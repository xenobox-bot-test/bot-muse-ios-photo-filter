import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDiagonalTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.diagonalText, "대각선 22.4")
    }

    func testDiagonalTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.undo()
        XCTAssertEqual(model.diagonalText, "대각선 44.7")
        model.redo()
        XCTAssertEqual(model.diagonalText, "대각선 22.4")
    }

    func testDiagonalTextResets() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.reset()
        XCTAssertEqual(model.diagonalText, "대각선 44.7")
    }
}
