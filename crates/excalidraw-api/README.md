# excalidraw-api

**Typed client for the public [Excalidraw Plus REST API](https://plus.excalidraw.com/docs/api), built on
[`excalidraw-document`](https://docs.rs/excalidraw-document).**

Build requests and decode responses for all 27 documented operations. Downloads
and uploads use the same `excalidraw_document::plus` types as the rest of
[excalidraw-rs](https://github.com/sagikazarmark/excalidraw-rs).

## Quick start

This crate is not yet published. With Rust **1.97+**, clone `excalidraw-rs`
next to your binary project and add this path to your project's `Cargo.toml`:

```toml
[dependencies]
excalidraw-api = { path = "../excalidraw-rs/crates/excalidraw-api" }
```

In `src/main.rs`, build a scene request without a network connection or API key:

```rust
use excalidraw_api::{Operation, SceneId, op};

fn main() -> Result<(), excalidraw_api::Error> {
    let op = op::GetSceneContent { scene: SceneId::new("abc123")? };
    let request = op.request()?;
    println!("{}", request.relative_url());
    Ok(())
}
```

Run `cargo run`. It prints `/scenes/abc123/content`. With your own HTTP stack,
pass the response to `op.decode(status, &headers, &body)`.

## Examples

From the repository root, try the [offline pipeline](examples/offline_pipeline.rs)
against a saved response, or [render a chart](examples/publish_chart.rs) and
preview its replacement request. Without a scene ID neither command sends data.

```bash
cargo run --locked -p excalidraw-api --example offline_pipeline
cargo run --locked -p excalidraw-api --features blocking --example publish_chart
```

## Feature flags

No features are enabled by default. Both clients use the same `Operation`
implementations and error mapping as the offline API.

| Feature | Default | Description |
|---|:---:|---|
| `client` | | Async `reqwest` client with `provider-ring` |
| `blocking` | | Synchronous `reqwest` client; enables `client` |
| `retry` | | Bounded backoff for `429` and `5xx` on replayable operations; enables `client` |
| `client-core` | | HTTP transport without a cryptography provider |
| `provider-ring` | | Enables `client-core` and installs the `ring` provider |

`reqwest` is built with `rustls-no-provider`, so `aws-lc-sys` and its cmake build
stay out of the tree; `client` then installs `ring`, which needs only a C
compiler. The client works with no setup.

Choosing your own provider means depending on `client-core` instead and calling
something like `rustls::crypto::aws_lc_rs::default_provider().install_default()`
before constructing a client. Nothing installs one for you in that
configuration, and reqwest panics on the first request without one.

## Compatibility

The API is in public beta. Payloads and response shapes can change.
`OPENAPI_SNAPSHOT` identifies the [pinned contract](tests/fixtures/README.md)
checked by [the snapshot tests](tests/openapi_snapshot.rs).

## Download, convert, upload

Add `features = ["blocking"]` to the path dependency above. Set
`EXCALIDRAW_API_KEY` in your environment and supply a scene ID you have
permission to overwrite. This example replaces the **entire scene** and
can overwrite concurrent edits.

```rust,ignore
use excalidraw_api::{ApiKey, SceneId, op, scene_content::{self, Embedding}};

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let client = excalidraw_api::blocking::Client::new(ApiKey::from_env()?)?;
    let scene = SceneId::new(std::env::var("EXCALIDRAW_SCENE_ID")?)?;
    let downloaded = client.send(op::GetSceneContent { scene: scene.clone() })?;
    let body = scene_content::into_replacement(downloaded, Embedding::RequireComplete)?;
    let replaced = client.send(op::ReplaceSceneContent { scene, body })?;
    println!("{}", replaced.scene_version());
    Ok(())
}
```

Set `EXCALIDRAW_SCENE_ID` to the target scene ID before running `cargo run`.

## What the conversion policy protects you from

- **A partial download is not a legal upload.** A `GET` that could not embed
  every referenced file reports them in `filesFailedToEmbed`; replaying it through
  `PUT` sends a `files` map missing records that elements still reference, and the
  service rejects that with `400 Referenced file ... is missing from scene files`
  (tombstones included). `Embedding::RequireComplete` fails locally instead, before
  uploading a body that cannot succeed, and names the files;
  `Embedding::AllowMissing` sends it anyway.
- **A `PATCH` reusing a client-side id inserts a duplicate.** The service rewrites
  any element id not already in its 21-character form, so merging by an id you
  chose yourself silently creates a second element instead of updating the one you
  meant — with a `200`. `scene_content::patch_from` takes an
  `ElementIds::RequireCanonical` or `AllowProvisional` decision: the first rejects
  ids the service would rewrite, the second says you are inserting. The guard is
  absent from `PUT`, where provisional ids are correct because the whole scene and
  all its references are rewritten together.
- **A `GET` body is not a legal `PATCH` body.** The merge root is closed to
  `elements`, `appState` and `files`. Build merge requests with
  `scene_content::patch_from`; there is deliberately no way to forward a response
  verbatim.
- **Native exports carry `appState` the transport does not.** `gridSize`,
  `gridStep` and `gridModeEnabled` are rejected rather than silently stripped.
  `scene_content::replacement_from_document` prunes them only when the policy
  says so, and reports every dropped key as a `Change`.

A document produced by this workspace's own generators already satisfies the
transport profile and projects with zero changes.

## Security considerations

`ApiKey` redacts its value in `Debug` and `Display`. Keep the bearer key on a
trusted host and keep authorization headers out of logs. Your application must
decide which callers may read or replace each scene.

## Limitations

- **No element model.** The published element schema is literally `{}` for both
  reads and writes, so elements stay preserving records.
  `unconfirmed_element_paths()` reports documentation gaps, not server rejections.
- **No compare-and-swap.** No content operation publishes an `ETag`, `If-Match`,
  `409` or `412`, and `PUT` recomputes `sceneVersion` from the submitted body.
  `SceneVersion` supports equality only, and the read-then-write helper is called
  `UnguardedCheckThenWrite`. It is weaker than even that name suggests:
  `sceneVersion` does not change when element geometry does, so another writer can
  move a whole scene while the check still passes.
- **No automatic retries** unless you enable `retry` and pass a policy. `POST` is
  never retried: the API publishes no idempotency key. Nor is `PATCH`: `appState`
  shallow-merges, so a replay can overwrite a collaborator's change to the same
  key, and a content patch with provisional element ids inserts those elements
  again on every submission. Nor is a full content
  replacement (`PUT /scenes/{id}/content`): a replay after an ambiguous `5xx` is a
  second authoritative write that bumps `contentEpoch`, reloads connected editors,
  and can erase a collaborator's edit made during the backoff.
- **Responses keep unknown fields** in an `extra` map. A field the server *stops*
  sending decodes as `None`, because serde cannot distinguish absent from null
  for an `Option`; catching removals is the drift check's job.
- No MCP client, no scene history, no key provisioning, no local reconciliation.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
