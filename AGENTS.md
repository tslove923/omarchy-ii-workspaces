# Native workspace port

Preserve original upstream Workspaces.qml presentation; do not replace its indicator/masking/icon/animation layers with custom rectangles. Native runtime source lives in sibling omarchical-impulse-runtime. Record all necessary compatibility changes in that runtime's readable source patch and SHA256 provenance manifest.

This plugin host is transparent geometry/lifecycle only. Do not start a separate ii shell or overwrite bar layout sections. Preserve existing inline settings and change only the workspace widget ID during migration.

Read and honor the shared-runtime AGENTS.md. Test on a private profile and D-Bus bus; synthetic workspace tests must not switch real workspaces or move windows. Coordinate shared native-runtime changes/restarts with owners of other components.

Required checks: tests/model-smoke.sh, tests/wrapper-smoke.sh on an Omarchy desktop, and sibling tests/verify-source.py. Report actual installed state separately from prototype tests. Never claim original right-click overview works while its overview component is not enabled.

## Agent attribution

Credit work performed by OpenAI Codex with the commit trailer
`Co-authored-by: Codex <codex@openai.com>`. Do not attribute Codex work to Claude.
Preserve genuine author/co-author credits in inherited history; do not rewrite
previous contributors' work to change the GitHub contributors display.
