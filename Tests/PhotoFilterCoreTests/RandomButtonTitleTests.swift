import XCTest
@testable import PhotoFilterCore

@MainActor
final class RandomButtonTitleTests: XCTestCase {
    func testRandomButtonShowsCandidateCount() {
        let suite = "RandomButtonTitleTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(model.randomButtonTitle(excluding: .vivid), "무작위 필터 \(FilterPreset.allCases.count - 1)개 중")
        model.setSearchText("없는필터이름")
        XCTAssertEqual(model.randomButtonTitle(excluding: nil), "무작위 필터")
        defaults.removePersistentDomain(forName: suite)
    }
}
