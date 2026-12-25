import CoreImage
import Foundation

public struct FilterSettings: Equatable, Sendable {
    public var exposure: Double {
        didSet { exposure = Self.clamped(exposure, fallback: 0, range: -2...2) }
    }
    public var contrast: Double {
        didSet { contrast = Self.clamped(contrast, fallback: 1, range: 0.5...1.5) }
    }
    public var saturation: Double {
        didSet { saturation = Self.clamped(saturation, fallback: 1, range: 0...2) }
    }

    public init(exposure: Double = 0, contrast: Double = 1, saturation: Double = 1) {
        self.exposure = Self.clamped(exposure, fallback: 0, range: -2...2)
        self.contrast = Self.clamped(contrast, fallback: 1, range: 0.5...1.5)
        self.saturation = Self.clamped(saturation, fallback: 1, range: 0...2)
    }

    private static func clamped(_ value: Double, fallback: Double, range: ClosedRange<Double>) -> Double {
        guard !value.isNaN else { return fallback }
        return min(max(value, range.lowerBound), range.upperBound)
    }

    public func scaled(by intensity: Double) -> FilterSettings {
        let amount = Self.clamped(intensity, fallback: 0, range: 0...1)
        return FilterSettings(
            exposure: exposure * amount,
            contrast: 1 + (contrast - 1) * amount,
            saturation: 1 + (saturation - 1) * amount
        )
    }

    public static let identity = FilterSettings()
    public var isIdentity: Bool { self == .identity }
}

public enum FilterPreset: String, CaseIterable, Sendable {
    case original
    case vivid
    case mono
    case warm
    case cinematic
    case cool
    case soft
    case vintage
    case sunset
    case forest
    case sea
    case night
    case morning
    case spring
    case summer
    case autumn
    case winter
    case rain
    case snow
    case cloud
    case wind
    case star
    case moon
    case sun
    case aurora
    case rainbow
    case dawn
    case dusk
    case meadow
    case desert
    case lake
    case mountain
    case island
    case river
    case valley
    case harbor
    case garden
    case orchard
    case bridge
    case castle
    case village
    case city
    case field
    case pond
    case stream
    case waterfall
    case canyon
    case glacier
    case volcano
    case peak
    case ridge
    case cliff
    case cave
    case dune
    case oasis
    case cactus
    case palm
    case bamboo
    case pine
    case oak
    case maple
    case birch
    case cedar
    case willow
    case cherry
    case apricot
    case plum
    case peach
    case pear
    case apple
    case fig
    case olive

    public var displayName: String {
        switch self {
        case .original: return "원본"
        case .vivid: return "선명하게"
        case .mono: return "흑백"
        case .warm: return "따뜻하게"
        case .cinematic: return "시네마틱"
        case .cool: return "차갑게"
        case .soft: return "부드럽게"
        case .vintage: return "빈티지"
        case .sunset: return "노을"
        case .forest: return "숲"
        case .sea: return "바다"
        case .night: return "밤"
        case .morning: return "아침"
        case .spring: return "봄"
        case .summer: return "여름"
        case .autumn: return "가을"
        case .winter: return "겨울"
        case .rain: return "비"
        case .snow: return "눈"
        case .cloud: return "구름"
        case .wind: return "바람"
        case .star: return "별"
        case .moon: return "달"
        case .sun: return "태양"
        case .aurora: return "오로라"
        case .rainbow: return "무지개"
        case .dawn: return "새벽"
        case .dusk: return "황혼"
        case .meadow: return "초원"
        case .desert: return "사막"
        case .lake: return "호수"
        case .mountain: return "산"
        case .island: return "섬"
        case .river: return "강"
        case .valley: return "계곡"
        case .harbor: return "항구"
        case .garden: return "정원"
        case .orchard: return "과수원"
        case .bridge: return "다리"
        case .castle: return "성"
        case .village: return "마을"
        case .city: return "도시"
        case .field: return "들판"
        case .pond: return "연못"
        case .stream: return "개울"
        case .waterfall: return "폭포"
        case .canyon: return "협곡"
        case .glacier: return "빙하"
        case .volcano: return "화산"
        case .peak: return "봉우리"
        case .ridge: return "능선"
        case .cliff: return "절벽"
        case .cave: return "동굴"
        case .dune: return "모래언덕"
        case .oasis: return "오아시스"
        case .cactus: return "선인장"
        case .palm: return "야자"
        case .bamboo: return "대나무"
        case .pine: return "소나무"
        case .oak: return "참나무"
        case .maple: return "단풍나무"
        case .birch: return "자작나무"
        case .cedar: return "삼나무"
        case .willow: return "버드나무"
        case .cherry: return "벚나무"
        case .apricot: return "살구나무"
        case .plum: return "자두나무"
        case .peach: return "복숭아나무"
        case .pear: return "배나무"
        case .apple: return "사과나무"
        case .fig: return "무화과나무"
        case .olive: return "올리브나무"
        }
    }

    public var settings: FilterSettings {
        switch self {
        case .original: return .identity
        case .vivid: return FilterSettings(exposure: 0.1, contrast: 1.15, saturation: 1.35)
        case .mono: return FilterSettings(exposure: 0, contrast: 1.1, saturation: 0)
        case .warm: return FilterSettings(exposure: 0.15, contrast: 1.05, saturation: 1.1)
        case .cinematic: return FilterSettings(exposure: -0.1, contrast: 1.25, saturation: 0.75)
        case .cool: return FilterSettings(exposure: -0.05, contrast: 1.1, saturation: 0.85)
        case .soft: return FilterSettings(exposure: 0.08, contrast: 0.92, saturation: 0.9)
        case .vintage: return FilterSettings(exposure: 0.05, contrast: 0.95, saturation: 0.65)
        case .sunset: return FilterSettings(exposure: 0.12, contrast: 1.08, saturation: 1.25)
        case .forest: return FilterSettings(exposure: -0.02, contrast: 1.12, saturation: 1.18)
        case .sea: return FilterSettings(exposure: 0.03, contrast: 1.06, saturation: 1.22)
        case .night: return FilterSettings(exposure: -0.18, contrast: 1.18, saturation: 0.8)
        case .morning: return FilterSettings(exposure: 0.14, contrast: 1.02, saturation: 1.05)
        case .spring: return FilterSettings(exposure: 0.06, contrast: 1.04, saturation: 1.15)
        case .summer: return FilterSettings(exposure: 0.1, contrast: 1.1, saturation: 1.3)
        case .autumn: return FilterSettings(exposure: 0.02, contrast: 1.12, saturation: 0.95)
        case .winter: return FilterSettings(exposure: 0.08, contrast: 1.06, saturation: 0.82)
        case .rain: return FilterSettings(exposure: -0.04, contrast: 1.08, saturation: 0.78)
        case .snow: return FilterSettings(exposure: 0.16, contrast: 1.04, saturation: 0.72)
        case .cloud: return FilterSettings(exposure: 0.04, contrast: 0.94, saturation: 0.88)
        case .wind: return FilterSettings(exposure: 0.02, contrast: 1.16, saturation: 1.02)
        case .star: return FilterSettings(exposure: -0.12, contrast: 1.22, saturation: 1.12)
        case .moon: return FilterSettings(exposure: -0.08, contrast: 1.14, saturation: 0.92)
        case .sun: return FilterSettings(exposure: 0.18, contrast: 1.12, saturation: 1.28)
        case .aurora: return FilterSettings(exposure: -0.06, contrast: 1.2, saturation: 1.38)
        case .rainbow: return FilterSettings(exposure: 0.09, contrast: 1.14, saturation: 1.45)
        case .dawn: return FilterSettings(exposure: 0.07, contrast: 1.03, saturation: 1.08)
        case .dusk: return FilterSettings(exposure: -0.03, contrast: 1.09, saturation: 1.16)
        case .meadow: return FilterSettings(exposure: 0.05, contrast: 1.07, saturation: 1.24)
        case .desert: return FilterSettings(exposure: 0.11, contrast: 1.1, saturation: 1.05)
        case .lake: return FilterSettings(exposure: 0.04, contrast: 1.08, saturation: 1.2)
        case .mountain: return FilterSettings(exposure: -0.02, contrast: 1.15, saturation: 1.1)
        case .island: return FilterSettings(exposure: 0.09, contrast: 1.06, saturation: 1.26)
        case .river: return FilterSettings(exposure: 0.02, contrast: 1.09, saturation: 1.18)
        case .valley: return FilterSettings(exposure: 0.01, contrast: 1.11, saturation: 1.14)
        case .harbor: return FilterSettings(exposure: 0.06, contrast: 1.05, saturation: 1.2)
        case .garden: return FilterSettings(exposure: 0.08, contrast: 1.04, saturation: 1.22)
        case .orchard: return FilterSettings(exposure: 0.07, contrast: 1.06, saturation: 1.18)
        case .bridge: return FilterSettings(exposure: 0.03, contrast: 1.13, saturation: 1.08)
        case .castle: return FilterSettings(exposure: -0.01, contrast: 1.17, saturation: 1.02)
        case .village: return FilterSettings(exposure: 0.05, contrast: 1.07, saturation: 1.15)
        case .city: return FilterSettings(exposure: 0.01, contrast: 1.18, saturation: 0.98)
        case .field: return FilterSettings(exposure: 0.09, contrast: 1.03, saturation: 1.19)
        case .pond: return FilterSettings(exposure: 0.03, contrast: 1.07, saturation: 1.21)
        case .stream: return FilterSettings(exposure: 0.04, contrast: 1.1, saturation: 1.17)
        case .waterfall: return FilterSettings(exposure: 0.06, contrast: 1.14, saturation: 1.13)
        case .canyon: return FilterSettings(exposure: 0.02, contrast: 1.16, saturation: 1.06)
        case .glacier: return FilterSettings(exposure: 0.1, contrast: 1.08, saturation: 0.9)
        case .volcano: return FilterSettings(exposure: -0.03, contrast: 1.2, saturation: 1.18)
        case .peak: return FilterSettings(exposure: 0.05, contrast: 1.13, saturation: 1.09)
        case .ridge: return FilterSettings(exposure: 0.03, contrast: 1.15, saturation: 1.05)
        case .cliff: return FilterSettings(exposure: 0.01, contrast: 1.19, saturation: 1.01)
        case .cave: return FilterSettings(exposure: -0.09, contrast: 1.16, saturation: 0.88)
        case .dune: return FilterSettings(exposure: 0.12, contrast: 1.08, saturation: 1.04)
        case .oasis: return FilterSettings(exposure: 0.07, contrast: 1.09, saturation: 1.24)
        case .cactus: return FilterSettings(exposure: 0.05, contrast: 1.12, saturation: 1.16)
        case .palm: return FilterSettings(exposure: 0.08, contrast: 1.08, saturation: 1.23)
        case .bamboo: return FilterSettings(exposure: 0.02, contrast: 1.11, saturation: 1.17)
        case .pine: return FilterSettings(exposure: -0.01, contrast: 1.14, saturation: 1.1)
        case .oak: return FilterSettings(exposure: 0.02, contrast: 1.12, saturation: 1.08)
        case .maple: return FilterSettings(exposure: 0.06, contrast: 1.11, saturation: 1.21)
        case .birch: return FilterSettings(exposure: 0.09, contrast: 1.05, saturation: 1.02)
        case .cedar: return FilterSettings(exposure: -0.02, contrast: 1.15, saturation: 1.07)
        case .willow: return FilterSettings(exposure: 0.07, contrast: 1.06, saturation: 1.13)
        case .cherry: return FilterSettings(exposure: 0.1, contrast: 1.04, saturation: 1.18)
        case .apricot: return FilterSettings(exposure: 0.09, contrast: 1.07, saturation: 1.15)
        case .plum: return FilterSettings(exposure: 0.04, contrast: 1.12, saturation: 1.19)
        case .peach: return FilterSettings(exposure: 0.11, contrast: 1.05, saturation: 1.17)
        case .pear: return FilterSettings(exposure: 0.08, contrast: 1.07, saturation: 1.12)
        case .apple: return FilterSettings(exposure: 0.06, contrast: 1.1, saturation: 1.2)
        case .fig: return FilterSettings(exposure: 0.03, contrast: 1.13, saturation: 1.1)
        case .olive: return FilterSettings(exposure: 0.04, contrast: 1.09, saturation: 0.96)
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
