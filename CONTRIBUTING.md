# Contributing to excalidraw-rs

Use `devenv shell -- just` to list the available checks. Run the pull request
suite with `devenv shell -- just ci`. The [editor checks](compatibility/README.md)
and [font verification](crates/plotters-excalidraw/assets/README.md) require Docker.
For local API documentation, run `cargo doc --locked --workspace --all-features --no-deps --open`.

`just audit` checks advisories. `just deny` checks dependency bans, licenses,
and sources against `deny.toml`. The [Live API workflow](.github/workflows/live.yaml)
runs `just api-drift` weekly and on demand to compare the Plus API with the
[reviewed snapshot](crates/excalidraw-api/tests/fixtures/README.md).

## Lint rollout

All four libraries inherit the workspace lint policy. On Rust 1.101, the
following check reported over 700 distinct missing documentation diagnostics
and over 800 pedantic diagnostics across the four crates and their targets:

```bash
cargo clippy --workspace --all-targets --all-features --locked -- -W missing-docs -W clippy::pedantic
```

Address public API documentation, return-value annotations and numeric
conversions crate by crate. Enable `missing_docs` and `clippy::pedantic`
independently in the workspace once each passes the feature matrix with
warnings denied. Check the [fuzz target](fuzz/README.md) separately.

## Releasing

The [Release workflow](.github/workflows/release.yaml) coordinates the four
public crates. `fuzz/` is a private workspace with its own local lockfile.

Before the first run:

1. Bootstrap `excalidraw-api` on crates.io from a reviewed commit with available
   sibling versions. Verify the archive before publishing the new name.
2. Configure [Trusted Publishing](https://crates.io/docs/trusted-publishing)
   for each crate with repository `sagikazarmark/excalidraw-rs`, workflow
   `release.yaml`, and environment `crates`. Restrict this environment to `main`.
3. Allow the workflow to push a version commit to `main` and create protected
   `vX.Y.Z` tags. The bot has no commit signing key. Keep local commit signing
   enabled in Git (`commit.gpgSign`).

Run **Release** from a green `main`. Choose `patch`, `minor`, or `major` relative
to the latest stable tag, or choose `version` and supply an exact version
without `v` (including for prereleases). Finish any incomplete release first.

The workflow commits the shared version and verifies the archives with
`cargo publish --dry-run --workspace --locked` before pushing the commit and
annotated tag atomically. It publishes missing versions from that commit in
dependency order: `excalidraw-document`, `plotters-excalidraw`, `excaliplot`,
then `excalidraw-api`. The GitHub Release appears after publication succeeds.

If publication stops, verify the tag and commit, check crates.io for accepted
versions, correct the failure, then choose **Re-run failed jobs** on the
original run. Never move a tag or dispatch another bump to retry. If a push
or GitHub Release response was lost, inspect the remote branch, tag, drafts
and published release before retrying. Stop on conflicting or yanked versions.
