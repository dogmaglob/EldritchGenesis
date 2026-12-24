import SwiftUI

// swiftlint:disable one_declaration_per_file

enum AppFont {
    static let ancientOneDetail = Font.system(.body, design: .serif)
    static let ancientOneName = Font.system(.largeTitle, design: .serif)
    static let button = Font.custom("HoeflerText-Regular", size: 20, relativeTo: .body)
    static let investigatorName = Font.custom("American Typewriter", size: 20, relativeTo: .title3)
    static let investigatorDetail = Font.custom("American Typewriter", size: 17, relativeTo: .body)
    static let listRow = Font.custom("HoeflerText-Regular", size: 20, relativeTo: .body)
    static let listHeader = Font.custom("HoeflerText-Regular", size: 22, relativeTo: .headline)
    static let replacedDetail = Font.custom("American Typewriter", size: 12, relativeTo: .caption)
}

enum AppMotion {
    private static let stepSeconds = 0.4
    static let reveal = Animation.spring(duration: stepSeconds, bounce: 0.15)
    static let revealStep = Duration.seconds(stepSeconds)
    static let revealOffset: CGFloat = 12

    static func ancientOneFade(steps: Int) -> Animation {
        .easeInOut(duration: stepSeconds * Double(steps))
    }
}

enum AppRadius {
    static let card: CGFloat = 16
}

// swiftlint:enable one_declaration_per_file
