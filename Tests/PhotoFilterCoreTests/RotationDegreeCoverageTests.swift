import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RotationDegreeCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRotationDegreeTextAfterTwoRotations() {
        let model = makeModel()
        model.rotate()
        model.rotate()
        XCTAssertEqual(model.rotationDegreeText, "180°")
    }

    func testRotationDegreeTextFollowsUndoAndRedo() {
        let model = makeModel()
        model.rotate()
        model.undo()
        XCTAssertEqual(model.rotationDegreeText, "0°")
        model.redo()
        XCTAssertEqual(model.rotationDegreeText, "90°")
    }

    func testRotationDegreeTextResets() {
        let model = makeModel()
        model.rotate()
        model.reset()
        XCTAssertEqual(model.rotationDegreeText, "0°")
    }
}
