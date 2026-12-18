# Agent session export atlas

Reference checked December 17, 2026. Confirm the steps against current docs or client help before use. Paths shown in commands assume the session is running from the interview repository root. Use an absolute path to its `transcripts/` folder if needed.

## Claude Code

- CLI, including the official Claude Code terminal integration in an IDE. In the interview session, enter `/export transcripts/claude-code.txt`. [Claude Code commands](https://code.claude.com/docs/en/commands)
- Desktop and VS Code extension. Check the conversation’s export and copy actions for that client. Use the JetBrains Air route if the conversation is open in Air. [Claude Code desktop](https://code.claude.com/docs/en/desktop), [VS Code extension](https://code.claude.com/docs/en/vs-code)
- Web and cloud. Copy or export from the original conversation if possible. Claude Code can open cloud sessions in the local CLI with `claude --teleport`, but messages compacted in the cloud may be missing from the local copy. [Claude Code cloud handoff](https://code.claude.com/docs/en/claude-code-on-the-web#continue-a-cloud-session-in-the-terminal)

## Codex

- CLI. Enter `/export transcripts/codex.md` in the interactive interview session. The command can also open a save or copy dialog. Check the start of long conversations because a partial export has been reported for paginated threads. [Codex CLI commands](https://learn.chatgpt.com/docs/developer-commands#export-a-conversation-with-export), [pagination report](https://github.com/openai/codex/issues/67580)
- Desktop, OpenAI IDE extension, and Codex Cloud. Check the specific conversation menu for copy or export. The desktop app’s **Copy conversation path** gives a path for a local conversation. Use the JetBrains Air route when Air owns the conversation. [Codex desktop commands](https://learn.chatgpt.com/docs/app/commands), [IDE extension](https://learn.chatgpt.com/docs/ide), [Codex Cloud](https://learn.chatgpt.com/docs/cloud)

## GitHub Copilot

- CLI. Enter `/share file transcripts/copilot.md` in an interactive session. `--share=PATH` applies to programmatic sessions. [Interactive session export](https://docs.github.com/en/copilot/how-tos/copilot-cli/use-copilot-cli/chronicle), [CLI command reference](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference)
- VS Code Chat. Open the conversation and run **Chat: Export Chat…** in the Command Palette for JSON, or right-click and select **Copy All** for Markdown. [VS Code session history](https://code.visualstudio.com/docs/agents/run/sessions/session-history#export-or-copy-a-conversation)
- Visual Studio, standalone JetBrains plugin, Copilot app or web. Verify the export or copy controls for that client. [Visual Studio chat](https://learn.microsoft.com/en-us/visualstudio/ide/visual-studio-github-copilot-chat), [GitHub Copilot documentation](https://docs.github.com/en/copilot)

## JetBrains Air and Junie

- Air in WebStorm, IntelliJ IDEA, or another JetBrains IDE. Open **View → Tool Windows → Agent Sessions**, right-click the interview session, and choose **Export Chat as Markdown**. Older builds may expose **Copy Session Info → Session Log**, which provides an `.airsession` diagnostic archive. Prefer a readable transcript or copy the visible messages when Markdown export is unavailable. [Air session management](https://www.jetbrains.com/help/air/air-in-ides-manage-sessions.html#rename-archive-delete-and-pin-sessions), [JetBrains issue tracker](https://youtrack.jetbrains.com/issue/IJAI-7263)
- Standalone Junie or another JetBrains AI interface. Verify the exact client’s help or conversation menu. [Junie documentation](https://junie.jetbrains.com/docs/)

## Cursor and Grok Build

- Cursor editor. Open the relevant chat and use the chat view’s Markdown export. Verify the label in the installed build. [Cursor editor changelog](https://cursor.com/changelog/0-50)
- Grok Build terminal. Use `/export` in the interview session or `grok export <id> [file]` from a shell. Check the CLI identity and current help before applying this to a terminal installation. [Grok Build sessions](https://docs.grok.com/build/features/sessions)

## OpenCode

- CLI v2. Use `opencode session list` to confirm the selected session ID. Export with `opencode session export <session-id> --sanitize` and save its JSON output under `transcripts/`. [OpenCode CLI commands](https://opencode.ai/docs/cli/commands)
- CLI v1. Use `opencode export <session-id> --sanitize` and save its JSON output. Check `--version` to choose the syntax. [OpenCode v1 export](https://opencode.ai/v1/docs/cli/#export)
- Desktop. Verify whether the selected UI session is accessible to the installed CLI. Use the desktop client’s controls or copy visible messages if the CLI cannot see it. [OpenCode docs](https://opencode.ai/docs/)

## Google Antigravity and Gemini

- Gemini CLI. In the interview session, enter `/chat share transcripts/gemini.md` or use a `.json` path. [Gemini CLI commands](https://geminicli.com/docs/reference/commands/)
- Antigravity IDE or app. Check the conversation menu for export and confirm that it writes a file. Some IDE builds have reported a nonfunctional export action. [Antigravity IDE](https://antigravity.google/docs/ide-getting-started/), [Google developer forum report](https://discuss.ai.google.dev/t/bug-antigravity-export-chat-button-not-working-no-output-no-error/130314)
- Antigravity CLI and Gemini Code Assist IDE. Check the respective command reference or chat controls. The legacy Gemini CLI command applies to Gemini CLI. [Antigravity CLI reference](https://antigravity.google/docs/cli/reference/), [Gemini Code Assist chat](https://docs.cloud.google.com/gemini/docs/codeassist/chat-gemini)

## Windsurf and Devin

- Older Windsurf Cascade builds have reports of **Download Trajectory** in the conversation menu. Check whether the installed client offers it and confirm that the output has the selected prompts and replies. The current Cascade documentation leaves this action undocumented. Verify the current Devin Desktop or Devin client separately. [Cascade docs](https://docs.devin.ai/desktop/cascade), [legacy UI report](https://www.reddit.com/r/windsurf/comments/1njiykb/why_download_trajectory_how_about_just_download/)

## Warp

- Warp Agent. Enter `/export-to-file` for Markdown. An agent running in Warp’s terminal uses its own CLI export. [Warp slash commands](https://docs.warp.dev/agents/capabilities/slash-commands/)

## Cline

- In the editor extension, open the interview task from the sidebar’s **History** and check its export action. Some builds open the task directory with structured JSON files. Check CLI help separately for terminal sessions. [Cline task history](https://docs.cline.bot/core-workflows/task-management), [Cline export issue](https://github.com/cline/cline/issues/7731)

## Pi

- Enter `/export [file]` in the interview session. Prefer JSONL for builds that provide it. The shell form `pi --export <in> [out]` renders a saved session as HTML. [Pi command reference](https://github.com/earendil-works/pi/tree/main/packages/coding-agent#commands)

## Zed

- In the Agent Panel, right-click the conversation and select **Open Thread as Markdown**, then save the tab. For a terminal thread, use the underlying CLI’s export. [Zed Agent Panel](https://zed.dev/docs/ai/agent-panel)

## Amp

- Run `amp threads markdown <thread-id>` for Markdown or `amp threads export <thread-id>` for JSON and save the output locally. In the thread UI, use **More Actions → Export**. [Amp thread export](https://ampcode.com/docs/threads#export-a-thread)

## Kiro

- IDE. Right-click the chat tab and choose **Export Conversation**. For the CLI, check the current session management and slash commands for that build. [Kiro IDE export](https://kiro.dev/docs/ide/chat/chat-export/), [Kiro CLI session management](https://kiro.dev/docs/cli/chat/session-management/)
