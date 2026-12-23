import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanHarmonicMeanLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanHarmonicMeanText() {
        XCTAssertEqual(makeModel().ratioTotalMeanHarmonicMeanText, "비율 총합 평균 조화 평균 55.66")
    }

    func testRatioTotalMeanHarmonicMeanTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanHarmonicMeanText, "비율 총합 평균 조화 평균 41.42")
    }

    func testRatioTotalMeanHarmonicMeanTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanHarmonicMeanText, "비율 총합 평균 조화 평균 55.66")
    }
}
