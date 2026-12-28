import XCTest
@testable import PhotoFilterCore

@MainActor
final class WatermarkProfileTests: XCTestCase {
    private func makeStore() -> WatermarkProfileStore {
        WatermarkProfileStore(fileURL: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("watermarks.json"))
    }

    func testClampingAndSizing() {
        let profile = WatermarkProfile(name: " 브랜드 ", text: " @studio ", opacity: 2, scale: .nan, marginFraction: -1)
        XCTAssertEqual(profile.name, "브랜드")
        XCTAssertEqual(profile.text, "@studio")
        XCTAssertEqual(profile.opacity, 1)
        XCTAssertEqual(profile.scale, 0.06, accuracy: 0.0001)
        XCTAssertEqual(profile.marginFraction, 0)
        XCTAssertEqual(profile.fontSize(forImageWidth: 1000), 60, accuracy: 0.001)
        XCTAssertEqual(profile.fontSize(forImageWidth: 0), 0)
        XCTAssertEqual(profile.fontSize(forImageWidth: .infinity), 0)
        XCTAssertEqual(profile.margin(forImageWidth: 1000), 0)
    }

    func testAddValidationDuplicateAndLimit() {
        let model = WatermarkProfileModel(store: makeStore(), maxProfileCount: 1)
        XCTAssertFalse(model.add(name: " ", text: "@studio"))
        XCTAssertFalse(model.add(name: "브랜드", text: " "))
        XCTAssertTrue(model.add(name: "브랜드", text: "@studio"))
        XCTAssertEqual(model.defaultProfile?.name, "브랜드")
        XCTAssertFalse(model.add(name: "다른", text: "@other"))

        let roomy = WatermarkProfileModel(store: makeStore())
        XCTAssertTrue(roomy.add(name: "브랜드", text: "@studio"))
        XCTAssertFalse(roomy.add(name: "브랜드", text: "@other"))
        XCTAssertEqual(roomy.profiles.count, 1)
    }

    func testDefaultToggleUpdateDeleteAndPersistence() throws {
        let store = makeStore()
        let model = WatermarkProfileModel(store: store)
        XCTAssertTrue(model.add(name: "기본", text: "@studio"))
        XCTAssertTrue(model.add(name: "고객용", text: "© client", position: .center, opacity: 0.5, scale: 0.1))
        let client = try XCTUnwrap(model.profiles.first(where: { $0.name == "고객용" }))
        XCTAssertTrue(model.setDefault(client.id))
        XCTAssertEqual(model.defaultProfile?.id, client.id)
        XCTAssertEqual(model.sortedProfiles.first?.id, client.id)
        XCTAssertTrue(model.toggleEnabled(client.id))
        XCTAssertEqual(model.profiles.first(where: { $0.id == client.id })?.previewText, "워터마크 꺼짐")
        XCTAssertTrue(model.update(client.id, name: "납품용", text: "© delivery", position: .topLeading, opacity: 0.7, scale: 0.08, marginFraction: 0.03))
        XCTAssertEqual(model.profiles.first(where: { $0.id == client.id })?.position, .topLeading)

        let reloaded = WatermarkProfileModel(store: store)
        XCTAssertEqual(reloaded.profiles.count, 2)
        XCTAssertEqual(reloaded.defaultProfile?.name, "납품용")
        XCTAssertTrue(reloaded.delete(client.id))
        XCTAssertEqual(reloaded.defaultProfile?.name, "기본")
        XCTAssertFalse(reloaded.delete(client.id))
    }

    func testCorruptStoreAndLegacyDecoding() throws {
        let store = makeStore()
        try FileManager.default.createDirectory(at: store.fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.fileURL)
        let model = WatermarkProfileModel(store: store)
        XCTAssertTrue(model.profiles.isEmpty)
        XCTAssertNotNil(model.errorMessage)

        let json = ##"[{"name":"옛 프로필","text":"@old"}]"##
        let profiles = try JSONDecoder().decode([WatermarkProfile].self, from: Data(json.utf8))
        XCTAssertEqual(profiles.first?.position, .bottomTrailing)
        XCTAssertEqual(profiles.first?.isEnabled, true)
        XCTAssertEqual(profiles.first?.opacityPercent, 85)
    }
}
