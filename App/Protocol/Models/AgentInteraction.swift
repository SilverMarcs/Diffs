import Foundation

/// A pending agent decision. The provider retains the context needed to send its answer.
nonisolated struct AgentInteraction: Codable, Sendable, Hashable, Identifiable {
    static let secretIDPrefix = "secret:"
    var isSecretRequest: Bool { id.hasPrefix(Self.secretIDPrefix) }

    var id: String
    var taskID: String
    var title: String
    var detail: String
    var questions: [AgentQuestion] = []
    /// Kept separate so older clients can submit without answering it.
    var optionalQuestion: AgentQuestion?
    var supportsResponse: Bool = true
}
