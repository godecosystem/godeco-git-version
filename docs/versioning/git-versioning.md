---
title: Git Versioning
description: Understand tags, commits, and the two project version values.
---

## How the version is resolved

The addon runs Git against the repository containing the Godot project, not the addon's repository. Tags in the form `vMAJOR.MINOR.PATCH`, such as `v1.2.3`, provide the numeric version. Commits after a tag keep that tag's numeric version and increase the distance. When no matching tag is resolved, the numeric version is `0.0.0`.

The commit hash identifies the current commit. Git's dirty indicator reflects changes to tracked files; untracked files alone do not set it.

## Numeric and display versions

| Project setting | Purpose |
| --- | --- |
| `application/config/version` | Numeric version used by Godot and platform exporters |
| `godeco/git_version/full_version` | Formatted display version, such as a version with its platform and commit |

During an editor run, these values are set in the running game without changing the editor's saved Project Settings. An export embeds both values in the exported project.

> [!NOTE]
> The numeric version does not automatically increase for commits after a tag. Use `{distance}` or `{commit}` in a display format if players need to distinguish those builds.

If Git or commit resolution fails, the addon reports an error instead of inventing a commit. See [Troubleshooting](../exports/troubleshooting.md).
