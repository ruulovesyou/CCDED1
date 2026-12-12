# API

`Library:CreateWindow(config)` creates a window. Configuration accepts `name`/`Name`, `subtitle`, `theme`, and `sidebarLayout`.

Windows provide `CreateTab`, `Navigate`, `Show`, `Hide`, `ToggleHide`, `ToggleMinimise`, `ChangeTheme`, `Save`, `Load`, `Get`, `Set`, and `Unload`.

Tabs and sections provide the component constructors. Value components provide `Get()`, `Set(value, silent)`, `OnChanged(callback)`, `Lock(reason)`, `Unlock()`, `IsLocked()`, `Remove()`, and ordering methods. `value` mirrors the current value.
