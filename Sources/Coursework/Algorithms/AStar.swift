//
//  AStar.swift
//  Coursework
//
//  Created by k on 07.11.2026.
//

struct AStar {
    private let start: Int
    private let goal: Int
    private let neighbors: [[Edge]]
    private let heuristic: (Int) -> UInt

    private var distances: [UInt?]
    private var previous: [Int?]
    private var queue: MinHeap

    // Эвристика должна быть нижней оценкой расстояния до goal.
    init(
        for graph: Graph,
        from start: Int,
        to goal: Int,
        heuristic: @escaping (Int) -> UInt = { _ in 0 }
    ) {
        let n = Int(graph.vertexCount)
        var neighbors = [[Edge]](repeating: [], count: n)
        for edge in graph.edges {
            neighbors[Int(edge.from)].append(edge)
        }

        self.start = start
        self.goal = goal
        self.neighbors = neighbors
        self.heuristic = heuristic
        distances = [UInt?](repeating: nil, count: n)
        previous = [Int?](repeating: nil, count: n)
        queue = MinHeap(capacity: graph.edges.count + 1)

        if distances.indices.contains(start) {
            distances[start] = 0
        }
    }

    var distance: UInt? {
        guard distances.indices.contains(goal) else { return nil }
        return distances[goal]
    }

    mutating func run() {
        guard distances.indices.contains(start), distances.indices.contains(goal) else { return }
        queue.push(vertex: start, distance: 0, priority: heuristic(start))

        while let current = queue.pop() {
            // Если нашли путь короче, старая запись в куче больше не нужна.
            guard distances[current.vertex] == current.distance else { continue }
            if current.vertex == goal { return }

            for edge in neighbors[current.vertex] {
                let next = Int(edge.to)
                let (distance, overflow) = current.distance.addingReportingOverflow(edge.weight)
                if overflow { continue }
                if let oldDistance = distances[next], oldDistance <= distance { continue }

                distances[next] = distance
                previous[next] = current.vertex

                let (priority, priorityOverflow) = distance.addingReportingOverflow(heuristic(next))
                queue.push(vertex: next, distance: distance, priority: priorityOverflow ? UInt.max : priority)
            }
        }
    }

    func path() -> [Int]? {
        guard distance != nil else { return nil }

        var path = [goal]
        var vertex = goal
        while let parent = previous[vertex] {
            path.append(parent)
            vertex = parent
        }
        return Array(path.reversed())
    }
}
