# Architecture

```
agents (tasks) ──Heard──▶ Pool ──draw──▶ window
      ▲                    │  ▲             │
      └──────Order─────────┘  └────Msg──────┘
```

| Package | |
|---|---|
| `core/` (`agents`) | Everything that needs no window. Pure but for `hub.blood`, `link.blood`, `profile.blood` and `settings.blood`. |
| `cli/` (`agentblood.cli`) | One prompt from the command line, on the same core. Keeps the core honest. |
| `app/` (`agentblood`) | The window: draws the state, turns input into messages. |
| `tui/` (`agentblood.tui`) | The same in a terminal, on Blood's `tui`. |
| `service/` (`agentblood.service`) | Shared service library unifying agent profiles, model enrichment and `pick`, hooks, named MCP servers, prompt/question tracking, decision models, secret masking, content snapshots, and Lua script execution. |
| `mcp/` (`agentblood.mcp`) | Model Context Protocol server (`agentblood-mcp`) exposing `agentblood.service` via `@derive(mcp.Tools)` over stdio and Streamable HTTP (`phil65/mcp-blood`). |
| `hooks/`, `script_engine/` | Standalone JSON filter/hook engine (`hooks.json`, secret-safe run history) and sandboxed Lua 5.1 runner with static `@meta`/`@input`/`@options`/`@gives` script inspection. |
| `models_dev/`, `model_scores/`, `mcp_registry/`, `decision_models/` | Typed HTTP clients and caches for `models.dev`, Artificial Analysis / Design Arena scores, the official MCP Registry, and OpenRouter / System One decision models. |
| `schema_form/`, `excalidraw/` | JSON Schema elicitation form state/validation (`schema_form`) and Excalidraw scene rendering/conversion (`excalidraw`). |

## Core

- `model.blood`: what agents say (`Event`, `Update`) and are told (`Request`). `convert.blood` (v2),
  `convert_v1.blood` and `link.blood` are the only files that know the protocol.
- `hub.blood`: one task per agent, requests in, events out. Nobody else waits for an agent.
- `pool.blood`: agents, open sessions, the one looked at. It decides but does nothing: what is to be
  done is collected in `Pool.orders`, so tests need no agent.
- `thread.blood` holds a session's entries, each with a revision; `rows.blood` folds them to rows and
  redoes only what changed; `queue.blood` holds prompts that wait.
- `settings.blood` reads `config.toml` and changes single lines of it; `registry.blood` lists the agents that are known.
- `draft.blood` (text being written) and `prose.blood` (Markdown as words, broken into lines) are here
  and not in the window because they are pure: they ask for the width of a text and draw nothing.

## Window

- `state.blood`: `State`, `Msg`, `State.on`. Nothing is drawn and nothing waited for.
- `main.blood`: the loop. Orders out, news in, clipboard, sizes. A task passes the news on and wakes the window.
- `window.blood`, `timeline.blood`, `prose_view.blood`, `composer.blood`: the view.
- `demo.blood`: the made-up sessions of `core/demo.blood`. `--shot` draws them without a window.

The transcript is a virtual list. A row's height is known only once it is drawn, so `State.settle`
takes the heights after a frame and asks for another one if they changed. Rows are memoised by
revision, width and fold.

## Terminal

`State` draws nothing and does nothing: what is to be done is collected as `Job`s, as in the core.

| | |
|---|---|
| `state.blood`, `keys.blood` | `State`, `Msg`, `State.on`; what keys do. |
| `menus.blood`, `pages.blood`, `filling.blood` | Lists to choose from, what takes the whole screen, forms. |
| `blocks.blood`, `tree.blood`, `archives.blood` | The marked block and picked text, the files at the side, what is in archives. |
| `lines.blood`, `rows.blood`, `pictures.blood` | Markdown, code, changes and diagrams as lines of styled text; a row of the transcript; pictures. |
| `view.blood`, `themes.blood` | Draws all of it. |
| `main.blood`, `options.blood` | The loop and the command line. |
| `world.blood`, `shell.blood` | Do the jobs: files, clipboard, notifications, history; shells in a pseudoterminal. What takes long is done by tasks. |
| `serve.blood`, `client.blood` | The program in browsers. |

A row is turned into lines once and kept until its revision or the width changes, so heights are exact and only
what the agent is writing is done again. All text of agents goes through `clean`, which takes out what a terminal
would act on. Keys do not answer a question that came up less than 0.7 seconds after the last key.

`serve` starts this same program in a pseudoterminal for each browser. Blood's `vt` keeps the screen of each, and the
browser gets the rows that have changed as JSON over a WebSocket, so the page is small and needs no terminal of its own.
One task waits for all of them (`std.sys.Poll`). Those who are slow miss pictures, not what is on them. `Door.answer`
decides who may come in, from the head of a request alone.

## What Blood 0.0.30 makes us do

| | |
|---|---|
| `ui`'s multi-line editor takes no input from a program | Own composer: `draft.blood`, `composer.blood`. |
| `tui` has no hyperlinks yet | Links are clicked in the program, and their target is written out. |
| `tui` follows the terminal's background only when told to | `Runtime.set_ground_follow`. |
| Text has one look per piece | Own line breaking: `prose.blood`. |
| No italics, no input methods under Wayland, no screen readers on Linux | Missing here too. |

Missing in the window, though the terminal has it: selecting text in the transcript, opening links, pictures, files
attached to a prompt, forms, and settings.
