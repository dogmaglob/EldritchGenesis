import EldritchCore
import SwiftUI

struct DisplayNameText: View {
    let displayName: DisplayName

    var body: some View {
        Text(verbatim: displayName.text)
    }
}

