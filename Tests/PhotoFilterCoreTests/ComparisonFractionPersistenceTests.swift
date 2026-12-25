import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonFractionPersistenceTests: XCTestCase {
    private func editor(defaults: UserDefaults, comparisonFraction: Double? = nil) -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)), comparisonFraction: comparisonFraction, defaults: defaults)
    }

    func testComparisonFractionPersistsAndResetSavesCenter() {
        let suite = "ComparisonFractionPersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = editor(defaults: defaults)
        XCTAssertEqual(model.comparisonFraction, 0.5)
        model.setComparisonFraction(0.25)
        XCTAssertEqual(editor(defaults: defaults).comparisonFraction, 0.25)
        let restored = editor(defaults: defaults)
        XCTAssertTrue(restored.reset())
        XCTAssertEqual(editor(defaults: defaults).comparisonFraction, 0.5)
        defaults.removePersistentDomain(forName: suite)
    }

    func testCorruptedComparisonFractionFallsBackAndExplicitValueWins() {
        let suite = "ComparisonFractionPersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set("left", forKey: "comparison-fraction")
        XCTAssertEqual(editor(defaults: defaults).comparisonFraction, 0.5)
        defaults.set(2.5, forKey: "comparison-fraction")
        XCTAssertEqual(editor(defaults: defaults).comparisonFraction, 1)
        XCTAssertEqual(editor(defaults: defaults, comparisonFraction: 0.75).comparisonFraction, 0.75)
        defaults.removePersistentDomain(forName: suite)
    }
}
