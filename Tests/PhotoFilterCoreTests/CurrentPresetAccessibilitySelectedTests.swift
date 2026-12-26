import XCTest
@testable import PhotoFilterCore

@MainActor
final class CurrentPresetAccessibilitySelectedTests: XCTestCase {
    func testCurrentPresetAccessibilityTextNamesSelectedState() {
        let defaults = UserDefaults(suiteName: "CurrentPresetAccessibilitySelectedTests")!
        defaults.removePersistentDomain(forName: "CurrentPresetAccessibilitySelectedTests")
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.accessibilityText(for: .vivid, isCurrent: true), "필터 [기본] 선명하게, 지금 선택돼 있어요")
        XCTAssertEqual(model.accessibilityText(for: .vivid, isCurrent: false), "필터 [기본] 선명하게")
        model.toggle(.vivid)
        XCTAssertEqual(model.accessibilityText(for: .vivid, isCurrent: true), "즐겨찾기 필터 [기본] 선명하게, 지금 선택돼 있어요")
    }
}
