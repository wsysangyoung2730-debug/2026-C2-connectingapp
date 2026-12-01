import SwiftUI

/// Decide from the available scene, never from the device model or screen bounds.
enum NaldamAdaptiveLayout {
    static func usesColumns(
        width: CGFloat, sizeClass: UserInterfaceSizeClass?,
        dynamicType: DynamicTypeSize
    ) -> Bool {
        sizeClass == .regular && width >= 600 && !dynamicType.isAccessibilitySize
    }
}

/// AnyLayout preserves child identity (and text focus/drafts) during resizing.
struct NaldamAdaptiveColumns<Content: View>: View {
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.dynamicTypeSize) private var dynamicType
    let width: CGFloat
    var spacing: CGFloat = 24
    @ViewBuilder var content: () -> Content

    var body: some View {
        let columns = NaldamAdaptiveLayout.usesColumns(
            width: width, sizeClass: sizeClass,
            dynamicType: dynamicType)
        let layout =
            columns
            ? AnyLayout(HStackLayout(alignment: .top, spacing: spacing))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: spacing))
        layout { content() }
    }
}
