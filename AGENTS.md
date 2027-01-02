# agentblood

Desktop and terminal client for ACP agents in Blood. Read `docs/architecture.md` first.

- `tools/check.sh` is what must pass: check, tests, lint, the programs, pictures of the demo scenes.
  Look at the pictures after a change to the view.
- Protocol knowledge stays in `core/convert*.blood` and `core/link.blood`; decisions stay in
  `core/pool.blood`; `app/` and `tui/` draw. Something that can be tested without a window belongs in `core/`.
- Colors and sizes only in `app/theme.blood`.
- A row's memo stamp (`app/timeline.blood`) must hold everything its look depends on.
- `tui/`: every text of an agent goes through `clean` or `fit`. Try keys in a real terminal too, such as `tmux`.
  `State` does nothing itself: it collects jobs, which `tui/world.blood` does.
- `tui/serve.blood`: whoever gets in can run commands. `Door.answer` and its tests decide that; change them together.
- acptui is AGPL and this is MIT: take over what it does, never its code, texts or sounds.
- Do not open test windows on somebody's desktop: use `--shot`, or Xvfb with the software renderer
  (`VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json`).
- Programs (`main`) never go into `core/`: Blood refuses a dependency that has one.
- `acp-blood` and `mcp-blood` are the owner's too: problems in them are fixed there, not here.

## Specs

`.repodeck.toml` has the upstreams with their pins (`[[watch]]`) and the recurring jobs with their steps
(`[[tasks]]`, e.g. `sync-blood`): look there before a sync.

| Spec | URL | Targets | Code | Update check |
|---|---|---|---|---|
| Agent Client Protocol | https://agentclientprotocol.com | v1 and v2, through `acp-blood` | `core/convert.blood`, `core/convert_v1.blood`, `core/link.blood` | releases of agentclientprotocol/agent-client-protocol |
| Model Context Protocol | https://modelcontextprotocol.io | through `mcp-blood` | `mcp/` | releases of modelcontextprotocol/modelcontextprotocol |
| agentpool-rs crates | https://github.com/phil65/agentpool-rs | commit in `.repodeck.toml` | `models_dev/`, `model_scores/`, `mcp_registry/`, `decision_models/`, `schema_form/`, `excalidraw/`, `script_engine/`, `hooks/`, `service/`, `mcp/` | commits on `crates/` |
