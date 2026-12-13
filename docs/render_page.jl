#
# The page driver of the documentation: renders a page `weave/<problem>-<page>.jmd` into Markdown.
# It depends on Base alone; `docs/weave.jl` and the drivers in `weave/` include it.
#
# A page is Markdown with chunks of Julia code. A chunk opens with a line ```julia and closes with
# the next line ```, each with trailing spaces allowed and nothing else on the line. Each line
# outside a chunk is copied, a fenced block that is not a chunk (such as ```math) included; each
# chunk is replaced by what its code writes to standard output, so the pages print their results
# as Markdown. Chunk options, inline code `j … and `julia …, and a chunk whose value is not
# `nothing`, which would have to be displayed, are refused with an `ArgumentError` that names the
# page and the line: no page uses them. So are a chunk opened by ~~~julia, ~~~{julia} or
# ```{julia}, an inline code line that starts with `!` and white space, and a YAML header, a first
# line equal to `---`.
#

"""
    render_page(source, out_dir, mod) -> String

Render the page `source` into `<out_dir>/<stem of source>.md`, creating `out_dir`, and return
that path, `joinpath(out_dir, <stem>.md)`; an existing page file is overwritten.

Each chunk is evaluated in the module `mod` by `Base.include_string(mod, code, "<source>:<n>")`,
with `n` the line of the chunk's first code line, so an exception inside a chunk propagates as a
`LoadError` that names the page and the line, and the page file is not written. The chunks run with
`out_dir` as the working directory, so that the figures and plot pages that they write relative to
it land beside the page; the caller's working directory is restored afterwards, also after an
exception.

Raises an `ArgumentError` that names the page and the line for a chunk header with options, for
inline code outside a chunk, for a chunk that is not closed at the end of the file, for a chunk
whose value is not `nothing`, for a chunk opened by ```` ~~~julia ````, ```` ~~~{julia} ```` or
```` ```{julia} ````, for a line that starts with `!` and white space, and for a YAML header, a
first line equal to `---`.
"""
function render_page(source::AbstractString, out_dir::AbstractString, mod::Module)
    segments = page_segments(source)
    mkpath(out_dir)
    page = IOBuffer()
    cd(out_dir) do
        for segment in segments
            if segment isa String
                print(page, segment)
            else
                line, code = segment
                print(page, chunk_output(source, line, code, mod))
            end
        end
    end
    path = joinpath(out_dir, first(splitext(basename(source))) * ".md")
    write(path, take!(page))
    return path
end

# Splits the page `source` into the text between its chunks, kept byte for byte, and its chunks,
# each as `(line of its first code line, code)`. Raises the `ArgumentError`s of the page's form
# before any chunk runs.
function page_segments(source::AbstractString)
    lines = readlines(source; keep = true)
    segments = Union{String, Tuple{Int, String}}[]
    text = IOBuffer()
    i = 1
    while i <= length(lines)
        line = chomp(lines[i])
        if startswith(line, "```julia")
            rstrip(line) == "```julia" || throw(ArgumentError(
                "$(source):$(i): the chunk header \"$(line)\" holds options, " *
                "which the page driver does not read"))
            j = findnext(l -> rstrip(l) == "```", lines, i + 1)
            j === nothing && throw(ArgumentError(
                "$(source):$(i): the chunk is not closed before the end of the page"))
            push!(segments, String(take!(text)))
            push!(segments, (i + 1, join(lines[(i + 1):(j - 1)])))
            i = j + 1
        else
            occursin(r"`(j|julia)\s", line) && throw(ArgumentError(
                "$(source):$(i): inline code, which the page driver does not evaluate"))
            startswith(line, r"~~~\{?julia|```\{julia") && throw(ArgumentError(
                "$(source):$(i): a chunk fence other than ```julia, which the page driver does not read"))
            startswith(lines[i], r"!\s") && throw(ArgumentError(
                "$(source):$(i): an inline code line `! …`, which the page driver does not evaluate"))
            i == 1 && rstrip(line) == "---" &&
                throw(ArgumentError(
                    "$(source):$(i): a YAML header, which the page driver does not read"))
            print(text, lines[i])
            i += 1
        end
    end
    push!(segments, String(take!(text)))
    return segments
end

# Evaluates the chunk `code` of `source`, whose first code line is `line`, in `mod`, and returns
# what it wrote to standard output, ending in a newline unless empty. `redirect_stdout` takes a
# file, not an `IOBuffer`, so the output goes through a temporary file.
function chunk_output(source::AbstractString, line::Int, code::AbstractString, mod::Module)
    name = "$(source):$(line)"
    output = mktemp() do path, io
        value = redirect_stdout(io) do
            Base.include_string(mod, code, name)
        end
        value === nothing || throw(ArgumentError(
            "$(name): the chunk's value is a $(typeof(value)), not nothing; " *
            "the page driver writes a chunk's standard output and displays no value"))
        close(io)
        read(path, String)
    end
    return isempty(output) || endswith(output, '\n') ? output : output * "\n"
end
