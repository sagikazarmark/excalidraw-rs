# excaliplot

[![crates.io](https://img.shields.io/crates/v/excaliplot?style=flat-square)](https://crates.io/crates/excaliplot)
[![docs.rs](https://img.shields.io/docsrs/excaliplot?style=flat-square)](https://docs.rs/excaliplot)
[![Rust version](https://img.shields.io/crates/msrv/excaliplot?style=flat-square)](https://crates.io/crates/excaliplot)

**High-level editable Excalidraw charts built on Plotters and `plotters-excalidraw`.**

Includes line, scatter, bar, area, pie/donut, band, error-bar, histogram and step/ECDF
charts; numeric and calendar axes; measured layout; native legends and annotations.
Scene, styling and export types are re-exported from `plotters-excalidraw`, so
high-level charts and direct Plotters drawings can share the same scene.

Part of [excalidraw-rs](https://github.com/sagikazarmark/excalidraw-rs).

## Quick start

With Rust **1.97+**, add the crate to your binary project:

```bash
cargo add excaliplot
```

In `src/main.rs`, create a line chart:

```rust,no_run
use excaliplot::{LineChart, Overwrite};

fn main() -> Result<(), excaliplot::Error> {
    let points = [(1., 2.), (5., 8.), (9., 4.)];
    let scene = LineChart::new(&points, 0.0..10.0, 0.0..10.0)
        .labels("Measurements", "Time", "Value")
        .render()?;
    scene.write("chart.excalidraw", Overwrite::Refuse)?;
    Ok(())
}
```

Run `cargo run` and open `chart.excalidraw` in [Excalidraw](https://excalidraw.com).
You can move the labels and recolor the line. An existing file is never replaced
with `Overwrite::Refuse`.

## Examples

Run the [feature gallery](examples/feature_gallery.rs) from the workspace:

```bash
cargo run --locked -p excaliplot --example feature_gallery
```

The example creates `output/feature-gallery.excalidraw` and protects existing
exports. An explicit destination is used as given.

## Documentation

For ordinary Plotters code without the chart helpers, depend on
[`plotters-excalidraw`](https://crates.io/crates/plotters-excalidraw) instead.
See the [API documentation](https://docs.rs/excaliplot) for every chart type and
its options.

## License

Licensed under either of

- Apache License, Version 2.0 ([LICENSE-APACHE](LICENSE-APACHE) or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license ([LICENSE-MIT](LICENSE-MIT) or <https://opensource.org/licenses/MIT>)

at your option.

### Contribution

Unless you explicitly state otherwise, any contribution intentionally submitted
for inclusion in the work by you, as defined in the Apache-2.0 license, shall be
dual licensed as above, without any additional terms or conditions.
