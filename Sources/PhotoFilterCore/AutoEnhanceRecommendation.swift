import CoreImage
import Foundation

public struct AutoEnhanceRecommendation: Equatable, Sendable {
    public let luminance: Double
    public let preset: FilterPreset
    public let intensity: Double
    public let reasonText: String

    public init(luminance: Double) {
        let bounded = luminance.isNaN ? 0.5 : min(max(luminance, 0), 1)
        self.luminance = bounded
        switch bounded {
        case ..<0.25:
            preset = .warm
            intensity = 1
            reasonText = "사진이 어두워 밝고 따뜻하게"
        case ..<0.42:
            preset = .morning
            intensity = 0.8
            reasonText = "사진이 조금 어두워 부드럽게 밝히기"
        case ..<0.68:
            preset = .vivid
            intensity = 0.6
            reasonText = "밝기가 적당해 색을 선명하게"
        case ..<0.85:
            preset = .cool
            intensity = 0.7
            reasonText = "사진이 밝아 눈부심을 차분하게"
        default:
            preset = .cinematic
            intensity = 0.8
            reasonText = "사진이 많이 밝아 대비를 살려 차분하게"
        }
    }

    public var luminancePercentText: String { "평균 밝기 \(Int((luminance * 100).rounded()))%" }
    public var buttonTitle: String { "자동 보정 추천: \(preset.displayName) \(Int((intensity * 100).rounded()))%" }
    public var summaryText: String { "\(luminancePercentText) · \(reasonText)" }
    public var accessibilityText: String { "\(buttonTitle), \(summaryText)" }

    public static func analyze(_ image: CIImage) -> AutoEnhanceRecommendation? {
        let extent = image.extent
        guard extent.width > 0, extent.height > 0, extent.width.isFinite, extent.height.isFinite else { return nil }
        let scale = min(1, 64 / max(extent.width, extent.height))
        let sampled = scale < 1 ? image.transformed(by: CGAffineTransform(scaleX: scale, y: scale)) : image
        let average = sampled.applyingFilter("CIAreaAverage", parameters: [kCIInputExtentKey: CIVector(cgRect: sampled.extent)])
        var pixel: [UInt8] = [0, 0, 0, 0]
        CIContext().render(average, toBitmap: &pixel, rowBytes: 4, bounds: CGRect(x: 0, y: 0, width: 1, height: 1), format: .RGBA8, colorSpace: CGColorSpaceCreateDeviceRGB())
        let red = Double(pixel[0]) / 255
        let green = Double(pixel[1]) / 255
        let blue = Double(pixel[2]) / 255
        return AutoEnhanceRecommendation(luminance: 0.2126 * red + 0.7152 * green + 0.0722 * blue)
    }
}

@MainActor
extension PhotoEditorModel {
    public var autoEnhanceRecommendation: AutoEnhanceRecommendation? {
        AutoEnhanceRecommendation.analyze(original)
    }

    @discardableResult
    public func applyAutoEnhanceRecommendation() -> AutoEnhanceRecommendation? {
        guard let recommendation = autoEnhanceRecommendation else { return nil }
        applyPreset(recommendation.preset, intensity: recommendation.intensity)
        return recommendation
    }
}
