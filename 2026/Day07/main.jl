filename = joinpath(@__DIR__, "input.txt")

@enum RefType direct_ from_ between_

struct Instruction
    reftype::RefType
    ref1::String
    ref2::String
    coord::Tuple{Int,Int}
    Instruction(coord::Tuple{Int,Int}) = new(direct_, "", "", coord)
    Instruction(ref1::AbstractString, coord::Tuple{Int,Int}) = new(from_, ref1, "", coord)
    Instruction(ref1::AbstractString, ref2::AbstractString) = new(between_, ref1, ref2, (0, 0))
end

struct Repo
    instructions::Dict{String,Instruction}
    coords::Dict{String,Tuple{Int,Int}}
    function Repo(rawinstructions::Dict{<:AbstractString,Instruction})
        instructions = Dict{String,Instruction}()
        coords = Dict{String,Tuple{Int,Int}}()
        for (name, instruction) in rawinstructions
            if instruction.reftype == direct_
                coords[name] = instruction.coord
            else
                instructions[name] = instruction
            end
        end
        return new(instructions, coords)
    end
end

function Base.getindex(r::Repo, name::String)
    haskey(r.coords, name) && return r.coords[name]
    haskey(r.instructions, name) || return nothing
    instruction = r.instructions[name]
    if instruction.reftype == from_
        parent = r[instruction.ref1]
        isnothing(parent) && return nothing
        r.coords[name] = parent .+ instruction.coord
    else
        parent1 = r[instruction.ref1]
        parent2 = r[instruction.ref2]
        isnothing(parent1) && return nothing
        isnothing(parent2) && return nothing
        r.coords[name] = (r[instruction.ref1] .+ r[instruction.ref2]) .÷ 2
    end
    pop!(r.instructions, name)
    return r.coords[name]
end

function parseinput(filename)
    Iterators.map(eachline(filename)) do line
        if (m = match(r"(\S+) is at (-?\d+),(-?\d+)", line)) !== nothing
            m.captures[1] => Instruction(Tuple(parse.(Int, m.captures[2:3])))
        elseif (m = match(r"(\S+) is ([+-]\d+),([+-]\d+) from (\S+)", line)) !== nothing
            m.captures[1] => Instruction(m.captures[4], Tuple(parse.(Int, m.captures[2:3])))
        elseif (m = match(r"(\S+) is between (\S+) and (\S+)", line)) !== nothing
            m.captures[1] => Instruction(m.captures[2], m.captures[3])
        else
            error("unknown instruction $line")
        end
    end |> Dict |> Repo
end

inp = parseinput(filename)

part1(inp::Repo) = inp["SHOVEL"]

println(part1(inp))

function part2(inp::Repo)
    for name in keys(inp.instructions)
        inp[name]
    end
end

println(part2(inp))

