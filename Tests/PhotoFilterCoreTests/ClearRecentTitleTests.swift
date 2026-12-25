import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearRecentTitleTests: XCTestCase {
    func testClearRecentButtonShowsCount() {
        let suite = "ClearRecentTitleTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(model.clearButtonTitle, "최근 기록 지우기")
        model.record(.vivid)
        model.record(.mono)
        XCTAssertEqual(model.clearButtonTitle, "최근 기록 2개 지우기")
        defaults.removePersistentDomain(forName: suite)
    }
}
