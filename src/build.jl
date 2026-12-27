include("Templates.jl")
include("Viewer.jl")
include("Styles.jl")

function site_origin()
    value = get(ENV,"SITE_URL","")
    if isempty(value) && isfile(".env")
        match_url = match(r"^SITE_URL\s*=\s*([^\r\n]+)"m,read(".env",String))
        isnothing(match_url) || (value = strip(match_url[1], [' ', '"', '\'']))
    end
    isempty(value) && return "https://aiegan.com"
    occursin(r"^https://[a-zA-Z0-9.-]+(:[0-9]+)?/?$",value) || error("SITE_URL must be an HTTPS origin")
    rstrip(value, '/')
end

function build_assets(output)
    cp("public", output)
    styles = mkpath(joinpath(output,"styles"))
    write(joinpath(styles,"portfolio.css"),PORTFOLIO_CSS)
    write(joinpath(styles,"protein.css"),PROTEIN_CSS)
    cp("content/projects/assets", joinpath(output,"assets"))
    write(joinpath(output,"viewer.js"),VIEWER)
end

function write_routes(build)
    for (path,target) in (("linear","/#about"),("research","/experience/"))
        dir = mkpath(joinpath(build.output,path))
        write(joinpath(dir,"index.html"),"""
        <!doctype html>
        <html lang="en"><head><meta charset="utf-8"><meta http-equiv="refresh" content="0;url=$target">
        <title>Portfolio</title></head><body>$(link(target,"Continue"))</body></html>
        """)
    end
    urls = join(("  <url><loc>$(escape_html(build.origin * path))</loc></url>" for path in build.paths),"\n")
    write(joinpath(build.output,"sitemap.xml"),"""
    <?xml version="1.0" encoding="UTF-8"?>
    <urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
    $urls
    </urlset>
    """)
    write(joinpath(build.output,"robots.txt"),"User-agent: *\nAllow: /\nSitemap: $(build.origin)/sitemap.xml\n")
end

function generate()
    site = load_site()
    model = load_structure()
    mktempdir(".") do staging
        build = (output=joinpath(staging,"site"), origin=site_origin(), paths=String[])
        build_assets(build.output)
        page!(build,"/",NAME,homepage(site,model))
        document_pages!(build,site)
        write_routes(build)
        # Publish only a complete build, preserving the last successful one on failure.
        backup = joinpath(staging,"previous")
        isdir("dist") && mv("dist",backup)
        try
            mv(build.output,"dist")
        catch
            isdir(backup) && mv(backup,"dist")
            rethrow()
        end
        println("Built $(length(build.paths)) pages and 2 redirects in dist/")
    end
end

cd(generate,joinpath(@__DIR__,".."))
