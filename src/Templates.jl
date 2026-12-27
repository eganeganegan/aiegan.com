include("Content.jl")
include("ProteinTTYRenderer.jl")

const NAME = "Anthony Egan"
const DESCRIPTION = "Cornell University student working across computational structural biology, molecular dynamics, and scientific software."
const EMAIL = "aie25@cornell.edu"
const LINKS = [
    (label="GitHub", href="https://github.com/eganeganegan"),
    (label="LinkedIn", href="https://www.linkedin.com/in/anthony-egan/"),
    (label="ORCID", href="https://orcid.org/0009-0005-0222-1653"),
    (label="Email", href="mailto:$EMAIL"),
]

escape_html(s) = replace(string(s), '&'=>"&amp;", '<'=>"&lt;", '>'=>"&gt;", '"'=>"&quot;", '\''=>"&#39;")
script_json(value) = replace(JSON3.write(value), "<"=>"\\u003c")
link(href, label) = """<a href="$(escape_html(href))">$(escape_html(label))</a>"""
list_items(items) = join(("<li>$item</li>" for item in items), "\n")
function head(origin, path, title, description; article=false)
    home = path == "/"
    page_title = escape_html(home ? NAME : "$title - $NAME")
    canonical = escape_html(origin * path)
    kind = article ? "article" : "website"
    styles = home ? ("portfolio","protein") : ("portfolio",)
    css = join(("""<link rel="stylesheet" href="/styles/$style.css">""" for style in styles))
    person = Dict("@context"=>"https://schema.org", "@type"=>"Person", "name"=>NAME,
                  "url"=>origin * "/", "sameAs"=>[l.href for l in LINKS[1:2]])
    schema = home ? """<script type="application/ld+json">$(script_json(person))</script>""" : ""
    """
    <head>
      <meta charset="utf-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <meta name="description" content="$(escape_html(description))">
      <meta name="theme-color" content="#101010">
      <meta property="og:title" content="$page_title">
      <meta property="og:description" content="$(escape_html(description))">
      <meta property="og:site_name" content="$NAME">
      <meta property="og:type" content="$kind">
      <meta property="og:url" content="$canonical">
      <meta property="og:image" content="$(escape_html(origin))/triangle-spiral.webp">
      <meta property="og:image:alt" content="Three white triangular spirals on black">
      <link rel="canonical" href="$canonical">
      <link rel="icon" type="image/svg+xml" href="/favicon.svg">
      $css

      $schema
      <title>$page_title</title>
    </head>
    """
end

function page!(build, path, title, body; description=DESCRIPTION, article=false)
    path in build.paths && error("Duplicate page: $path")
    push!(build.paths, path)
    dir = mkpath(joinpath(build.output, lstrip(path,'/')))
    metadata = head(build.origin, path, title, description; article)
    content = if path == "/"
        """<body><main id="main">$body</main><script type="module" src="/viewer.js"></script></body>"""
    else
        """
        <body>
          <main id="main" class="document-main">
            <a class="portfolio-return" href="/">Portfolio</a>
            $body
          </main>

        </body>
        """
    end
    write(joinpath(dir, "index.html"), """
    <!doctype html>
    <html lang="en" id="top">
    $metadata
    $content
    </html>
    """)
end

include("Portfolio.jl")
include("Documents.jl")
