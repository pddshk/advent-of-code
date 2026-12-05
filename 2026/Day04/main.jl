filename = joinpath(@__DIR__, "input.txt")

parseinput(filename) = collect(eachline(filename))

function has_pattern(len, barcode)
    patt = fill('?', len)
    for window in Iterators.partition(barcode, len)
        for (i, (dst, src)) in enumerate(Iterators.zip(patt, window))
            src == '?' && continue
            src != dst != '?' && return false
            patt[i] = src
        end
    end
    return true
end

function instruction_length(barcode)
    uniq = Set(barcode)
    delete!(uniq, '?')
    length(uniq) <= 1 && return 1
    for len in length(uniq):length(barcode)
        if has_pattern(len, barcode)
            return len
        end
    end
end

input = parseinput(filename)

part1(input) = sum(instruction_length, input)

println(part1(input))

part2(input) = instruction_length(prod(input))

println(part2(input))
