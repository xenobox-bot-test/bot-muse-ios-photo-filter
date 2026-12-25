import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentPresetLimitNormalizeTests: XCTestCase {
    func testStoredLimitOutsideChoicesSnapsToNearestChoice() {
        let suite = "RecentPresetLimitNormalizeTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set(7, forKey: "recent-presets-limit")
        defaults.set(["vivid", "mono", "warm", "cool", "soft", "vintage"], forKey: "recent-presets")
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(model.limit, 5)
        XCTAssertEqual(model.recent.count, 5)
        XCTAssertEqual(model.limitButtonTitle(for: 5), "✓ 5개")
        defaults.removePersistentDomain(forName: suite)
    }

    func testSetLimitOutsideChoicesSnapsAndPersistsChoice() {
        let suite = "RecentPresetLimitNormalizeTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(model.setLimit(8), 10)
        XCTAssertEqual(model.setLimit(4), 3)
        XCTAssertEqual(model.setLimit(Int.min), 3)
        XCTAssertEqual(model.setLimit(Int.max), 10)
        XCTAssertEqual(RecentPresetModel(defaults: defaults).limit, 10)
        defaults.removePersistentDomain(forName: suite)
    }

    func testBooleanStoredLimitDoesNotBecomeOne() {
        let suite = "RecentPresetLimitNormalizeTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set(true, forKey: "recent-presets-limit")
        XCTAssertEqual(RecentPresetModel(defaults: defaults).limit, 3)
        defaults.removePersistentDomain(forName: suite)
    }
}
