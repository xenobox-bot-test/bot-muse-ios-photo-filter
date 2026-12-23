import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanProductCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanProductTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanProductText, "비율 총합 평균 곱 1223.00")
    }

    func testRatioTotalMeanProductTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanProductText, "비율 총합 평균 곱 3342.93")
    }

    func testRatioTotalMeanProductTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanProductText, "비율 총합 평균 곱 3342.93")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanProductText, "비율 총합 평균 곱 1846.03")
    }
}
