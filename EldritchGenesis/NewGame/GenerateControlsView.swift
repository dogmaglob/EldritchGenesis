import SwiftUI

struct GenerateControlsView: View {
    @Binding var count: Int

    let range: ClosedRange<Int>

    let generate: () -> Void

    var body: some View {
        VStack {
            Stepper(.investigatorsCount(count), value: $count, in: range)
                .fixedSize()
                .padding()
                .font(AppFont.button)
            Button(.generate, action: generate)
                .buttonStyle(.borderedProminent)
                .font(AppFont.button)
                .controlSize(.large)
                .padding()
        }
    }
}

#Preview {
    @Previewable @State var count = 4
    let range = (1...8)
    let generate = { }
    GenerateControlsView(count: $count, range: range, generate: generate)
}
