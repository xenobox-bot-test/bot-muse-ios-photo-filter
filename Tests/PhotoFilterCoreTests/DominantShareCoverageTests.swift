import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DominantShareCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDominantShareTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.dominantShareText, "긴 변 비중 66.7%")
    }

    func testDominantShareTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.dominantShareText, "긴 변 비중 66.7%")
        model.redo()
        XCTAssertEqual(model.dominantShareText, "긴 변 비중 50.0%")
    }

    func testDominantShareTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.dominantShareText, "긴 변 비중 66.7%")
    }
}
