# Bug fix: notes for hashlib

Read with the shared `bug-fix` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/bug-fix/SKILL.md>,
or `../agent-skills/plugins/dart/skills/bug-fix/SKILL.md`). These notes add only
what it cannot know, and win where the two disagree.

- **Regression tests** go in `test/<algo>_test.dart` (layout: `.claude/testing-notes.md`); a wrong hash gets a
  cited vector.
- **The siblings include the `_32bit` twin** (`.claude/testing-notes.md`).
- **Upstream:** a bug in a codec belongs to convertlib.
