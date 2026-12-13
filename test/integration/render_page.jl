using Markdown
using Test

include(joinpath(@__DIR__, "..", "..", "docs", "render_page.jl"))

# The fixture's chunks call `fixture_run`, which only this module defines, and print Markdown
# through `show(stdout, "text/markdown", …)` as `run_list` and `run_poincare` do.
module FixtureModule
using Markdown
using Markdown: MD, Paragraph, LineBreak
_linebreak(io) = show(io, "text/markdown", MD(Paragraph([LineBreak()])))
function fixture_run(k)
    show(stdout, "text/markdown", Markdown.parse("## Method $(k)"))
    _linebreak(stdout)
    show(stdout, "text/markdown", Markdown.parse("[Plots](method$(k).md)"))
    _linebreak(stdout)
    show(stdout, "text/markdown",
        Markdown.parse("**Simulation crashed after $(k) of 10 time steps: solver error – Unstable.**"))
    _linebreak(stdout)
    show(stdout, "text/markdown", Markdown.parse("![fixture](figures/method$(k).png)"))
    nothing
end
end

# The module in which the chunks of the edge pages run.
module ChunkModule end

# Drops trailing spaces and collapses runs of blank lines, which Markdown does not read.
normalise(s) = strip(replace(join(rstrip.(split(s, '\n')), '\n'), r"\n{3,}" => "\n\n"))

# The reference page is a rendering on Julia 1.13, whose Markdown standard library
# prints a hard line break, `LineBreak()`, as an empty line; Julia 1.15 prints it as a line that
# holds only `\`. On a Julia other than 1.13 the comparison drops such a line first.
hardbreaks(s) = VERSION.minor == 13 ? s : replace(s, r"^\\$"m => "")

# Writes `text` to `<dir>/<name>` and returns the path.
function write_page(dir, name, text)
    path = joinpath(dir, name)
    write(path, text)
    return path
end

# The `ArgumentError` that `render_page(source, out_dir, ChunkModule)` raises, or `nothing`.
function argument_error(source, out_dir)
    try
        render_page(source, out_dir, ChunkModule)
    catch err
        err isa ArgumentError && return err
        rethrow()
    end
    return nothing
end

@testset "The fixture renders as the reference page" begin
    mktempdir() do dir
        out = joinpath(dir, "out")
        fixtures = joinpath(@__DIR__, "..", "fixtures")
        path = render_page(joinpath(fixtures, "page.jmd"), out, FixtureModule)
        @test path == joinpath(out, "page.md")
        @test isfile(path)
        @test normalise(hardbreaks(read(path, String))) ==
              normalise(read(joinpath(fixtures, "page.expected.md"), String))
    end
end

@testset "A chunk runs in the output directory" begin
    mktempdir() do dir
        caller = mkdir(joinpath(dir, "caller"))
        good = write_page(dir, "good.jmd", "# Page\n\n```julia\nwrite(\"written.txt\", \"x\"); nothing\n```\n")
        bad = write_page(dir, "bad.jmd",
            "# Page\n\n```julia\nwrite(\"written.txt\", \"x\"); nothing\n```\n\n```julia\nerror(\"boom\")\n```\n")
        # `pwd()` returns the resolved path, and a temporary directory can lie below a link, such as
        # `/var` on macOS, so the directories are compared by `realpath`
        cd(caller) do
            out = joinpath(dir, "out")
            render_page(good, out, ChunkModule)
            @test isfile(joinpath(out, "written.txt"))
            @test !isfile(joinpath(caller, "written.txt"))
            @test realpath(pwd()) == realpath(caller)

            out_bad = joinpath(dir, "out-bad")
            @test_throws LoadError render_page(bad, out_bad, ChunkModule)
            @test isfile(joinpath(out_bad, "written.txt"))
            @test !isfile(joinpath(caller, "written.txt"))
            @test realpath(pwd()) == realpath(caller)
        end
    end
end

@testset "A relative output directory" begin
    mktempdir() do dir
        source = write_page(dir, "rel.jmd", "# Page\n\n```julia\nprint(\"out\")\n```\n")
        cd(dir) do
            path = render_page(source, joinpath("a", "b"), ChunkModule)
            @test path == joinpath("a", "b", "rel.md")
            @test read(path, String) == "# Page\n\nout\n"
        end
    end
end

@testset "A page with no chunk is copied" begin
    mktempdir() do dir
        text = "# Poincaré Invariants\n\nThe step Δt and the one-form ϑ.  \n\n```math\nI_{1} = \\oint_{\\gamma} \\vartheta_{i} (q) \\, dq^{i}\n```\n\nLast line, no newline"
        source = write_page(dir, "plain.jmd", text)
        out = joinpath(dir, "out")
        mkpath(out)
        write(joinpath(out, "plain.md"), "an older page")
        path = render_page(source, out, ChunkModule)
        @test read(path) == codeunits(text)
    end
end

@testset "An empty chunk, its header and its closer with trailing spaces" begin
    mktempdir() do dir
        source = write_page(dir, "empty.jmd", "# Page\n\n```julia  \n```  \n\nText\n")
        path = render_page(source, joinpath(dir, "out"), ChunkModule)
        @test read(path, String) == "# Page\n\n\nText\n"
    end
end

@testset "A chunk value that is not nothing" begin
    mktempdir() do dir
        source = write_page(dir, "value.jmd", "# Page\n\nText\n\n```julia\n1 + 1\n```\n")
        out = joinpath(dir, "out")
        err = argument_error(source, out)
        @test err isa ArgumentError
        @test err !== nothing &&
              err.msg ==
              "$(source):6: the chunk's value is a $(Int), not nothing; " *
              "the page driver writes a chunk's standard output and displays no value"
        @test !isfile(joinpath(out, "value.md"))
    end
end

@testset "An exception in a chunk" begin
    mktempdir() do dir
        source = write_page(dir, "boom.jmd", "# Page\n\n```julia\nx = 1\nerror(\"boom\")\n```\n")
        out = joinpath(dir, "out")
        err = try
            render_page(source, out, ChunkModule)
            nothing
        catch e
            e
        end
        @test err isa LoadError
        @test err.file == "$(source):4"
        @test err.line == 2
        @test err.error == ErrorException("boom")
        @test !isfile(joinpath(out, "boom.md"))
    end
end

@testset "A chunk header with options" begin
    mktempdir() do dir
        headers = (("semicolon.jmd", "```julia; echo = true"),
            ("brace.jmd", "```julia{echo = true}"))
        for (name, header) in headers
            source = write_page(dir, name, "# Page\n\nText\n\n$(header)\nprint(\"x\")\n```\n")
            err = argument_error(source, joinpath(dir, "out"))
            @test err isa ArgumentError
            @test err !== nothing &&
                  err.msg ==
                  "$(source):5: the chunk header \"$(header)\" holds options, " *
                  "which the page driver does not read"
        end
    end
end

@testset "Inline code" begin
    mktempdir() do dir
        lines = (("j.jmd", "Inline `j 2 + 3` here."),
            ("julia.jmd", "Inline `julia 2 + 3` here."))
        for (name, line) in lines
            source = write_page(dir, name, "# Page\n\n$(line)\n")
            err = argument_error(source, joinpath(dir, "out"))
            @test err isa ArgumentError
            @test err !== nothing &&
                  err.msg ==
                  "$(source):3: inline code, which the page driver does not evaluate"
        end
    end
end

@testset "A chunk that is not closed" begin
    mktempdir() do dir
        source = write_page(dir, "open.jmd", "# Page\n\nText\n\n```julia\nprint(\"x\")\n")
        err = argument_error(source, joinpath(dir, "out"))
        @test err isa ArgumentError
        @test err !== nothing &&
              err.msg ==
              "$(source):5: the chunk is not closed before the end of the page"
    end
end

@testset "Other chunk fences, inline code lines and a YAML header" begin
    mktempdir() do dir
        out = joinpath(dir, "out")
        fence = "a chunk fence other than ```julia, which the page driver does not read"
        bang = "an inline code line `! …`, which the page driver does not evaluate"
        yaml = "a YAML header, which the page driver does not read"
        cases = (("tilde.jmd", "# Page\n\n~~~julia\nnothing\n~~~\n", 3, fence),
            ("tilde-braces.jmd", "# Page\n\n~~~{julia}\nnothing\n~~~\n", 3, fence),
            ("braces.jmd", "# Page\n\n```{julia}\nnothing\n```\n", 3, fence),
            ("bang.jmd", "# Page\n\n! 2 + 3\n", 3, bang),
            ("bang-bare.jmd", "# Page\n\n!\n2 + 3\n", 3, bang),
            ("yaml.jmd", "---\ntitle: Page\n---\n\n# Page\n", 1, yaml))
        for (name, text, line, phrase) in cases
            source = write_page(dir, name, text)
            err = argument_error(source, out)
            @test err isa ArgumentError
            @test err !== nothing && err.msg == "$(source):$(line): $(phrase)"
            @test !isfile(joinpath(out, first(splitext(name)) * ".md"))
        end
        # The same characters elsewhere on a line, and a `---` below the first line, are text.
        text = "# Page\n\nA line with ! 2 + 3 and ~~~julia inside.\n\n" *
               "![figure](figure.png)\n\n---\n\nText.\n"
        source = write_page(dir, "text.jmd", text)
        @test read(render_page(source, out, ChunkModule), String) == text
    end
end
