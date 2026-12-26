import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditorAccessibilitySummaryTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultAccessibilitySummaryText() {
        XCTAssertEqual(makeModel().accessibilitySummaryText, "편집 중인 사진, 40 x 20, 비교 50%, 삼분할 격자 꺼짐, 노출 0.0 · 대비 1.0 · 채도 1.0, 크롭 없음")
    }

    func testAccessibilitySummaryTextAfterCropAndComparisonChange() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.setComparisonFraction(0.25)
        XCTAssertEqual(model.accessibilitySummaryText, "편집 중인 사진, 20 x 20, 비교 25%, 삼분할 격자 꺼짐, 노출 0.0 · 대비 1.0 · 채도 1.0, 크롭 적용")
    }

    func testAccessibilitySummaryTextAfterPreset() {
        let model = makeModel()
        model.applyPreset(.vivid)
        XCTAssertTrue(model.accessibilitySummaryText.contains("노출 0.1 · 대비 1.1 · 채도 1.4"))
    }
}
