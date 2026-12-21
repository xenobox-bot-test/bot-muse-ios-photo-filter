import CoreImage
import ImageIO
import XCTest
@testable import PhotoFilterCore

final class MemoryAndMetadataTests: XCTestCase {
    func testPreviewScaleCapsLongestDimension() {
        let policy = ImageMemoryPolicy(maxPreviewDimension: 1000, tileDimension: 256)
        let image = CIImage(color: .blue).cropped(to: CGRect(x: 0, y: 0, width: 4000, height: 2000))
        XCTAssertEqual(policy.previewScale(for: image.extent), 0.25, accuracy: 0.0001)
        XCTAssertEqual(policy.previewImage(image).extent.width, 1000, accuracy: 0.001)
    }

    func testTileRectsCoverExtentWithoutOverflow() {
        let policy = ImageMemoryPolicy(tileDimension: 256)
        let rects = policy.tileRects(for: CGRect(x: 0, y: 0, width: 600, height: 300))
        XCTAssertEqual(rects.count, 6)
        XCTAssertEqual(rects.map { $0.width * $0.height }.reduce(0, +), 180_000, accuracy: 0.001)
    }

    func testEXIFOrientationBoundaries() {
        XCTAssertEqual(EXIFOrientation(rawValue: 6).quarterTurnsClockwise, 1)
        XCTAssertTrue(EXIFOrientation(rawValue: 6).swapsDimensions)
        XCTAssertTrue(EXIFOrientation(rawValue: 2).isMirrored)
        XCTAssertEqual(EXIFOrientation(rawValue: 99).rawValue, 1)
        let properties = [kCGImagePropertyOrientation as String: NSNumber(value: 8)]
        XCTAssertEqual(ImageMetadata.orientation(from: properties).quarterTurnsClockwise, 3)
    }

    func testSRGBColorSpaceNameIsAvailable() {
        let name = ImageMetadata.colorSpaceName(CGColorSpace(name: CGColorSpace.sRGB))
        XCTAssertTrue(name.localizedCaseInsensitiveContains("srgb"))
    }
}
