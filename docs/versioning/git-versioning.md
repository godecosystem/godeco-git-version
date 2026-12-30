---
title: Git Versioning
description: Understand how Git tags, commits, and file changes become your game's version.
---

## How versions are built

Keeping track of which build a player or tester is running gets messy when you export test builds between releases. With Godeco Git Version, you mark each release once in Git and let the addon label every build after it automatically.

The addon always reads the Git repository that contains your Godot project, not the addon's own repository. Here is how each piece of Git information works:

- **Version tag (`vMAJOR.MINOR.PATCH`)**: A named bookmark you place on a release commit in Git, such as `v1.2.3`. The addon uses the latest matching tag for your numeric version (`1.2.3`).
- **Commit ID**: The short code Git gives to your current saved change, such as `fd1afde`. Every new commit gets its own ID, so you can always trace a build back to the exact code that produced it.
- **Commit distance**: The number of commits made since the latest matching version tag. Right on a tagged commit, the distance is `0`.
- **Dirty indicator**: Marks builds made while tracked files have uncommitted edits. Brand-new files that Git is not tracking yet do not make the project dirty.

> [!NOTE]
> If your repository has no tag matching `vMAJOR.MINOR.PATCH`, the addon falls back to `0.0.0` for the numeric version and still includes your current commit ID.

## Where versions are stored

Godot and platform stores expect a simple numeric version, while players and testers often benefit from extra build details. The addon stores both values in separate Project Settings:

| Project setting | What it holds | Example |
| --- | --- | --- |
| `application/config/version` | Numeric version used by Godot and platform exporters | `1.2.3` |
| `godeco/git_version/full_version` | Formatted display label for your game's UI and logs | `1.2.3-windows[editor]+fd1afde` |

When you run the project from the editor, the addon sets both values in memory for that run without changing your saved `project.godot` file. When you export your game, both values are baked into the exported project.

> [!TIP]
> Making new commits after a tag does not automatically increase the numeric version in `application/config/version`. Include `{distance}` or `{commit}` in your display format if testers need to tell builds between releases apart.

## If Git cannot find a commit

> [!WARNING]
> If Git is unavailable or your repository has no commits yet, the addon logs an error instead of inventing a fake commit ID.

For step-by-step fixes, see [Troubleshooting](../exports/troubleshooting.md).
