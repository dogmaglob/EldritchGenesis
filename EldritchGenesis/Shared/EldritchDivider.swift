import SwiftUI

nonisolated struct EldritchDivider: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let midX = rect.midX
        let midY = rect.midY
        let height = rect.height / 2
        let half = rect.width / 2
        let spear = height * 1.8                     // spear tip length
        let reach = half - spear                // center to base of tip

        // Shaft
        path.move(to: CGPoint(x: midX - reach, y: midY))
        path.addLine(to: CGPoint(x: midX + reach, y: midY))

        for side in [-1.0, 1.0] {               // left, right
            let base = midX + side * reach
            let tip = midX + side * half

            for vertical in [-1.0, 1.0] {              // above, below
                // Half of the spear tip
                path.move(to: CGPoint(x: base, y: midY))
                path.addQuadCurve(to: CGPoint(x: tip, y: midY),
                                  control: CGPoint(x: base + side * spear * 0.25,
                                                   y: midY + vertical * height * 0.9))
            }
        }
        return path
    }
}

#Preview {
    EldritchDivider()
        .stroke(.primary, style: StrokeStyle(lineWidth: 2, lineCap: .round))
        .frame(height: 24)
        .padding()
}
