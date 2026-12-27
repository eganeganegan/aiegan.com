include("ProteinTTYRenderer.jl")

function preview()
    model = load_structure()
    height, width = displaysize(stdout)
    cols = clamp(min(width, 2*(height-2)), 32, 160)
    section = "--research" in ARGS ? 2 : 0
    frame = render_frame(model; cols, rows=cols÷2, section, ascii="--ascii" in ARGS)
    if "--color" in ARGS || (stdout isa Base.TTY && !haskey(ENV,"NO_COLOR"))
        for row in axes(frame.glyphs,1)
            for col in axes(frame.glyphs,2)
                glyph = frame.glyphs[row,col]
                glyph == ' ' && (print(' '); continue)
                color = color_for(frame.colors[row,col],frame.depth[row,col],section)
                rgb = join((parse(Int,color[i:i+1];base=16) for i in (2,4,6)), ";")
                print("\e[38;2;",rgb,"m",glyph)
            end
            println("\e[0m")
        end
    else
        println(frame_text(frame))
    end
    println("PDB 10IM · Chain A · $(length(model.positions)) Cα · Aldolase A")
end
preview()
