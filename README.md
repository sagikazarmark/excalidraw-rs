# excalidraw-rs

[![CI](https://img.shields.io/github/actions/workflow/status/sagikazarmark/excalidraw-rs/ci.yaml?style=flat-square&label=CI)](https://github.com/sagikazarmark/excalidraw-rs/actions/workflows/ci.yaml)
[![OpenSSF Scorecard](https://api.securityscorecards.dev/projects/github.com/sagikazarmark/excalidraw-rs/badge?style=flat-square)](https://securityscorecards.dev/viewer/?uri=github.com/sagikazarmark/excalidraw-rs)
[![crates.io](https://img.shields.io/crates/v/excaliplot?style=flat-square)](https://crates.io/crates/excaliplot)
[![docs.rs](https://img.shields.io/docsrs/excaliplot?style=flat-square)](https://docs.rs/excaliplot)
[![Rust version](https://img.shields.io/crates/msrv/excaliplot?style=flat-square)](https://crates.io/crates/excaliplot)

**Editable native [Excalidraw](https://excalidraw.com) charts and documents in Rust.**

Generate charts as native shapes and text, then open them in Excalidraw to move,
recolor, and annotate them. Generation runs entirely in Rust.

[Examples](crates/excaliplot/examples/) · [Documentation](#documentation) · [API reference](https://docs.rs/excaliplot)

## Features

- 📈 **Ready-made charts** — Plot lines, bars, scatter points, areas, histograms, steps, pies, and donuts with numeric or calendar axes where applicable.
- 📐 **Measured layout** — Add legends, annotations, bands, and error bars to your data.
- 🎨 **Plotters backend** — Export existing vector drawings as editable Excalidraw elements.
- 🧩 **Scene composition** — Group drawings, add borders and frames, or save reusable library items.
- 📝 **Document editing** — Change typed fields while preserving unknown JSON data and validate against a specific editor version.
- ☁️ **Excalidraw Plus** — Build requests offline or use the optional HTTP client to read and write hosted scenes from the source checkout.

## Crates

| Crate | Description | Version | Documentation |
|---|---|---|---|
| [`excaliplot`](crates/excaliplot/) | Build charts from data | [![crates.io](https://img.shields.io/crates/v/excaliplot?style=flat-square)](https://crates.io/crates/excaliplot) | [![docs.rs](https://img.shields.io/docsrs/excaliplot?style=flat-square)](https://docs.rs/excaliplot) |
| [`plotters-excalidraw`](crates/plotters-excalidraw/) | Draw directly with Plotters | [![crates.io](https://img.shields.io/crates/v/plotters-excalidraw?style=flat-square)](https://crates.io/crates/plotters-excalidraw) | [![docs.rs](https://img.shields.io/docsrs/plotters-excalidraw?style=flat-square)](https://docs.rs/plotters-excalidraw) |
| [`excalidraw-document`](crates/excalidraw-document/) | Read, edit, and validate scenes and libraries | [![crates.io](https://img.shields.io/crates/v/excalidraw-document?style=flat-square)](https://crates.io/crates/excalidraw-document) | [![docs.rs](https://img.shields.io/docsrs/excalidraw-document?style=flat-square)](https://docs.rs/excalidraw-document) |
| [`excalidraw-api`](crates/excalidraw-api/) | Access the Excalidraw Plus REST API | *Unreleased* | [Source guide](crates/excalidraw-api/README.md) |

## Quick start

With Rust **1.97+** and Cargo, add `excaliplot` to a binary project:

```bash
cargo add excaliplot
```

In `src/main.rs`, render three measurements and write the scene to disk:

```rust
use excaliplot::{LineChart, Overwrite};

fn main() -> Result<(), excaliplot::Error> {
    let points = [(1.0, 2.0), (2.0, 5.0), (4.0, 3.0)];
    let scene = LineChart::new(&points, 0.0..5.0, 0.0..6.0)
        .labels("Measurements", "Time (s)", "Value")
        .render()?;
    scene.write("measurements.excalidraw", Overwrite::Refuse)?;
    Ok(())
}
```

```bash
cargo run
```

Open `measurements.excalidraw` in [Excalidraw](https://excalidraw.com) and
double-click the title to edit it. `Overwrite::Refuse` protects an existing file.

## Examples

Run these commands from the repository root:

| Example | Description | Run |
|---|---|---|
| [Line](crates/excaliplot/examples/line.rs) | Generate `output/line.excalidraw` | `cargo run --locked -p excaliplot --example line` |
| [Feature gallery](crates/excaliplot/examples/feature_gallery.rs) | Explore 30 panels of chart features | `cargo run --locked -p excaliplot --example feature_gallery` |
| [Operations gallery](crates/excaliplot/examples/operations_gallery.rs) | Compare 18 synthetic scenarios in three sketch styles | `cargo run --locked -p excaliplot --example operations_gallery` |
| [Plotters chart](crates/plotters-excalidraw/examples/plotters_chart.rs) | Use the backend directly | `cargo run --locked -p plotters-excalidraw --example plotters_chart` |
| [Offline pipeline](crates/excalidraw-api/examples/offline_pipeline.rs) | Prepare Plus requests without an API key | `cargo run --locked -p excalidraw-api --example offline_pipeline` |

Chart examples create `output/` automatically. Pass `-- --overwrite` to replace
generated output. Save manual edits to a separate path.

## Documentation

| I want to… | Start here |
|---|---|
| Choose a chart and style its series | [Chart API](https://docs.rs/excaliplot) · [Series styles](crates/excaliplot/examples/series_styles.rs) |
| Combine charts or export a library | [Composition](crates/excaliplot/examples/composition.rs) · [Library items](crates/excaliplot/examples/library.rs) |
| Create shapes with bound text and arrows | [Programmatic authoring](crates/excalidraw-document/README.md#programmatic-authoring) |
| Update a hosted scene | [Conversion policies](crates/excalidraw-api/README.md#what-the-conversion-policy-protects-you-from) |

## Feature flags

Both crates below have empty default feature sets.

### `excalidraw-document`

| Feature | Default | Description |
|---|:---:|---|
| `embedded` | | Embed and extract scene JSON in PNG and SVG files |

```bash
cargo add excalidraw-document --features embedded
```

### `excalidraw-api`

The [source checkout](crates/excalidraw-api/README.md#quick-start) builds
requests and decodes responses offline by default.

| Feature | Default | Description |
|---|:---:|---|
| `client` | | Async HTTP client with `provider-ring` |
| `blocking` | | Synchronous HTTP client; enables `client` |
| `retry` | | Opt-in backoff for replayable requests; enables `client` |
| `client-core` | | HTTP transport; install a rustls provider yourself when used alone |
| `provider-ring` | | Enable `client-core` with the `ring` provider; requires a C compiler |

## Compatibility

The crates share a pre-1.0 version. The [browser checks](compatibility/README.md)
use Excalidraw **0.18.1** and, for documents, a pinned source snapshot.
Earlier chart checks used **0.18.0**.

## Limitations

- Chart/backend text uses normal Excalifont: printable ASCII plus `é`, `−`, `°`, and `±`.
- Invalid data, unsupported drawing, and layouts that cannot fit return errors.
  Pixel drawing and bitmap output are unsupported.
- Editing is one-way: native edits do not update Rust data or survive regeneration.

## Acknowledgements

The bundled Excalifont metrics asset is licensed separately under
[SIL OFL 1.1](crates/plotters-excalidraw/assets/OFL.txt).

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
