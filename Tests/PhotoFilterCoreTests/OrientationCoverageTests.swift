import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class OrientationCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testOrientationTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.orientationText, "가로 사진")
    }

    func testOrientationTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.rotate()
        model.undo()
        XCTAssertEqual(model.orientationText, "가로 사진")
        model.redo()
        XCTAssertEqual(model.orientationText, "세로 사진")
    }

    func testOrientationTextResets() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.orientationText, "가로 사진")
    }
}
