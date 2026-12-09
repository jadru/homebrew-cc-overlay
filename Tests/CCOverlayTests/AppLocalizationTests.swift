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
}
