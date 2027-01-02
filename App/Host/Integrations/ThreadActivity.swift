import Foundation

struct ThreadActivity: Codable, Equatable {
    var date: Date
    private var status: AgentThreadStatus
    private var unread = false
    private var readRevision: String?
    /// The original project of a worktree chat, even after checkout history expires.
    var worktreeProjectDirectory: String?

    init(thread: AgentThread) {
        date = thread.updatedAt
        status = thread.status
    }

    /// Older chats may only have the provider's worktree path. Recover the
    /// project before Git mistakes the surviving parent for its repository.
    @MainActor
    mutating func restoreProject(of thread: inout AgentThread, from history: TaskWorkspaces) {
        if worktreeProjectDirectory == nil, thread.projectDirectory == nil || thread.projectDirectory == thread.directory {
            worktreeProjectDirectory = history.repositoryOfRemovedWorktree(for: thread)?.filePath
        }
        if let worktreeProjectDirectory { thread.projectDirectory = worktreeProjectDirectory }
    }

    @MainActor
    mutating func update(_ source: AgentThread, isViewed: Bool, history: TaskWorkspaces) -> AgentThread {
        var thread = source
        restoreProject(of: &thread, from: history)
        if thread.status == .idle, [.processing, .done].contains(status) {
            thread.status = .done
        }
        let completed = thread.status == .done && status != .done
        let beganWorking = thread.status == .processing && status != .processing
        if completed { unread = true }
        if beganWorking { unread = false }
        if thread.status != .unknown { status = thread.status }
        thread.updatedAt = date
        if isViewed { markRead(thread) }
        thread.hasUnreadResult = thread.readState.map { $0.isUnread && $0.revision != readRevision } ?? unread
        return thread
    }

    mutating func markRead(_ thread: AgentThread) {
        unread = false
        readRevision = thread.readState?.revision
    }

    mutating func markUnread() {
        unread = true
    }

    mutating func resurface(now: Date = .now, markUnread: Bool) {
        date = max(date, now)
        if markUnread { unread = true }
    }

    mutating func clearReadRevision() {
        readRevision = nil
    }
}
