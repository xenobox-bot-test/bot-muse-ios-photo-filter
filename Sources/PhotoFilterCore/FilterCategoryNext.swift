import Foundation
public extension FilterCategory {
    var nextCategory: FilterCategory {
        let list = FilterCategory.allCases
        let index = list.firstIndex(of: self) ?? 0
        return list[(index + 1) % list.count]
    }
}
