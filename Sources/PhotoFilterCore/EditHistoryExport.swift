import CoreImage
import Foundation

public struct EditState: Codable, Equatable, Sendable {
    public var settings: FilterSettings
    public var cropRect: CGRect?
    public var quarterTurns: Int

    public init(settings: FilterSettings = .identity, cropRect: CGRect? = nil, quarterTurns: Int = 0) {
        self.settings = settings
        self.cropRect = cropRect
        self.quarterTurns = ((quarterTurns % 4) + 4) % 4
    }
}

public struct EditHistory: Equatable, Sendable {
    public private(set) var current: EditState
    private var undoStack: [EditState] = []
    private var redoStack: [EditState] = []

    public init(current: EditState = EditState()) {
        self.current = current
    }

    public var canUndo: Bool { !undoStack.isEmpty }
    public var canRedo: Bool { !redoStack.isEmpty }

    public mutating func apply(_ next: EditState) {
        guard next != current else { return }
        undoStack.append(current)
        current = next
        redoStack.removeAll()
    }

    @discardableResult
    public mutating func undo() -> EditState {
        guard let previous = undoStack.popLast() else { return current }
        redoStack.append(current)
        current = previous
        return current
    }

    @discardableResult
    public mutating func redo() -> EditState {
        guard let next = redoStack.popLast() else { return current }
        undoStack.append(current)
        current = next
        return current
    }
}

public enum ExportFormat: Sendable {
    case png
    case jpeg(quality: Double)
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
        for _ in 0..<state.quarterTurns {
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
            return context.jpegRepresentation(of: output, colorSpace: colorSpace, options: [kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption: min(max(quality, 0), 1)])
        }
    }
}
