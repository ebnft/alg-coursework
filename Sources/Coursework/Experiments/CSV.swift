//
//  CSV.swift
//  Coursework
//
//  Created by k on 07.11.2026.
//

enum CSV {
    static func printResults(_ results: [Runner.Result]) {
        print("density,vertices,edges,samples,a_star_mean_ns,floyd_warshall_mean_ns")
        for result in results {
            let values = [
                result.density,
                String(result.vertexCount),
                String(result.edgeCount),
                String(result.sampleCount),
                String(result.aStarMeanNanoseconds),
                String(result.floydWarshallMeanNanoseconds),
            ]
            print(values.joined(separator: ","))
        }
    }
}
