# In the terminal

`agentblood-tui` is modelled on [acptui](https://github.com/phil65/acptui): most keys, settings and commands are the
same. Nothing of its code is in here.

```sh
agentblood-tui                              # the list of agents, or `default_agent`
agentblood-tui codex                        # an agent of the list; `run codex` is the same
agentblood-tui run -- my-agent --acp        # any program that speaks ACP v1 or v2
agentblood-tui connect wss://host/acp -H 'Authorization: Bearer ${TOKEN}'
agentblood-tui -o model=opus --resume ID run claude
agentblood-tui agents                       # the agents it knows, and which of them are here
agentblood-tui options codex                # the options and commands an agent offers
agentblood-tui config                       # where the settings are
```

`--help` lists the options. `${NAME}` in a header is filled in from the environment.

## Agents

Ctrl+T lists them. Letters search the list, so what can be done with an agent is on Alt:

| Key | |
|---|---|
| Alt+I | about it: its command, how to install it, how to sign in |
| Alt+T | start it once and ask for its version, without a session |
| Alt+P | pin it: pinned agents come first, and 1 to 9 start them |
| Alt+D, Alt+C | another folder; another command or URL |
| Alt+R | earlier sessions of all agents |

An agent that wants someone to sign in says so, and Enter shows how. Ways that need a terminal get this one meanwhile.

## Sessions

| Key | |
|---|---|
| Enter | send. While the agent works, steer it, if it can take that; else the prompt waits |
| Tab | while the agent works: wait for the next turn. When the composer is empty: take the prompt the agent proposes |
| Shift+Enter, Alt+Enter, Ctrl+J | new line |
| Alt+Z, Alt+S | take back what waits; send it now |
| Escape | stop the turn, refuse a question, leave whatever is open |
| Up, Down at the edge of the composer | earlier prompts |
| Ctrl+P, F1 | everything that can be done; all keys |
| Ctrl+N, Ctrl+R, F2 | a new session, an earlier one, rename this one |
| Alt+Left, Alt+Right, Ctrl+S, Alt+W | the other sessions, all of them, close this one |
| Ctrl+O, Shift+Tab, Alt+F | options, next mode, next speed |
| Ctrl+F, F8 | fork; rewind to a point the agent offers, with the prompt back in the composer |
| Y, N, 1 to 9, Enter | answer a question; Alt+Y and Alt+N also while something is written |
| Ctrl+D | changes unified, side by side, or by the width |
| Ctrl+L, F4, F5 | log of the agent, its limits, restart it |
| F3, F12 | settings; a picture of the screen as SVG |
| Shift with arrows, the mouse | select in the composer; a double click takes the word. Ctrl+X cuts, Ctrl+Z and Ctrl+Y undo and redo |
| Ctrl+C | copy what is selected, clear the composer; twice when it is empty: quit |

A question that comes up while someone types takes no key until there has been a short rest.

**Blocks.** Alt+Up and Alt+Down go through what was said and done. Then Enter folds, C copies, P quotes it in the
composer, M shows it on the whole screen, V saves it as SVG, R shows what a tool was given and gave, X stops it, and D
turns a diagram into its source. Enter on a subagent opens its conversation. The mouse picks text; Ctrl+C copies it.

**Shell.** `!` or `$` in an empty composer. One bash or zsh runs for the session, so `cd` and variables stay. While a
command runs, Enter writes to it and Ctrl+C stops it. What the commands gave goes with the next prompt; Ctrl+G drops it.

**Pictures** are drawn with kitty's graphics, or with half blocks where that is missing. **Mermaid** is drawn with
characters.

## Files

`@` completes a path. Small text files, pictures and sound go along if the agent takes them; of anything else only the
link. A wrong letter does no harm, and as in fzf there are `@^start`, `@end$`, `@'exact` and `@!not`. `.gitignore` applies.

Ctrl+B shows the plan, the sessions and the files at the side, and Alt+E gives the files the keyboard. Folders, zip and
tar archives, Markdown (by its headings) and code (by its functions and types) fold open; A names what is marked in the
prompt, so that the agent gets just that function or section: `@src/main.rs:10-42`, `@docs.zip!/guide.md`. A `●` marks
what the agent has read or changed.

## In a browser

```sh
agentblood-tui serve codex                                  # http://localhost:8000/?token=…
agentblood-tui --cwd ~/project serve --port 9000 run codex
agentblood-tui serve --host 0.0.0.0 --public-url https://box.example.com
```

Each tab of a browser gets a program of its own on the server, which ends when the tab is closed. **Whoever gets in can
run commands on the server**, so:

- A random token is made at every start and stands in the address. The first visit turns it into a cookie for this site
  alone; without either there is only `401`. `--token` or `AGENTBLOOD_SERVE_TOKEN` sets one.
- `--no-token` is refused unless the address is this computer's own, and then only its own names are answered.
- The WebSocket is opened only to pages from the server's own address or that of `--public-url`; others get `403`.
- There is no encryption. Beyond this computer, put something with HTTPS in front and name it with `--public-url`.

Links open in the browser and text is copied to its clipboard. A browser keeps some keys, such as Ctrl+T and Ctrl+N, for
itself: Ctrl+P has all of it.

## Settings

F3 changes most of them. They are in `~/.config/agentblood/config.toml`, or where `AGENTBLOOD_CONFIG` or `--config` says;
what is changed in the program is written there, and comments stay.

```toml
default_agent = "codex"
pinned_agents = ["claude", "codex"]
theme = "auto"                 # auto (as the terminal), dark, light, or one of those F3 lists
diff_view = "auto"             # auto (side by side from 120 columns), unified, split
diff_wrap = false
tool_expand = "auto"           # auto (by its kind), always, never, failed
expand_thoughts = false
images = "auto"                # auto, kitty, blocks, off
diagrams = "auto"              # auto, text, source
sidebar = "auto"               # auto (opens for a plan from 120 columns), open, closed
tabs = "multiple"              # multiple, always, never
column_width = 0               # the most columns for the conversation; 0 for all
footer = true
status_line = true
compact_input = false
auto_copy = false              # copy text as soon as it is picked
history = true                 # keep prompts and sessions between starts
system_prompt = "Prefer small commits."
system_prompt_mode = "append"  # or override
additional_directories = ["~/shared"]

[notifications]
when = "unfocused"             # never, unfocused, always
method = "auto"                # auto, terminal, desktop
sounds = true
turn_end = true
title = true

[mounts]                       # more folders for the files at the side
notes = "~/notes"

[agents.mine]
name = "My agent"
command = "my-agent --acp"     # or a list of words
env = { MY_FLAG = "1" }        # ${NAME} is filled in
drop_env = ["HTTP_PROXY"]
options = { model = "fast" }

[agents.claude]                # one it knows: only what stands here is changed
use_login = true               # its own login: no API keys or other endpoints from the environment

[agents.far]
url = "wss://example.com/acp"
headers = { Authorization = "Bearer ${MY_TOKEN}" }

[agent_options.claude]
model = "opus"

[[mcp_servers]]                # for agents that take servers of this kind
name = "docs"
command = "docs-mcp"
args = ["--stdio"]

[[mcp_servers]]
name = "search"
url = "https://example.com/mcp"
headers = { "X-API-Key" = "${SEARCH_KEY}" }
```

## What acptui has and this does not

- Mounts of remote places: only folders of this computer.
- Sixel, and Mermaid as a picture.
- Connecting to T3 Code (`t3tui`).
