import Foundation

public enum PresetListDensity: String, CaseIterable, Equatable {
    case comfortable
    case compact

    public var displayName: String {
        switch self {
        case .comfortable: return "편하게"
        case .compact: return "촘촘하게"
        }
    }

    public var spacing: Double {
        switch self {
        case .comfortable: return 12
        case .compact: return 4
        }
    }

    public var fontSize: Double {
        switch self {
        case .comfortable: return 16
        case .compact: return 13
        }
    }

    public var next: PresetListDensity {
        self == .comfortable ? .compact : .comfortable
    }
}
