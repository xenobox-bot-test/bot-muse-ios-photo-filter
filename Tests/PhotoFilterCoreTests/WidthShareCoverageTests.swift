import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class WidthShareCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testWidthShareTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.widthShareText, "가로 비중 66.7%")
    }

    func testWidthShareTextAfterUndoAndRedo() {
        let model = makeModel()
        model.rotate()
        model.undo()
        XCTAssertEqual(model.widthShareText, "가로 비중 66.7%")
        model.redo()
        XCTAssertEqual(model.widthShareText, "가로 비중 33.3%")
    }

    func testWidthShareTextAfterReset() {
        let model = makeModel()
        model.rotate()
        model.reset()
        XCTAssertEqual(model.widthShareText, "가로 비중 66.7%")
    }
}
