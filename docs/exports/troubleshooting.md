---
title: Troubleshooting
description: Fix common Git, configuration, and export version problems.
---

## Quick diagnostic checklist

If your game shows a missing version, `0.0.0`, or an export error, find the symptom below to jump straight to the fix:

| Symptom | Likely cause | Where to look |
| --- | --- | --- |
| Error that a Git commit could not be found | Git is missing, not in `PATH`, or the repository has no commits | [Git commit cannot be found](#git-commit-cannot-be-found) |
| Numeric version is `0.0.0` | No matching `vMAJOR.MINOR.PATCH` tag exists in Git | [Version shows 0.0.0](#version-shows-000) |
| Display version is empty or missing | Plugin is disabled, lookup failed, or code reads the wrong setting | [Display version is missing](#display-version-is-missing) |
| Custom format changes do not appear | Wrong config path, missing file, or invalid format syntax | [Config changes ignored](#config-changes-ignored) |
| Old `GitVersion` scripts or autoload fail | Project still uses the older autoload name | [Upgrade from an older version](#upgrade-from-an-older-version) |

## Git commit cannot be found

If your version is missing or an export logs a Git error, check these three things:

- Git is installed on your computer and available in `PATH` so Godot can run `git`.
- Your Godot project folder is inside the Git repository you expect.
- That Git repository has at least one commit.

> [!IMPORTANT]
> The addon never invents a fake commit ID. When it cannot find a Git commit, it logs an error in Godot's Output panel and leaves the version settings unchanged.

## Version shows 0.0.0

Seeing `0.0.0` means your Git repository does not have a tag matching `vMAJOR.MINOR.PATCH` (such as `v1.0.0`) yet. Create a version tag on a release commit when you are ready for a real release number. See [Git Versioning](../versioning/git-versioning.md) for details.

## Display version is missing

- Confirm **Godeco Git Version** is enabled in **Project > Project Settings > Plugins**.
- Check Godot's **Output** panel for Git or configuration errors.
- Make sure your script reads `godeco/git_version/full_version` for the formatted label. The `application/config/version` setting holds only the numeric version.
- For an exported game, check the export output to confirm that version lookup succeeded during export.

## Config changes ignored

Open **Project > Project Settings** and check **Godecosystem > Git Version > Config Path** (`godecosystem/git_version/config_path`). Confirm that the file exists at that path and uses the `GodecoGitVersionConfig` resource type.

If the file is missing, the addon logs a warning and falls back to `res://addons/godeco_git_version/default.config.tres`. If the file is the wrong resource type, any format is empty, or a format has an unknown placeholder or unmatched `{` or `}`, the addon logs an error.

> [!NOTE]
> If both `godecosystem/git_version/config_path` and the older `godeco/git_version/config_path` setting exist, `godecosystem/git_version/config_path` is always used first.

## Upgrade from an older version

If you are upgrading a project that used the older `GitVersion` autoload name, follow these steps:

<!-- godeco:steps -->

1. **Rename the autoload**

   Open **Project > Project Settings > Autoload** and rename `GitVersion` to `GodecoGitVersion`.

2. **Update your scripts**

   Replace any references to the old `GitVersion` name, and read `godeco/git_version/full_version` from `ProjectSettings` wherever you display the formatted build label.
