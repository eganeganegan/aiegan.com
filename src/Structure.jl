using BioStructures, LinearAlgebra

const CIF = joinpath(@__DIR__, "..", "data", "10IM.cif")
const CHAPTERS = ("About", "Research", "Experience", "Projects", "Contributions", "Notes", "Contact")
const COLORS = ("#642bb0", "#08755e", "#a82d67", "#234ebc", "#43c6d8", "#ffcf55", "#af3d25")
const REGIONS = ("N-terminal helices", "Lys230 active site", "Barrel flank", "Central helices", "Helical flank", "Outer loops", "C-terminal region")
const Point = NTuple{3,Float64}

struct Backbone
    sequence_length::Int
    numbers::Vector{Int}
    positions::Vector{Point}
    marker::Point
    bonds::Vector{Int}
    secondary::Vector{Char}
    domains::Vector{Int}
    pocket::Vector{Int}
    centers::Vector{Point}
    radius::Float64
end

function annotations(cif, numbers)
    types = fill('L', length(numbers))
    for (table, code) in (("_struct_conf", 'H'), ("_struct_sheet_range", 'E'))
        strands = cif[table * ".beg_auth_asym_id"]
        starts = cif[table * ".beg_auth_seq_id"]
        stops = cif[table * ".end_auth_seq_id"]
        for i in findall(==("A"), strands)
            range = parse(Int, starts[i]):parse(Int, stops[i])
            types[findall(in(range), numbers)] .= code
        end
    end
    types
end

# Use the eight parallel beta strands to orient the barrel in the PCA frame.
# Their mean direction is oblique to the smallest principal axis in 10IM.
function align_backbone(ca, marker, cif, numbers)
    origin = sum(ca; dims=2) / size(ca, 2)
    centered = ca .- origin
    axes = eigen(Symmetric(centered * centered')).vectors
    strands = findall(==("AA1"), cif["_struct_sheet_range.sheet_id"])
    length(strands) == 8 || error("Expected the eight strands of the Chain A barrel")
    function strand(i)
        a = parse(Int, cif["_struct_sheet_range.beg_auth_seq_id"][i])
        b = parse(Int, cif["_struct_sheet_range.end_auth_seq_id"][i])
        normalize(ca[:,findfirst(==(b),numbers)] - ca[:,findfirst(==(a),numbers)])
    end
    z = normalize(sum(strand.(strands)))
    x = axes[:,3] - dot(axes[:,3],z)*z
    dot(x,centered[:,1]) < 0 && (x = -x)
    x = normalize(x)
    basis = hcat(x, cross(z,x), z)
    points = Point[Tuple(v) for v in eachcol(basis' * centered)]
    points, Tuple(basis' * (marker - vec(origin)))
end

function load_structure(path=CIF)
    cif = MMCIFDict(path)
    only(cif["_entry.id"]) == "10IM" || error("Expected 10IM")
    seq = count(==("A"), cif["_pdbx_poly_seq_scheme.asym_id"])
    chain = read(path, MMCIFFormat)["A"]
    ca = collectatoms(chain, standardselector, calphaselector)
    numbers = resnumber.(ca)
    numbers == collect(2:363) && seq == 364 || error("Unexpected Chain A residue coverage")
    # 10IM includes the initiator methionine in its numbering. Lys230 is
    # the Schiff-base lysine (Lys229 in the mature rabbit enzyme).
    lys = only(collectatoms(chain, a -> resname(a) == "LYS" && resnumber(a) == 230 && atomname(a) == "NZ"))
    points, marker = align_backbone(hcat(coords.(ca)...), coords(lys), cif, numbers)
    bonds = [i for i in 1:length(ca)-1 if numbers[i+1] == numbers[i]+1 &&
             norm(coords(ca[i+1]) - coords(ca[i])) < 4.5]
    # Include the catalytic residues and neighbors in the geometric pocket.
    pocket = [34,147,188,230]
    function domain(i)
        n = numbers[i]
        if any(r -> abs(n-r) <= 2, pocket) || dist(points[i], marker) <= 10
            return 2
        end
        n <= 65 ? 1 : n <= 141 ? 3 : n <= 220 ? 4 : n <= 261 ? 5 : n <= 289 ? 6 : 7
    end
    domains = domain.(eachindex(numbers))
    centers = [k == 2 ? marker : centroid(points[domains .== k]) for k in eachindex(CHAPTERS)]
    radius = maximum(norm, points)
    Backbone(seq, numbers, points, marker, bonds, annotations(cif,numbers), domains, pocket, centers, radius)
end

dist(a,b) = sqrt(sum(abs2, a .- b))
centroid(points) = ntuple(i -> sum(p[i] for p in points)/length(points), 3)

function ranges(model, k)
    selected = model.numbers[model.domains .== k]
    starts = [1; findall(!=(1), diff(selected)) .+ 1]
    [selected[a]:selected[b] for (a,b) in zip(starts, [starts[2:end] .- 1; length(selected)])]
end
