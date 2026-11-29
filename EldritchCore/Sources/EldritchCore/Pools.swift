public enum Pools {
    public static func ancientOnes(excluding currentID: AncientOne.ID,
                                   catalog: Catalog,
                                   owned: Set<Expansion.ID>) -> [AncientOne] {
        catalog.ancientOnes.filter { owned.contains($0.expansion) && $0.id != currentID }
    }

    public static func investigators(excluding used: Set<Investigator.ID>,
                                     catalog: Catalog,
                                     owned: Set<Expansion.ID>) -> [Investigator] {
        catalog.investigators.filter { owned.contains($0.expansion) && !used.contains($0.id) }
    }
}
