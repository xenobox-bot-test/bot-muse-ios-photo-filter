import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AppShellTests: XCTestCase {
    func testLoadRejectsInvalidData() {
        let model = PhotoSelectionModel()
        XCTAssertFalse(model.load(data: Data([0, 1, 2])))
        XCTAssertNil(model.editor)
        XCTAssertNotNil(model.errorMessage)
    }

    func testLoadAcceptsExportedPNGAndClearResets() throws {
        let image = CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 4, height: 4))
        let data = try XCTUnwrap(ImageExporter().export(image, state: EditState(), format: .png))
        let model = PhotoSelectionModel()
        XCTAssertTrue(model.load(data: data))
        XCTAssertNotNil(model.editor)
        model.clear()
        XCTAssertNil(model.editor)
        XCTAssertNil(model.errorMessage)
    }
}
