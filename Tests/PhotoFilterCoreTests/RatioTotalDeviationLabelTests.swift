import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalDeviationLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalDeviationText() {
        XCTAssertEqual(makeModel().ratioTotalDeviationText, "비율 총합 표준편차 38.29")
    }

    func testRatioTotalDeviationTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalDeviationText, "비율 총합 표준편차 28.15")
    }

    func testRatioTotalDeviationTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalDeviationText, "비율 총합 표준편차 38.29")
    }
}
