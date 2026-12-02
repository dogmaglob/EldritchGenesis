import Foundation

struct AppVersion {
    init(bundle: Bundle = Bundle.main) {
        version = bundle.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
        build = bundle.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?"
    }

    let version: String
    let build: String
}
