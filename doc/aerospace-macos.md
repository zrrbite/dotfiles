# AeroSpace on macOS

How the tiling setup works on macOS, and the things that will confuse you at
least once. Keybinds mirror [GlazeWM on Windows](glazewm.md) — same `hjkl`,
same chords — under a different modifier, so the letters carry between the
two. [Hyprland on Linux](hyprland.md) shares the `hjkl` half but uses `SUPER` as
its modifier, because `ctrl-alt-shift` there is taken by the dk/us keyboard-layout
switcher.

Config lives in `aerospace/.config/aerospace/aerospace.toml`.

## The modifier is Control+Option (⌃⌥)

Every binding below uses `ctrl-alt`: **Control and Option (⌥) together**. It
used to be Option alone, like GlazeWM, but on the Danish layout Option types
`[ ] { } | \` (⌥ 8, ⌥ 9, ⌥⇧ 8/9, ⌥ i, ⌥⇧ 7), and AeroSpace's bindings are
global: they switched workspaces instead of typing the character, in every
app. Control+Option plus a key types nothing on a Mac, so nothing collides.
On an external PC keyboard the physical `Alt` maps to Option by default
(remappable under System Settings → Keyboard → Keyboard Shortcuts → Modifier
Keys).

## What actually runs

Three processes, started two ways:

| Process | What it does | How it starts |
|---|---|---|
| AeroSpace | Tiles windows, owns the keybinds | `start-at-login = true` |
| sketchybar | Status bar | AeroSpace `after-startup-command` |
| borders | 5pt rounded border: cyan on the active window, grey on the rest | AeroSpace `after-startup-command` |
| AutoRaise | Focus follows the mouse (see below) | launchd service (`brew services`) |

See [status-bar-theming.md](status-bar-theming.md) for the bar itself.

## Keybindings

### Focus and move

| Key | Action |
|---|---|
| `ctrl-alt` + `h/j/k/l` | Focus left / down / up / right |
| `ctrl-alt-shift` + `h/j/k/l` | Move the focused window in that direction |
| `ctrl-alt-tab` | Cycle to the next window in the workspace |
| `ctrl-alt-shift-tab` | Cycle to the previous window |

Two ways to change focus. The `hjkl` bindings are **directional** — with two
windows side by side, `ctrl-alt-l` and `ctrl-alt-h` move between them. `ctrl-alt-tab` instead
walks every window in the workspace in tree order (`focus dfs-next`), which is
easier when you have several windows and do not want to think about where they
sit.

Neither wraps into other workspaces; use `ctrl-alt-1`–`ctrl-alt-9` or `ctrl-alt-s`/`ctrl-alt-a` for
that.

### Workspaces

| Key | Action |
|---|---|
| `ctrl-alt` + `1`–`9` | Switch to workspace N |
| `ctrl-alt-shift` + `1`–`9` | Move window to workspace N **and follow it** |
| Caps Lock + `1`–`9` | The same as `ctrl-alt` + `1`–`9`: Karabiner sends it |
| Caps Lock + `shift` + `1`–`9` | The same as `ctrl-alt-shift` + `1`–`9` |
| `ctrl-alt-s` / `ctrl-alt-a` | Next / previous workspace |
| `ctrl-alt-d` | Back and forth between the last two |
| `ctrl-alt-shift-a` / `ctrl-alt-shift-f` | Move the whole workspace to the previous / next monitor |

### Layout

| Key | Action |
|---|---|
| `ctrl-alt-v` | Toggle tiling direction: tiles horizontal ↔ vertical |
| `ctrl-alt-f` | Toggle fullscreen |
| `ctrl-alt-shift-space` | Toggle floating / tiling |

### Windows and session

| Key | Action |
|---|---|
| `ctrl-alt-enter` | New Ghostty window, in the Ghostty that's running (AppleScript; the first press asks to let AeroSpace control Ghostty). Starts Ghostty if it isn't running, or a separate copy if that was refused |
| `ctrl-alt-shift-q` | Close the focused window |
| `ctrl-alt-shift-r` | Reload the config |
| `ctrl-alt-shift-v` | Clipboard history (Raycast's), like `Super+Shift+V` on Hyprland |

### Resizing

Either nudge directly, or enter a mode and stay there:

| Key | Action |
|---|---|
| `ctrl-alt-u` / `ctrl-alt-p` | Width −50 / +50 |
| `ctrl-alt-i` / `ctrl-alt-o` | Height −50 / +50 |
| `ctrl-alt-r` | Enter resize mode |

In resize mode, `h`/`l` change width, `j`/`k` change height, and `esc` or
`enter` returns to main mode. While it's on, sketchybar shows a yellow
**RESIZE** pill after the workspaces (yellow like tmux's prefix pill: a key
layer is armed). Nothing else is bound there, so if the keyboard seems dead,
look for the pill and press escape.

## Layouts, and the trap in them

AeroSpace has two layout algorithms, each with a horizontal and a vertical
orientation. The config defaults to `tiles` with `auto` orientation, which
picks horizontal on a display wider than it is tall.

- **tiles** — i3 style. Windows split the space and never overlap.
- **accordion** — windows stack, with only the focused one expanded.

**Accordion is the one that will confuse you.** It looks exactly like a broken
tiling layout: another window sits "beneath" the focused one and you can still
focus it, and resizing appears to make the focused window fill the screen. It is
easy to land in without meaning to — collapsing many windows into one workspace
can leave a nested container in accordion.

The fix is `ctrl-alt-v`, or from a shell:

```bash
aerospace layout tiles horizontal
```

Note that `aerospace layout horizontal` alone is **not** enough: accordion has
horizontal and vertical variants too, so setting only the orientation leaves you
in accordion. Change the layout, not just the direction.

`layout` exits **1 when the change is a no-op** — that is, when you are already
in the requested layout — and 0 when it actually changed something. An exit of 1
with no error message means there was nothing to do, not that the command
failed.

`fullscreen` does **not** behave the same way, despite the similarity: a no-op
`aerospace fullscreen off` exits **0** and prints "Already not fullscreen". Only
with `--fail-if-noop` does it exit 1. So use the flag whenever you intend to read
the exit code.

Either way, read `$?` directly. Piping the command into anything gives you the
pipeline's exit code instead of AeroSpace's — an easy way to convince yourself a
command succeeded when it did nothing.

`ctrl-alt-f` fullscreen produces a similar "the other window vanished" impression.
`aerospace fullscreen off --fail-if-noop` tells you which it was: exit 0 means
the window really was fullscreen and has been un-fullscreened, exit 1 means it
was not. Check `$?` directly rather than through a pipe, or you will read the
exit code of the last command in the pipeline instead.

If the tree itself is tangled, flatten it:

```bash
aerospace flatten-workspace-tree     # applies to the focused workspace
```

## Where apps open

`[[on-window-detected]]` rules at the end of `aerospace.toml`, matching
Hyprland's window rules on Arch:

| App | Goes to |
|---|---|
| Google Chrome | workspace 2 |
| Discord, Slack, WhatsApp, Telegram, DeltaChat, Messages | workspace 3 |
| System Settings, Calculator, PrivadoVPN, Steam, Battle.net | floating, where it opens |

Every new window of these apps goes there, including one opened while you're
on another workspace. To add an app, find its id with `aerospace list-apps`
and copy a block; `aerospace reload-config` applies it to windows opened from
then on.

## Restarting loses your window placement

AeroSpace has **no session persistence**. Restarting it re-detects every window
and drops them all onto the focused workspace; your arrangement across
workspaces is gone. There is also no `restart` subcommand — only
`reload-config`, which re-reads the config but does not re-run
`after-startup-command`.

The rules in "Where apps open" run at startup too, so the browser and chat
apps go back to 2 and 3; everything else collapses. So capture the layout
before restarting:

```bash
aerospace list-windows --all --format '%{window-id} %{workspace}' > /tmp/layout
```

and put it back afterwards:

```bash
while read -r id ws; do
    aerospace move-node-to-workspace --window-id "$id" "$ws"
done < /tmp/layout
```

A full restart, when you need one:

```bash
killall AeroSpace && open -a AeroSpace
```

sketchybar and borders detect a running instance and will not duplicate when
`after-startup-command` fires again.

Expect to run `flatten-workspace-tree` afterwards — unwinding the collapse tends
to leave nested containers behind.

## Focus follows mouse

AutoRaise does it (`autoraise/.config/AutoRaise/config`), as a launchd
service. Hold Control to pause it.

AeroSpace has its own since 0.21, `focus-follows-mouse.enabled`, and it did
the job from 2026-10-12 to 2026-12-30. It's off again because it closes
popups. When the mouse enters a popup (a browser extension's, a menu-bar
app's panel), it focuses the managed window underneath, and the popup closes
as its app loses focus. Its only option is `enabled`, so no app can be
excluded, and `on-window-detected` can't float a popup it never sees. Reported
as [discussion #2328](https://github.com/nikitabobko/AeroSpace/discussions/2328),
unanswered as of 0.22. AutoRaise focuses the window actually under the mouse.
Keep AeroSpace's off while AutoRaise runs: two of them fight over focus.

The price of AutoRaise is a service, a config file and an Accessibility
grant again after every upgrade (macOS ties it to the binary).
`scripts/update.sh` restarts AutoRaise after upgrading it and says so;
`scripts/macos-permissions.sh --check` reads AutoRaise's log to tell whether
the grant works.

Next to it, `aerospace.toml` contains:

```toml
on-focus-changed = ['move-mouse window-lazy-center']
```

That is the **opposite** direction — mouse follows focus — and it must stay.
It warps the cursor onto whatever window you focus by keyboard. Without it the
cursor would still be sitting over the *previous* window, and AutoRaise would
immediately take focus straight back.

## Gaps

```toml
inner.horizontal = 20    inner.vertical = 20
outer.left = 12          outer.right = 12        outer.bottom = 12
outer.top = 44
```

`outer.top` is not arbitrary: it is the 32pt sketchybar height plus the same
12pt margin used on the other three sides. Change the bar height and this has to
change with it, or windows will sit under the bar or float below it.

## Useful commands

```bash
aerospace list-windows --all          # every window, with workspace
aerospace list-windows --focused      # just the focused one
aerospace list-workspaces --focused   # which workspace am I on
aerospace list-workspaces --monitor all --empty no   # workspaces in use
aerospace reload-config               # after editing the toml
aerospace move-node-to-workspace --window-id <id> <ws>
```

One caveat on introspection: `aerospace config --get` only resolves `mode.*`
keys in 0.20.3. Every root-level key — `gaps`, `after-startup-command`,
`on-focus-changed`, even `start-at-login` — returns "No value at key token" even
though the setting is live. To check what the config actually says, parse the
file:

```bash
python3 -c "import tomllib; print(tomllib.load(open('$HOME/.config/aerospace/aerospace.toml','rb')))"
```

`tomllib` needs Python 3.11+. macOS itself ships 3.9.6 and nothing in
`install_darwin.sh` installs a newer one, so on a machine set up purely from
this repo that command fails with `ModuleNotFoundError`. Either `brew install
python` or just read the file — it is short, and `grep` answers most questions:

```bash
grep -n 'ctrl-alt-tab\|after-startup\|outer.top' ~/.config/aerospace/aerospace.toml
```
