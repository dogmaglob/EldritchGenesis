import EldritchCore
import SwiftUI

struct SetupRevealView: View {
    let model: NewGameModel

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled

    @State private var buttonWidth: CGFloat = 0

    var body: some View {
        VStack {
            if let ancientOneName = model.ancientOneName {
                RevealCardView(isRevealed: model.isAncientOneRevealed) {
                    HStack {
                        DisplayNameText(displayName: ancientOneName)
                            .font(AppFont.ancientOneName)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical)
                            .padding(.horizontal, buttonWidth)
                            .overlay(alignment: .trailing) {
                                Button(.reroll, systemImage: "arrow.trianglehead.2.clockwise") {
                                    model.rerollAncientOne()
                                }
                                .labelStyle(.iconOnly)
                                .accessibilityLabel(.rerollWithName(ancientOneName.text))
                                .disabled(!model.canRerollAncientOne)
                                .padding(.trailing)
                                .onGeometryChange(for: CGFloat.self) { proxy in
                                    proxy.size.width
                                } action: { width in
                                    buttonWidth = width
                                }
                            }
                    }
                }
                .animation(reduceMotion ? nil : AppMotion.ancientOneFade(steps: model.revealTotal),
                           value: model.isAncientOneRevealed)
            }
            ForEach(model.investigatorNames.enumerated(), id: \.offset) { index, name in
                RevealCardView(isRevealed: model.isInvestigatorRevealed(at: index)) {
                    HStack {
                        DisplayNameText(displayName: name)
                            .font(AppFont.investigatorName)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding()
                            .overlay(alignment: .trailing) {
                                Button(.reroll, systemImage: "arrow.trianglehead.2.clockwise") {
                                    model.rerollInvestigator(at: index)
                                }
                                .labelStyle(.iconOnly)
                                .accessibilityLabel(.rerollWithName(name.text))
                                .disabled(!model.canRerollInvestigators)
                                .padding(.trailing)
                            }
                    }
                }
            }
        }
        .task(id: model.revealID) {
            guard !model.isRevealComplete else { return }

            if reduceMotion || voiceOverEnabled {
                model.revealAll()
                if voiceOverEnabled {
                    if let resource = model.revealAnnouncement {
                        AccessibilityNotification.Announcement(AttributedString(localized: resource)).post()
                    }
                }
                return
            }

            while !model.isRevealComplete {
                withAnimation(AppMotion.reveal) {
                    model.revealNext()
                }

                do {
                    try await Task.sleep(for: AppMotion.revealStep)
                } catch {
                    return
                }
            }
        }
        .sensoryFeedback(.impact, trigger: model.isRevealComplete)
    }
}

#Preview {
    let model: NewGameModel = {
        let model = NewGameModel(catalog: try! Catalog.bundled(),
                                 ownedStore: OwnedExpansionsStore(expansionIDs: ["core"],
                                                                  store: UserDefaults.standard),
                                 rng: SystemRandomNumberGenerator())
        model.setup = Setup(ancientOneID: "cthulhu",
                            investigatorIDs: ["shaman", "athlete", "politician", "redeemed-cultist"])
        return model
    }()
    SetupRevealView(model: model)
}
