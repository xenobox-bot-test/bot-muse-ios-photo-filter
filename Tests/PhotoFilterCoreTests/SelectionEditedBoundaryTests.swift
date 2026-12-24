import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SelectionEditedBoundaryTests: XCTestCase {
    func testHasEditsFollowsEditorAndClear() throws {
        let image = CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 8))
        let data = try XCTUnwrap(ImageExporter().export(image, state: EditState(), format: .png))
        let model = PhotoSelectionModel()
        XCTAssertFalse(model.hasEdits)
        XCTAssertTrue(model.load(data: data))
        XCTAssertFalse(model.hasEdits)
        model.editor?.applyPreset(.warm)
        XCTAssertTrue(model.hasEdits)
        XCTAssertTrue(model.clear())
        XCTAssertFalse(model.hasEdits)
    }
}
