using DataStructures

filename = joinpath(@__DIR__, "input.txt")

function parseinput(filename)
    raw = read(filename, String)
    mazes = eachsplit(raw, "\n\n")
    maze(input) = stack(Vector{Char}, eachsplit(strip(input))) |> permutedims
    return maze.(mazes)
end

const dirs = CartesianIndex.([
    (-1, 0),
    (1, 0),
    (0, -1),
    (0, 1),
])

function BFS(maze; startchar=('S'), stopchar=('@'), early_exit=true)
    costs = map(maze) do el
        el == '#' ? 10000 : 0
    end
    BFS(maze, costs; startchar=startchar, stopchar=stopchar, early_exit=early_exit)
end

function BFS(maze, costs; startchar=('S'), stopchar=('@'), early_exit=true)
    res = 0
    start = findfirst(==(startchar), maze)
    q = Deque{CartesianIndex{2}}()
    while !isnothing(start)
        # @info "BFSing $start"
        maze[start] = '\0'
        empty!(q)
        push!(q, start)
        costs[start] = 1
        while !isempty(q)
            cur = popfirst!(q)
            curcost = costs[cur]
            if maze[cur] == stopchar
                res += curcost - 1
                early_exit && break
            end
            for dir in dirs
                next = cur + dir
                costs[next] == 0 || continue
                costs[next] = curcost + 1
                push!(q, next)
            end
        end
        start = findfirst(==(startchar), maze)
    end
    replace!(maze, '\0' => startchar)
    return res, costs
end

mazes = parseinput(filename)

part1(mazes) = prod(first∘BFS, mazes)

println(part1(mazes))

function A_star(maze, cost_map)
    N = count(==('@'), maze)
    return A_star(maze, cost_map, Val(N))
end

function A_star(maze, cost_map, n::Val{N}) where N
    bud_type = NTuple{N,CartesianIndex{2}}
    buddies = bud_type(findall(==('@'), maze))
    targets = bud_type(findall(==('S'), maze))
    visited = Dict(buddies => 0)
    function move_buddies(maze, buddies, dir)
        map(buddies) do buddy
            maze[buddy+dir] == '#' ? buddy : buddy + dir
        end
    end
    q = PriorityQueue{typeof(buddies),Tuple{Int,Int,Int}}()
    function cost_fun(cost_map, buddies, visited)
        f = visited[buddies]
        g = maximum(cost_map[buddy] for buddy in buddies)
        return f + g, g, f
    end
    function enq_cost!(q, buddies)
        q[buddies] = cost_fun(cost_map, buddies, visited)
        q
    end
    enq_cost!(q, buddies)
    while buddies != targets
        buddies, _ = popfirst!(q)
        for dir in dirs
            nextbuddies = move_buddies(maze, buddies, dir)
            newcost = visited[buddies] + 1
            get(visited, nextbuddies, typemax(Int)) <= newcost && continue
            visited[nextbuddies] = newcost
            enq_cost!(q, nextbuddies)
        end
    end

    return visited[targets]
end

function part2(mazes)
    cost_maps = map(mazes) do maze
        last(BFS(maze; early_exit=false))
    end
    prod(zip(mazes, cost_maps)) do (maze, cost_map)
        A_star(maze, cost_map)
    end
end
println(part2(mazes))
