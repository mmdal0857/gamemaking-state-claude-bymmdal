# gamemaking-state-claude-bymmdal

Claude Code skills, rules, and memory templates for game development workflows.

Focused on Unity + local AI (Gemma/Gemini) pipelines. Modest in scope.

## What's inside

| Category | Contents |
|----------|----------|
| `skills/core/` | General-purpose skills for any project |
| `skills/unity/` | Unity Editor automation, scene YAML, SQLite, MCP |
| `skills/local-ai/` | Gemma (Ollama/LM Studio) and Gemini CLI workflows |
| `rules/unity/` | Unity C# and asset pipeline rule templates |
| `rules/general/` | Collaboration and wiki workflow rules |
| `memory/` | Sanitized memory templates — personalize after copying |

## Install

```bash
git clone https://github.com/mmdal/gamemaking-state-claude-bymmdal
cd gamemaking-state-claude-bymmdal
./install.sh
```

Run locally. No remote execution.

## Update

```bash
cd gamemaking-state-claude-bymmdal
git pull
```

Symlinked skills update automatically. Copied memory files require manual re-copy if needed.

## Requirements

- [Claude Code](https://claude.ai/code)
- `skills/local-ai/` — Ollama or LM Studio running locally

## Structure

```
skills/
  core/        general-purpose
  unity/       Unity Editor workflows
  local-ai/    local LLM collaboration
rules/
  unity/       Unity C# patterns (templates)
  general/     collaboration workflows
memory/
  core/        general feedback and reference templates
  unity/       Unity-specific patterns
  local-ai/    Gemma/Gemini workflow references
```

## Notes

- Memory files are templates. Copy to your project's memory folder and personalize.
- Rules files are templates. Reference via `@path/to/rules.md` in your CLAUDE.md.
- No personal data, no absolute paths, no API keys included.
