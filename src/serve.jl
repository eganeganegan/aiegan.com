using HTTP

const ROOT = joinpath(@__DIR__,"..","dist")
const MIME_TYPES = Dict(
    ".html" => "text/html; charset=utf-8", ".css" => "text/css", ".js" => "text/javascript",
    ".svg" => "image/svg+xml", ".png" => "image/png", ".webp" => "image/webp",
    ".woff2" => "font/woff2", ".xml" => "application/xml", ".txt" => "text/plain; charset=utf-8",
)
function response(request)
    request.method in ("GET","HEAD") || return HTTP.Response(405)
    uri = HTTP.URI(request.target)
    path = HTTP.unescapeuri(uri.path)
    any(p -> p in (".",".."),split(path,'/')) && return HTTP.Response(404)
    occursin('\0',path) && return HTTP.Response(400)
    file = joinpath(ROOT,lstrip(path,'/'))
    if isdir(file)
        if !endswith(path,'/')
            suffix = isempty(uri.query) ? "" : "?" * uri.query
            return HTTP.Response(302,["Location" => uri.path * "/" * suffix])
        end
        file = joinpath(file,"index.html")
    end
    isfile(file) || return HTTP.Response(404, "Not found")
    mime = get(MIME_TYPES,splitext(file)[2],"application/octet-stream")
    HTTP.Response(200,["Content-Type" => mime],request.method == "HEAD" ? UInt8[] : read(file))
end

function serve()
    isfile(joinpath(ROOT,"index.html")) || error("Build the site first with julia --project=. src/build.jl")
    port = parse(Int,get(ENV,"PORT","4327"))
    println("http://127.0.0.1:$port/")
    HTTP.serve(response,"127.0.0.1",port)
end
serve()
