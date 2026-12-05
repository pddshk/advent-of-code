using StatsBase

filename = joinpath(@__DIR__, "input.txt")

parseinput(filename) = parse.(Int, eachline(filename))

function part1(inp)
    cm = collect(countmap(inp))
    partialsort!(cm, 1:3; rev=true, by=last)
    return @views prod(p[1] for p in cm[1:3])
end

in = parseinput(filename)

println(part1(in))

function part2(inp)
    cm = collect(countmap(inp))
    partialsort!(cm, 1:3; by=last)
    return @views prod(p[1] for p in cm[1:3])
end

println(part2(in))
