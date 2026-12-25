import Foundation
public enum FilterCategory: String, CaseIterable, Sendable {
    case basic, mood, nature, place, tree
    public var displayName: String {
        switch self {
        case .basic: return "기본"
        case .mood: return "분위기"
        case .nature: return "자연"
        case .place: return "장소"
        case .tree: return "나무"
        }
    }
    public var presets: [FilterPreset] { FilterPreset.allCases.filter { $0.category == self } }
}
extension FilterPreset {
    public var category: FilterCategory {
        switch self {
        case .original, .vivid, .mono: return .basic
        case .warm, .cinematic, .cool, .soft, .vintage, .sunset, .night, .morning, .dawn, .dusk: return .mood
        case .bridge, .castle, .village, .city, .harbor, .garden, .orchard: return .place
        case .pine, .oak, .maple, .birch, .cedar, .willow, .cherry, .apricot, .plum, .peach, .pear, .apple, .fig, .olive, .palm, .bamboo, .cactus: return .tree
        default: return .nature
        }
    }
}
