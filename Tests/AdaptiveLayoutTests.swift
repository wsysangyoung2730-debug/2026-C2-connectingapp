import SwiftUI
import Testing
@testable import C2_connecting_app

@Suite("접힘 화면과 가변 창 레이아웃")
struct AdaptiveLayoutTests {
    @Test("같은 가로 폭이어도 compact 창은 한 열을 유지한다")
    func sceneTraits() {
        #expect(!NaldamAdaptiveLayout.usesColumns(width: 800, sizeClass: .compact, dynamicType: .large))
        #expect(NaldamAdaptiveLayout.usesColumns(width: 620, sizeClass: .regular, dynamicType: .large))
        #expect(!NaldamAdaptiveLayout.usesColumns(width: 450, sizeClass: .regular, dynamicType: .large))
        #expect(!NaldamAdaptiveLayout.usesColumns(width: 900, sizeClass: .regular, dynamicType: .accessibility3))
    }

    @Test("짧은 창에서도 봉투가 전체 화면을 덮지 않고 단계가 순서대로 유지된다",
          arguments: [240.0, 350.0, 540.0, 860.0])
    func envelopeFits(height: CGFloat) {
        let collapsed = InterestLayoutHelper.height(for: .collapsed, screenHeight: height)
        let middle = InterestLayoutHelper.height(for: .mid, screenHeight: height)
        let expanded = InterestLayoutHelper.height(for: .expanded, screenHeight: height)
        #expect(collapsed < height * 0.7)
        #expect(collapsed <= middle && middle <= expanded && expanded <= height)
        #expect(InterestLayoutHelper.nearestState(for: collapsed, screenHeight: height) == .collapsed)
    }
}
