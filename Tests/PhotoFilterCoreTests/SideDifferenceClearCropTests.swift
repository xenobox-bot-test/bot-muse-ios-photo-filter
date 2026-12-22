import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SideDifferenceClearCropTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testSideDifferenceTextAfterClearingCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.clearCrop()
        XCTAssertEqual(model.sideDifferenceText, "가로세로 차 20")
    }

    func testSideDifferenceTextAfterClearingInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        model.clearCrop()
        XCTAssertEqual(model.sideDifferenceText, "가로세로 차 20")
    }

    func testSideDifferenceTextAfterFourRotations() {
        let model = makeModel()
        model.rotate()
        model.rotate()
        model.rotate()
        model.rotate()
        XCTAssertEqual(model.sideDifferenceText, "가로세로 차 20")
    }
}
