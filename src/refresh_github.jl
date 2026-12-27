using HTTP
include("Contributions.jl")

function fetch_github(url)
    headers = ["User-Agent"=>"aiegan.com portfolio"]
    response = HTTP.get(url,headers; readtimeout=15, retry=false)
    String(response.body)
end

function refresh()
    days = contribution_days(fetch_github("https://github.com/users/$GITHUB_USER/contributions"))
    url = "https://api.github.com/search/issues?q=author%3A$GITHUB_USER+type%3Apr+is%3Apublic&sort=updated&order=desc&per_page=5"
    pulls = recent_pulls(JSON3.read(fetch_github(url)))
    snapshot = (; days, pulls)
    mktemp(dirname(CONTRIBUTION_FILE)) do file, io
        JSON3.write(io,snapshot)
        close(io)
        mv(file,CONTRIBUTION_FILE;force=true)
    end
    println("GitHub through $(last(days).date): $(sum(d.count for d in days)) contributions, $(length(pulls)) pull requests")
end

refresh()
