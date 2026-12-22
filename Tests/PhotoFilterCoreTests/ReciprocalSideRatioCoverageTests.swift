import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ReciprocalSideRatioCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testReciprocalSideRatioTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.reciprocalSideRatioText, "짧은 변 대 긴 변 0.50:1")
    }

    func testReciprocalSideRatioTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.reciprocalSideRatioText, "짧은 변 대 긴 변 0.50:1")
        model.redo()
        XCTAssertEqual(model.reciprocalSideRatioText, "짧은 변 대 긴 변 1.00:1")
    }

    func testReciprocalSideRatioTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.reciprocalSideRatioText, "짧은 변 대 긴 변 0.50:1")
    }
}
