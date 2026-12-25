import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PickerTitleTests: XCTestCase {
    func testPickerButtonShowsCurrentFilter() throws {
        let image = CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 8))
        let data = try XCTUnwrap(ImageExporter().export(image, state: EditState(), format: .png))
        let model = PhotoSelectionModel()
        XCTAssertEqual(model.pickerButtonTitle, "사진 선택")
        XCTAssertTrue(model.load(data: data))
        model.editor?.applyPreset(.warm)
        XCTAssertEqual(model.pickerButtonTitle, "사진 선택 현재 필터: 따뜻하게")
    }
}
