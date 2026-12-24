import Foundation

public enum ExportFileName {
    public static func sanitizedBaseName(_ value: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        let scalars = value.unicodeScalars.map { allowed.contains($0) ? Character($0) : "-" }
        let collapsed = String(scalars).split(separator: "-", omittingEmptySubsequences: true).joined(separator: "-")
        let bounded = String(collapsed.prefix(60)).trimmingCharacters(in: CharacterSet(charactersIn: "-_"))
        return bounded.isEmpty ? "photo-filter" : bounded
    }

    public static func make(baseName: String, uniqueID: String, format: ExportFormat) -> String {
        "\(sanitizedBaseName(baseName))-\(sanitizedBaseName(uniqueID)).\(format.fileExtension)"
    }
}
