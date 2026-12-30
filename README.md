## Godeco Git Version

Updating version numbers by hand before every playtest or export is easy to forget. Godeco Git Version reads your Godot project's Git history and automatically fills in version information for editor runs and exported builds, so you can always tell which release or commit a build came from.

This standalone Godot 4.8 project holds the addon source in [`godot/addons/godeco_git_version`](godot/addons/godeco_git_version/README.md) and its user guides in [`docs/`](docs/getting-started/introduction.md). The first addon release has not been published yet.

## Documentation

- [Introduction](docs/getting-started/introduction.md) — what the addon does and what you need before starting.
- [Quick Start](docs/getting-started/quick-start.md) — install the addon and display your version in-game.
- [Git Versioning](docs/versioning/git-versioning.md) — how Git tags, commits, and file changes become version numbers.
- [Version Formats](docs/versioning/formats.md) — customize build labels for editor, debug, and release builds.
- [Exporting](docs/exports/exporting.md) — what happens during export and how to make clean production builds.
- [Troubleshooting](docs/exports/troubleshooting.md) — fix common Git, configuration, and upgrade issues.

## Test the addon

The **Test and build** workflow runs the addon checks on pushes and pull requests, then uploads a packaged addon ZIP.

To run the same checks on your computer, install **Godot 4.8** and make sure `godot` is available in `PATH`. Then, from this folder, import the project and run the probes:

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
