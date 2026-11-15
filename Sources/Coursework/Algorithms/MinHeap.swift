extension AStar {
    struct MinHeap {
        struct Entry {
            let vertex: Int
            let distance: UInt
            let priority: UInt
        }

        private var entries: [Entry] = []

        init(capacity: Int) {
            entries.reserveCapacity(capacity)
        }

        mutating func push(vertex: Int, distance: UInt, priority: UInt) {
            entries.append(Entry(vertex: vertex, distance: distance, priority: priority))
            var index = entries.count - 1

            while index > 0 {
                let parent = (index - 1) / 2
                if entries[parent].priority <= entries[index].priority { break }
                entries.swapAt(parent, index)
                index = parent
            }
        }

        mutating func pop() -> Entry? {
            guard !entries.isEmpty else { return nil }
            entries.swapAt(0, entries.count - 1)
            let first = entries.removeLast()
            var index = 0

            while true {
                let left = 2 * index + 1
                if left >= entries.count { break }

                let right = left + 1
                var child = left
                if right < entries.count, entries[right].priority < entries[left].priority {
                    child = right
                }

                if entries[index].priority <= entries[child].priority { break }
                entries.swapAt(index, child)
                index = child
            }

            return first
        }
    }
}
