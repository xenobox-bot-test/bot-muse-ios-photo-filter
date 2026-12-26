import Foundation
extension FilterCategory {
    public var presetCount: Int { presets.count }
}
extension FavoritePresetModel {
    public var totalCategoryPresetCount: Int { FilterCategory.allCases.reduce(0) { $0 + $1.presetCount } }
}
