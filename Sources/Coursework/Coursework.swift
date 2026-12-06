@main
struct Coursework {
    static func main() {
        if CommandLine.arguments.dropFirst().first == "--benchmark" {
            CSV.printResults(Runner.run())
        } else {
            demo()
        }
    }

    private static func demo() {
        let edges: [Edge] = [
            Edge(from: 0, to: 1, weight: 2),
            Edge(from: 1, to: 2, weight: 5),
            Edge(from: 0, to: 2, weight: 20),
            Edge(from: 2, to: 3, weight: 1)
        ]

        let demoGraph = Graph(vertexCount: 4, edges: edges)
        for edge in demoGraph.edges {
            print("\(edge.from) -> \(edge.to), W: \(edge.weight)")
        }

        let start = 0
        let goal = 3
        // Вершины стоят на прямой на отметках 0, 2, 7 и 8.
        let positions = [0, 2, 7, 8]
        var aStar = AStar(for: demoGraph, from: start, to: goal) { vertex in
            UInt(abs(positions[vertex] - positions[goal]))
        }
        aStar.run()

        var floydWarshall = FloydWarshall(for: demoGraph)
        floydWarshall.run()

        print("\nМатрица расстояний Флойда–Уоршелла")
        for row in floydWarshall.matrix {
            let values = row.map { distance in distance.map(String.init) ?? "·" }
            print(values.joined(separator: " "))
        }

        print("\nМаршрут из \(start) в \(goal)")
        printPath("A*", path: aStar.path(), distance: aStar.distance)
        printPath(
            "Флойд–Уоршелл",
            path: floydWarshall.path(from: start, to: goal),
            distance: floydWarshall.matrix[start][goal]
        )
    }

    private static func printPath(_ algorithm: String, path: [Int]?, distance: UInt?) {
        guard let path, let distance else {
            print("\(algorithm): пути нет")
            return
        }
        let route = path.map(String.init).joined(separator: " -> ")
        print("\(algorithm): \(route), вес \(distance)")
    }
}
