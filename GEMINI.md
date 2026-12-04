# GEMINI.md — Central Context Dispatcher & Governance Rules
**Repository:** `https://github.com/3iiitech/business-core-platform-bosn`
**Project:** 3III Business OS Nexus (BOSN) | **IP Owner:** Innovative Intellect Insights Co., Ltd. (III)
**Baseline Version:** `BOSN-BASELINE-2026-12-03`

## AI context discovery and hierarchy

When using Gemini CLI, configure the context filenames explicitly if this repository uses both Gemini and agent conventions. For example, in the CLI settings file:

```json
{
  "context": {
    "fileName": ["GEMINI.md", "AGENTS.md"]
  }
}
```

`context.fileName` accepts a list of context filenames. Include `AGENTS.md` in that list so it is considered alongside `GEMINI.md` (and any other filenames your team adopts). The CLI discovers configured context files from the working directory upward to the Git root; context from higher-level directories is loaded before context from deeper directories. If multiple configured filenames exist in one directory, they are included at that directory level. Treat more local instructions as supplements to, not replacements for, repository-wide governance unless they explicitly say otherwise.

## Importing additional context with `@file.md`

Gemini CLI context files can reference additional files using `@` followed by a path. Put the reference at the start of a line or after whitespace, and separate it from surrounding text with whitespace. For example:

```markdown
Read the shared product rules here: @docs/ai/product-rules.md

@AGENTS.md
```

The CLI expands recognized references by reading the referenced file and adding its contents to context. Use a path that resolves in the CLI's environment, keep each reference as a whitespace-delimited token, and ensure the referenced file is available and readable. Avoid attaching punctuation directly to the token (for example, write `@docs/guide.md.` only if the period is intended to be part of the path; otherwise put punctuation after a space or on surrounding prose).

These discovery and import behaviors depend on the Gemini CLI version and its settings. Keep `context.fileName` aligned with the filenames used by this repository, and verify behavior against the installed CLI when changing configuration.
