# CotEditor with whole-line copy

Personal build of [CotEditor](https://github.com/coteditor/CotEditor) with one patch:
**Copy (⌘C) and Cut (⌘X) act on the whole line when nothing is selected**, and pasting such a
copy inserts it above the current line, as in VS Code or Sublime Text. With multiple cursors
(⌘-click), each affected line is copied once. Behavior with a selection is unchanged.

The feature was proposed upstream in
[coteditor/CotEditor#2203](https://github.com/coteditor/CotEditor/issues/2203) and declined
because it departs from standard macOS text editing behavior. This fork is not affiliated with
the CotEditor project; please report problems here, not upstream.

## Branches

| Branch | Content |
|---|---|
| `build` (default) | This README, `install.sh` and the build workflow |
| `whole-line-copy` | The patch: a single commit on top of an upstream release |

## How builds are made

[`.github/workflows/build.yml`](.github/workflows/build.yml) runs daily on GitHub's
`xcode-27` runner. It takes the latest stable upstream release, cherry-picks the tip commit of
`whole-line-copy` onto it, builds the app in CotEditor's documented ad-hoc signing mode and
publishes it as a release named `<version>-wholeline`. If that release already exists, the run
does nothing.

A run can also be started by hand (Actions › Build patched CotEditor › Run workflow), with an
upstream tag such as a beta, and with *force* to rebuild an existing release after changing the
patch. Beta and RC builds are published as pre-releases.

If the patch no longer applies to a new upstream version, the run fails at
"Apply patch onto upstream tag" and GitHub sends a notification. Rebase the patch branch onto
the new tag, keep it a single commit, force-push it and run the workflow again.

## Installing

```bash
./install.sh
```

The script downloads the latest release with the GitHub CLI, checks its checksum and signature,
quits CotEditor, moves the old app to the Trash and installs the new one. It asks for the
administrator password only if the existing app is not writable (for example, the App Store
version). Pass a release tag to install a specific build, for example `./install.sh 7.3.0-beta-wholeline`.

The app is ad-hoc signed and not notarized. Downloads through a browser get quarantined and
are blocked by Gatekeeper; `gh release download` does not set the quarantine attribute.
Because every build has a different ad-hoc signature, macOS may ask after an update whether
CotEditor may access its own data. Allow it to keep your settings.

## License

CotEditor is licensed under the Apache License 2.0; see `LICENSE` on the `whole-line-copy` branch.
