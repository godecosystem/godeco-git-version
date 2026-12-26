# Godeco Git Version

Godeco Git Version is an editor plugin that registers a `GitVersion` autoload.
Its development project targets Godot 4.8.
When the game starts locally, the autoload derives the development version from Git and applies it to `ProjectSettings` inside the game process.
Projects do not need to provide runtime integration.
The autoload uses the concrete runtime script path so fresh imports do not depend on an existing UID cache during bootstrap.

## Installation

1. Copy `addons/godeco-git-version` into the project.
2. Enable **Godeco Git Version** in **Project > Project Settings > Plugins**.

## Version resolution

The addon reads the Git repository containing the host Godot project, not the addon's repository.
Version tags are optional:

- Tags named `vMAJOR.MINOR.PATCH` provide a release baseline.
- An exact clean tag becomes `MAJOR.MINOR.PATCH`.
- Later commits become `MAJOR.MINOR.PATCH-dev.N+COMMIT`.
- Without a valid version tag, the current commit becomes `0.0.0-dev+COMMIT`.
- Dirty worktrees append `.dirty` to the build metadata.
- If Git or commit information is unavailable, the addon falls back to the version already in ProjectSettings.

Stable Git tags are the persistent version source.
For local runs, the addon updates the running game process without changing the editor's ProjectSettings value.

## Exports

At export time, the plugin resolves the host project's version and temporarily sets `application/config/version` in the editor process so the exported project includes it.
After export, it restores the editor's previous value without writing the change to `project.godot`.
The exported version does not require Git or a runtime autoload.

The plugin removes its autoload from exported project settings and skips files under `res://addons/godeco-git-version/`.
Disabling the plugin also removes the autoload when it still points to the addon's runtime script.
Godot's compiled-script export stage can bypass per-resource callbacks for enabled editor plugins; for production exports, consider exporting from a temporary project copy that physically omits the addon and its autoload entry.
If exporting from a copy that omits the addon, set the version in that copy before exporting.

## Testing

From the standalone project root with Godot 4.8 on `PATH`:

```powershell title="godot/addons/godeco-git-version/tests/run-probes.gd"
godot --headless --path godot --editor --quit
godot --headless --path godot --script res://addons/godeco-git-version/tests/run-probes.gd
```

The runner executes probes sequentially in isolated Godot processes.
A probe that runs longer than 60 seconds is terminated, reported as failed, and causes a non-zero suite result after the remaining probes finish.
