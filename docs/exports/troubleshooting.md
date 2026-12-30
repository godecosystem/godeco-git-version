---
title: Troubleshooting
description: Resolve common configuration and Git version problems.
---

## The addon cannot resolve a commit

Check that Git is available to Godot, that the project is inside the intended Git repository, and that the repository has a commit. The addon reports a resolution error if it cannot identify one.

## The display version is missing

Enable the plugin and check the Godot output for Git or configuration errors. For an export, verify that version resolution succeeded during export. Read `godeco/git_version/full_version` for the formatted value; `application/config/version` contains only the numeric version.

## The configuration is not being used

Check **Godecosystem > Git Version > Config Path**. A missing resource causes a warning and uses the bundled default. An invalid resource or an empty or malformed format produces an error. When both config path settings exist, `godecosystem/git_version/config_path` takes precedence over the legacy `godeco/git_version/config_path`.

## Upgrading from an older addon

Rename the old `GitVersion` autoload to `GodecoGitVersion` and update any script references. Code that needs the formatted display version should read `godeco/git_version/full_version`.
