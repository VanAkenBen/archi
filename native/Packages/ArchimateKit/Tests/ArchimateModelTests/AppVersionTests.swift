import ArchimateModel
import Testing

@Test func appVersionHasThreeNumericParts() {
    #expect(AppVersion.current.wholeMatch(of: /\d+\.\d+\.\d+/) != nil)
}
