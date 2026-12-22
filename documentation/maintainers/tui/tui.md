---
title: The gittuf TUI
parent: 4. gittuf for Maintainers
layout: default
nav_order: 5
permalink: /documentation/maintainers/tui
---

# The gittuf TUI

{: .experimental}

> We're working on improving the gittuf TUI, as it's a complex piece of code. If
> you encounter any issues with the TUI, we ask that you [report them] to us so
> that we can improve it.

So far, we've seen how we can edit gittuf metadata with commands, with one
command reflecting a singular operation in gittuf metadata. This can quickly
become cumbersome for repositories where frequent updates are needed or with
complex policies.

gittuf provides an alternative UI for managing gittuf metadata, called the
Terminal UI (TUI). It's a GUI, just rendered in your terminal window instead as
a discrete application window.

The gittuf TUI is navigated as any other terminal UI, using your arrow keys to
select an operation from the menu and the appropriate fields and buttons.

The TUI is capable of managing all parts of gittuf metadata. As such, after you
perform the initial repository initialization procedure with commands, we
envision that you will need only interact with the TUI (unless you prefer the
CLI).

## Launching the TUI

To invoke the gittuf TUI, run:

```
gittuf tui [-k your signing key]
```

The TUI must be run from within a Git repository that has been initialized with
gittuf. Specifying a signing key is only required if you wish to make changes to
gittuf metadata, and is not required for operations that only *view* gittuf
metadata.

The `tui` command is a top-level gittuf command and accepts the following flags:

| Flag | Description |
| --- | --- |
| `-k`, `--signing-key` | The signing key to use to sign gittuf metadata. This can be a path to an SSH key, `gpg:<fingerprint>` for GPG, or `fulcio:` for Sigstore. If omitted (or if the key cannot be loaded), the TUI starts in read-only mode. |
| `--policy-name` | The name of the policy file to make changes to. Defaults to `targets`. |
| `--target-ref` | Which policy ref should be inspected. Defaults to `policy`. |
| `--read-only` | Interact with the TUI in read-only mode, even if a signing key is available. |

For example, to edit the `targets` policy using a signing key:

```
gittuf tui -k ~/.ssh/id_ed25519
```

To browse metadata without making any changes:

```
gittuf tui --read-only
```

### Read-only mode

If you launch the TUI without a signing key, provide an invalid key, or explicitly
pass `--read-only`, the TUI runs in read-only mode. In this mode you can navigate
and view all rules, principals and other metadata, but write operations are
disabled and the corresponding menu entries are hidden. The status bar shows a
`Read-only` badge while the TUI is in this mode.

### How changes are recorded

Every change you make in the TUI is *staged* immediately against the policy
staging reference. Staged changes do not take effect until they are applied. To
apply the staged changes, use the Lifecycle screens described below (Apply
Changes) or run `gittuf policy apply` from the CLI once you exit the TUI.

## Navigating the TUI

When the TUI starts, it first shows a short loading screen while it reads the
repository and your signing key. You then land on the **Home** screen, which
offers three top-level operations:

- **Policy** — view and manage gittuf Policy.
- **Trust** — view and manage the gittuf Root of Trust.
- **Verify** — verify references and mergeability.

Each selection takes you to a submenu, and so on. A status bar at the top of the
screen always shows where you are using a breadcrumb trail, for example
`Home › Policy › Rules`, along with the current mode (`Edit Mode` or
`Read-only`). Press `esc` at any point to go back one level, and `q` to quit.

### Global keybindings

The following keys work across the TUI:

| Key | Action |
| --- | --- |
| `↑` / `↓` | Navigate up and down a menu or list. |
| `Enter` | Select the highlighted item, or submit a form. |
| `Tab` / `Shift+Tab` | Move to the next / previous field in a form. |
| `esc` | Go back / cancel the current action. |
| `h` | Toggle the help screen (which lists keybindings). |
| `v` | Toggle the **staged changes diff** overlay (see below). |
| `q` | Quit the TUI. |
| `Ctrl+C` | Quit the TUI at any time. |

In list screens, additional actions are available when you are in edit mode:

| Key | Action |
| --- | --- |
| `a` | Add a new item (rule, principal, global rule, and so on). |
| `e` | Edit the selected item (opens a prefilled form). |
| `d` | Delete the selected item (prompts for a `y`/`n` confirmation). |
| `k` / `j` | On the Rules screen, move the selected rule up or down to reorder it. |

When a form is open, `Tab`/`Shift+Tab` (or the arrow keys) move between fields
and `Enter` advances to the next field, or submits the form when you are on the
last field. Errors are shown either inline in the footer or in a dialog; press
`Enter` or `esc` to dismiss an error dialog.

### Reviewing staged changes

Because every edit is staged immediately, it can be useful to see exactly what
you have changed before applying it. Press `v` from any menu or list screen to
open the **Staged Policy & Trust Changes (Diff)** overlay. This shows a
color-coded comparison between the active policy (`refs/gittuf/policy`) and your
staged changes (`refs/gittuf/policy-staging`), grouped into added, removed, and
modified rules, global rules, and principals. Inside the overlay, use the arrow
keys (or `j`/`k`) and `Page Up`/`Page Down` to scroll, and press `esc` or `v`
again to close it.

## Managing Policy

The **Policy** section lets you view and edit the rules, principals, and
lifecycle of a policy file. The available entries depend on whether you are in
read-only or edit mode.

### Rules

The Rules screen lists all the rules defined in the current policy file, showing
each rule's name, pattern, authorized principals, and threshold.

- **Add a rule** — press `a`. You are prompted for the rule name, the rule
  pattern (the protected namespaces, comma-separated), the authorized principals
  (comma-separated IDs), and a threshold.
- **Edit a rule** — select a rule and press `e`. The form is prefilled with the
  rule's current values.
- **Delete a rule** — select a rule and press `d`, then confirm with `y`.
- **Reorder rules** — select a rule and press `k` to move it up or `j` to move it
  down. Rule order matters for evaluation, so reordering is reflected in the
  staged metadata.

### Principals

The Principals screen lists all principals (persons and standalone keys) defined
in the policy file, along with their keys, associated identities, and any custom
metadata.

When you press `a` to add a principal, the TUI first asks you to choose the kind
of principal (press the corresponding number):

1. **Add Person** — a named principal that wraps one or more keys and may carry
   associated identities (`provider::identity`) and custom metadata
   (`Key=Value`).
2. **Add Standalone Key(s)** — directly authorize one or more public keys
   (paths or key IDs, comma-separated) without wrapping them in a person.

For both kinds, the public keys field accepts a comma-separated list of paths or
key IDs. Selecting an existing person and pressing `e` opens a prefilled edit
form. Standalone keys cannot be edited in place — remove them and add them again
instead. Press `d` (then `y`) to delete the selected principal.

### Lifecycle

The Lifecycle menu groups the operations that move a policy from staged changes
to an applied, signed, and distributed state:

- **Initialize Policy** — create a new policy file. You are prompted for the
  policy/role name (defaults to `targets`).
- **Increment Version** — increment the version of the specified rule file
  metadata. This is an advanced operation that is rarely needed in normal
  workflows; the TUI warns you before proceeding.
- **Sign Policy** — sign the specified policy file.
- **Stage Changes** — stage local policy changes. Optionally provide a remote
  name to stage to that remote, or leave it blank to stage locally only.
- **Apply Changes** — apply the staged policy changes so they take effect.
  Optionally provide a remote name, or leave it blank to apply locally only.
- **Discard Changes** — discard the staged policy changes (no form is shown).
- **Pull Policy** — pull policy from a remote (defaults to `origin`).
- **Push Policy** — push policy to a remote (defaults to `origin`).

Selecting an option opens a small form for its arguments (if any); press `Enter`
to run the operation. The result is reported in the footer.

## Managing the Root of Trust

The **Trust** section lets you inspect and manage the gittuf root of trust. In
read-only mode you can view the global rules and propagation directives; write
operations for keys, the GitHub App, lifecycle, and repository/network settings
require edit mode.

### Global Rules

The Global Rules screen lists the global rules defined in the root of trust,
showing each rule's name, type, protected namespaces, and (for threshold rules)
its threshold.

- **Add a global rule** — press `a`. You are prompted for the rule name, the rule
  type (`threshold` or `block-force-pushes`), the namespaces
  (comma-separated), and a threshold (only used for `threshold` rules).
- **Edit a global rule** — select a rule and press `e` to open a prefilled form.
- **Delete a global rule** — select a rule and press `d`, then confirm with `y`.

Changes here are staged against the trust metadata; the footer reminds you to run
`gittuf trust apply` (or use the Lifecycle screen) to apply them.

### Keys and Thresholds

The **Keys & Thresholds** menu manages the root and policy keys and their
signature thresholds:

- **Add Root Key** / **Remove Root Key**
- **Add Policy Key** / **Remove Policy Key**
- **Update Root Threshold** / **Update Policy Threshold**

Each selection opens a short form for the relevant arguments.

### Propagation

The **Propagation** screen manages propagation directives, which control how
trust metadata is propagated across a network of repositories:

- **List Directives** — view all configured propagation directives.
- **Add Directive** / **Update Directive** / **Remove Directive**

### GitHub App

The **GitHub App** menu manages the trusted GitHub App used to verify
repo-native (e.g. pull request approval) attestations:

- **Add GitHub App** — add a trusted GitHub App key.
- **Remove GitHub App** — remove a trusted GitHub App.
- **Enable App Approvals** — mark GitHub App approvals as trusted.
- **Disable App Approvals** — mark GitHub App approvals as untrusted.

### Trust Lifecycle

The **Lifecycle** menu moves staged root of trust changes through the same
stage → sign → apply workflow as the policy file:

- **Stage Trust Changes** — stage trust changes for signing.
- **Sign Trust Changes** — sign the staged trust changes.
- **Apply Trust Changes** — apply the signed trust changes to the policy file.

### Repository and Network

The **Repo/Network** menu manages the repository's place within a network of
gittuf-protected repositories:

- **Add Controller Repository** — designate a controller repository.
- **Add Network Repository** — add another repository to the network.
- **Set Repository Location** — set this repository's canonical location.
- **Make Controller** — mark this repository as a controller.

## Verifying

The **Verify** section runs gittuf's verification routines and streams the
detailed, color-coded log output into a scrollable viewport while the operation
runs. You can scroll the log with the arrow keys and return to the Verify menu
when verification finishes.

- **Verify Reference** — verify a specific reference (for example
  `refs/heads/main`) against the gittuf policies. You are prompted for the
  target reference.
- **Verify Mergeability** — check whether a feature branch can be merged into a
  base branch. You are prompted for both the feature branch and the base branch.
- **Verify Network** — verify the state of the network of repositories.

A successful verification is reported in the footer. Note that a mergeability
check that succeeds may still report that the merge must be performed by an
authorized user who signs the merge's RSL entry; gittuf communicates this
directly in the result message.

## Tips

- Use the help screen (`h`) whenever you need a reminder of the keybindings for
  the screen you're on.
- Press `v` before applying to double-check exactly what you're about to commit.
- The TUI covers every metadata operation, so once a repository is initialized you
  can manage gittuf entirely from here if you prefer not to remember individual
  CLI commands.

## Next: Writing your own gittuf Policy

Now that we've seen how to manage gittuf metadata, let's look at how to
formulate a policy for your own repository in [Writing your own gittuf Policy].

[Writing your own gittuf Policy]: /documentation/maintainers/policy/own
[report them]: https://github.com/gittuf/gittuf/issues/new
