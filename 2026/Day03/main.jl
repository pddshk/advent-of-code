filename = joinpath(@__DIR__, "input.txt")

parseinput(filename) = stack(str -> [c == '#' for c in str], eachline(filename))

input = parseinput(filename)

diagmove(ind) = ind + CartesianIndex(1, 1)

function valid(input, tople, botri)
    return input[botri] && input[tople[1], botri[2]] && input[botri[1], tople[2]]
end

function part1(input)
    tople = findfirst(input)
    res = 0
    while !isnothing(tople)
        botri = diagmove(tople)
        while checkbounds(Bool, input, botri)
            res += valid(input, tople, botri)
            botri = diagmove(botri)
        end
        tople = findnext(input, nextind(input, tople))
    end
    return res
end

println(part1(input))

function valid2(input, tople, botri)
    tople[1] < botri[1] && tople[2] <= botri[2] || return false
    diag = Tuple(botri - tople) .// 2
    center = Tuple(tople) .+ diag
    topri = center .+ (diag[2], -diag[1])
    any(!isinteger, topri) && return false
    topri = CartesianIndex(Int.(topri))
    botle = CartesianIndex(Int.(center .+ (-diag[2], diag[1])))
    return checkbounds(Bool, input, topri) && checkbounds(Bool, input, botle) && input[topri] && input[botle]
end

function part2(input)
    trees = findall(input)
    sort!(trees)
    res = 0
    for (i, tople) in enumerate(trees)
        for botri in @view trees[i+1:end]
            res += valid2(input, tople, botri)
        end
        @info res
    end
    return res
end

part2(input)
