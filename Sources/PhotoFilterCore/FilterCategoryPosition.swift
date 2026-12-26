import Foundation
public extension FilterCategory {
    var positionText: String {
        let list = FilterCategory.allCases
        let index = (list.firstIndex(of: self) ?? 0) + 1
        return "\(displayName) \(index)/\(list.count)"
    }
}
