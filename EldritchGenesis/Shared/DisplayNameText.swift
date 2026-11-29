import EldritchCore
import SwiftUI

struct DisplayNameText: View {
    let displayName: DisplayName

    var body: some View {
        switch displayName {
        case .name(let name):
            Text(verbatim: name)
        case .unknown(let id):
            Text(.unknownName(id))
        }
    }
}

