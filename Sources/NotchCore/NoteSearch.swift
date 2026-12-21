import Foundation

public enum NoteSearch {
    public static func isAvailable(count: Int) -> Bool { count >= 4 }

    public static func query(_ query: String, count: Int) -> String {
        isAvailable(count: count) ? query : ""
    }

    public static func matches(_ text: String, query: String) -> Bool {
        query.isEmpty || text.localizedCaseInsensitiveContains(query)
    }
}
