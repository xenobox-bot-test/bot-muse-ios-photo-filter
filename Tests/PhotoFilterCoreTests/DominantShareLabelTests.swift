import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DominantShareLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultDominantShareText() {
        XCTAssertEqual(makeModel().dominantShareText, "긴 변 비중 66.7%")
    }

    func testDominantShareTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.dominantShareText, "긴 변 비중 50.0%")
    }

    func testDominantShareTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.dominantShareText, "긴 변 비중 66.7%")
    }
}
