# Architecture

```
agents (tasks) ──Heard──▶ Pool ──draw──▶ window
      ▲                    │  ▲             │
      └──────Order─────────┘  └────Msg──────┘
```

| Package | |
|---|---|
| `core/` (`agents`) | Everything that needs no window. Pure but for `hub.blood`, `link.blood` and `profile.blood`. |
| `cli/` (`agentblood.cli`) | One prompt from the command line, on the same core. Keeps the core honest. |
| `app/` (`agentblood`) | The window: draws the state, turns input into messages. |
| `pkg/` | Blood's own `ui`, fetched by `tools/vendor-ui.sh`, not in git. |

## Core

- `model.blood`: what agents say (`Event`, `Update`) and are told (`Request`). `convert.blood` (v2),
  `convert_v1.blood` and `link.blood` are the only files that know the protocol.
- `hub.blood`: one task per agent, requests in, events out. Nobody else waits for an agent.
- `pool.blood`: agents, open sessions, the one looked at. It decides but does nothing: what is to be
  done is collected in `Pool.orders`, so tests need no agent.
- `thread.blood` holds a session's entries, each with a revision; `rows.blood` folds them to rows and
  redoes only what changed; `queue.blood` holds prompts that wait.
- `draft.blood` (text being written) and `prose.blood` (Markdown as words, broken into lines) are here
  and not in the window because they are pure: they ask for the width of a text and draw nothing.

## Window

- `state.blood`: `State`, `Msg`, `State.on`. Nothing is drawn and nothing waited for.
- `main.blood`: the loop. Orders out, news in, clipboard, sizes.
- `window.blood`, `timeline.blood`, `prose_view.blood`, `composer.blood`: the view.
- `demo.blood`: made-up sessions, told to the real `Pool`. `--shot` draws them without a window.

The transcript is a virtual list. A row's height is known only once it is drawn, so `State.settle`
takes the heights after a frame and asks for another one if they changed. Rows are memoised by
revision, width and fold.

## What Blood 0.0.19 made us do

| | |
|---|---|
| `ui` does not build on Linux as a dependency ([#229](https://github.com/anomalyco/blood/issues/229)) | It is a workspace member, `tools/vendor-ui.sh`. |
| A window cannot wait for file descriptors on Linux ([#782](https://github.com/anomalyco/blood/issues/782)) | It looks for news every 20 ms while an agent works, else every 100 ms. About 2 % of a core. |
| `ui`'s multi-line editor takes no input from a program | Own composer: `draft.blood`, `composer.blood`. |
| Text has one look per piece | Own line breaking: `prose.blood`. |
| No italics, no input methods under Wayland, no screen readers on Linux | Missing here too. |

Also missing: selecting text in the transcript, opening links, images, files attached to a prompt,
settings in the window, and saving anything between starts (the agents keep the sessions).
