import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentVisibilityCountTests: XCTestCase {
    func testVisibilityButtonShowsRecentCount() {
        let suite = "RecentVisibilityCountTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = RecentPresetModel(defaults: defaults)
        model.record(.vivid)
        model.record(.mono)
        XCTAssertEqual(model.visibilityButtonTitle, "최근 사용 2개 숨기기")
        model.toggleVisibility()
        XCTAssertEqual(model.visibilityButtonTitle, "최근 사용 2개 보이기")
        defaults.removePersistentDomain(forName: suite)
    }
}
