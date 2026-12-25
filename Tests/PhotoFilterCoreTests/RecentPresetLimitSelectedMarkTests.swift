import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentPresetLimitSelectedMarkTests: XCTestCase {
    func testLimitButtonTitleMarksCurrentChoice() {
        let suite = "RecentPresetLimitSelectedMarkTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(model.limitButtonTitle(for: 3), "✓ 3개")
        XCTAssertEqual(model.limitButtonTitle(for: 5), "5개")
        model.setLimit(10)
        XCTAssertEqual(model.limitButtonTitle(for: 10), "✓ 10개")
        XCTAssertEqual(model.limitButtonTitle(for: 3), "3개")
        defaults.removePersistentDomain(forName: suite)
    }
}
