import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RandomZeroIntensityTests: XCTestCase {
    func testRandomCandidatesExcludeZeroIntensitySelection() {
        let suite = "RandomZeroIntensityTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        editor.applyPreset(.sunset, intensity: 0)
        let favorites = FavoritePresetModel(defaults: defaults)
        XCTAssertEqual(favorites.randomButtonTitle(excluding: editor.selectedPreset), "무작위 필터 \(FilterPreset.allCases.count - 1)개 중")
        defaults.removePersistentDomain(forName: suite)
    }
}
