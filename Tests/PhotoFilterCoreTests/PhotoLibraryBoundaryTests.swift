import Foundation
import XCTest
@testable import PhotoFilterCore

final class PhotoLibraryBoundaryTests: XCTestCase {
    func testDuplicatePhotoIDsAreRemoved() {
        let id = UUID()
        let library = PhotoLibrary(photos: [PhotoItem(id: id, title: "첫째", album: "앨범"), PhotoItem(id: id, title: "둘째", album: "앨범")])
        XCTAssertEqual(library.photos.map(\.title), ["첫째"])
    }

    func testPhotoCountIsBounded() {
        let photos = (0..<1005).map { PhotoItem(title: "사진 \($0)", album: "앨범") }
        XCTAssertEqual(PhotoLibrary(photos: photos).photos.count, 1000)
    }

    func testFilterInputsAreTrimmed() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "사진", album: "여행", tags: ["가족"])])
        XCTAssertEqual(library.photos(album: " 여행 ", tag: " 가족 ").count, 1)
    }

    func testDirectMutationIsNormalized() {
        var library = PhotoLibrary()
        let item = PhotoItem(title: "사진", album: "앨범")
        library.photos = [item, item]
        XCTAssertEqual(library.photos.count, 1)
    }
}
