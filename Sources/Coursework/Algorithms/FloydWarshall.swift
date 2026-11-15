//
//  FloydWarshall.swift
//  Coursework
//
//  Created by k on 07.11.2026.
//

struct FloydWarshall {
    private(set) var matrix: [[UInt?]]
    private var next: [[Int?]]

    init(for graph: Graph) {
        let n = Int(graph.vertexCount)
        matrix = [[UInt?]](
            repeating: [UInt?](repeating: nil, count: n),
            count: n
        )
        next = [[Int?]](
            repeating: [Int?](repeating: nil, count: n),
            count: n
        )

        for i in 0..<n {
            matrix[i][i] = 0
            next[i][i] = i
        }

        for edge in graph.edges {
            let from = Int(edge.from)
            let to = Int(edge.to)
            if let distance = matrix[from][to], distance <= edge.weight { continue }

            matrix[from][to] = edge.weight
            next[from][to] = to
        }
    }

    mutating func run() {
        for k in matrix.indices {
            let distancesFromK = matrix[k]
            for i in matrix.indices {
                guard let ik = matrix[i][k] else { continue }
                let firstStep = next[i][k]

                for j in distancesFromK.indices {
                    guard let kj = distancesFromK[j] else { continue }
                    let (candidate, overflow) = ik.addingReportingOverflow(kj)
                    if overflow { continue }
                    if let distance = matrix[i][j], distance <= candidate { continue }

                    matrix[i][j] = candidate
                    next[i][j] = firstStep
                }
            }
        }
    }

    func path(from start: Int, to goal: Int) -> [Int]? {
        guard next.indices.contains(start), next.indices.contains(goal) else { return nil }
        guard next[start][goal] != nil else { return nil }

        var path = [start]
        var vertex = start
        while vertex != goal {
            guard let step = next[vertex][goal] else { return nil }
            path.append(step)
            vertex = step
        }
        return path
    }

    public static func makeDistanceMatrix(for graph: Graph) -> [[UInt?]] {
        var floydWarshall = FloydWarshall(for: graph)
        floydWarshall.run()
        return floydWarshall.matrix
    }
}
