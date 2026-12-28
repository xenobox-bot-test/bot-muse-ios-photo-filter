import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShareCaptionTemplateTests: XCTestCase {
    private func makeStore() -> ShareCaptionTemplateStore {
        ShareCaptionTemplateStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("caption-templates.json"))
    }

    func testRenderPlaceholdersAndCleanup() {
        let photo = PhotoItem(title: "제주 바다", album: "여행", tags: ["여름", "바다"], rating: 5)
        let template = ShareCaptionTemplate(name: "공유용", body: "{title} · {album}\n{hashtags}\n{rating}")
        XCTAssertEqual(template.placeholders, ["title", "album", "hashtags", "rating"])
        XCTAssertEqual(template.render(for: photo), "제주 바다 · 여행\n#바다 #여름\n5점")

        let sparse = ShareCaptionTemplate(name: "간단", body: "{title}\n{hashtags}\n{rating}")
        XCTAssertEqual(
            sparse.render(for: PhotoItem(title: "무제", album: "일상")),
            "무제\n별점 없음"
        )
    }

    func testUnknownPlaceholderDetection() {
        let template = ShareCaptionTemplate(name: "잘못된", body: "{title} {location} {title}")
        XCTAssertEqual(template.placeholders, ["title", "location"])
        XCTAssertEqual(template.unknownPlaceholders, ["location"])
        XCTAssertFalse(template.isValid)
    }

    func testAddValidationDuplicateAndLimit() {
        let model = ShareCaptionTemplateModel(store: makeStore(), maxTemplateCount: 1)
        XCTAssertFalse(model.add(name: " ", body: "{title}"))
        XCTAssertFalse(model.add(name: "공유", body: " "))
        XCTAssertFalse(model.add(name: "공유", body: "{location}"))
        XCTAssertTrue(model.add(name: "공유", body: "{title} {hashtags}"))
        XCTAssertFalse(model.add(name: "다른", body: "{title}"))

        let roomy = ShareCaptionTemplateModel(store: makeStore())
        XCTAssertTrue(roomy.add(name: "공유", body: "{title}"))
        XCTAssertFalse(roomy.add(name: "공유", body: "{album}"))
        XCTAssertEqual(roomy.templates.count, 1)
    }

    func testPinUpdateRenderDeleteAndPersistence() throws {
        let store = makeStore()
        let model = ShareCaptionTemplateModel(store: store)
        XCTAssertTrue(model.add(name: "나중", body: "{album}"))
        XCTAssertTrue(model.add(name: "먼저", body: "{title}"))
        let target = try XCTUnwrap(model.templates.last)
        XCTAssertTrue(model.togglePinned(target.id))
        XCTAssertEqual(model.sortedTemplates.first?.id, target.id)
        XCTAssertTrue(model.update(target.id, name: "대표", body: "{title}\n{tags}"))
        let photo = PhotoItem(title: "제주 바다", album: "여행", tags: ["바다"])
        XCTAssertEqual(model.render(templateID: target.id, for: photo), "제주 바다\n바다")
        XCTAssertNil(model.render(templateID: UUID(), for: photo))
        XCTAssertNotNil(model.errorMessage)

        let reloaded = ShareCaptionTemplateModel(store: store)
        XCTAssertEqual(reloaded.templates.count, 2)
        XCTAssertEqual(reloaded.sortedTemplates.first?.name, "대표")
        XCTAssertTrue(reloaded.delete(target.id))
        XCTAssertFalse(reloaded.delete(target.id))
    }

    func testCorruptStoreAndLegacyDecoding() throws {
        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.fileURL)
        let model = ShareCaptionTemplateModel(store: store)
        XCTAssertTrue(model.templates.isEmpty)
        XCTAssertNotNil(model.errorMessage)

        let json = ##"[{"name":"옛 템플릿","body":"{title}"}]"##
        let templates = try JSONDecoder().decode([ShareCaptionTemplate].self, from: Data(json.utf8))
        XCTAssertEqual(templates.first?.isPinned, false)
        XCTAssertEqual(templates.first?.placeholders, ["title"])
    }
}
