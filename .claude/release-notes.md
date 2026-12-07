# Release: notes for hashlib

Read with the shared `release` skill
(<https://github.com/bitanon/agent-skills/blob/main/skills/release/SKILL.md>,
or `../agent-skills/skills/release/SKILL.md`). These notes win where the
two disagree.

- **Branch:** `master`. Never touch the `v1` maintenance branch unless
  asked. **Package:** `hashlib`.
- **Upstream:** convertlib. After bumping it, add
  `` - Update `convertlib` dependency to A.B.C `` to the CHANGELOG.
- **Version:** major also for a removed or renamed `$`-member or changed
  hash output; minor for a new algorithm, MAC or KDF.
- **CHANGELOG style:** the `commit-and-changelog` skill.
- **Downstream:** cipherlib (`../cipherlib`, branch `main`). Add a bullet
  for the bump under its `# _next_`, in its emoji style.
