import CubeKit

/// One annotated step of a CFOP solve. The `turns` are what the learner
/// executes; `explanation`/`caseId`/`caseName` are what the coach shows.
public struct SolveStage: Equatable, Sendable {
    public enum Kind: Equatable, Sendable {
        case cross
        case f2l(pair: Int)     // 0…3, in solve order
        case ollEdges           // orient last-layer edges (U cross)
        case ollCorners         // orient last-layer corners
        case permutation        // permute last layer (corners + edges)
    }

    public let kind: Kind
    public let turns: [Turn]
    public let explanation: String
    public let caseId: String?
    public let caseName: String?

    public init(kind: Kind, turns: [Turn], explanation: String,
                caseId: String? = nil, caseName: String? = nil) {
        self.kind = kind
        self.turns = turns
        self.explanation = explanation
        self.caseId = caseId
        self.caseName = caseName
    }
}

/// A full human-CFOP solution as an ordered list of annotated stages.
public struct Solution: Equatable, Sendable {
    public let stages: [SolveStage]

    public init(stages: [SolveStage]) {
        self.stages = stages
    }

    /// All turns flattened, in order — what actually solves the cube.
    public var turns: [Turn] { stages.flatMap(\.turns) }

    /// Total move count (turns; last-layer AUFs included).
    public var moveCount: Int { turns.count }
}
