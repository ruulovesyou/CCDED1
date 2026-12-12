# Architecture

`src/core` owns state, signals, lifecycle, registries, runtime capabilities, and themes. `src/layout` owns windows and navigation. `src/components` owns public component modules. `src/utility` contains stable facades and validation. `build.mjs` emits deterministic standalone bundles into `dist/`.
