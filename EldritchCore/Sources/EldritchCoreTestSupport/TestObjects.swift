@testable import EldritchCore

extension Expansion {
    public static func core() -> Expansion {
        Expansion(name: "core", id: "core")
    }

    public static func first() -> Expansion {
        Expansion(name: "first", id: "first")
    }
}

extension AncientOne {
    public static func cthulhu() -> AncientOne {
        AncientOne(name: "Cthulhu", expansion: "core", id: "cthulhu")
    }

    public static func yig() -> AncientOne {
        AncientOne(name: "Yig", expansion: "core", id: "yig")
    }

    public static func barney() -> AncientOne {
        AncientOne(name: "Barney", expansion: "first", id: "barney")
    }
}

extension Investigator {
    public static func dickTracy() -> Investigator {
        Investigator(name: "Dick Tracy", expansion: "core", id: "dick-tracy")
    }

    public static func greenHornet() -> Investigator {
        Investigator(name: "Green Hornet", expansion: "core", id: "green-hornet")
    }

    public static func sherlock() -> Investigator {
        Investigator(name: "Sherlock", expansion: "first", id: "sherlock")
    }
}

extension Catalog {
    public static func test() -> Catalog {
        Catalog(expansions: [.core(), .first()],
                ancientOnes: [.cthulhu(), .yig(), .barney()],
                investigators: [.dickTracy(), .greenHornet(), .sherlock()])
    }

    public static func testWithNoAncientOnes() -> Catalog {
        Catalog(expansions: [.core(), .first()],
                ancientOnes: [],
                investigators: [.dickTracy(), .greenHornet(), .sherlock()])
    }

    public static func testWithOneAncientOne() -> Catalog {
        Catalog(expansions: [.core(), .first()],
                ancientOnes: [.cthulhu()],
                investigators: [.dickTracy(), .greenHornet(), .sherlock()])
    }

    public func owned() -> Set<Expansion.ID> {
        ["core"]
    }
}

extension Setup {
    public static func test(investigators: [Investigator] = [.dickTracy(), .greenHornet(), .sherlock()]) -> Setup {
        Setup(ancientOneID: AncientOne.cthulhu().id,
              investigatorIDs: investigators.map(\.id))
    }
}
