import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditorControlsCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .green).cropped(to: CGRect(x: 0, y: 0, width: 6, height: 3)))
    }

    func testFourRotationsReturnToOriginalOrientation() {
        let model = makeModel()
        for _ in 0..<4 { model.rotate() }
        XCTAssertEqual(model.quarterTurns, 0)
        XCTAssertEqual(model.edited.extent.width, 6, accuracy: 0.001)
        XCTAssertTrue(model.canUndo)
    }

    func testResetWhenAlreadyIdentityDoesNotAddUndoStep() {
        let model = makeModel()
        model.reset()
        XCTAssertFalse(model.canUndo)
    }

    func testJPEGExportAfterPreset() {
        let model = makeModel()
        model.applyPreset(.warm)
        XCTAssertFalse(model.export(format: .jpeg(quality: 0.7))?.isEmpty ?? true)
    }
}
