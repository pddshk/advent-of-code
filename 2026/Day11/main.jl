filename = joinpath(@__DIR__, "input.txt")

@enum InstructionType add_ sub_
@enum ConditionType none_ gt_ lt_

struct Instruction
    type::InstructionType
    val::Int
    condtype::ConditionType
    condval::Int
end

Base.broadcastable(i::Instruction) = Ref(i)

function Instruction(s::AbstractString)
    _, expr = split(s, " = ")
    expr = split(expr, " if ")
    condtype = none_
    condval = 0
    if length(expr) == 2
        expr, cond = expr
        condtype = occursin('<', cond) ? lt_ : gt_
        condval = parse(Int, split(cond, r" [<>] ")[end])
    else
        expr = expr[1]
    end
    type = occursin('+', expr) ? add_ : sub_
    val = parse(Int, split(expr, r" [+-] ")[type == add_ ? 2 : 1])
    Instruction(type, val, condtype, condval)
end

function cond(val::Integer, i::Instruction)
    return (i.condtype == lt_ && val < i.condval) || (i.condtype == gt_ && val > i.condval)
end

function exec(acc::Integer, instruction::Instruction)
    (instruction.condtype == none_
        || cond(acc, instruction)
        || return acc
    )
    return instruction.val + (instruction.type == add_ ? acc : -acc)
end

parseinput(filename) = Instruction.(eachline(filename))

function part1(instructions::AbstractVector{Instruction})
    foldl(exec, instructions; init=2026)
end

instructions = parseinput(filename)
println(part1(instructions))

function exec_continuous(acc::StepRange{T}, instruction::Instruction) where T<:Integer
    (instruction.condtype == none_
        || cond(acc.start, instruction)
        || return acc
    )
    return instruction.val .+ (instruction.type == add_ ? acc : .-acc)
end

function rev_exec_continuous(acc::StepRange, instruction::Instruction, cond::Bool)
    cond || return acc
    res = acc .- instruction.val
    res = instruction.type == add_ ? res : -res
    res = res.step < 0 ? reverse(res) : res
    return res
end

function push_doms!(doms, doms_types, dom::StepRange, instruction::Instruction)
    cut = instruction.condval
    if cut in dom
        lo = dom.start:1:cut
        hi = (cut+1):1:dom.stop
        push!(doms, lo, hi)
        push!(doms_types, cond(first(lo), instruction), cond(first(hi), instruction))
    else
        push!(doms, dom)
        push!(doms_types, cond(first(dom), instruction))
    end
end

function rev_exec(acc::StepRange, instruction::Instruction)
    dom1 = rev_exec_continuous(acc, instruction, true)
    instruction.condtype == none_ && return [dom1]
    doms = typeof(acc)[]
    sizehint!(doms, 4)
    doms_types = Bool[]
    sizehint!(doms_types, 4)
    push_doms!(doms, doms_types, dom1, instruction)
    push_doms!(doms, doms_types, acc, instruction)
    ims = intersect.(exec_continuous.(doms, instruction), Ref(acc))
    doms .= rev_exec_continuous.(ims, instruction, doms_types)
    filter!(!isempty, doms)
    return doms
end

function domain(instruction::Instruction, acc::Vector{StepRange{T, Int}}) where T
    res = vcat(rev_exec.(acc, instruction)...)::Vector{StepRange{T, Int}}
    sort!(res; by=first)
    to_delete = Int[]
    for i in 2:length(res)
        prev = res[i-1]
        next = res[i]
        if next.start - 1 <= prev.stop
            res[i] = min(prev.start, next.start):max(prev.stop, next.stop)
            push!(to_delete, i-1)
        end
    end
    deleteat!(res, to_delete)
    res
end

function part2(instructions; init=[2026:1:2026])
    sum(length, foldr(domain, instructions; init=init))
end

println(part2(instructions))
