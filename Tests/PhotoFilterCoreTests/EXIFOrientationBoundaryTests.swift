import Foundation
import ImageIO
import XCTest
@testable import PhotoFilterCore

final class EXIFOrientationBoundaryTests: XCTestCase {
    func testStringOrientationIsRead() {
        let properties: [String: Any] = [kCGImagePropertyOrientation as String: " 6 "]
        XCTAssertEqual(ImageMetadata.orientation(from: properties).rawValue, 6)
    }

    func testTIFFOrientationIsRead() {
        let properties: [String: Any] = [kCGImagePropertyTIFFDictionary as String: [kCGImagePropertyOrientation as String: 8]]
        XCTAssertEqual(ImageMetadata.orientation(from: properties).rawValue, 8)
    }

    func testFractionalOrientationFallsBackToOne() {
        let properties: [String: Any] = [kCGImagePropertyOrientation as String: 6.5]
        XCTAssertEqual(ImageMetadata.orientation(from: properties).rawValue, 1)
    }

    func testInvalidNestedOrientationDoesNotBlockTIFF() {
        let properties: [String: Any] = [
            kCGImagePropertyExifDictionary as String: [kCGImagePropertyOrientation as String: "bad"],
            kCGImagePropertyTIFFDictionary as String: [kCGImagePropertyOrientation as String: 3]
        ]
        XCTAssertEqual(ImageMetadata.orientation(from: properties).rawValue, 3)
    }
}
