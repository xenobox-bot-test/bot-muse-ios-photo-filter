import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioDifferenceLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultDiagonalRatioDifferenceText() {
        XCTAssertEqual(makeModel().diagonalRatioDifferenceText, "대각선 비율 차이 0.45")
    }

    func testDiagonalRatioDifferenceTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.diagonalRatioDifferenceText, "대각선 비율 차이 0.00")
    }

    func testDiagonalRatioDifferenceTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.diagonalRatioDifferenceText, "대각선 비율 차이 0.45")
    }
}
