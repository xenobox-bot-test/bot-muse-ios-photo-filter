import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShareDifferenceCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testShareDifferenceTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.shareDifferenceText, "비중 차 33.3%")
    }

    func testShareDifferenceTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.shareDifferenceText, "비중 차 33.3%")
        model.redo()
        XCTAssertEqual(model.shareDifferenceText, "비중 차 0.0%")
    }

    func testShareDifferenceTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.shareDifferenceText, "비중 차 33.3%")
    }
}
