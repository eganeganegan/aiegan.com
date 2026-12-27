using Test
include("../src/Templates.jl")
cd(joinpath(@__DIR__,".."))

@testset "Deposited 10IM chain A" begin
    model = load_structure()
    @test model.sequence_length == 364
    @test model.numbers == collect(2:363)
    @test length(model.positions) == 362
    @test length(model.bonds) == 361
    @test all(model.numbers[i+1] == model.numbers[i]+1 for i in model.bonds)
    @test norm(centroid(model.positions)) < 1e-10
    @test model.centers[2] == model.marker
    @test dist(model.marker,model.positions[findfirst(==(230),model.numbers)]) < 7
    @test Set(model.secondary) == Set(['H','E','L'])
    @test all(model.domains[findfirst(==(r),model.numbers)] == 2 for r in model.pocket)
    @test sort(vcat([collect(r) for k in eachindex(CHAPTERS) for r in ranges(model,k)]...)) == model.numbers
    @test all(k -> k in model.domains,eachindex(CHAPTERS))
    for ascii in (true,false), section in 0:length(CHAPTERS)
        frame = render_frame(model; section, ascii)
        @test size(frame.glyphs) == (56,112)
        @test section in (0,2) ? count(==(MARKER),frame.colors) == 1 : any(==(section),frame.colors)
        @test ascii ? all(isascii,frame.glyphs) : all(c -> c in (' ', '✳') || '⠁' <= c <= '⣿',frame.glyphs)
    end
    art = read("dist/index.html", String)
    fallback_frame = match(r"<pre class=\"fallback\"[^>]*>(.*?)</pre>"s,art).captures[1]
    @test chomp(replace(fallback_frame,r"<[^>]+>" => "")) == frame_text(render_frame(model))
end

@testset "Published portfolio" begin
    site = load_site()
    @test length(site.projects) == 7
    @test length(site.experience) == 5
    @test length(site.notes) == 2
    @test length(site.documents) == 3
    html = read("dist/index.html", String)
    for items in (site.projects,site.experience,site.notes)
        for item in items
            @test isempty(item.body) || occursin(item.rendered,html)
            for key in ("summary","title","organization","role","dates","github","docs")
                haskey(item.data,key) || continue
                @test occursin(escape_html(item.data[key]),html)
            end
        end
    end
    for doc in site.documents
        @test occursin(doc.rendered,read(joinpath("dist", lstrip(document_path(doc.id),'/'),"index.html"), String))
    end
    for l in LINKS
        @test occursin(l.href,html)
    end
    @test !ispath("dist/workstation")
    @test !isfile("dist/styles/workstation.css")
    @test !occursin("/workstation/", read("dist/viewer.js",String))
    for page in ("linear","research","projects","notes","experience","uses")
        @test isfile(joinpath("dist",page,"index.html"))
    end
    for (dir,_,files) in walkdir("dist"), file in files
        @test !(splitext(file)[2] in (".ts",".astro",".mjs"))
        endswith(file,".js") && @test file == "viewer.js" && dir == "dist"
    end
end

@testset "Public contribution calendar" begin
    snapshot = JSON3.read(read(CONTRIBUTION_FILE,String))
    days = snapshot.days
    @test length(days) in (365,366)
    @test all(diff(Date.(getproperty.(days,:date))) .== Day(1))
    @test all(day -> day.count >= 0 && 0 <= day.level <= 4, days)
    section = contributions()
    @test count("data-level=", section) == length(days)
    @test occursin("$(sum(day.count for day in days)) contributions", section)
    @test all(pr -> occursin(pr.url, section),snapshot.pulls)
    @test occursin(section,read("dist/index.html",String))
    @test_throws ErrorException contribution_days("<html>Incomplete response</html>")
end
