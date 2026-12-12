# Release: notes for hashlib

Read with the shared `release` skill
(<https://github.com/bitanon/agent-skills/blob/main/plugins/dart/skills/release/SKILL.md>,
or `../agent-skills/plugins/dart/skills/release/SKILL.md`). These notes win
where the two disagree.

- **Branch:** `main`. Never touch the `v1` maintenance branch unless
  asked. **Package:** `hashlib`.
- **Upstream:** convertlib. After bumping it, add a 📦 **Dependencies**
  bullet, `` Bump `convertlib` to `^A.B.C`. ``
- **Version:** major also for a removed or renamed `$`-member or changed
  hash output; minor for a new algorithm, MAC or KDF.
- **CHANGELOG style:** the `commit-and-changelog` skill.
- **Downstream:** cipherlib (`../cipherlib`, branch `main`). Add a 📦
  **Dependencies** bullet, `` Bump `hashlib` to `^X.Y.Z`. ``, under its
  `# _next_`.
