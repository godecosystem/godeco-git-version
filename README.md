# Godeco Git Version

This standalone project contains the addon in [godot/addons/godeco_git_version](godot/addons/godeco_git_version/README.md).
The first addon release has not yet been published.

## Testing

The **Test and build** workflow runs on pushes and pull requests, runs the probes, and uploads an addon ZIP.

With Godot 4.8 on `PATH`, import the project and run its probes:

```powershell title="godot/addons/godeco_git_version/tests/run_probes.gd"
godot --headless --path godot --editor --quit
godot --headless --path godot --script res://addons/godeco_git_version/tests/run_probes.gd
```

## Releases

Run **Prepare release** manually on `main` to test and create a draft release; review and publish it on GitHub.
The first release is `v1.0.0`; later versions follow Conventional Commits, with other changes defaulting to a patch.
The packaged plugin is stamped with the release version without changing the source.
Resolve existing drafts or conflicting tags before preparing another release.
