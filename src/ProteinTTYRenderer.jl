include("Structure.jl")

const DOTS = (1, 8, 2, 16, 4, 32, 64, 128)
const RAMP = ".:;=+xX#@"
const FOCUS = ((0.10,0.18,1.0), (0.34,0.45,1.85), (0.0,0.0,2.6),
               (-0.4,0.42,1.85), (-0.37,-0.28,1.9), (0.12,-0.38,2.05), (0.38,-0.32,1.9), (0.46,0.14,1.85))
const MARKER = length(CHAPTERS) + 1
const INK = "#f1f0eb"
const BACKGROUND = "#101010"

struct Frame
    glyphs::Matrix{Char}
    colors::Matrix{Int}
    depth::Matrix{Int}
end

function project(p, center, yaw, pitch, scale, width, height)
    x,y,z = p .- center
    sy,cy = sincos(yaw)
    sp,cp = sincos(pitch)
    u = cy*x + sy*z
    w = cy*z - sy*x
    (width/2 + u*scale, height/2 - (cp*y - sp*w)*scale, sp*y + cp*w)
end

function render_frame(model; cols=112, rows=56, section=0, ascii=false, camera=FOCUS[section+1])
    width, height = 2cols, 4rows
    yaw, pitch, zoom = camera
    center = section == 0 ? (0.,0.,0.) : model.centers[section]
    scale = min(width,height) * 0.55 * zoom / model.radius
    screen(p) = project(p, center, yaw, pitch, scale, width, height)
    positions = screen.(model.positions)
    zbuffer = fill(-Inf, width, height)
    owners = zeros(Int, width, height)
    function plot(x,y,z,owner)
        a, b = floor(Int,x)+1, floor(Int,y)+1
        # Slightly wider strokes on the nearer half of the molecule.
        thickness = z >= -0.15model.radius ? 1 : 0
        for u in a:a+thickness, v in b:b+thickness
            if 1 <= u <= width && 1 <= v <= height && z > zbuffer[u,v]
                zbuffer[u,v] = z
                owners[u,v] = owner
            end
        end
    end
    for i in model.bonds
        a,b = positions[i],positions[i+1]
        steps = max(1,ceil(Int,2max(abs(b[1]-a[1]),abs(b[2]-a[2]))))
        for j in 0:steps
            t = j/steps
            p = a .+ t .* (b .- a)
            plot(p..., model.domains[i + (t >= 0.5)])
        end
    end
    glyphs = fill(' ',rows,cols)
    colors = zeros(Int,rows,cols)
    depth = zeros(Int,rows,cols)
    for col in 1:cols, row in 1:rows
        mask = 0
        z = -Inf
        for j in 0:3, i in 0:1
            x,y = 2col-1+i,4row-3+j
            owners[x,y] == 0 && continue
            mask |= DOTS[2j+i+1]
            if zbuffer[x,y] > z
                z = zbuffer[x,y]
                colors[row,col] = owners[x,y]
            end
        end
        mask == 0 && continue
        level = clamp(floor(Int, 4 + z*6/model.radius), 0, 8)
        depth[row,col] = level
        glyphs[row,col] = ascii ? RAMP[level+1] : Char(0x2800 + mask)
    end
    # Mark the catalytic nitrogen in front of the backbone.
    if section in (0,2)
        x,y,_ = screen(model.marker)
        col,row = floor(Int,x/2)+1, floor(Int,y/4)+1
        if 1 <= col <= cols && 1 <= row <= rows
            glyphs[row,col] = ascii ? '*' : '✳'
            colors[row,col] = MARKER
            depth[row,col] = 8
        end
    end
    Frame(glyphs, colors, depth)
end

function color_for(owner, depth, section)
    owner == MARKER && return INK
    section != 0 && owner != section && return depth < 4 ? "#2a2a28" : "#383834"
    color = COLORS[owner]
    # Preserve the section hue at mid-depth, tint the leading edges toward the ink.
    weight = (depth-2)/10
    target = weight < 0 ? BACKGROUND : INK
    rgb(c,i) = parse(Int,c[i:i+1];base=16)
    "#" * join(string(round(Int, rgb(color,i)*(1-abs(weight))+rgb(target,i)*abs(weight));base=16,pad=2)
               for i in (2,4,6))
end

function frame_text(frame)
    join((join(row) for row in eachrow(frame.glyphs)), "\n")
end
