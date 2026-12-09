import XCTest
@testable import CCOverlay

final class AppLocalizationTests: XCTestCase {
    func testKoreanPreferencesLoadPackagedUsageLabels() throws {
        let bundle = try XCTUnwrap(AppLocalization.bundle(for: ["ko-KR", "en-KR"]))
        XCTAssertEqual(bundle.localizedString(forKey: "AI usage", value: nil, table: nil), "AI 사용량")
        XCTAssertEqual(bundle.localizedString(forKey: "Remaining credits", value: nil, table: nil), "남은 크레딧")
        XCTAssertEqual(bundle.localizedString(forKey: "%@ profiles", value: nil, table: nil), "프로필 %@개")
    }

    func testEnglishPreferencesUseEnglishSourceLabels() {
        XCTAssertNil(AppLocalization.bundle(for: ["en-US", "ko-KR"]))
    }

    func testPackagedAppResolvesKoreanResourcesFromItsOwnBundle() throws {
        let resources = try XCTUnwrap(AppResources.bundle)
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let app = root.appendingPathComponent("CC-Overlay.app", isDirectory: true)
        let destination = app.appendingPathComponent("Contents/Resources", isDirectory: true)
        try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
        let info = try PropertyListSerialization.data(
            fromPropertyList: ["CFBundleIdentifier": "local.cc-overlay.localization-fixture", "CFBundlePackageType": "APPL"],
            format: .xml,
            options: 0
        )
        try info.write(to: app.appendingPathComponent("Contents/Info.plist"))
        try FileManager.default.copyItem(
            at: resources.bundleURL,
            to: destination.appendingPathComponent(resources.bundleURL.lastPathComponent)
        )

        let host = try XCTUnwrap(Bundle(url: app))
        let packaged = try XCTUnwrap(AppResources.bundle(in: host))
        XCTAssertEqual(packaged.bundleURL.resolvingSymlinksInPath(), destination
            .appendingPathComponent(resources.bundleURL.lastPathComponent).resolvingSymlinksInPath())
        let korean = try XCTUnwrap(AppLocalization.bundle(for: ["ko-KR"], resources: packaged))
        XCTAssertEqual(korean.localizedString(forKey: "AI usage", value: nil, table: nil), "AI 사용량")
    }

    func testMissingResourcesLeaveKoreanLabelsOnTheSourceLanguageFallback() {
        XCTAssertNil(AppLocalization.bundle(for: ["ko-KR"], resources: nil))
    }
}
