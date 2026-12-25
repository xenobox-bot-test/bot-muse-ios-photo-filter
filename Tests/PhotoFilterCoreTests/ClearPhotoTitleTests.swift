import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearPhotoTitleTests: XCTestCase {
    func testClearButtonShowsCurrentFilter() throws {
        let image = CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 8))
        let data = try XCTUnwrap(ImageExporter().export(image, state: EditState(), format: .png))
        let model = PhotoSelectionModel()
        XCTAssertEqual(model.clearButtonTitle, "사진 지우기")
        XCTAssertTrue(model.load(data: data))
        model.editor?.applyPreset(.warm)
        XCTAssertEqual(model.clearButtonTitle, "사진 지우기 현재 필터: 따뜻하게")
    }
}
