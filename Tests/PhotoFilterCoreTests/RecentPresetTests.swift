import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentPresetTests: XCTestCase {
    func testRecentPresetsMoveToFrontCapPersistAndClear() {
        let suite = "RecentPresetTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let model = RecentPresetModel(defaults: defaults, limit: 3)
        model.record(.warm)
        model.record(.mono)
        model.record(.warm)
        model.record(.vivid)
        model.record(.cinematic)
        XCTAssertEqual(model.recent, [.cinematic, .vivid, .warm])
        XCTAssertEqual(RecentPresetModel(defaults: defaults, limit: 3).recent, model.recent)
        XCTAssertTrue(model.clear())
        XCTAssertFalse(model.clear())
        XCTAssertTrue(RecentPresetModel(defaults: defaults).recent.isEmpty)
    }

    func testRecentPresetsIgnoreUnknownAndDuplicateStoredValues() {
        let suite = "RecentPresetTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(["warm", "unknown", "warm", "mono"], forKey: "recent-presets")
        XCTAssertEqual(RecentPresetModel(defaults: defaults).recent, [.warm, .mono])
    }
}
