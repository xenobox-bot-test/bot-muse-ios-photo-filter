import CoreImage
import Foundation

public struct FilterSettings: Equatable, Sendable {
    public var exposure: Double
    public var contrast: Double
    public var saturation: Double

    public init(exposure: Double = 0, contrast: Double = 1, saturation: Double = 1) {
        self.exposure = min(max(exposure, -2), 2)
        self.contrast = min(max(contrast, 0.5), 1.5)
        self.saturation = min(max(saturation, 0), 2)
    }

    public static let identity = FilterSettings()
}

public enum FilterPreset: String, CaseIterable, Sendable {
    case original
    case vivid
    case mono
    case warm

    public var settings: FilterSettings {
        switch self {
        case .original: return .identity
        case .vivid: return FilterSettings(exposure: 0.1, contrast: 1.15, saturation: 1.35)
        case .mono: return FilterSettings(exposure: 0, contrast: 1.1, saturation: 0)
        case .warm: return FilterSettings(exposure: 0.15, contrast: 1.05, saturation: 1.1)
        }
    }
}

public struct FilterPipeline: Sendable {
    public init() {}

    public func apply(_ settings: FilterSettings, to image: CIImage) -> CIImage {
        let exposed = image.applyingFilter("CIExposureAdjust", parameters: [kCIInputEVKey: settings.exposure])
        return exposed.applyingFilter("CIColorControls", parameters: [
            kCIInputContrastKey: settings.contrast,
            kCIInputSaturationKey: settings.saturation
        ])
    }

    public func apply(_ preset: FilterPreset, to image: CIImage) -> CIImage {
        apply(preset.settings, to: image)
    }
}
