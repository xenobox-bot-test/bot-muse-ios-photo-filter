import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalProductCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalProductTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalProductText, "비율 총합 곱 1064.01")
    }

    func testRatioTotalProductTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalProductText, "비율 총합 곱 2891.67")
    }

    func testRatioTotalProductTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalProductText, "비율 총합 곱 2891.67")
        model.redo()
        XCTAssertEqual(model.ratioTotalProductText, "비율 총합 곱 1599.94")
    }
}
