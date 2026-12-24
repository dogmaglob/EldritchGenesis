import SwiftUI

struct RevealCardView<Content: View>: View {
    let isRevealed: Bool
    @ViewBuilder let content: Content

    var body: some View {
        content
            .opacity(isRevealed ? 1 : 0)
            .offset(y: isRevealed ? 0 : AppMotion.revealOffset)
    }
}
