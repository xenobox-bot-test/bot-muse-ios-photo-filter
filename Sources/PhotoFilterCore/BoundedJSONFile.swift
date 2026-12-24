import Foundation

public enum PersistenceBoundaryError: Error, Equatable, Sendable {
    case fileTooLarge(limit: Int)
    case invalidFileURL
}

public enum BoundedJSONFile {
    public static let defaultMaxBytes = 5_000_000

    public static func validate(_ fileURL: URL) throws {
        guard fileURL.isFileURL else { throw PersistenceBoundaryError.invalidFileURL }
    }

    public static func data(at fileURL: URL, maxBytes: Int = defaultMaxBytes) throws -> Data? {
        try validate(fileURL)
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return nil }
        let limit = min(defaultMaxBytes, max(1, maxBytes))
        let values = try fileURL.resourceValues(forKeys: [.fileSizeKey])
        if let fileSize = values.fileSize, fileSize > limit {
            throw PersistenceBoundaryError.fileTooLarge(limit: limit)
        }
        let data = try Data(contentsOf: fileURL)
        guard data.count <= limit else {
            throw PersistenceBoundaryError.fileTooLarge(limit: limit)
        }
        return data
    }
}
