import Foundation
import DequeModule

public struct EventQueue<Element> {
    public struct Entry: Identifiable {
        public let id: UUID
        public let element: Element

        fileprivate init(element: Element) {
            self.id = UUID()
            self.element = element
        }
    }

    public private(set) var current: Entry?
    private var pending: Deque<Entry>

    public init() {
        self.current = nil
        self.pending = []
    }

    @discardableResult
    public mutating func enqueue(_ element: Element) -> Entry.ID {
        let entry = Entry(element: element)
        pending.append(entry)
        return entry.id
    }

    @discardableResult
    public mutating func beginNext() -> Entry? {
        guard current == nil, let entry = pending.popFirst() else { return nil }

        current = entry
        return entry
    }

    public mutating func cancel(id: Entry.ID) {
        if current?.id == id {
            current = nil
        } else {
            pending.removeAll { $0.id == id }
        }
    }

    public mutating func removeAll() {
        current = nil
        pending.removeAll()
    }

    @discardableResult
    public mutating func complete(id: Entry.ID) -> Bool {
        guard current?.id == id else { return false }

        current = nil
        return true
    }
}
