/// Resolves old numeric display IDs while preserving disconnected and automatic selections.
public enum DisplaySelection {
    public static func migrate(_ selection: String, uuidsByID: [UInt32: String]) -> String {
        guard let id = UInt32(selection), let uuid = uuidsByID[id], !uuid.isEmpty else { return selection }
        return uuid
    }
}
