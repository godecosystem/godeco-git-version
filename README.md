## Godeco Git Version

Updating a version number by hand before every playtest or export is easy to forget, and when a tester sends a screenshot or bug report, it can be hard to tell which build they were running. **Godeco Git Version** reads your **Godot 4.8** project's Git history and automatically fills in version information for editor runs and exported builds—so every playtest and release knows exactly where it came from.

> [!NOTE]
> Players never need Git installed on their computers. When you export your game, Godeco Git Version bakes the version values directly into the exported project settings.

## Why choose Godeco Git Version

- **Two version values automatically**: Sets `application/config/version` to a clean numeric version (for Godot and platform stores) and `godeco/git_version/full_version` to a customizable display label for your in-game UI and logs.
- **Separate formats for editor, debug, and release**: Customize `editor_format`, `debug_format`, and `release_format` in `GodecoGitVersionConfig` using `{version}`, `{commit}`, `{platform}`, `{distance}`, and `{dirty}` placeholders.
- **Zero manual version bumps**: Reads `vMAJOR.MINOR.PATCH` tags, commit hashes, commit distance, and uncommitted file changes straight from your project's Git repository.
- **Safe editor workflow**: Updates settings in memory during editor runs without dirtying your `project.godot` file.

## Quick example

Read the formatted build label anywhere in your game—for example, on a title-screen `Label`:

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

## Quick installation

<!-- godeco:steps -->

1. **Copy the addon into your project**

   Download a release ZIP or copy `godot/addons/godeco_git_version` into your project at `res://addons/godeco_git_version`.

2. **Enable the plugin in Godot 4.8**

   Open **Project > Project Settings > Plugins** and enable **Godeco Git Version**. This registers the `GodecoGitVersion` autoload, enables the export helper, and adds the `godecosystem/git_version/config_path` Project Setting.

3. **Create your configuration file**

   Create a `GodecoGitVersionConfig` resource at `res://godeco_git_version.config.tres` (or copy `res://addons/godeco_git_version/default.config.tres` there) to customize your display formats.

## Documentation

Read the full guides on the [Godecosystem documentation site](https://godecosystem.github.io/godecosystem/docs/git-version), or browse them in this repository:

- [Introduction](docs/getting-started/introduction.md) — what the addon does and what you need before starting.
- [Quick Start](docs/getting-started/quick-start.md) — install the addon and display your version in-game.
- [Git Versioning](docs/versioning/git-versioning.md) — how Git tags, commits, and file changes become version numbers.
- [Version Formats](docs/versioning/formats.md) — customize build labels for editor, debug, and release builds.
- [Exporting](docs/exports/exporting.md) — what happens during export and how to make clean production builds.
- [Troubleshooting](docs/exports/troubleshooting.md) — fix common Git, configuration, and upgrade issues.
- [Packaged addon README](godot/addons/godeco_git_version/README.md) — quick reference for settings and placeholders.

## Test the addon

This standalone Godot 4.8 repository holds the addon source in `godot/addons/godeco_git_version` and its user guides in `docs/`.

The **Test and build** workflow runs the addon checks on pushes and pull requests, then uploads a packaged addon ZIP.

To run the same checks on your computer, install **Godot 4.8** and make sure `godot` is available on `PATH`. Then, from the repository root, import the project and run the probes:

```powershell
godot --headless --path godot --editor --quit
godot --headless --path godot --script res://addons/godeco_git_version/tests/run_probes.gd
```

## Prepare a release

Run the **Prepare release** workflow manually on the `main` branch to run the checks and create a draft GitHub release. Review the draft and publish it on GitHub when ready.

- The first release is `v1.0.0`.
- Later release numbers are chosen automatically from commit messages that follow Conventional Commits. Commits without a release type default to a patch bump.
- The workflow writes the release number into the packaged addon without modifying the source project.

> [!NOTE]
> Before preparing a new release, publish or delete any existing draft releases and resolve any conflicting Git tags.

## Part of Godecosystem

Godeco Git Version is part of the [Godecosystem](https://github.com/godecosystem) suite of Godot 4.8 addons: [Commands](https://github.com/godecosystem/godeco-commands), [Git Version](https://github.com/godecosystem/godeco-git-version), [Router](https://github.com/godecosystem/godeco-router), [Settings](https://github.com/godecosystem/godeco-settings), and [UI](https://github.com/godecosystem/godeco-ui).
