import EldritchCoreTestSupport
import Testing
@testable import EldritchCore

@Suite("Pools")
struct PoolsTests {

    let catalog = Catalog.test()

    @Test func ancientOnes() {
        let pool = Pools.ancientOnes(excluding: "cthulhu", catalog: catalog, owned: catalog.owned())
        #expect(pool.count == 1)
        #expect(pool.contains(.yig()))
    }

    @Test func investigators() {
        let pool = Pools.investigators(excluding: ["dick-tracy"], catalog: catalog, owned: catalog.owned())
        #expect(pool.count == 1)
        #expect(pool.contains(.greenHornet()))
    }

    @Test func noMoreInvestigators() {
        let pool = Pools.investigators(excluding: ["dick-tracy", "green-hornet"], catalog: catalog, owned: catalog.owned())
        #expect(pool.isEmpty)
    }
}
