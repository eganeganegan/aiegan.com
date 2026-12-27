function project_pages!(build, site)
    projects = site.projects
    rows = join("""<li class="project-row">$(link("/projects/$(p.id)/", p.data["title"]))</li>""" for p in projects)
    page!(build, "/projects/", "Projects", """<h1>Projects</h1><ul class="project-list">$rows</ul>""")
    tools = list_items("$(link("/projects/$(p.id)/",p.data["title"])), $(escape_html(join(p.data["technologies"],", ")))"
                       for p in projects if haskey(p.data,"github"))
    page!(build, "/uses/", "Uses", """
      <header class="page-intro"><h1>Uses</h1><p class="lede">Tools and languages from my published projects.</p></header>
      <section class="prose"><ul>$tools</ul></section>
      """; description="Languages and tools used in Anthony Egan's published projects.")
    for p in projects
        d = p.data
        repo = repository(site,p)
        language = get(repo,"language",nothing)
        primary = isnothing(language) ? "" : "<p>Primary GitHub language: $(escape_html(language))</p>"
        archived = get(repo,"archived",false) ? "<p>Archived on GitHub</p>" : ""
        year = d["year"] == 0 ? "" : " / $(d["year"])"
        page!(build, "/projects/$(p.id)/", d["title"], """
          <header class="page-intro">
            <a class="text-link back-link" href="/projects/">Back to all projects</a>
            <p class="meta eyebrow">$(escape_html(d["category"]))$year</p>
            <h1>$(escape_html(d["title"]))</h1>
            <div class="hero-links">$(project_links(p; standalone=true))</div>
          </header>
          <article class="project-detail">
            <aside class="meta project-facts" aria-label="Project information">
              <p>$(escape_html(get(d,"status","")))</p>
              <span>Technologies</span>
              <p>$(escape_html(join(d["technologies"],", ")))</p>
              $primary$archived
            </aside>
            <div class="prose">$(project_plate(p))$(p.rendered)</div>
          </article>
          """; description=d["summary"])
    end
end

function experience_pages!(build, entries)
    groups = Dict(key => String[] for key in ("research","professional","extracurricular"))
    for e in entries
        d = e.data
        path = "/experience/$(e.id)/"
        organization = escape_html(d["organization"])
        role = escape_html(d["role"])
        dates = escape_html(d["dates"])
        location = escape_html(get(d,"location",""))
        summary = escape_html(d["summary"])
        external = haskey(d,"link") ? link(d["link"],d["organization"]) : ""
        push!(groups[d["type"]], """
        <article class="experience-entry">
          <div class="meta entry-date">$dates<span>$location</span></div>
          <div><h3>$(link(path,d["organization"]))</h3><p class="role">$role</p><p>$summary</p></div>
        </article>
        """)
        page!(build,path,d["organization"], """
        <article class="prose">
          <nav class="document-links"><a href="/experience/">Experience</a></nav>
          <h1>$organization</h1>
          <p><strong>$role</strong></p>
          <p>$dates$(isempty(location) ? "" : ", $location")</p>
          <p>$summary</p>$(e.rendered)$external
        </article>
        """; description=d["summary"])
    end
    sections = join("""
        <section class="cv-section"><h2>$(titlecase(key))</h2>$(join(groups[key]))</section>
        """ for key in ("research","professional","extracurricular") if !isempty(groups[key]))
    page!(build,"/experience/","Experience", """
      <header class="page-intro" id="resume">
        <p class="meta">Résumé</p>
        <h1>Experience</h1>
        <p class="lede">Anthony Egan, Biochemistry at Cornell University</p>
      </header>$sections
    """)
end

function note_archive(notes)
    rows = map(notes) do n
        d = n.data
        topics = join(d["tags"]," / ")
        """
        <li>
          <time class="meta" datetime="$(d["date"])">$(d["date"])</time>
          $(link("/notes/$(n.id)/",d["title"]))
          <span class="meta note-tags">$(escape_html(topics))</span>
        </li>
        """
    end
    """
    <header class="page-intro"><h1>Notes</h1></header>
    <section aria-labelledby="archive-title">
      <div class="section-heading">
        <h2 id="archive-title">Archive</h2>
      </div>
      <div id="archive-notes"><ul class="note-list" role="list">$(join(rows))</ul></div>
      $(isempty(notes) ? "<p>No published notes yet.</p>" : "")

    </section>

    """
end

function related(title, collection, entries)
    isempty(entries) && return ""
    rows = list_items(link("/$collection/$(n.id)/",n.data["title"]) for n in entries)
    """<section class="related-projects"><h2>$title</h2><ul>$rows</ul></section>"""
end

function note_page(site, i)
    n = site.notes[i]
    d = n.data
    toc = ""
    if d["toc"] && length(n.headings) > 1
        rows = join("""<li class="$(h.level == 3 ? "subsection" : "")">$(link("#$(h.id)",h.title))</li>""" for h in n.headings)
        toc = """<nav class="note-toc" aria-label="Table of contents"><h2>Contents</h2><ul>$rows</ul></nav>"""
    end
    others = filter(e -> e.id != n.id,site.notes)
    backlinks = filter(e -> occursin("/notes/$(n.id)/",e.body),others)
    similar = filter(e -> !isempty(intersect(d["tags"],e.data["tags"])),others)
    projects = filter(p -> p.id in d["relatedProjects"],site.projects)
    neighbors = join("""
        <a href="/notes/$(site.notes[j].id)/"><span class="meta">$label</span>$(escape_html(site.notes[j].data["title"]))</a>
        """ for (j,label) in ((i+1,"Older"),(i-1,"Newer")) if checkbounds(Bool,site.notes,j))
    updated = haskey(d,"updated") ? """<span>Updated <time datetime="$(d["updated"])">$(d["updated"])</time></span>""" : ""
    """
    <article class="note-article">
      <header class="page-intro">
        <a class="text-link back-link" href="/notes/">Back to notes archive</a>
        <div class="meta note-dates">
          <span>Published <time datetime="$(d["date"])">$(d["date"])</time></span>$updated
        </div>
        <h1>$(escape_html(d["title"]))</h1>
        <p class="meta note-labels">$(escape_html(join(d["tags"]," / ")))</p>
      </header>
      $toc
      <div class="prose">$(n.rendered)</div>
      $(related("Related projects","projects",projects))
      $(related("Related notes","notes",first(similar,5)))
      $(related("Linked from","notes",backlinks))
      $(isempty(neighbors) ? "" : """<nav class="note-neighbors" aria-label="Adjacent notes">$neighbors</nav>""")
    </article>
    """
end

function document_pages!(build, site)
    for doc in site.documents
        title = doc.data["title"]
        heading = doc.id == "about" ? "About" : escape_html(title)
        page!(build,document_path(doc.id),title,"""<article class="prose"><h1>$heading</h1>$(doc.rendered)</article>""";
              description=doc.data["description"])
    end
    project_pages!(build,site)
    experience_pages!(build,site.experience)
    page!(build,"/notes/","Notes",note_archive(site.notes);
          description="A research notebook on structural biology, molecular dynamics, and scientific software.")
    for (i,n) in enumerate(site.notes)
        page!(build,"/notes/$(n.id)/",n.data["title"],note_page(site,i); description=n.data["description"],article=true)
    end
end
