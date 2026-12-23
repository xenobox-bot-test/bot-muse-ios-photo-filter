import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanQuadraticMeanCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanQuadraticMeanTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanQuadraticMeanText, "비율 총합 평균 이차 평균 37.37")
    }

    func testRatioTotalMeanQuadraticMeanTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanQuadraticMeanText, "비율 총합 평균 이차 평균 62.22")
    }

    func testRatioTotalMeanQuadraticMeanTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanQuadraticMeanText, "비율 총합 평균 이차 평균 62.22")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanQuadraticMeanText, "비율 총합 평균 이차 평균 46.13")
    }
}
