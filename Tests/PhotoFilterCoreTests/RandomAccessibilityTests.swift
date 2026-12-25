import XCTest
@testable import PhotoFilterCore

@MainActor
final class RandomAccessibilityTests: XCTestCase {
    func testRandomAccessibilityText() {
        let defaults = UserDefaults(suiteName: "random-accessibility")!
        defaults.removePersistentDomain(forName: "random-accessibility")
        let model = FavoritePresetModel(defaults: defaults)
        _ = model.setSearchText("선명하게")
        XCTAssertEqual(model.randomAccessibilityText(excluding: .vivid), "무작위 필터, 고를 필터가 없어요")
        _ = model.clearSearch()
        XCTAssertTrue(model.randomAccessibilityText(excluding: nil).contains("개 중에서"))
    }
}
