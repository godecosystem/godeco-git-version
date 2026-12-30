# Godeco Git Version

Godeco Git Version derives project versions from the host project's Git repository.
It supports Godot 4.8 and provides configurable display formats for editor runs, debug exports, and release exports.

## Installation

1. Copy `addons/godeco_git_version` into the project.
2. Enable **Godeco Git Version** in **Project > Project Settings > Plugins**.
3. Optionally, copy `addons/godeco_git_version/default.config.tres` to `res://godeco_git_version.config.tres` and edit its formats in the Inspector.
   To use another location, set **Godecosystem > Git Version > Config Path** in Project Settings.
   If the configured resource is missing, the addon warns and uses its bundled defaults.

The plugin installs the `GodecoGitVersion` autoload. When upgrading an existing project, rename its old `GitVersion` autoload to `GodecoGitVersion` and update script references.

Existing `godeco/git_version/config_path` values remain supported when the new setting is absent; `godecosystem/git_version/config_path` takes precedence when both exist.

The resource has three format fields:

| Field | Default | Example |
| --- | --- | --- |
| Editor Format | `{version}-{platform}[editor]+{commit}{dirty}` | `1.2.3-windows[editor]+fd1afde` |
| Debug Format | `{version}-{platform}[debug]+{commit}{dirty}` | `1.2.3-windows[debug]+fd1afde` |
| Release Format | `{version}-{platform}+{commit}` | `1.2.3-windows+fd1afde` |

Available placeholders are `{version}` for the numeric Git tag, `{commit}` for the abbreviated commit hash, `{platform}` for the target platform, `{distance}` for commits since the tag, and `{dirty}` for `.dirty` when tracked files have changed, or an empty string otherwise.
Editor runs use the host platform; exports use the target platform.
Unknown placeholders and invalid configuration resources are reported as errors.
Formats are display strings and are not automatically validated as semantic versions.

## Version resolution

The addon reads the Git repository containing the host Godot project, not the addon's repository.
Tags named `vMAJOR.MINOR.PATCH` provide the numeric version.
Commits after a tag use that tag's version as their baseline.
Without a matching tag, the numeric version is `0.0.0`.
Release exports warn if the project is untagged, has commits after its tag, or has tracked changes.
Git must be available to resolve the commit; resolution failures are reported rather than inventing a commit.

The numeric version is stored in `application/config/version`, which Godot and platform exporters require.
The formatted display version is stored separately and can be read in both editor runs and exports:

```gdscript
var display_version: String = ProjectSettings.get_setting("godeco/git_version/full_version")
```

Code that previously displayed `application/config/version` should use the full version setting if it needs the build label or commit.
Local runs update the running game process without changing the editor's Project Settings.

## Exports

The export plugin resolves the numeric and display versions and temporarily updates Project Settings so both values are embedded in the exported project.
After export, it restores the editor's previous settings without writing them to `project.godot`.
Exported games do not need Git or the config resource to read the embedded values.

Godot's export-plugin callback cannot cancel an export.
If Git or configuration resolution fails, the addon reports an error and does not replace the version settings, but Godot may still produce an export.
Release automation should treat such errors as failures.

The plugin removes its autoload from exported project settings and skips the config resource and files under `res://addons/godeco_git_version/`.
Disabling the plugin also removes the autoload when it still points to the addon's runtime script.
Godot's compiled-script export stage can bypass per-resource callbacks for enabled editor plugins; for production exports, consider exporting from a temporary project copy that physically omits the addon and its autoload entry.
If exporting from a copy that omits the addon, set both version settings in that copy before exporting.

## Testing

From the standalone project root with Godot 4.8 on `PATH`:

```powershell title="godot/addons/godeco_git_version/tests/run_probes.gd"
godot --headless --path godot --editor --quit
godot --headless --path godot --script res://addons/godeco_git_version/tests/run_probes.gd
```

The runner executes probes sequentially in isolated Godot processes.
A probe that runs longer than 60 seconds is terminated, reported as failed, and causes a non-zero suite result after the remaining probes finish.
