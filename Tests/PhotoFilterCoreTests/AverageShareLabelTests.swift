import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AverageShareLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultAverageShareText() {
        XCTAssertEqual(makeModel().averageShareText, "평균 비중 50.0%")
    }

    func testAverageShareTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.averageShareText, "평균 비중 50.0%")
    }

    func testAverageShareTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.averageShareText, "평균 비중 50.0%")
    }
}
