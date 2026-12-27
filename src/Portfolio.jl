include("Contributions.jl")
function panel(id, content; kind=id)
    node = kind in ("projects","project") ? "" : """data-node-page="$id" """
    """
    <section class="portfolio-section panel-$kind" id="$id" aria-labelledby="$id-title" $node tabindex="-1">
      $content
    </section>
    """
end

function project_image(p)
    preview = get(p.data, "preview", nothing)
    isnothing(preview) && return ""
    file = basename(preview["image"])
    """<img src="/assets/$(escape_html(file))" alt="$(escape_html(preview["alt"]))" loading="lazy">"""
end

const DIAGRAMS = Dict(
    "mesh" => ("Submit job","Controller","Workers"),
    "ribosome-analysis" => ("Structure","Binding site","Contact map"),
    "proteintty" => ("Coordinates","Projection","Terminal"),
    "ensembleql" => ("Trajectory","Predicates","Events"),
    "runwatch" => ("Process","Scientific log","Monitor"),
)

function project_plate(p)
    if haskey(p.data,"preview")
        return """<figure class="project-plate">$(project_image(p))</figure>"""
    end
    p.id == "casmi26" && return spectrum()
    haskey(DIAGRAMS,p.id) || return ""
    labels = DIAGRAMS[p.id]
    grid = join("""<path d="M$x 0v235"/>""" for x in 10:20:330) *
           join("""<path d="M0 $y h340"/>""" for y in 8:20:228)
    steps = map(collect(enumerate(labels))) do (i,label)
        arrow = i < length(labels) ? """<path class="diagram-arrow" d="M81 40v12h53v13m-4-5 4 5 4-5"/>""" : ""
        """
        <g transform="translate($(36+53*(i-1)) $(32+65*(i-1)))">
          <rect class="diagram-node" width="162" height="40"/>
          <text x="15" y="25">$label</text>$arrow
        </g>
        """
    end
    """
    <figure class="project-plate">
      <svg viewBox="0 0 340 235" role="img" aria-label="$(join(labels,", then "))">
        <g class="diagram-grid">$grid</g>$(join(steps))
      </svg>
    </figure>
    """
end

function project_links(p; standalone=false)
    github = standalone ? "Source on GitHub" : "GitHub"
    join(link(p.data[key], label) for (key,label) in (("github",github),("docs","Documentation")) if haskey(p.data,key))
end

function project_panel(p)
    d = p.data
    category = join([d[k] for k in ("category","status") if haskey(d,k)], " / ")
    panel("projects/$(p.id)", """
    <div class="individual-project">
        <p class="panel-kicker">$(escape_html(category))</p>
        <h3 id="projects/$(p.id)-title">$(escape_html(d["title"]))</h3>
        <p class="project-summary">$(escape_html(d["summary"]))</p>
        <p class="project-technologies">$(escape_html(join(d["technologies"]," / ")))</p>
        <div class="project-actions">$(project_links(p))</div>
    </div>
    <details><summary>Project details</summary>
      $(project_plate(p))
      <div class="prose inline-content">$(p.rendered)</div>
    </details>
    """; kind="project")
end

function experience_item(entry)
    d = entry.data
    details = isempty(entry.body) ? "" : """
    <details><summary>Details</summary><div class="prose inline-content">$(entry.rendered)</div></details>
    """
    """
    <li id="experience/$(entry.id)" tabindex="-1">
      <span class="entry-when">$(escape_html(d["dates"]))</span>
      <div>
        <h3>$(escape_html(d["organization"]))</h3>
        <p class="experience-role">$(escape_html(d["role"]))</p>
        <p class="experience-summary">$(escape_html(d["summary"]))</p>
        $details
      </div>
    </li>
    """
end

function portfolio_content(site, model)
    research = site.research.data
    project_index = list_items(link("#projects/$(p.id)", p.data["title"]) for p in site.projects)
    notes = list_items("""
        <time datetime="$(n.data["date"])">$(n.data["date"])</time>
        <details id="notes/$(n.id)">
          <summary>$(escape_html(n.data["title"]))</summary>
          <div class="prose inline-content">$(n.rendered)</div>
        </details>
        """ for n in site.notes)
    contacts = list_items(link(l.href,l.label) for l in LINKS if l.label != "Email")

    """
    <div class="reading">
        $(panel("about", """
          <div class="about-layout">
            <div>
              <h2 id="about-title">About.</h2>
              <p class="panel-lede">I study biochemistry at Cornell and build software for scientific research.</p>
              <p>I'm interested in computational structural biology, molecular simulation, and how structural models can inform therapeutic discovery.</p>
            </div>
            $(backbone_plate(model))
          </div>
        """))
        $(panel("research", """
          <div class="research-layout">
            <div><h2 id="research-title">Research.</h2>
              <p class="panel-lede">How do ribosomal structures help explain antibiotic recognition?</p>
            </div>
            <div class="research-entry">
              <p class="panel-kicker">$(escape_html(research["dates"]))</p>
              <h3>$(escape_html(research["organization"]))</h3>
              <p>$(escape_html(research["summary"]))</p>
              <a class="panel-link" href="#experience/banavali-lab">Research experience</a>
              <a class="panel-link" href="#projects/ribosome-analysis">RibosomeAnalysis.jl</a>
            </div>
          </div>
        """))
        $(panel("experience", """
          <h2 id="experience-title">Experience.</h2>
          <ul class="experience-ledger">$(join(experience_item.(site.experience)))</ul>
        """))
        <div data-node-page="projects" tabindex="-1">
          $(panel("projects", """
            <div class="projects-layout">
              <h2 id="projects-title">Projects.</h2>
              <ol class="project-index">$project_index</ol>
            </div>
          """))
          $(join(project_panel.(site.projects)))
        </div>
        $(panel("contributions", contributions()))
        $(panel("notes", """
          <div class="projects-layout">
            <h2 id="notes-title">Notes.</h2>
            <ul class="notes-ledger">$notes</ul>
          </div>
        """))
        $(panel("contact", """
          <div class="projects-layout">
            <div>
              <h2 id="contact-title">Contact.</h2>
              <p class="panel-lede">$(link("mailto:$EMAIL", EMAIL))</p>
            </div>
            <ul class="contact-ledger">$contacts<li><a href="#experience">Résumé</a></li></ul>
          </div>
          <div class="panel-foot"><a class="panel-action" href="#intro">Return to the beginning</a></div>
        """))
    </div>
    """
end

function spectrum()
    # A schematic stick plot with no experimental values or peak assignments.
    sticks = (14, 32, 11, 47, 20, 13, 82, 29, 54, 15, 26, 9, 43, 19, 12, 66, 9, 20, 8)
    peaks = join("M$(24+14i) 100v-$(h)" for (i,h) in enumerate(sticks))
    """
    <figure class="project-plate">
      <svg viewBox="0 0 320 126" role="img" aria-label="Illustrative stick mass spectrum">
        <path d="M18 8V100H310$peaks" fill="none" stroke="currentColor" stroke-width="1"/>
        <text x="288" y="118">m/z</text>
      </svg>
    </figure>
    """
end

function backbone_plate(model)
    xy(p) = "$(round(120+3.6p[1];digits=1)) $(round(120-3.6p[2];digits=1))"
    path = join("M$(xy(model.positions[i]))L$(xy(model.positions[i+1]))" for i in model.bonds)
    strands = join("M$(xy(model.positions[i]))L$(xy(model.positions[i+1]))" for i in model.bonds
                   if model.secondary[i] == model.secondary[i+1] == 'E')
    """
    <figure class="backbone-plate">
      <svg viewBox="0 0 240 240" role="img" aria-label="Chain A of 10IM viewed along the TIM barrel axis">
        <path d="$path" fill="none" stroke="#8a8a84" stroke-width="1"/>
        <path d="$strands" fill="none" stroke="#f1f0eb" stroke-width="1"/>
      </svg>
    </figure>
    """
end

function fallback(model)
    frame = render_frame(model; cols=112, rows=56)
    art = IOBuffer()
    for row in axes(frame.glyphs,1)
        last_color = ""
        for col in axes(frame.glyphs,2)
            glyph = frame.glyphs[row,col]
            glyph == ' ' && (print(art, ' '); continue)
            color = color_for(frame.colors[row,col], frame.depth[row,col], 0)
            if color != last_color
                isempty(last_color) || print(art,"</span>")
                print(art,"<span style=\"color:$color\">")
                last_color = color
            end
            print(art,glyph)
        end
        isempty(last_color) || print(art,"</span>")
        println(art)
    end
    """<noscript><pre class="fallback" role="img" aria-label="10IM Chain A, Cα trace with Lys230">$(String(take!(art)))</pre></noscript>"""
end

function model_data(model)
    hud = ["PDB 10IM::Chain A::$(length(model.positions)) Cα::Aldolase A"]
    for k in eachindex(CHAPTERS)
        assigned = ranges(model,k)
        extent = "$(first(first(assigned)))–$(last(last(assigned)))"
        region = k == 2 ? "Lys230 site ($(length(assigned)) segments)" : REGIONS[k]
        push!(hud, "10IM:A::res $extent::$region")
    end
    palette = [[[color_for(k,d,section) for d in 0:8] for k in 1:MARKER] for section in 0:length(CHAPTERS)]
    (; points=model.positions, bonds=model.bonds .- 1, domains=model.domains,
       marker=model.marker, centers=[(0.,0.,0.); model.centers], radius=model.radius,
       cameras=FOCUS, hud, palette, dots=DOTS, ramp=RAMP)
end

function homepage(site, model)
    nav = join("""<a href="#$(lowercase(label))" style="--color:$(COLORS[i])">$label</a>"""
               for (i,label) in enumerate(CHAPTERS))
    data = model_data(model)
    """
    <div id="intro" style="--sections:$(length(CHAPTERS)+1)">
      <details class="sections">
        <summary>Sections</summary>
        <nav aria-label="Portfolio">$nav</nav>
      </details>
      <a class="overview" href="#intro" hidden>Overview</a>
      <h1>$NAME</h1>
      <canvas id="protein" role="img" aria-label="Orthographic Cα trace of 10IM Chain A. Drag to rotate or select a region."></canvas>
      $(fallback(model))
      <a class="explore" href="#about">Scroll to explore</a>
      <div class="hud">
        <button type="button" id="mode" hidden aria-label="Toggle Braille or ASCII">Braille</button>
        <output>$(data.hud[1])</output>
      </div>
      $(portfolio_content(site, model))
      <script type="application/json" id="structure">$(script_json(data))</script>
    </div>
    """
end
