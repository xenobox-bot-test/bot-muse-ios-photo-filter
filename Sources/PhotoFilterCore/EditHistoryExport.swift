import CoreImage
import Foundation

public struct EditState: Codable, Equatable, Sendable {
    public var settings: FilterSettings
    public var cropRect: CGRect? {
        didSet { cropRect = Self.sanitized(cropRect) }
    }
    public var quarterTurns: Int {
        didSet { quarterTurns = Self.normalized(quarterTurns) }
    }
    public var presetRawValue: String?
    public var presetIntensity: Double

    private enum CodingKeys: String, CodingKey {
        case settings
        case cropRect
        case quarterTurns
        case presetRawValue
        case presetIntensity
    }

    public init(settings: FilterSettings = .identity, cropRect: CGRect? = nil, quarterTurns: Int = 0, presetRawValue: String? = nil, presetIntensity: Double = 1) {
        self.settings = settings
        self.cropRect = Self.sanitized(cropRect)
        self.quarterTurns = Self.normalized(quarterTurns)
        self.presetRawValue = presetRawValue
        self.presetIntensity = presetIntensity.isNaN ? 0 : min(max(presetIntensity, 0), 1)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            settings: try container.decodeIfPresent(FilterSettings.self, forKey: .settings) ?? .identity,
            cropRect: try container.decodeIfPresent(CGRect.self, forKey: .cropRect),
            quarterTurns: try container.decodeIfPresent(Int.self, forKey: .quarterTurns) ?? 0,
            presetRawValue: try container.decodeIfPresent(String.self, forKey: .presetRawValue),
            presetIntensity: try container.decodeIfPresent(Double.self, forKey: .presetIntensity) ?? 1
        )
    }

    public static func normalizedQuarterTurns(_ value: Int) -> Int {
        normalized(value)
    }

    private static func normalized(_ value: Int) -> Int {
        ((value % 4) + 4) % 4
    }

    private static func sanitized(_ rect: CGRect?) -> CGRect? {
        guard let rect, rect.origin.x.isFinite, rect.origin.y.isFinite, rect.size.width.isFinite, rect.size.height.isFinite else { return nil }
        let standardized = rect.standardized
        guard standardized.width > 0, standardized.height > 0 else { return nil }
        return standardized
    }
}

public struct EditHistory: Equatable, Sendable {
    public private(set) var current: EditState
    private var undoStack: [EditState] = []
    private var redoStack: [EditState] = []
    public let maxHistoryCount: Int

    public init(current: EditState = EditState(), maxHistoryCount: Int = 100) {
        self.current = current
        self.maxHistoryCount = min(100, max(1, maxHistoryCount))
    }

    public var canUndo: Bool { !undoStack.isEmpty }
    public var canRedo: Bool { !redoStack.isEmpty }
    public var undoCount: Int { undoStack.count }
    public var redoCount: Int { redoStack.count }

    private static func trim(_ stack: inout [EditState], limit: Int) {
        if stack.count > limit {
            stack.removeFirst(stack.count - limit)
        }
    }

    public mutating func apply(_ next: EditState) {
        guard next != current else { return }
        undoStack.append(current)
        Self.trim(&undoStack, limit: maxHistoryCount)
        current = next
        redoStack.removeAll()
    }

    @discardableResult
    public mutating func undo() -> EditState {
        guard let previous = undoStack.popLast() else { return current }
        redoStack.append(current)
        Self.trim(&redoStack, limit: maxHistoryCount)
        current = previous
        return current
    }

    @discardableResult
    public mutating func redo() -> EditState {
        guard let next = redoStack.popLast() else { return current }
        undoStack.append(current)
        Self.trim(&undoStack, limit: maxHistoryCount)
        current = next
        return current
    }
}

public enum ExportFormat: Sendable {
    case png
    case jpeg(quality: Double)

    public var displayName: String {
        switch self {
        case .png: return "PNG"
        case .jpeg: return "JPEG"
        }
    }

    public var fileExtension: String {
        switch self {
        case .png: return "png"
        case .jpeg: return "jpg"
        }
    }
}

public struct ExportedPhoto: Equatable, Identifiable, Sendable {
    public let url: URL
    public let formatName: String
    public let byteCount: Int

    public init(url: URL, formatName: String, byteCount: Int) {
        self.url = url
        let trimmed = formatName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.formatName = trimmed.isEmpty ? "이미지" : String(trimmed.prefix(20))
        self.byteCount = max(0, byteCount)
    }

    public var id: URL { url }
    public var isShareableFile: Bool { url.isFileURL }
    public var fileName: String { (url.lastPathComponent.isEmpty || url.lastPathComponent == "/") ? "photo-filter" : url.lastPathComponent }
}

public struct ImageExporter: Sendable {
    private let pipeline = FilterPipeline()

    public init() {}

    public func transformed(_ image: CIImage, state: EditState) -> CIImage {
        var result = pipeline.apply(state.settings, to: image)
        if let cropRect = state.cropRect {
            let intersection = cropRect.intersection(result.extent)
            if !intersection.isNull, intersection.width > 0, intersection.height > 0 {
                result = result.cropped(to: intersection)
            }
        }
        for _ in 0..<EditState.normalizedQuarterTurns(state.quarterTurns) {
            let extent = result.extent
            let transform = CGAffineTransform(translationX: extent.minX, y: extent.minY)
                .rotated(by: -.pi / 2)
                .translatedBy(x: -extent.minX, y: -extent.minY)
            result = result.transformed(by: transform)
            result = result.transformed(by: CGAffineTransform(translationX: -result.extent.minX, y: -result.extent.minY))
        }
        return result
    }

    public func export(_ image: CIImage, state: EditState, format: ExportFormat) -> Data? {
        let output = transformed(image, state: state)
        let context = CIContext()
        let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
        switch format {
        case .png:
            return context.pngRepresentation(of: output, format: .RGBA8, colorSpace: colorSpace)
        case .jpeg(let quality):
            return context.jpegRepresentation(of: output, colorSpace: colorSpace, options: [kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption: quality.isNaN ? 0.9 : min(max(quality, 0), 1)])
        }
    }
}
