import Foundation
public extension FilterCategory {
    var previousCategory: FilterCategory? {
        let list = FilterCategory.allCases
        guard let index = list.firstIndex(of: self), index > 0 else { return nil }
        return list[index - 1]
    }
    var previousCategoryName: String { previousCategory?.displayName ?? "전체" }
}
