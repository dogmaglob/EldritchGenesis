import SwiftUI

struct ExpansionRowView: View {
    let row: ExpansionRow
    let onChange: (Bool) -> Void

    var body: some View {
        Toggle(row.name,
               isOn: Binding(get: { row.isOwned },
                             set: { onChange($0) }))
        .disabled(row.isLocked)
    }
}
