import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShorterSidePerimeterRatioCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testShorterSidePerimeterRatioTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.shorterSidePerimeterRatioText, "짧은 변 대 둘레 0.17:1")
    }

    func testShorterSidePerimeterRatioTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.shorterSidePerimeterRatioText, "짧은 변 대 둘레 0.17:1")
    }

    func testShorterSidePerimeterRatioTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.shorterSidePerimeterRatioText, "짧은 변 대 둘레 0.17:1")
        model.redo()
        XCTAssertEqual(model.shorterSidePerimeterRatioText, "짧은 변 대 둘레 0.25:1")
    }
}
