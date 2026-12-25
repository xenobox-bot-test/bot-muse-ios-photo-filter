import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentPresetVisibilityTests: XCTestCase {
    func testRecentVisibilityPersistsAcrossModels() {
        let suite = "RecentPresetVisibilityTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertTrue(model.isVisible)
        XCTAssertEqual(model.visibilityButtonTitle, "최근 사용 숨기기")
        XCTAssertFalse(model.toggleVisibility())
        XCTAssertEqual(model.visibilityButtonTitle, "최근 사용 보이기")
        XCTAssertFalse(RecentPresetModel(defaults: defaults).isVisible)
        XCTAssertTrue(RecentPresetModel(defaults: defaults).toggleVisibility())
        XCTAssertTrue(RecentPresetModel(defaults: defaults).isVisible)
        defaults.removePersistentDomain(forName: suite)
    }

    func testCorruptedRecentVisibilityFallsBackToVisible() {
        let suite = "RecentPresetVisibilityTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set("hidden", forKey: "recent-presets-visible")
        XCTAssertTrue(RecentPresetModel(defaults: defaults).isVisible)
        defaults.removePersistentDomain(forName: suite)
    }
}
