---
title: Exporting
description: Bake Git-based version numbers into exported Godot builds.
---

## What happens during export

You should not have to remember to update Project Settings before exporting, and players should not need Git installed to see your game's version. Godeco Git Version includes a Godot export plugin (an editor helper that runs automatically whenever you export) to handle this for you.

During an export, the plugin:

- Reads your project's Git history and temporarily sets `application/config/version` and `godeco/git_version/full_version` so Godot bakes both values into the exported game.
- Removes the `GodecoGitVersion` autoload (the script that runs automatically in the editor) from the exported project settings.
- Skips the addon's files and your configuration resource so they are not needed by the exported game.
- Restores your editor's original Project Settings as soon as the export finishes, without saving changes to `project.godot`.

> [!NOTE]
> Your exported game reads `godeco/git_version/full_version` directly from its baked-in Project Settings. Players do not need Git or your configuration file installed.

## Release export warnings

When you export a release build, the addon checks that your Git repository is in a clean release state and logs a warning in Godot's Output panel if:

- There is no matching `vMAJOR.MINOR.PATCH` tag (it uses `0.0.0`).
- There are extra commits after the latest matching version tag.
- Tracked files have uncommitted changes.

> [!WARNING]
> Godot does not let an export plugin cancel an export. If Git lookup or configuration loading fails, the addon logs an error and leaves the version settings unchanged, but Godot may still finish creating the exported files. Treat these errors as failed builds in automated release pipelines.

## Clean production exports

> [!IMPORTANT]
> While the editor plugin is enabled, Godot's script-export step may ignore the plugin's skip rules and still package addon scripts. To guarantee that zero addon files ship in a production build, export from a temporary copy of your project.

<!-- godeco:steps -->

1. **Copy your project to a temporary folder**

   Make a separate copy of your Godot project so your main working folder stays untouched.

2. **Remove the addon and its autoload**

   Delete `addons/godeco_git_version` from the temporary copy, then open **Project > Project Settings > Autoload** in that copy and remove the `GodecoGitVersion` entry.

3. **Set the version values in Project Settings**

   In the temporary copy's Project Settings, set both `application/config/version` and `godeco/git_version/full_version` to the values you want for this release.

4. **Export from the temporary copy**

   Run your production export from the cleaned copy, then delete the temporary folder when the export finishes.
