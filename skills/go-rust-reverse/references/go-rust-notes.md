# Go/Rust notes

Go: find `runtime.main` / `main.main` first and recover with pclntab.
Rust: collect `src/` path strings and `Option`/`Result` handling blocks first.
Both: let strings drive the analysis; do not get lost inside the runtime libraries.
