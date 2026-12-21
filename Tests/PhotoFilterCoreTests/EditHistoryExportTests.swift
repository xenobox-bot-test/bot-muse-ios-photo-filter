import CoreImage
import XCTest
@testable import PhotoFilterCore

final class EditHistoryExportTests: XCTestCase {
    private func sampleImage() -> CIImage {
        CIImage(color: CIColor(red: 0.2, green: 0.5, blue: 0.8))
            .cropped(to: CGRect(x: 0, y: 0, width: 12, height: 8))
    }

    func testUndoRedoAndRedoInvalidation() {
        var history = EditHistory()
        history.apply(EditState(quarterTurns: 1))
        history.apply(EditState(quarterTurns: 2))
        XCTAssertEqual(history.undo().quarterTurns, 1)
        XCTAssertTrue(history.canRedo)
        XCTAssertEqual(history.redo().quarterTurns, 2)
        history.undo()
        history.apply(EditState(quarterTurns: 3))
        XCTAssertFalse(history.canRedo)
    }

    func testCropAndQuarterTurnSwapDimensions() {
        let exporter = ImageExporter()
        let state = EditState(cropRect: CGRect(x: 2, y: 1, width: 6, height: 4), quarterTurns: 1)
        let output = exporter.transformed(sampleImage(), state: state)
        XCTAssertEqual(output.extent.width, 4, accuracy: 0.001)
        XCTAssertEqual(output.extent.height, 6, accuracy: 0.001)
    }

    func testExportsPNGAndJPEG() {
        let exporter = ImageExporter()
        XCTAssertFalse(exporter.export(sampleImage(), state: EditState(), format: .png)?.isEmpty ?? true)
        XCTAssertFalse(exporter.export(sampleImage(), state: EditState(), format: .jpeg(quality: 0.8))?.isEmpty ?? true)
    }
}
