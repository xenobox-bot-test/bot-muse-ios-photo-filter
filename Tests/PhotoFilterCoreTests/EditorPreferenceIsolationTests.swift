import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditorPreferenceIsolationTests: XCTestCase {
    private func image() -> CIImage {
        CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4))
    }

    func testEditorWithoutDefaultsDoesNotTouchStoredPreferences() {
        let suite = "EditorPreferenceIsolationTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set(0.25, forKey: "comparison-fraction")
        defaults.set(0.7, forKey: "export-jpeg-quality")
        defaults.set("kept-name", forKey: "export-base-name")
        let isolated = PhotoEditorModel(original: image())
        isolated.setComparisonFraction(0.75)
        isolated.setJPEGQuality(0.5)
        isolated.setExportBaseName("other-name")
        XCTAssertEqual(defaults.double(forKey: "comparison-fraction"), 0.25)
        XCTAssertEqual(defaults.double(forKey: "export-jpeg-quality"), 0.7)
        XCTAssertEqual(defaults.string(forKey: "export-base-name"), "kept-name")
        defaults.removePersistentDomain(forName: suite)
    }

    func testExplicitComparisonDoesNotOverwriteStoredValueUntilChanged() {
        let suite = "EditorPreferenceIsolationTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set(0.25, forKey: "comparison-fraction")
        let model = PhotoEditorModel(original: image(), comparisonFraction: 0.75, defaults: defaults)
        XCTAssertEqual(model.comparisonFraction, 0.75)
        XCTAssertEqual(defaults.double(forKey: "comparison-fraction"), 0.25)
        model.showComparisonCenter()
        XCTAssertEqual(defaults.double(forKey: "comparison-fraction"), 0.5)
        defaults.removePersistentDomain(forName: suite)
    }
}
