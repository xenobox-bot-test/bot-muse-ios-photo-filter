import XCTest
@testable import PhotoFilterCore
@MainActor final class ClearFiltersButtonTests: XCTestCase {
    func testClearFiltersButtonTitle() {
        let defaults = UserDefaults(suiteName: "ClearFiltersButtonTests")!
        defaults.removePersistentDomain(forName: "ClearFiltersButtonTests")
        XCTAssertEqual(FavoritePresetModel(defaults: defaults, storageKey: "audit").clearFiltersButtonTitle, "필터 조건 모두 지우기")
    }
}
