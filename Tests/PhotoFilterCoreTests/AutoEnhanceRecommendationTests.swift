import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AutoEnhanceRecommendationTests: XCTestCase {
    private func solidImage(red: CGFloat, green: CGFloat, blue: CGFloat) -> CIImage {
        CIImage(color: CIColor(red: red, green: green, blue: blue))
            .cropped(to: CGRect(x: 0, y: 0, width: 32, height: 24))
    }

    func testDarkPhotoRecommendsWarmAtFullIntensity() {
        let recommendation = AutoEnhanceRecommendation.analyze(solidImage(red: 0.05, green: 0.05, blue: 0.05))
        XCTAssertEqual(recommendation?.preset, .warm)
        XCTAssertEqual(recommendation?.intensity, 1)
        XCTAssertTrue(recommendation?.reasonText.contains("어두워") ?? false)
    }

    func testBrightPhotoRecommendsCalmingPreset() {
        let recommendation = AutoEnhanceRecommendation.analyze(solidImage(red: 0.95, green: 0.95, blue: 0.95))
        XCTAssertEqual(recommendation?.preset, .cinematic)
        XCTAssertEqual(recommendation?.intensity, 0.8)
    }

    func testBalancedPhotoRecommendsVivid() {
        let recommendation = AutoEnhanceRecommendation(luminance: 0.55)
        XCTAssertEqual(recommendation.preset, .vivid)
        XCTAssertEqual(recommendation.buttonTitle, "자동 보정 추천: 선명하게 60%")
        XCTAssertEqual(recommendation.luminancePercentText, "평균 밝기 55%")
    }

    func testLuminanceIsClampedAndNaNFallsBackToBalanced() {
        XCTAssertEqual(AutoEnhanceRecommendation(luminance: 4).luminance, 1)
        XCTAssertEqual(AutoEnhanceRecommendation(luminance: -1).luminance, 0)
        XCTAssertEqual(AutoEnhanceRecommendation(luminance: .nan).preset, .vivid)
    }

    func testEmptyImageHasNoRecommendation() {
        XCTAssertNil(AutoEnhanceRecommendation.analyze(.empty()))
    }

    func testApplyingRecommendationChangesEditorAndIsUndoable() {
        let editor = PhotoEditorModel(original: solidImage(red: 0.05, green: 0.05, blue: 0.05))
        let recommendation = editor.applyAutoEnhanceRecommendation()
        XCTAssertEqual(recommendation?.preset, .warm)
        XCTAssertEqual(editor.lastAppliedPreset, .warm)
        XCTAssertTrue(editor.hasEdits)
        XCTAssertTrue(editor.canUndo)
        XCTAssertTrue(editor.undo())
        XCTAssertFalse(editor.hasEdits)
    }
}
