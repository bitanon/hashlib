---
name: release
description: Release hashlib: upstream check, version, CHANGELOG, Version X.Y.Z commit, tag, CI watch, pub.dev check, then the cipherlib constraint bump. Use when asked to release, publish, ship, cut a version, or tag.
argument-hint: "[X.Y.Z | patch | minor | major]"
---

# Release: tag-driven publish to pub.dev

Pushing tag `vX.Y.Z` runs `.github/workflows/release.yml`:

1. checks that the tag equals `pubspec.yaml`'s version;
2. runs `test.yml` with `release: true` (adds the beta SDK and
   `pana --exit-code-threshold 0` to the usual matrix);
3. publishes to pub.dev via OIDC (`dart pub publish -f`, irreversible);
4. creates a GitHub release whose notes are the **top CHANGELOG section**.

Your job: make tag, pubspec and CHANGELOG agree, and push nothing CI will
reject.

## Hard rules

- **The maintainer picks the version.** Propose one with a reason and wait.
- **Tag, `version:` and the top `# X.Y.Z` heading are identical, on one
  commit.** CI hard-fails on a mismatch.
- **Never move, reuse or delete a tag.** A botched release gets a new patch
  version.
- **Never run `dart pub publish`** (only `--dry-run`); CI publishes.
- **Commit, push and tag only on the maintainer's go-ahead in the current
  message.** Ask once, covering commit + push + tag together.
- Release only from a clean `master` that is in sync with `origin/master`.
  Never touch the `v1` maintenance branch unless asked.

## Steps

0. **Upstream check.** If this release needs an unreleased `convertlib`
   change, convertlib releases first (its own `release` skill), then bump
   `convertlib: ^A.B.C` here, `dart pub get`, and add
   `- Update \`convertlib\` dependency to A.B.C` to the CHANGELOG.
1. **Preflight** (`preflight` skill with the `release` argument). Everything
   green.
2. **Propose the version.** Read what changed since the last tag:
   ```sh
   last=$(git describe --tags --abbrev=0)
   git log --oneline $last..HEAD
   git diff --stat $last..HEAD -- lib/
   ```
   - **major:** a removed or renamed exported symbol (including `$`-members),
     changed hash output, or an SDK floor change;
   - **minor:** a new algorithm, MAC, KDF, or public API;
   - **patch:** a fix with unchanged output, a dependency bump, docs, or perf.
3. **CHANGELOG:** rename `# _next_` to `# X.Y.Z`. If there is no `# _next_`,
   write the section from the log above. House style: `-` bullets, imperative
   and capitalized, backticked identifiers, nested details indented 2 spaces,
   breaking changes as `- [**Breaking Changes**]:` with a sub-list. Only
   user-visible changes; it becomes the release notes verbatim.
4. **`pubspec.yaml`:** `version: X.Y.Z`. Update the README install snippet.
5. **Verify and commit:**
   ```sh
   grep '^version:' pubspec.yaml; head -1 CHANGELOG.md   # both say X.Y.Z
   git add CHANGELOG.md pubspec.yaml README.md
   git commit -m "Version X.Y.Z"
   ```
6. **Push and wait for green** before tagging, so a CI failure costs a fix
   commit instead of a burned version:
   ```sh
   git push origin master
   gh run watch "$(gh run list --workflow=test.yml --branch master --limit 1 --json databaseId -q '.[0].databaseId')" --exit-status
   ```
7. **Tag and watch the release:**
   ```sh
   git tag vX.Y.Z && git push origin vX.Y.Z
   gh run watch "$(gh run list --workflow=release.yml --limit 1 --json databaseId -q '.[0].databaseId')" --exit-status
   ```
   - Fails **before** publish → fix on `master` and release a new patch
     version. Don't re-tag.
   - Fails **after** publish → the release is live; fix the leftover (e.g. the
     GitHub release) and say so.
8. **Verify pub.dev** (can take a few minutes):
   ```sh
   curl -s https://pub.dev/api/packages/hashlib | python -c "import json,sys; print(json.load(sys.stdin)['latest']['version'])"
   ```
9. **Bump the dependent package.** In the cipherlib checkout (usually
   `../cipherlib`, branch `main`; locate it, don't assume):
   - set `hashlib: ^X.Y.Z` in `pubspec.yaml`, run `dart pub get`;
   - run cipherlib's `preflight` (vm and node at least);
   - add a bullet for the bump under cipherlib's `# _next_` (create it if
     missing), in its emoji style;
   - leave cipherlib's own version alone: releasing cipherlib is its own
     `release` run, on the maintainer's request;
   - commit (`Bump \`hashlib\` to \`^X.Y.Z\``) only with the maintainer's
     go-ahead.

## Report

Released version, both workflow run URLs and statuses, the pub.dev latest
version, and the cipherlib bump (done, uncommitted, or why it was skipped).
