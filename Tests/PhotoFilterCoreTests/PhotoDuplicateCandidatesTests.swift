import XCTest
@testable import PhotoFilterCore

final class PhotoDuplicateCandidatesTests: XCTestCase {
    func testGroupsCopySuffixesAndNumberedTitlesInSameAlbum() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "바다 노을", album: "여행"),
            PhotoItem(title: "바다 노을 복사본", album: "여행"),
            PhotoItem(title: "바다  노을 (2)", album: "여행"),
            PhotoItem(title: "바다 노을", album: "가족"),
            PhotoItem(title: "산", album: "여행")
        ])
        let groups = library.duplicateCandidateGroups()
        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(groups.first?.count, 3)
        XCTAssertEqual(groups.first?.extraCount, 2)
        XCTAssertEqual(library.duplicateCandidateSummaryText, "중복 후보 1묶음 · 정리하면 2개 줄일 수 있어요")
    }

    func testArchivedPhotosExcludedUnlessRequestedAndEmptySummary() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "꽃", album: "봄"),
            PhotoItem(title: "꽃 copy", album: "봄", isArchived: true)
        ])
        XCTAssertTrue(library.duplicateCandidateGroups().isEmpty)
        XCTAssertEqual(library.duplicateCandidateSummaryText, "중복 후보 없음")
        XCTAssertEqual(library.duplicateCandidateGroups(includeArchived: true).first?.count, 2)
    }

    func testGroupsSortedByLargestFirst() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "강", album: "여행"),
            PhotoItem(title: "강 복사본", album: "여행"),
            PhotoItem(title: "호수", album: "여행"),
            PhotoItem(title: "호수 복사본", album: "여행"),
            PhotoItem(title: "호수 (3)", album: "여행")
        ])
        XCTAssertEqual(library.duplicateCandidateGroups().map(\.baseTitle), ["호수", "강"])
    }
}
