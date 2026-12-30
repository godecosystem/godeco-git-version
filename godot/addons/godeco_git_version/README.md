## Godeco Git Version

Updating a version number by hand before every playtest or export is easy to forget, and without a build label it is hard to tell which build a tester was running. Godeco Git Version reads your Godot 4.8 project's Git history and automatically sets both a numeric version and a customizable display label when you run from the editor or export a debug or release build.

> [!IMPORTANT]
> Git must be installed and available on the computer where you run the Godot editor or export builds, and your project must be inside a Git repository with at least one commit. Exported games read their baked-in version values and do not need Git on players' computers.

## Install the addon

<!-- godeco:steps -->

1. **Copy the addon into your project**

   Copy the `addons/godeco_git_version` folder into your project's `addons` folder.

2. **Enable the plugin**

   In Godot, open **Project > Project Settings > Plugins** and enable **Godeco Git Version**.

   Enabling the plugin adds a `GodecoGitVersion` autoload (a script Godot starts automatically when your game runs), registers the addon's export helper, and adds the `godecosystem/git_version/config_path` Project Setting.

3. **Create your configuration file**

   Create a new `GodecoGitVersionConfig` resource at `res://godeco_git_version.config.tres` (or copy `res://addons/godeco_git_version/default.config.tres` there) and open it in the Inspector to review or customize your display formats.

   To store the config file in a different folder, open **Project > Project Settings** and set **Godecosystem > Git Version > Config Path** (`godecosystem/git_version/config_path`) to the new path.

> [!NOTE]
> If the configured resource is missing, the addon logs a warning and falls back to its bundled default (`res://addons/godeco_git_version/default.config.tres`). The older `godeco/git_version/config_path` setting still works as a fallback, while `godecosystem/git_version/config_path` is used first when both exist. When upgrading an older project, rename the old `GitVersion` autoload to `GodecoGitVersion` and update scripts that used the old name.

## Choose display formats

The `GodecoGitVersionConfig` resource has three display format fields:

| Field | Used when | Default | Example |
| --- | --- | --- | --- |
| `editor_format` | Running from the editor | `{version}-{platform}[editor]+{commit}{dirty}` | `1.2.3-windows[editor]+fd1afde` |
| `debug_format` | Exporting a debug build | `{version}-{platform}[debug]+{commit}{dirty}` | `1.2.3-windows[debug]+fd1afde` |
| `release_format` | Exporting a release build | `{version}-{platform}+{commit}` | `1.2.3-windows+fd1afde` |

Use these placeholders inside any format:

| Placeholder | Replaced with |
| --- | --- |
| `{version}` | Numeric version from the latest `vMAJOR.MINOR.PATCH` tag, or `0.0.0` |
| `{commit}` | Short Git commit ID |
| `{platform}` | Your computer's platform in the editor, or the target platform during export |
| `{distance}` | Number of commits since the latest matching version tag |
| `{dirty}` | `.dirty` when tracked files have uncommitted edits, otherwise empty |

Formats are plain display text—the addon does not check whether the result follows Semantic Versioning rules. An empty format, an unknown or malformed placeholder, or an invalid configuration resource logs an error.

## Read the version in your game

The addon reads the Git repository that contains your Godot project, not the addon's own repository. A Git tag named `vMAJOR.MINOR.PATCH` (such as `v1.2.3`) sets the numeric version. New commits after that tag keep the same numeric version and increase the commit distance. If no matching tag exists yet, the numeric version falls back to `0.0.0`.

The addon stores the two values in separate Project Settings:

| Project setting | What it holds |
| --- | --- |
| `application/config/version` | Numeric version used by Godot and platform exporters |
| `godeco/git_version/full_version` | Formatted display label for your game's UI and logs |

To show the display label on a `Label` node in your game, attach a script like this:

```gdscript title="version_label.gd"
extends Label


func _ready() -> void:
	var display_version: Variant = ProjectSettings.get_setting("godeco/git_version/full_version", "")
	if display_version is String and not display_version.is_empty():
		text = display_version
	else:
		text = "Version unavailable"
		push_warning("The Git display version is unavailable.")
```

When you run from the editor, both settings are updated in memory for that run without changing your saved `project.godot` file. If Git cannot find a commit, the addon logs an error instead of inventing one.

## Export your game

During an export, the plugin temporarily updates both Project Settings so Godot bakes them into the exported game, removes its `GodecoGitVersion` autoload from the exported settings, and skips the addon's files and your configuration resource. When the export finishes, it restores your editor's original settings without saving changes to `project.godot`. Disabling the plugin also removes the autoload if it still points to the addon's runtime script.

Release exports log a warning if your repository has no matching version tag, has commits after the latest tag, or has uncommitted edits in tracked files.

> [!WARNING]
> Godot does not let an export plugin cancel an export. If Git or configuration lookup fails, the addon logs an error and leaves the version settings unchanged, but Godot may still finish creating an export. Treat these errors as failures in automated release pipelines.

For production exports, Godot's script-export step may ignore the plugin's skip rules while the editor plugin is enabled. To guarantee that zero addon files ship in a production build, export from a temporary copy of your project:

<!-- godeco:steps -->

1. **Copy your project to a temporary folder**

   Make a separate copy of your Godot project so your main working folder stays untouched.

2. **Remove the addon and its autoload**

   Delete `addons/godeco_git_version` from the copy and remove the `GodecoGitVersion` entry from **Project > Project Settings > Autoload**.

3. **Set the version values in Project Settings**

   Set both `application/config/version` and `godeco/git_version/full_version` in the temporary copy's Project Settings.

4. **Export from the temporary copy**

   Run your production export from the cleaned copy, then delete the temporary folder.

## Run the addon checks

If you have the standalone addon project and Godot 4.8 installed, make sure `godot` is available in `PATH`. Open a terminal in the project root, import the project, and run the probes:

```powershell
godot --headless --path godot --editor --quit
godot --headless --path godot --script res://addons/godeco_git_version/tests/run_probes.gd
```

The runner starts each check in a separate Godot process and runs them in order. Any check that takes longer than 60 seconds is stopped and marked as failed. After the remaining checks finish, the runner exits with a failure status if any check failed.
