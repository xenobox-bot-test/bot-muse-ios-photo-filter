import CoreImage
import XCTest
@testable import PhotoFilterCore

final class EditHistoryCoverageTests: XCTestCase {
    func testQuarterTurnsNormalize() {
        XCTAssertEqual(EditState(quarterTurns: 5).quarterTurns, 1)
        XCTAssertEqual(EditState(quarterTurns: -1).quarterTurns, 3)
    }

    func testEmptyUndoRedoAndDuplicateApplyAreNoOps() {
        var history = EditHistory()
        XCTAssertEqual(history.undo(), EditState())
        XCTAssertEqual(history.redo(), EditState())
        history.apply(EditState())
        XCTAssertFalse(history.canUndo)
    }

    func testCropOutsideImageKeepsExtent() {
        let image = CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 4, height: 3))
        let output = ImageExporter().transformed(image, state: EditState(cropRect: CGRect(x: 100, y: 100, width: 2, height: 2)))
        XCTAssertEqual(output.extent, image.extent)
    }
}
