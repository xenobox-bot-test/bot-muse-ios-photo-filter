import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShorterShareCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testShorterShareTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.shorterShareText, "짧은 변 비중 33.3%")
    }

    func testShorterShareTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.shorterShareText, "짧은 변 비중 33.3%")
        model.redo()
        XCTAssertEqual(model.shorterShareText, "짧은 변 비중 50.0%")
    }

    func testShorterShareTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.shorterShareText, "짧은 변 비중 33.3%")
    }
}
