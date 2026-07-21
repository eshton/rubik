public extension CubeState {
    /// Why a `CubeState` cannot correspond to a real, solvable cube.
    ///
    /// The first three are structural (malformed arrays). The last three are the
    /// three classic solvability laws — a scan that trips one of these means a
    /// sticker was misread, which is exactly what the scan-confirmation UI needs
    /// to surface before attempting a solve.
    enum ValidationError: Equatable, Sendable {
        case malformedCorners           // cp/co wrong length or co out of 0…2
        case malformedEdges             // ep/eo wrong length or eo out of 0…1
        case notAPermutation            // cp or ep is not a bijection
        case cornerTwist                // Σ co ≢ 0 (mod 3) — a single corner twisted
        case edgeFlip                   // Σ eo ≢ 0 (mod 2) — a single edge flipped
        case permutationParity          // corner and edge permutation parities differ
    }

    /// All ways this state is invalid; empty means it is a solvable cube.
    func validate() -> [ValidationError] {
        var errors: [ValidationError] = []

        let cornersWellFormed = cp.count == 8 && co.count == 8 && co.allSatisfy { (0...2).contains($0) }
        let edgesWellFormed = ep.count == 12 && eo.count == 12 && eo.allSatisfy { (0...1).contains($0) }
        if !cornersWellFormed { errors.append(.malformedCorners) }
        if !edgesWellFormed { errors.append(.malformedEdges) }
        // Remaining checks assume well-formed arrays.
        guard cornersWellFormed && edgesWellFormed else { return errors }

        let cornersArePermutation = Set(cp) == Set(0..<8)
        let edgesArePermutation = Set(ep) == Set(0..<12)
        if !cornersArePermutation || !edgesArePermutation {
            errors.append(.notAPermutation)
            return errors    // parity below is meaningless on a non-permutation
        }

        if co.reduce(0, +) % 3 != 0 { errors.append(.cornerTwist) }
        if eo.reduce(0, +) % 2 != 0 { errors.append(.edgeFlip) }
        if Self.parity(cp) != Self.parity(ep) { errors.append(.permutationParity) }

        return errors
    }

    /// Whether this is a physically solvable cube.
    var isValid: Bool { validate().isEmpty }

    /// Parity of a permutation: `false` = even, `true` = odd. Computed by
    /// counting transpositions via cycle decomposition.
    static func parity(_ perm: [Int]) -> Bool {
        var seen = [Bool](repeating: false, count: perm.count)
        var transpositions = 0
        for start in perm.indices where !seen[start] {
            var i = start
            var cycleLength = 0
            while !seen[i] {
                seen[i] = true
                i = perm[i]
                cycleLength += 1
            }
            transpositions += cycleLength - 1
        }
        return transpositions % 2 == 1
    }
}
