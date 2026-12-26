import Foundation

public enum PresetSortMode: String, CaseIterable, Equatable {
    case recommended
    case nameAscending
    case nameDescending

    public var displayName: String {
        switch self {
        case .recommended: return "추천 순서"
        case .nameAscending: return "이름순"
        case .nameDescending: return "이름 역순"
        }
    }

    public var next: PresetSortMode {
        let all = Self.allCases
        let index = all.firstIndex(of: self) ?? 0
        return all[(index + 1) % all.count]
    }
}
