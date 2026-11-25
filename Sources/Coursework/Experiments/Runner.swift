//
//  Runner.swift
//  Coursework
//
//  Created by k on 07.11.2026.
//

import Dispatch

enum Runner {
    struct Result {
        let density: String
        let vertexCount: Int
        let edgeCount: Int
        let sampleCount: Int
        let aStarMeanNanoseconds: Double
        let floydWarshallMeanNanoseconds: Double
    }

    static func run() -> [Result] {
        let sampleCount = 100
        var generator = Generator()
        var results: [Result] = []

        for vertexCount in [20, 50, 100, 150] {
            let sparseEdges = 3 * vertexCount
            let denseEdges = vertexCount * (vertexCount - 1) / 4

            for (density, edgeCount) in [("sparse", sparseEdges), ("dense", denseEdges)] {
                var seenGraphs: Set<[Edge]> = []
                var aStarTime: UInt64 = 0
                var floydWarshallTime: UInt64 = 0

                while seenGraphs.count < sampleCount {
                    let sample = generator.makeSample(vertexCount: vertexCount, edgeCount: edgeCount)
                    guard seenGraphs.insert(sample.graph.edges).inserted else { continue }

                    let goalPoint = sample.points[sample.goal]
                    var aStar = AStar(for: sample.graph, from: sample.start, to: sample.goal) { vertex in
                        sample.points[vertex].distance(to: goalPoint)
                    }
                    aStarTime += measure { aStar.run() }

                    var floydWarshall = FloydWarshall(for: sample.graph)
                    floydWarshallTime += measure { floydWarshall.run() }

                    let expectedDistance = floydWarshall.matrix[sample.start][sample.goal]
                    precondition(aStar.distance == expectedDistance, "Алгоритмы получили разные расстояния")
                }

                results.append(Result(
                    density: density,
                    vertexCount: vertexCount,
                    edgeCount: edgeCount,
                    sampleCount: sampleCount,
                    aStarMeanNanoseconds: Double(aStarTime) / Double(sampleCount),
                    floydWarshallMeanNanoseconds: Double(floydWarshallTime) / Double(sampleCount)
                ))
            }
        }

        return results
    }

    private static func measure(_ run: () -> Void) -> UInt64 {
        let start = DispatchTime.now().uptimeNanoseconds
        run()
        return DispatchTime.now().uptimeNanoseconds - start
    }
}
