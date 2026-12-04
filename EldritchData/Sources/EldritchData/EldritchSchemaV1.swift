import SwiftData

public enum EldritchSchemaV1: VersionedSchema {
    public static let models: [any PersistentModel.Type] = [
        Game.self,
        Appearance.self
    ]

    public static let versionIdentifier = Schema.Version(1, 0, 0)
}
