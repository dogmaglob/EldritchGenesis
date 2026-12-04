import Foundation
import SwiftData

public enum EldritchDataStore {
    public static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: EldritchSchemaV1.self)
        let config = ModelConfiguration(schema: schema,
                                        isStoredInMemoryOnly: inMemory,
                                        cloudKitDatabase: .none)
        return try ModelContainer(for: schema,
                                  migrationPlan: EldritchSchemaMigrationPlan.self,
                                  configurations: config)
    }

    public static func makeContainer(url: URL) throws -> ModelContainer {
        let schema = Schema(versionedSchema: EldritchSchemaV1.self)
        let config = ModelConfiguration(schema: schema,
                                        url: url,
                                        cloudKitDatabase: .none)
        return try ModelContainer(for: schema,
                                  migrationPlan: EldritchSchemaMigrationPlan.self,
                                  configurations: config)
    }
}
