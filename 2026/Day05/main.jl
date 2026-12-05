filename = joinpath(@__DIR__, "input.txt")

function parseinput(filename)
    raw = read(filename, String)
    return op.(eachmatch(r"\[.*?\]", raw))
end

function op(m)
    if (mm = match(r"\[(\d+)\]", m.match)) !== nothing
        app(parse(Int, mm.captures[1]))
    elseif (mm = match(r"\[\*(\d+)\]", m.match)) !== nothing
        mul(parse(Int, mm.captures[1]))
    elseif (mm = match(r"\[/(\d+)\]", m.match)) !== nothing
        divide(parse(Int, mm.captures[1]))
    elseif (mm = match(r"\[(\d+)->(\d+)\]", m.match)) !== nothing
        replc(parse(Int, mm.captures[1]), parse(Int, mm.captures[2]))
    elseif m.match == "[oct]"
        oct
    elseif m.match == "[bksp]"
        bksp
    else
        identity
    end
end

app(dgt) = number -> number * 10 + dgt
mul(num) = number -> number * num
divide(num) = number -> number ÷ num

function replc(old, new)
    function __replace(number)
        number == old == 0 && return new
        pos = 1
        while pos <= number
            tmp = number ÷ pos
            dgt = tmp % 10
            if dgt == old
                number -= old * pos
                number += new * pos
            end
            pos *= 10
        end
        return number
    end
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

bksp(number) = number ÷ 10

input = parseinput(filename)

function part1(input)
    res = Set{Int}()
    for op1 in input
        push!(res, op1(0))
    end
    for op1 in input, op2 in input
        push!(res, op1(op2(0)))
    end
    for op1 in input, op2 in input, op3 in input
        push!(res, op1(op2(op3((0)))))
    end
    sum(res)
end

println(part1(input))

function part2(input)
    res = Set{Int}()
    step = Set{Int}()
    nextstep = Set{Int}(0)
    while step != nextstep
        union!(res, step)
        empty!(step)
        union!(step, nextstep)
        empty!(nextstep)
        for op in input, arg in step
            opres = op(arg)
            push!(nextstep, opres > 9999 ? arg : opres)
        end
    end
    union!(res, step)
    return sum(res)
end

println(part2(input))
