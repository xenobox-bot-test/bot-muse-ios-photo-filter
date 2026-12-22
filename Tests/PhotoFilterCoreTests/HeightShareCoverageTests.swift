import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HeightShareCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testHeightShareTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.heightShareText, "세로 비중 33.3%")
    }

    func testHeightShareTextAfterUndoAndRedo() {
        let model = makeModel()
        model.rotate()
        model.undo()
        XCTAssertEqual(model.heightShareText, "세로 비중 33.3%")
        model.redo()
        XCTAssertEqual(model.heightShareText, "세로 비중 66.7%")
    }

    func testHeightShareTextAfterReset() {
        let model = makeModel()
        model.rotate()
        model.reset()
        XCTAssertEqual(model.heightShareText, "세로 비중 33.3%")
    }
}
