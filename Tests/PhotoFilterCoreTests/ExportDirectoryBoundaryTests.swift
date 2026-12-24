import CoreImage
import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportDirectoryBoundaryTests: XCTestCase {
    private func model() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRemoteDirectoryIsRejected() throws {
        let model = model()
        XCTAssertFalse(model.exportToFile(format: .png, directory: try XCTUnwrap(URL(string: "https://example.com/exports"))))
        XCTAssertEqual(model.exportErrorMessage, "사진을 내보낼 수 없어요")
    }

    func testFileDirectoryExports() {
        let model = model()
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        XCTAssertTrue(model.exportToFile(format: .png, directory: directory))
        XCTAssertNotNil(model.exportedPhoto)
    }

    func testRejectedDirectoryClearsPreviousExport() throws {
        let model = model()
        XCTAssertTrue(model.exportToFile(format: .png))
        XCTAssertFalse(model.exportToFile(format: .png, directory: try XCTUnwrap(URL(string: "https://example.com/exports"))))
        XCTAssertNil(model.exportedPhoto)
    }
}
