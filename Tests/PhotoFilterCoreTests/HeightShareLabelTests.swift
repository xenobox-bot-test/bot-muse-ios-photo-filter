import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HeightShareLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultHeightShareText() {
        XCTAssertEqual(makeModel().heightShareText, "세로 비중 33.3%")
    }

    func testHeightShareTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.heightShareText, "세로 비중 50.0%")
    }

    func testHeightShareTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.heightShareText, "세로 비중 66.7%")
    }
}
