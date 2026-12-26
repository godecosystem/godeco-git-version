# Godeco Git Version

This standalone project contains the addon in [godot/addons/godeco-git-version](godot/addons/godeco-git-version/README.md).
The first addon release has not yet been published.

## Testing

The **Test and build** workflow runs on pushes and pull requests, runs the probes, and uploads an addon ZIP.

With Godot 4.8 on `PATH`, import the project and run its probes:

```powershell title="godot/addons/godeco-git-version/tests/run-probes.gd"
godot --headless --path godot --editor --quit
godot --headless --path godot --script res://addons/godeco-git-version/tests/run-probes.gd
```
