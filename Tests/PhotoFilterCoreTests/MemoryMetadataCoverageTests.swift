import CoreImage
import ImageIO
import XCTest
@testable import PhotoFilterCore

final class MemoryMetadataCoverageTests: XCTestCase {
    func testSmallPreviewIsNotUpscaledAndEmptyTilesAreEmpty() {
        let policy = ImageMemoryPolicy(maxPreviewDimension: 100, tileDimension: 10)
        XCTAssertEqual(policy.previewScale(for: CGRect(x: 0, y: 0, width: 50, height: 40)), 1)
        XCTAssertTrue(policy.tileRects(for: .zero).isEmpty)
    }

    func testRenderTilesProducesExpectedCount() {
        let image = CIImage(color: .green).cropped(to: CGRect(x: 0, y: 0, width: 20, height: 10))
        let tiles = ImageMemoryPolicy(tileDimension: 10).renderTiles(image)
        XCTAssertEqual(tiles.count, 2)
        XCTAssertEqual(tiles.map(\.width), [10, 10])
    }

    func testNestedEXIFAndMissingMetadata() {
        let nested: [String: Any] = [kCGImagePropertyExifDictionary as String: [kCGImagePropertyOrientation as String: NSNumber(value: 3)]]
        XCTAssertEqual(ImageMetadata.orientation(from: nested).quarterTurnsClockwise, 2)
        XCTAssertEqual(ImageMetadata.orientation(from: [:]).rawValue, 1)
        XCTAssertEqual(ImageMetadata.colorSpaceName(nil), "unknown")
    }
}
