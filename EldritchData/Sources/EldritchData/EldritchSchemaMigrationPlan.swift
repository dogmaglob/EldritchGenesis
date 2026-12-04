import SwiftData

enum EldritchSchemaMigrationPlan: SchemaMigrationPlan {
    static let schemas: [any VersionedSchema.Type] = [
        EldritchSchemaV1.self
    ]

    static let stages: [MigrationStage] = []
}
