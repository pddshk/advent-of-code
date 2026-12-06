using DataStructures
using BenchmarkTools
using Base.MultiplicativeInverses: SignedMultiplicativeInverse

filename = joinpath(@__DIR__, "input.txt")

function parseinput(filename)
    raw = read(filename, String)
    return [parse_op(op.captures[1]) for op in eachmatch(r"\[(.*?)\]", raw)]
end

@enum OpType append_ div_ mul_ oct_ replace_

struct Op
    type::OpType
    arg1::Int
    arg2::Int
end

Base.broadcastable(x::Op) = Ref(x)
function replc(n, old, new)
    n == 0 && return old == 0 ? new : 0
    res, pos = 0, 1
    while n > 0
        d = n % 10
        res += (d == old ? new : d) * pos
        n ÷= 10
        pos *= 10
    end
    return res
end

function oct(number)
    res = 0
    pos = 1
    while number > 0
        res += pos * (number % 8)
        pos *= 10
        number ÷= 8
    end
    return res
end

function parse_op(op)
    if op == "bksp"
        Op(div_, 10, 0)
    elseif op == "oct"
        Op(oct_, 0, 0)
    elseif startswith(op, "*")
        Op(mul_, parse(Int, op[2:end]), 0)
    elseif occursin("->", op)
        old, new = parse.(Int, split(op, "->"))
        Op(replace_, old, new)
    elseif startswith(op, "/")
        Op(div_, parse(Int, op[2:end]), 0)
    else
        Op(append_, parse(Int, op), 0)
    end
end

@inbounds function batch_exec!(dst, src, op::Op)
    a, b = op.arg1, op.arg2
    if op.type == append_
        for k in eachindex(dst, src)
            v = src[k]
            r = 10v + a
            dst[k] = ifelse(r > 9999, v, r)
        end
    elseif op.type == mul_
        for k in eachindex(dst, src)
            v = src[k]
            r = v * a
            dst[k] = ifelse(r > 9999, v, r)
        end
    elseif op.type == div_
        inv = SignedMultiplicativeInverse(a)
        for k in eachindex(dst, src)
            dst[k] = div(src[k], inv)
        end
    elseif op.type == oct_
        for k in eachindex(dst, src)
            v = src[k]
            r = oct(v)
            dst[k] = ifelse(r > 9999, v, r)
        end
    else
        for k in eachindex(dst, src)
            v = src[k]
            r = replc(v, a, b)
            dst[k] = ifelse(r > 9999, v, r)
        end
    end
end

@inbounds @views function part1(ops, frame)
    nops = length(ops)
    track = fill(false, 10000)
    res = 0
    frame[1] = 0
    frame_size = 1
    for _ in 1:3 
        src = frame[1:frame_size]
        for i in nops:-1:1
            batch_exec!(frame[((i-1)*frame_size+1):(i*frame_size)], src, ops[i])
        end

        w = 0
        for r in 1:(nops*frame_size)
            x = frame[r]
            track[x+1] && continue
            track[x+1] = true
            res += x
            w += 1
            frame[w] = x
        end
        frame_size = w
    end
    return res
end

@inbounds @views function part2(ops, frame)
    nops = length(ops)

    track = fill(false, 10000)
    track[1] = true
    # frame = Vector{Int}(undef, 10000 * nops)
    frame[1] = 0
    frame_size = 1
    res = 0

    while frame_size != 0
        # expand: block i gets ops[i] applied to frame[1:fs].
        # Go in reverse so block 1 (which is the source) is overwritten last.
        src = frame[1:frame_size]
        for i in nops:-1:1
            batch_exec!(frame[((i-1)*frame_size+1):(i*frame_size)], src, ops[i])
        end

        # filter + dedup + accumulate, compacting into the front of frame
        w = 0
        for r in 1:(nops*frame_size)
            x = frame[r]
            track[x+1] && continue
            track[x+1] = true
            res += x
            w += 1
            frame[w] = x
        end
        frame_size = w
    end
    return res
end

ops = parseinput(filename)
frame = Vector{Int}(undef, 10000 * length(ops))

println(part1(ops, frame))
display(@benchmark part1(ops, frame))
println(part2(ops, frame))
display(@benchmark part2(ops, frame))
