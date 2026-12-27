using Markdown, Dates, JSON3, TOML

const REQUIRED = Dict(
    "projects" => ("title", "summary", "category", "technologies"),
    "experience" => ("organization", "summary", "role", "dates", "type"),
    "notes" => ("title", "date", "description"),
    "documents" => ("title", "description"),
)

struct Entry{K}
    id::String
    data::Dict{String,Any}
    body::String
    rendered::String
    headings::Vector{NamedTuple}
end

struct Portfolio
    about::Entry{:documents}
    research::Entry{:experience}
    experience::Vector{Entry{:experience}}
    projects::Vector{Entry{:projects}}
    notes::Vector{Entry{:notes}}
    contact::Entry{:documents}
    documents::Vector{Entry{:documents}}
    repositories::Dict{String,Any}
end

# The existing files use a flat frontmatter dialect. Keep unquoted text
# verbatim, including punctuation, and parse typed values separately.
function frontmatter(header)
    data = Dict{String,Any}()
    for line in split(header,'\n')
        isempty(strip(line)) && continue
        key, raw = split(line, ':'; limit=2)
        value = strip(raw)
        haskey(data,key) && error("Duplicate field $key")
        data[key] = if startswith(value, '[') && endswith(value, ']')
            [String(strip(v, [' ', '"', '\''])) for v in split(value[2:end-1],',';keepempty=false)]
        elseif startswith(value, '{')
            TOML.parse("preview = " * replace(value, r"(image|alt):" => s"\1 ="))["preview"]
        elseif startswith(value, '"') || value in ("true","false") || occursin(r"^-?\d+$",value)
            TOML.parse("value = " * value)["value"]
        else
            String(value)
        end
    end
    data
end

function validate!(data, collection, file)
    for key in REQUIRED[collection]
        haskey(data, key) || error("$file is missing $key")
        key == "technologies" || data[key] isa String || error("$file: expected text for $key")
    end
    haskey(data,"featured") && !(data["featured"] isa Bool) && error("$file: expected a boolean for featured")
    for key in ("github", "docs", "link")
        haskey(data, key) && !occursin(r"^https?://[^\s/]+"i, data[key]) && error("$file: invalid $key URL")
    end
    if collection == "notes"
        for key in ("tags", "relatedProjects")
            get!(data, key, String[])
        end
        for key in ("draft", "toc")
            get!(data, key, false) isa Bool || error("$file: expected a boolean for $key")
        end
        date = Date(data["date"])
        Date(get(data, "updated", data["date"])) >= date || error("$file: update precedes publication")
    elseif collection == "projects"
        get!(data, "order", 100)
        get!(data, "year", 0)
        for key in ("order", "year")
            data[key] isa Int || error("$file: expected an integer for $key")
        end
        if haskey(data, "preview")
            preview = data["preview"]
            image = preview["image"]
            image == "./assets/" * basename(image) ||
                error("$file: expected a project image in ./assets/")
            isfile(joinpath(dirname(file), image)) || error("$file: missing image $image")
            isempty(strip(preview["alt"])) && error("$file: missing image description")
        end
        get(data, "status", "Active") in ("Active","Experimental","Archived","Proposed","Released","Research") ||
            error("$file: invalid status")
    elseif collection == "experience"
        data["type"] in ("research","professional","extracurricular") || error("$file: invalid experience type")
        haskey(data, "start") && Date(data["start"])
    end
    for key in ("technologies", "tags", "relatedProjects")
        haskey(data, key) || continue
        values = data[key]
        values isa Vector && all(x -> x isa String, values) || error("$file: expected a list of strings for $key")
    end
end

function render_markdown(body)
    doc = Markdown.parse(body)
    rendered = repr(MIME"text/html"(), doc)
    headings = NamedTuple[]
    seen = Dict{String,Int}()
    rendered = replace(rendered, r"<h[23]>.*?</h[23]>" => function (tag)
        title = replace(tag, r"<[^>]+>" => "")
        slug = strip(replace(lowercase(title), r"[^\p{L}\p{N}]+" => "-"), '-')
        count = get(seen,slug,0)
        seen[slug] = count + 1
        id = count == 0 ? slug : "$slug-$count"
        level = parse(Int, tag[3])
        push!(headings, (;id, title, level))
        replace(tag, "<h$level>" => """<h$level id="$id"><a class="anchor" href="#$id" aria-label="Permalink"></a>""")
    end)
    rendered, headings
end

function load_collection(collection)
    dir = joinpath("content", collection)
    entries = Entry{Symbol(collection)}[]
    for file in readdir(dir; join=true)
        endswith(file, ".md") || continue
        source = replace(read(file, String), "\r\n" => "\n")
        parts = match(r"\A---\n(.*?)\n---(?:\n|\z)(.*)\z"s, source)
        isnothing(parts) && error("Missing frontmatter: $file")
        data = frontmatter(parts[1])
        id = splitext(basename(file))[1]
        occursin(r"^[a-zA-Z0-9][a-zA-Z0-9._-]*$", id) || error("Invalid slug: $file")
        validate!(data, collection, file)
        collection == "notes" && data["draft"] && continue
        body = strip(parts[2])
        rendered, headings = render_markdown(body)
        push!(entries, Entry{Symbol(collection)}(id, data, body, rendered, headings))
    end
    entries
end

function load_site()
    projects = sort!(load_collection("projects"); by=p -> (p.data["order"], -p.data["year"], p.id))
    experience = sort!(load_collection("experience"); by=e -> (-Dates.value(Date(get(e.data,"start","0001-01-01"))), e.id))
    notes = sort!(load_collection("notes"); by=n -> (-Dates.value(Date(n.data["date"])), n.id))
    documents = load_collection("documents")
    repos = JSON3.read(read("content/github-repositories.json",String))
    repositories = Dict(lowercase(repo["html_url"]) => repo for repo in repos)
    entry(items, id) = only(filter(x -> x.id == id, items))
    Portfolio(entry(documents,"about"), entry(experience,"banavali-lab"), experience,
              projects, notes, entry(documents,"contact"), documents, repositories)
end

repository(site, p) = get(site.repositories, lowercase(get(p.data,"github","")), Dict())
document_path(id) = id in ("about","contact","now") ? "/$id/" : "/documents/$id/"
