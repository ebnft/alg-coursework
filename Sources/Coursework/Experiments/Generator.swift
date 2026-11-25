//
//  Generator.swift
//  Coursework
//
//  Created by k on 07.11.2026.
//

struct Generator {
    struct Point {
        let x: Int
        let y: Int

        func distance(to other: Point) -> UInt {
            UInt(abs(x - other.x) + abs(y - other.y))
        }
    }

    struct Sample {
        let graph: Graph
        let points: [Point]
        let start: Int
        let goal: Int
    }

    private struct SeededRandom: RandomNumberGenerator {
        var state: UInt64 = 42

        mutating func next() -> UInt64 {
            // SplitMix64. Фиксированный seed даёт те же графы при повторном запуске.
            state &+= 0x9E3779B97F4A7C15
            var value = state
            value = (value ^ (value >> 30)) &* 0xBF58476D1CE4E5B9
            value = (value ^ (value >> 27)) &* 0x94D049BB133111EB
            return value ^ (value >> 31)
        }
    }

    private var random = SeededRandom()

    mutating func makeSample(vertexCount: Int, edgeCount: Int) -> Sample {
        var points: [Point] = []
        var connections: [(from: Int, to: Int)] = []
        var extraConnections: [(from: Int, to: Int)] = []

        for from in 0..<vertexCount {
            let x = Int.random(in: 0...1000, using: &random)
            let y = Int.random(in: 0...1000, using: &random)
            points.append(Point(x: x, y: y))

            // Кольцо гарантирует, что из любой вершины можно доехать до любой другой.
            let next = (from + 1) % vertexCount
            connections.append((from, next))
            for to in 0..<vertexCount where to != from && to != next {
                extraConnections.append((from, to))
            }
        }

        extraConnections.shuffle(using: &random)
        connections.append(contentsOf: extraConnections.prefix(edgeCount - vertexCount))
        connections.sort { $0 < $1 }

        var edges: [Edge] = []
        for (from, to) in connections {
            // Вес ребра не меньше расстояния между точками.
            let distance = points[from].distance(to: points[to])
            let extraWeight = UInt.random(in: 1...50, using: &random)
            edges.append(Edge(from: UInt(from), to: UInt(to), weight: distance + extraWeight))
        }

        let start = Int.random(in: 0..<vertexCount, using: &random)
        let offset = Int.random(in: 1..<vertexCount, using: &random)
        let goal = (start + offset) % vertexCount
        let graph = Graph(vertexCount: UInt(vertexCount), edges: edges)
        return Sample(graph: graph, points: points, start: start, goal: goal)
    }
}
