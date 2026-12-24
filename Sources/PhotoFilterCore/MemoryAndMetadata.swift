import CoreImage
import Foundation
import ImageIO

public struct ImageMemoryPolicy: Equatable, Sendable {
    public var maxPreviewDimension: CGFloat {
        didSet { maxPreviewDimension = Self.sanitized(maxPreviewDimension, fallback: 2048) }
    }
    public var tileDimension: CGFloat {
        didSet { tileDimension = Self.sanitized(tileDimension, fallback: 1024) }
    }

    public init(maxPreviewDimension: CGFloat = 2048, tileDimension: CGFloat = 1024) {
        self.maxPreviewDimension = Self.sanitized(maxPreviewDimension, fallback: 2048)
        self.tileDimension = Self.sanitized(tileDimension, fallback: 1024)
    }

    private static func sanitized(_ value: CGFloat, fallback: CGFloat) -> CGFloat {
        guard value.isFinite else { return fallback }
        return max(1, value)
    }

    public func previewScale(for extent: CGRect) -> CGFloat {
        let standardized = extent.standardized
        let longest = max(standardized.width, standardized.height)
        guard longest.isFinite, longest > 0 else { return 1 }
        let scale = maxPreviewDimension / longest
        guard scale.isFinite, scale > 0 else { return 1 }
        return min(1, scale)
    }

    public func previewImage(_ image: CIImage) -> CIImage {
        let scale = previewScale(for: image.extent)
        guard scale < 1 else { return image }
        return image.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
    }

    public func tileRects(for extent: CGRect) -> [CGRect] {
        let standardized = extent.standardized
        guard standardized.origin.x.isFinite, standardized.origin.y.isFinite, standardized.width > 0, standardized.height > 0, standardized.width.isFinite, standardized.height.isFinite else { return [] }
        let effectiveTileDimension = max(tileDimension, ceil(standardized.width / 64), ceil(standardized.height / 64))
        var rects: [CGRect] = []
        rects.reserveCapacity(Int(ceil(standardized.width / effectiveTileDimension)) * Int(ceil(standardized.height / effectiveTileDimension)))
        var y = standardized.minY
        while y < standardized.maxY {
            var x = standardized.minX
            while x < standardized.maxX {
                rects.append(CGRect(x: x, y: y, width: min(effectiveTileDimension, standardized.maxX - x), height: min(effectiveTileDimension, standardized.maxY - y)))
                x += effectiveTileDimension
            }
            y += effectiveTileDimension
        }
        return rects
    }

    public func renderTiles(_ image: CIImage) -> [CGImage] {
        let context = CIContext()
        return tileRects(for: image.extent).compactMap { context.createCGImage(image, from: $0) }
    }
}

public struct EXIFOrientation: Equatable, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = (1...8).contains(rawValue) ? rawValue : 1
    }

    public var quarterTurnsClockwise: Int {
        switch rawValue {
        case 6: return 1
        case 3: return 2
        case 8: return 3
        default: return 0
        }
    }

    public var isMirrored: Bool {
        [2, 4, 5, 7].contains(rawValue)
    }

    public var swapsDimensions: Bool {
        [5, 6, 7, 8].contains(rawValue)
    }
}

public enum ImageMetadata {
    public static func orientation(from properties: [String: Any]) -> EXIFOrientation {
        if let orientation = orientationValue(properties[kCGImagePropertyOrientation as String]) {
            return orientation
        }
        for key in [kCGImagePropertyExifDictionary as String, kCGImagePropertyTIFFDictionary as String] {
            if let dictionary = properties[key] as? [String: Any],
               let orientation = orientationValue(dictionary[kCGImagePropertyOrientation as String]) {
                return orientation
            }
        }
        return EXIFOrientation(rawValue: 1)
    }

    private static func orientationValue(_ value: Any?) -> EXIFOrientation? {
        switch value {
        case let number as NSNumber:
            let double = number.doubleValue
            guard double.isFinite, double.rounded() == double else { return nil }
            return EXIFOrientation(rawValue: Int(double))
        case let string as String:
            guard let rawValue = Int(string.trimmingCharacters(in: .whitespacesAndNewlines)) else { return nil }
            return EXIFOrientation(rawValue: rawValue)
        default:
            return nil
        }
    }

    public static func colorSpaceName(_ colorSpace: CGColorSpace?) -> String {
        guard let name = colorSpace?.name as String? else { return "unknown" }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "unknown" : String(trimmed.prefix(100))
    }

    public static func colorSpaceDisplayName(_ colorSpace: CGColorSpace?) -> String {
        let name = colorSpaceName(colorSpace)
        if name == CGColorSpace.sRGB as String { return "sRGB" }
        if name == CGColorSpace.displayP3 as String { return "Display P3" }
        return name == "unknown" ? "알 수 없음" : name
    }
}
