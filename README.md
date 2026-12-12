# bebebe UI Library v0.1.0-alpha

Dependency-free Luau UI architecture with a capability-based runtime adapter. The source is organized into core systems, layout, components, and storage. Component objects expose `Get`, `Set`, `OnChanged`, `SetDisabled`, and `Destroy`.

Build with `node build.mjs`, then load `dist/Library.lua` in a Luau-compatible environment. Roblox rendering is intentionally capability-gated; the library remains usable for state, callbacks, and tests when GUI capabilities are unavailable.

Live Roblox behavior is UNVERIFIED in this workspace.
