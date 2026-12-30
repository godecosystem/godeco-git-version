---
title: Exporting
description: Embed Git-derived versions in exported games.
---

When exporting, Godeco Git Version resolves the current Git information and temporarily sets both the numeric and display version in Project Settings. Godot embeds those values in the export, and the plugin restores the editor's previous settings afterward.

The exported game can read `godeco/git_version/full_version` without Git or the configuration resource. The export plugin removes its autoload entry and skips the addon and configured resource during export.

Release exports warn if the project has no resolved version tag, has commits after the tag, or has tracked changes.

> [!WARNING]
> Godot's export callback cannot cancel an export. If version resolution fails, the addon reports an error and does not replace the version settings, but Godot may still produce an export. Treat these errors as failures in release automation.

For production, Godot's compiled-script export stage can bypass per-resource exclusion callbacks for enabled editor plugins. Consider exporting from a temporary project copy that physically omits the addon and its autoload entry. If doing so, set **both** `application/config/version` and `godeco/git_version/full_version` in the copy before exporting.
