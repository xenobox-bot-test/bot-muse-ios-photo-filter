import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentPresetLimitChoiceTests: XCTestCase {
    func testLimitChoiceTrimsPersistsAndRestores() {
        let suite = "RecentPresetLimitChoiceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(model.limit, 3)
        model.record(.vivid)
        model.record(.mono)
        model.record(.warm)
        model.record(.cool)
        XCTAssertEqual(model.recent, [.cool, .warm, .mono])
        XCTAssertEqual(model.setLimit(5), 5)
        model.record(.vivid)
        model.record(.soft)
        XCTAssertEqual(model.recent.count, 5)
        XCTAssertEqual(model.setLimit(3), 3)
        XCTAssertEqual(model.recent, [.soft, .vivid, .cool])
        let restored = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(restored.limit, 3)
        XCTAssertEqual(restored.recent, model.recent)
        XCTAssertEqual(restored.limitAccessibilityText(for: 3), "최근 사용 3개까지, 지금 선택돼 있어요")
        defaults.removePersistentDomain(forName: suite)
    }

    func testCorruptedLimitFallsBackToProvidedLimit() {
        let suite = "RecentPresetLimitChoiceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set("many", forKey: "recent-presets-limit")
        XCTAssertEqual(RecentPresetModel(defaults: defaults).limit, 3)
        defaults.removePersistentDomain(forName: suite)
    }
}
