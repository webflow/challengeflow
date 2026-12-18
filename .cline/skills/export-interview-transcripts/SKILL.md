---
name: export-interview-transcripts
description: Export the coding-agent conversations used for this interview into the repository's transcripts folder. Use when the candidate asks to save, export, or prepare their interview chats for submission.
---

# Export interview transcripts

1. Identify the agent, interface, and interview sessions from context. Use the interface that owns each conversation. Codex running in the WebStorm terminal uses the Codex CLI. Codex running in JetBrains Air uses Air. If the agent or interface is unclear, ask which agent and interface the candidate used before choosing an export route. Ask for the version when it affects the instructions.
2. Choose the lookup path for each session.
   - For a known tool, read only its section in the [export atlas](references/export-atlas.md) first. Known tools are Claude Code, Codex, GitHub Copilot, JetBrains Air or Junie, Cursor or Grok Build, OpenCode, Google Antigravity or Gemini, Windsurf or Devin, Warp, Cline, Pi, Zed, Amp, and Kiro. Then quickly check current official docs or release notes and consult installed help when available for the exact interface and version. If the atlas has no route for that interface, look it up directly.
   - For a tool outside that list, skip the atlas and search the web for the exact agent and interface. Prefer official documentation and release notes. Use only product, interface, and version terms in searches. Keep interview content and credentials local.
   - If web access is unavailable, use the client’s help or an applicable atlas entry and say what you could verify. If a native export cannot be confirmed or used, help the candidate copy the visible prompts and replies into Markdown and label any gaps.
3. Save one file per selected interview conversation under `transcripts/` at the Git repository root. Prefer Markdown or plain text and keep native JSON or JSONL when that is the available export. Use distinct filenames and keep existing files intact. Run a documented local shell export when it can access the selected session. For an interactive slash command or IDE action you cannot invoke, tell the candidate exactly where to run or click it and where to save the file. If the export lands elsewhere, ask for its path if needed and copy only that file. If the candidate used no agent, tell them there is nothing to export.
4. Verify each saved file is readable and contains the intended conversation, including its first and last prompts where available. Report any gaps. Use local files and keep unrelated sessions out of scope.
5. List saved paths and any remaining manual steps. A request to export authorizes local preparation. A Git push requires an explicit request for that push.
