using Test

filename = joinpath(@__DIR__, "input.txt")

function parseinput(filename)
    seed, start, len = map(eachline(filename)) do line
        split(line, ": ")[2]
    end
    password = Password(seed)
    start = parse(Int, start)
    len = parse(Int, len)
    return password, start:(start+len-1)
end

struct Password
    seed::String
end

Base.broadcastable(x::Password) = Ref(x)

function find_step(seed_length::Integer, ind::Integer)
    return floor(Int, (1 + sqrt(1 - 8(seed_length + 1 - ind))) / 2)
end

dst_offset(seed_length::Integer, step::Integer) = seed_length + step*(step-1)÷2 + 1

function Base.getindex(p::Password, i::Integer)
    seed_length = length(p.seed)
    i <= seed_length && return p.seed[i]
    step_no = find_step(seed_length, i)
    # @show step_no
    pos_in_dst = i - dst_offset(seed_length, step_no) + 1
    # @show pos_in_dst
    src = 2step_no - pos_in_dst
    # @show src
    return p[src]
end

p = Password("abcdefgh")
@test String(getindex.(p, 9:18)) == "acbedcgfed"

p, rng = parseinput(filename)

getrng(p, rng) = String(getindex.(p, rng))

getrng(p, rng) |> println  # part 1
getrng(p, rng .+ 100000000000000) |> println  # part 2
