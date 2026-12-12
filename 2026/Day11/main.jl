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

function rev_exec!(target, acc::StepRange, instruction::Instruction, doms_types)
    dom1 = rev_exec_continuous(acc, instruction, true)
    if instruction.condtype == none_
        push!(target, dom1)
        return
    end
    push_doms!(target, doms_types, dom1, instruction)
    push_doms!(target, doms_types, acc, instruction)
    ndoms = length(doms_types)
    for i in 1:ndoms
        ti = i + length(target) - ndoms
        target[ti] = rev_exec_continuous(intersect(exec_continuous(target[ti], instruction), acc), instruction, doms_types[i])
    end
    nothing
end

function domain!(res, instruction::Instruction, acc::Vector{StepRange{T,Int}}, doms_types) where T
    for interval in acc
        empty!(doms_types)
        rev_exec!(res, interval, instruction, doms_types)
    end
    filter!(!isempty, res)
    sort!(res; by=first)
    for i in 2:length(res)
        prev = res[i-1]
        next = res[i]
        if next.start - 1 <= prev.stop
            res[i] = min(prev.start, next.start):max(prev.stop, next.stop)
            res[i-1] = 1:0
        end
    end
    filter!(!isempty, res)
    res
end

function part2(instructions; init=[2026:1:2026])
    res1 = copy(init)
    res2 = StepRange{Int,Int}[]
    sizehint!(res1, 90000)
    sizehint!(res2, 90000)
    doms_types = Bool[]
    sizehint!(doms_types, 4)
    for instruction in reverse(instructions)
        empty!(res2)
        domain!(res2, instruction, res1, doms_types)
        res1, res2 = res2, res1
    end
    sum(length, res1)
end

println(part2(instructions))
