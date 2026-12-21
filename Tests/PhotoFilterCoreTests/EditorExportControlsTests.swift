import CoreImage
import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditorExportControlsTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .blue).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 6)))
    }

    private func makeDirectory() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    }

    func testPNGExportWritesShareableFile() throws {
        let directory = makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = makeModel()

        XCTAssertTrue(model.exportToFile(format: .png, directory: directory))

        let exported = try XCTUnwrap(model.exportedPhoto)
        XCTAssertEqual(exported.formatName, "PNG")
        XCTAssertEqual(exported.url.pathExtension, "png")
        XCTAssertTrue(exported.url.lastPathComponent.hasPrefix("photo-filter-"))
        XCTAssertGreaterThan(exported.byteCount, 0)
        XCTAssertEqual(try Data(contentsOf: exported.url).count, exported.byteCount)
        XCTAssertNil(model.exportErrorMessage)
    }

    func testJPEGExportUsesJPGExtension() throws {
        let directory = makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = makeModel()

        XCTAssertTrue(model.exportToFile(format: .jpeg(quality: 0.9), directory: directory))

        let exported = try XCTUnwrap(model.exportedPhoto)
        XCTAssertEqual(exported.formatName, "JPEG")
        XCTAssertEqual(exported.url.pathExtension, "jpg")
        XCTAssertGreaterThan(exported.byteCount, 0)
    }

    func testEditingAfterExportClearsStaleExport() {
        let directory = makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = makeModel()
        XCTAssertTrue(model.exportToFile(format: .png, directory: directory))

        model.applyPreset(.vivid)

        XCTAssertNil(model.exportedPhoto)
        XCTAssertNil(model.exportErrorMessage)
    }

    func testExportFailureReportsError() throws {
        let directory = makeDirectory()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let fileURL = directory.appendingPathComponent("not-a-directory")
        try Data([1]).write(to: fileURL)
        let model = makeModel()

        XCTAssertFalse(model.exportToFile(format: .png, directory: fileURL))

        XCTAssertNil(model.exportedPhoto)
        XCTAssertNotNil(model.exportErrorMessage)
    }

    func testClearExportResetsState() {
        let directory = makeDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let model = makeModel()
        XCTAssertTrue(model.exportToFile(format: .png, directory: directory))

        model.clearExport()

        XCTAssertNil(model.exportedPhoto)
        XCTAssertNil(model.exportErrorMessage)
    }
}
