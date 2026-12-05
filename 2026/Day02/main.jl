using IterTools

filename = joinpath(@__DIR__, "input.txt")

parseinput(filename) = read(filename, String)[1:(end-1)]

const pattern = "roygbv"
const ind = Dict(val => ind for (ind, val) in enumerate(pattern))

inp = parseinput(filename)

index_input(input) = pushfirst!([ind[c] for c in input], 1)

const distances = [(i == j) ? 6 : mod(j-i, 6) for (i, src) in enumerate(pattern), (j, dst) in enumerate(pattern)]

part1(inp) = sum(distances[i, j] for (i, j) in IterTools.partition(index_input(inp), 2, 1))

println(part1(inp))

const pattern2 = "oygbvr"
const ind2 = Dict(val => ind for (ind, val) in enumerate(pattern2))
mysort(inp) = sort!(collect(inp); by=c -> ind2[c], rev=true)
part2(inp) = part1(mysort(inp))
println(part2(inp))
