filename = joinpath(@__DIR__, "input.txt")
testfile = joinpath(@__DIR__, "testinput.txt")

function parseinput(filename)
    mat = stack(Vector{Char}, eachline(filename)) |> permutedims
    return mat
end


const UP = CartesianIndex(-1, 0)
const DOWN = CartesianIndex(1, 0)
const LEFT = CartesianIndex(0, -1)
const RIGHT = CartesianIndex(0, 1)
const UD = '|'
const LR = '-'
const RD = 'F'
const LD = '7'
const RU = 'L'
const LU = 'J'
const EMPTY = '.'
const BLOCK = '#'

const dirs = Set([UP, DOWN, LEFT, RIGHT])

const per_char_costs = Dict(
    UD => 2,
    LR => 3,
    RD => 5,
    LD => 7,
    RU => 11,
    LU => 13,
    EMPTY => 0,
    BLOCK => 0,
)

const _dir2char = (
    Set((UP, DOWN)) => UD,
    Set((LEFT, RIGHT)) => LR,
    Set((RIGHT, DOWN)) => RD,
    Set((LEFT, DOWN)) => LD,
    Set((RIGHT, UP)) => RU,
    Set((LEFT, UP)) => LU,
)

function dir2char(d)
    for (dirs, c) in _dir2char
        issetequal(d, dirs) && return c
    end
    return EMPTY
end

const _accepts_dir = Dict(
    UD => Set((UP, DOWN)),
    LR => Set((LEFT, RIGHT)),
    RD => Set((LEFT, UP)),
    LD => Set((RIGHT, UP)),
    LU => Set((RIGHT, DOWN)),
    RU => Set((LEFT, DOWN)),
    BLOCK => Set(),
    EMPTY => dirs,
)
print_cost(p) = print_cost(p[1], p[2])

function print_cost(i::CartesianIndex{2}, c::Char)
    return per_char_costs[c] * (i[1] + 1000(i[2] - 1))
end

function can_connect(board, src, direction)
    dst = src + direction
    checkbounds(Bool, board, dst) || return false
    return direction in _accepts_dir[board[dst]]
end

function must_connect(board, src, direction)
    dst = src + direction
    checkbounds(Bool, board, dst) || return false
    board[dst] == '.' && return false
    return direction in _accepts_dir[board[dst]]
end

function deduce!(board)
    changed_any = false
    _can_connect = Set{CartesianIndex{2}}()
    _must_connect = Set{CartesianIndex{2}}()
    for i in eachindex(IndexCartesian(), board)
        board[i] == '.' || continue
        empty!(_can_connect)
        empty!(_must_connect)
        union!(_can_connect, dirs)
        for dir in dirs
            can_connect(board, i, dir) || delete!(_can_connect, dir)
            must_connect(board, i, dir) && push!(_must_connect, dir)
        end
        would_connect = if length(_must_connect) == 2
            _must_connect
        elseif length(_can_connect) == 2
            _can_connect
        end
        if !isnothing(would_connect)
            board[i] = dir2char(would_connect)
            changed_any = true
        end
    end
    return changed_any
end

calc_time(board) = sum(print_cost, pairs(board))

part1(board) = part1!(copy(board))

function part1!(board)
    while deduce!(board)  end
    calc_time(board)
end

board = parseinput(testfile)
println(part1(board))

using DataStructures

const char2dir = Dict(
    UD => Set((UP, DOWN)),
    LR => Set((LEFT, RIGHT)),
    RD => Set((RIGHT, DOWN)),
    LD => Set((LEFT, DOWN)),
    RU => Set((RIGHT, UP)),
    LU => Set((LEFT, UP)),
)

function trace!(board, cnt=count(==(EMPTY), board), curpos=findfirst(==(EMPTY), board), init=nothing, prev=nothing)
    cnt == 0 && return true
    if init == curpos
        return false
    end
    if isnothing(init)
        init = curpos
    end
    if haskey(char2dir, board[curpos])
        m1, m2 = char2dir[board[curpos]]
        nxt = curpos + m1 != prev ? curpos + m1 : curpos + m2
        return trace!(board, cnt, nxt, init, curpos)
    end
    _can_connect = Set{CartesianIndex{2}}()
    _must_connect = Set{CartesianIndex{2}}()
    for dir in dirs
        candidate = curpos + dir
        checkbounds(Bool, board, candidate) || continue
        if board[candidate] == '.'
            push!(_can_connect, dir)
        elseif dir in _accepts_dir[board[candidate]]
            push!(_must_connect, dir)
        end
    end
    if length(_must_connect) == 2
        m1, m2 = _must_connect
        board[curpos] = dir2char(_must_connect)
        nxt = curpos + m1 != prev ? curpos + m1 : curpos + m2
        if trace!(board, cnt-1, nxt, init, curpos)
            return true
        end
        board[curpos] = '.'
        return false
    end
    for must in _must_connect, can in _can_connect
        board[curpos] = dir2char((must, can))
        if trace!(board, cnt-1, curpos + can, init, curpos)
            return true
        end
        board[curpos] = '.'
    end
    return false
end

part2(board) = part2!(copy(board))

function part2!(board)
    while deduce!(board)  end
    trace!(board)
    calc_time(board)
end
