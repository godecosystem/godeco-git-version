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
