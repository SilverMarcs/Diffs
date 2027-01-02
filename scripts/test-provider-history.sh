#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
scratch="$(mktemp -d "${DIFFS_TEST_SCRATCH:-${TMPDIR:-/tmp}}/diffs-history-tests.XXXXXXXX")"
trap 'rm -rf "$scratch"' EXIT
xcrun swiftc -swift-version 5 -enable-bare-slash-regex -default-isolation MainActor -parse-as-library -whole-module-optimization \
  App/Protocol/{Models,Protocol,Wire}/*.swift \
  App/Host/Integrations/Contracts/{AgentThread,AgentShellCommand,AgentContextUsage,AgentEdits,AgentReadState,AgentBackgroundSession,HistoryPage}.swift \
  App/Host/Process/IntegrationError.swift App/Host/Integrations/{AgentProviderDefinition,ToolActivity+Provider,ToolActivity+Shell,Digest+Hex,JSONLines}.swift \
  App/Host/Integrations/Media/{ChatPages,PageImageScope,PromptAttachments,TranscriptMedia,TranscriptImage}.swift App/Protocol/Media/AVURLAsset+PosterFrame.swift \
  App/Host/Integrations/Claude/Claude{SessionHistory,SessionMetadata,Transcript,LiveTranscript,Permissions}.swift \
  App/Host/Integrations/Codex/Codex{Transcript,LiveConversation,AsyncQuestion,QuestionReply,HistoryReader,SavedItems,Socket}.swift \
  App/Host/Integrations/ACP/ACPConversation.swift \
  App/Host/Tasks/{PromptQueue,TaskWorkspaces}.swift App/Host/Integrations/ThreadActivity.swift \
  App/Host/Git/GitCheckout.swift App/Host/Projects/*.swift App/Host/Commands/*.swift \
  App/Host/Server/Services/WorkspaceAccess.swift App/Host/Server/Notifications/{MacAlerts,NotificationPresence,NotificationRouting}.swift \
  App/Host/Server/Relay/PairedDevice.swift App/MacShared/HostLink/AgentAccess.swift \
  App/Host/Server/Feeds/{TopicFeed,TranscriptFeed}.swift \
  App/Host/Orchestration/RelayedMessage.swift \
  scripts/fixtures/provider-history.swift -o "$scratch/tests"
TMPDIR="$scratch" python3 scripts/fixtures/history-server.py "$scratch/tests"
