using Dates, JSON3

const GITHUB_USER = "eganeganegan"
const CONTRIBUTION_FILE = joinpath(@__DIR__, "..", "data", "github-contributions.json")

# Match each calendar cell to its own tooltip, since GitHub groups cells by
# weekday in the HTML. Validate the full year before replacing the cache.
function contribution_days(html)
    counts = Dict{String,Int}()
    for tip in eachmatch(r"<tool-tip\b[^>]*\bfor=\"(contribution-day-component-[^\"]+)\"[^>]*>\s*(No|[\d,]+) contributions?\b", html)
        counts[tip[1]] = tip[2] == "No" ? 0 : parse(Int, replace(tip[2], "," => ""))
    end
    days = map(collect(eachmatch(r"<td\b[^>]*\bdata-date=\"([\d-]+)\"[^>]*\bid=\"(contribution-day-component-[^\"]+)\"[^>]*\bdata-level=\"([0-4])\"", html))) do cell
        (; date=string(Date(cell[1])), count=counts[cell[2]], level=parse(Int,cell[3]))
    end
    sort!(days; by=d -> d.date)
    length(days) in (365,366) || error("Incomplete GitHub contribution calendar")
    all(diff(Date.(getproperty.(days,:date))) .== Day(1)) || error("Nonconsecutive calendar dates")
    summary = match(r"id=\"js-contribution-activity-description\"[^>]*>\s*([\d,]+)\s+contributions?",html)
    total = parse(Int,replace(summary[1],","=>""))
    sum(d.count for d in days) == total || error("Calendar counts disagree with GitHub total")
    days
end

function recent_pulls(response)
    response.incomplete_results && error("Incomplete GitHub pull request search")
    map(response.items) do pr
        pr.user.login == GITHUB_USER || error("Unexpected pull request author")
        path = match(r"^https://github\.com/([\w.-]+/[\w.-]+)/pull/(\d+)$",pr.html_url)
        isnothing(path) && error("Invalid GitHub pull request URL")
        status = !isnothing(pr.pull_request.merged_at) ? "Merged" : titlecase(pr.state)
        (; repository=String(path[1]), number=pr.number, title=pr.title, status, url=pr.html_url)
    end
end

function contributions()
    profile = "https://github.com/$GITHUB_USER"
    heading = """<h2 id="contributions-title">Contributions.</h2>"""
    isfile(CONTRIBUTION_FILE) || return heading * link(profile,"GitHub profile")
    data = JSON3.read(read(CONTRIBUTION_FILE,String))
    days = data.days
    start, stop = Date(first(days).date), Date(last(days).date)
    total = sum(d.count for d in days)
    weeks = cld(length(days) + dayofweek(start)%7, 7)
    cells = map(enumerate(days) |> collect) do (index, day)
        position = index - 1 + dayofweek(start)%7
        label = "$(day.date) · $(day.count) $(day.count == 1 ? "contribution" : "contributions")"
        """<span data-level="$(day.level)" title="$label" style="grid-row:$(position%7+1);grid-column:$(position÷7+1)"></span>"""
    end
    pulls = map(data.pulls) do pr
        label = "$(pr.repository) #$(pr.number)"
        """
        <li>
          <span class="meta">$(escape_html(label)) · $(escape_html(pr.status))</span>
          $(link(pr.url,pr.title))
        </li>
        """
    end
    """
    $heading
    <p class="panel-lede">$total contributions on $(link(profile,"GitHub"))</p>
    <figure class="activity">
      <div class="calendar" style="--weeks:$weeks" role="img" aria-label="Daily GitHub activity from $start through $stop">
        $(join(cells))
      </div>
      <figcaption class="meta">$(Dates.format(start,"u d, yyyy")) – $(Dates.format(stop,"u d, yyyy"))</figcaption>
    </figure>
    <h3>Recent pull requests</h3>
    <ul class="pulls">$(join(pulls))</ul>
    """
end
