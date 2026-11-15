import Testing
@testable import Coursework

@Suite("Маршруты в графе")
struct PathTests {
    @Test("A* повторно обрабатывает вершину, если нашёл путь короче")
    func betterRoute() {
        let graph = Graph(vertexCount: 4, edges: [
            Edge(from: 0, to: 1, weight: 4),
            Edge(from: 0, to: 2, weight: 1),
            Edge(from: 2, to: 1, weight: 1),
            Edge(from: 1, to: 3, weight: 5),
        ])
        let estimates: [UInt] = [0, 0, 6, 0]
        var aStar = AStar(for: graph, from: 0, to: 3) { estimates[$0] }
        aStar.run()

        var floydWarshall = FloydWarshall(for: graph)
        floydWarshall.run()

        #expect(aStar.distance == 7)
        #expect(aStar.path() == [0, 2, 1, 3])
        #expect(floydWarshall.path(from: 0, to: 3) == aStar.path())
    }

    @Test("Нулевой цикл, путь до себя и недостижимая вершина")
    func zeroWeightCycle() {
        let graph = Graph(vertexCount: 3, edges: [
            Edge(from: 0, to: 1, weight: 0),
            Edge(from: 1, to: 0, weight: 0),
            Edge(from: 1, to: 2, weight: 4),
        ])
        var aStar = AStar(for: graph, from: 0, to: 2)
        aStar.run()
        var sameVertex = AStar(for: graph, from: 0, to: 0)
        sameVertex.run()
        var unreachable = AStar(for: graph, from: 2, to: 0)
        unreachable.run()

        var floydWarshall = FloydWarshall(for: graph)
        floydWarshall.run()

        #expect(aStar.distance == 4)
        #expect(aStar.path() == [0, 1, 2])
        #expect(sameVertex.distance == 0)
        #expect(sameVertex.path() == [0])
        #expect(unreachable.distance == nil)
        #expect(unreachable.path() == nil)
        #expect(floydWarshall.path(from: 0, to: 2) == aStar.path())
        #expect(floydWarshall.path(from: 0, to: 0) == sameVertex.path())
        #expect(floydWarshall.path(from: 2, to: 0) == nil)
    }

    @Test("A* пропускает переполнение и сохраняет вес UInt.max")
    func maximumWeight() {
        let graph = Graph(vertexCount: 3, edges: [
            Edge(from: 0, to: 1, weight: UInt.max - 1),
            Edge(from: 1, to: 2, weight: 4),
            Edge(from: 0, to: 2, weight: UInt.max),
        ])
        var aStar = AStar(for: graph, from: 0, to: 2)
        aStar.run()

        #expect(aStar.distance == UInt.max)
        #expect(aStar.path() == [0, 2])
    }
}
