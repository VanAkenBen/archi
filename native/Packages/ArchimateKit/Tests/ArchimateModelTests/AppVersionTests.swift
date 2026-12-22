import ArchimateModel
import Testing

struct AppVersionTests {
    @Test func currentHasThreeNumericParts() {
        #expect(
            AppVersion.current.wholeMatch(of: /\d+\.\d+\.\d+/) != nil,
            "\(AppVersion.current) is not three numbers separated by dots"
        )
    }
}
