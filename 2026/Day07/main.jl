filename = joinpath(@__DIR__, "input.txt")

@enum RefType direct_ from_ between_

struct Instruction
    reftype::RefType
    ref1::String
    ref2::String
    coord::Complex{Int}
    Instruction(coord::Complex{Int}) = new(direct_, "", "", coord)
    Instruction(ref1::AbstractString, coord::Complex{Int}) = new(from_, ref1, "", coord)
    Instruction(ref1::AbstractString, ref2::AbstractString) = new(between_, ref1, ref2, 0)
end

function parseinput(filename)::Vector{Pair{String, Instruction}}
    map(eachline(filename)) do line
        if (m = match(r"(\S+) is at (-?\d+),(-?\d+)", line)) !== nothing
            m.captures[1] => Instruction(complex(parse.(Int, m.captures[2:3])...))
        elseif (m = match(r"(\S+) is ([+-]\d+),([+-]\d+) from (\S+)", line)) !== nothing
            m.captures[1] => Instruction(m.captures[4], complex(parse.(Int, m.captures[2:3])...))
        elseif (m = match(r"(\S+) is between (\S+) and (\S+)", line)) !== nothing
            m.captures[1] => Instruction(m.captures[2], m.captures[3])
        else
            error("unknown instruction $line")
        end
    end
end

function collect_var_names(d::Vector{Pair{String, Instruction}})
    res = Set{String}()
    for (name, instruction) in d
        push!(res, name)
        push!(res, instruction.ref1)
        push!(res, instruction.ref2)
    end
    delete!(res, "")
    res = sort!(collect(res); rev=true)
    return Dict(name => i for (i, name) in enumerate(res))
end

function solve(d)
    var_names = collect_var_names(d)
    A = zeros(Complex{Int}, length(d), length(var_names))
    b = Vector{Complex{Int}}(undef, length(d))
    for (i, (name, instruction)) in enumerate(d)
        if instruction.reftype == from_
            A[i, var_names[name]] = 1
            A[i, var_names[instruction.ref1]] = -1
            b[i] = instruction.coord
        elseif instruction.reftype == between_
            A[i, var_names[name]] = -2
            A[i, var_names[instruction.ref1]] = 1
            A[i, var_names[instruction.ref2]] = 1
            b[i] = 0
        elseif instruction.reftype == direct_
            A[i, var_names[name]] = 1
            b[i] = instruction.coord
        end
    end
    return round.(Complex{Int}, A \ b), var_names
end

inp = parseinput(filename)
solution, var_names = solve(inp)

function where_is(solution, var_names, name)
    res = solution[var_names[name]]
    return "$(real(res)),$(imag(res))"
end

println(where_is(solution, var_names, "SHOVEL"))
println(where_is(solution, var_names, "X"))

