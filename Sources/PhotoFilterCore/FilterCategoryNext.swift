import Foundation
public extension FilterCategory {
    var nextCategory: FilterCategory? {
        let list = FilterCategory.allCases
        guard let index = list.firstIndex(of: self), index + 1 < list.count else { return nil }
        return list[index + 1]
    }
    var nextCategoryName: String { nextCategory?.displayName ?? "전체" }
}
