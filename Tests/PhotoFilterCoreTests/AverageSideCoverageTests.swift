import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AverageSideCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testAverageSideTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.averageSideText, "평균 변 15.0")
    }

    func testAverageSideTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.averageSideText, "평균 변 30.0")
        model.redo()
        XCTAssertEqual(model.averageSideText, "평균 변 20.0")
    }

    func testAverageSideTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.averageSideText, "평균 변 30.0")
    }
}
