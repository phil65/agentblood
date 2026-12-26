# agentblood

A small desktop window and a terminal program for coding agents that speak the
[Agent Client Protocol](https://agentclientprotocol.com) (v1 and v2), written in
[Blood](https://github.com/anomalyco/blood). An experiment: it ports the groundwork of
[agentpool-rs](https://github.com/phil65/agentpool-rs) to see how far Blood and its UI carry.

It starts agents as programs or reaches them over HTTP and WebSocket, shows several sessions at
once, folds tool calls, shows diffs, asks for permission, and lets prompts wait while a turn runs.

![A session with a folded tool call, a diff and an answer](docs/chat.png)

The same in a terminal, as `agentblood-tui`:

![A plan, a diff and a question of the agent in a terminal](docs/tui.png)

## Build

Needs Blood 0.0.23, and on Linux what [its `ui` package lists](https://github.com/anomalyco/blood/tree/v0.0.23/pkg/ui#install):
Clang 19 or newer, the development packages of Wayland, XCB, xkbcommon, FreeType, HarfBuzz and Fontconfig, and
wgpu-native v29. Headers outside `/usr/include` and `/usr/local/include` are only found when
`BLOOD_CC` names a Clang (or a wrapper of it) in the `bin/` next to their `include/`.

```sh
tools/vendor-ui.sh   # fetches Blood's ui package, see the script for why
blood build agentblood.main -o build/agentblood
blood build agentblood.cli.main -o build/agentblood-cli
blood build agentblood.tui.main -o build/agentblood-tui
```

The last two need none of the libraries for the window.

## Use

```sh
build/agentblood --agent codex --cwd ~/project
build/agentblood-cli --cwd ~/project codex "What is this project about?"
build/agentblood-tui --cwd ~/project codex        # in the terminal; also a URL, or "my-agent --acp"
build/agentblood --demo chat                      # a made-up session
build/agentblood --demo chat --shot chat.png      # the same as a picture, without a window
```

Agents are read from `~/.config/agentblood/agents.json`; without it there are Claude Code, Codex
and opencode.

```json
{"agents": [
  {"id": "codex", "name": "Codex", "command": "codex-acp"},
  {"id": "far", "name": "Far away", "url": "wss://example.com/acp", "headers": {"Authorization": "Bearer …"}}
]}
```

An agent inherits all environment variables. With `"inherit_env": false` in its entry (or `--clean-env`
for the command-line client) it gets only the basic ones, such as `HOME`, `PATH`, `LANG` and `XDG_*_HOME`,
and what its `"env": {"KEY": "value"}` sets. So API keys in your shell stay there. It is no sandbox: the
agent can still read your files.

| Key | |
|---|---|
| Enter, Shift+Enter | send, new line |
| Escape | stop the turn |
| Page Up, Page Down | scroll |
| Ctrl+A, C, X, V, Z | as usual, in the composer |
| Ctrl+Q | quit |

### In the terminal

It is modelled on [acptui](https://github.com/phil65/acptui), and so are its keys.

| Key | |
|---|---|
| Enter; Shift+Enter, Alt+Enter, Ctrl+J | send, or queue while the agent works; new line |
| Escape | stop the turn, refuse a question, leave a menu |
| Ctrl+P or F1 | everything that can be done, with its key |
| Ctrl+T, Ctrl+N, Ctrl+R | start an agent, a session, open an earlier session |
| Ctrl+O, Shift+Tab | options of the session, next mode |
| Alt+Left, Alt+Right, Alt+W | the other sessions, close this one |
| `/` | commands of the agent; Tab takes one |
| Y, N, 1–9, Enter | answer a question; Alt+Y and Alt+N also while something is written |
| Alt+S, Alt+Z | send what waits now, take it back |
| Alt+Up, Alt+Down, then Enter | go through what is folded, fold it out |
| Page Up, Page Down, Ctrl+Home, Ctrl+End, mouse wheel | scroll |
| Up, Down at the edge of the composer | earlier prompts |
| Ctrl+B | plan and sessions at the side |
| Ctrl+C | clear the composer; twice when it is empty: quit |
| Ctrl+Q | quit |

What it does not have of acptui yet: forms the agent asks to fill in, files attached with `@`, images,
Mermaid, subagents, fork and rewind, a shell, notifications, MCP servers and system prompts for sessions, and
settings.

What is inside: [docs/architecture.md](docs/architecture.md).

## License

MIT
