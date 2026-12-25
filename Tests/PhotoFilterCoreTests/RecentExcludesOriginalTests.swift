import XCTest
@testable import PhotoFilterCore

@MainActor
final class RecentExcludesOriginalTests: XCTestCase {
    func testOriginalIsNotRecordedAsRecent() {
        let defaults = UserDefaults(suiteName: "RecentExcludesOriginalTests")!
        defaults.removePersistentDomain(forName: "RecentExcludesOriginalTests")
        let model = RecentPresetModel(defaults: defaults)
        XCTAssertEqual(model.record(.original), [])
        XCTAssertEqual(model.record(.vivid), [.vivid])
        XCTAssertEqual(model.record(.original), [.vivid])
    }
}
