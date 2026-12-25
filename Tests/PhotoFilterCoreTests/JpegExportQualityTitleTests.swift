import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class JpegExportQualityTitleTests: XCTestCase {
    func testJpegButtonShowsQuality() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.setJpegQuality(0.75)
        XCTAssertEqual(model.exportButtonTitle(for: "JPEG"), "JPEG 내보내기 photo-filter 75%")
        XCTAssertEqual(model.exportButtonTitle(for: "PNG"), "PNG 내보내기 photo-filter")
    }
}
