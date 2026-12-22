import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AverageShareCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testAverageShareTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.averageShareText, "평균 비중 50.0%")
    }

    func testAverageShareTextAfterUndoAndRedo() {
        let model = makeModel()
        model.rotate()
        model.undo()
        XCTAssertEqual(model.averageShareText, "평균 비중 50.0%")
        model.redo()
        XCTAssertEqual(model.averageShareText, "평균 비중 50.0%")
    }

    func testAverageShareTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.averageShareText, "평균 비중 50.0%")
    }
}
