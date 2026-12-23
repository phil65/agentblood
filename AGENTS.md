# agentblood

Desktop client for ACP agents in Blood. Read `docs/architecture.md` first.

- `tools/check.sh` is what must pass: check, tests, lint, both programs, pictures of the demo scenes.
  Look at the pictures after a change to the view.
- Protocol knowledge stays in `core/convert*.blood` and `core/link.blood`; decisions stay in
  `core/pool.blood`; `app/` draws. Something that can be tested without a window belongs in `core/`.
- Colors and sizes only in `app/theme.blood`.
- A row's memo stamp (`app/timeline.blood`) must hold everything its look depends on.
- Do not open test windows on somebody's desktop: use `--shot`, or Xvfb with the software renderer
  (`VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.json`).
- The `acp` dependency points at a local clone until acp-blood keeps its programs in a package of
  their own (Blood refuses a dependency with a `main`). It must be the GitHub URL before a push.

## Specs

| Spec | URL | Targets | Code | Update check |
|---|---|---|---|---|
| Agent Client Protocol | https://agentclientprotocol.com | v1 and v2, through `acp-blood` | `core/convert.blood`, `core/convert_v1.blood`, `core/link.blood` | releases of agentclientprotocol/agent-client-protocol |
