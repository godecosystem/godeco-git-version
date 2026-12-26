# Godeco Git Version

Godeco Git Version is an editor plugin that registers a `GitVersion` autoload.
When the game starts locally, the autoload derives the development version from Git and applies it to `ProjectSettings` inside the game process.
Projects do not need to provide runtime integration.
The autoload uses the concrete runtime script path so fresh imports do not depend on an existing UID cache during bootstrap.

## Installation

1. Copy `addons/godeco-git-version` into the project.
2. Enable **Godeco Git Version** in **Project > Project Settings > Plugins**.

## Version resolution

Versions are derived from tags named `vMAJOR.MINOR.PATCH`:

- An exact clean tag becomes `MAJOR.MINOR.PATCH`.
- Later commits become `MAJOR.MINOR.PATCH-dev.N+COMMIT`.
- Dirty worktrees append `.dirty` to the build metadata.
- Missing Git information falls back to the version already in ProjectSettings.

Stable Git tags are the persistent version source.
The addon updates only the running game process and never changes the editor's ProjectSettings value.

## Exports

The plugin removes its autoload from exported project settings and skips files under `res://addons/godeco-git-version/`.
Disabling the plugin also removes the autoload when it still points to the addon's runtime script.
Godot's compiled-script export stage can bypass per-resource callbacks for enabled editor plugins; for production exports, consider exporting from a temporary project copy that physically omits the addon and its autoload entry.
If the exported game needs a version, set it in that temporary copy before exporting.

## Testing

From the standalone project root with Godot 4.8 on `PATH`:

```powershell title="godot/addons/godeco-git-version/tests/run-probes.gd"
godot --headless --path godot --editor --quit
godot --headless --path godot --script res://addons/godeco-git-version/tests/run-probes.gd
```

The runner executes probes sequentially in isolated Godot processes.
A probe that runs longer than 60 seconds is terminated, reported as failed, and causes a non-zero suite result after the remaining probes finish.
