# manotify sender

Make and manage senders. A sender is a small app with its own icon and name, so notifications show that icon on the left.

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/sender-gallery.png" width="420" alt="five notifications from five senders, each with its own icon on the left">

## Synopsis

```
manotify sender add <name> [--display-name <text>] (-sf <symbol> | -i <path>) [<icon-options>]
manotify sender edit <name> [--display-name <text>] [-sf <symbol> | -i <path>] [<icon-options>]
manotify sender list [-j]
manotify sender rm <name>...
```

## Description

macOS always shows the sending app's icon on the left, and doesn't let an app change it per notification. So manotify makes one app per icon: `~/Library/Application Support/manotify/senders/<name>.app`.

Each sender asks for permission once. Use one with `send -n <name>`. `send -n <name> -sf <symbol>` also creates it the first time, so `sender add` is only needed to set a display name up front.

## Commands

### sender add

Create a sender. Needs `-sf` or `-i`.

| Argument / option | Description |
|---|---|
| `<name>` | Name used with `-n`. |
| `--display-name <text>` | Name shown on notifications. Default: `<name>`. |
| `<icon-options>` | `-sf`, `-c`, `-C`, `--weight`, `--scale`, `--style`, `--palette`, `--value`, `-i`. Same as in [send](send.md#icon). |

`sender add build -sf hammer.fill -c orange`, then `-n build`:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/sender.png" width="420" alt="build done notification with an orange hammer on the left">

### sender edit

Change a sender's icon or display name. Takes the same options as `add`. A changed sender may need a moment before macOS shows the new icon.

### sender list

List sender names, one per line. `-j, --json` prints a JSON array.

### sender rm

Delete one or more senders. macOS may keep their rows in System Settings.

| Argument | Description |
|---|---|
| `<name>...` | The senders to delete. |

## Examples

```sh
manotify sender add ci -sf hammer.fill -c orange --display-name "CI Bot"
manotify sender edit ci -sf server.rack -c green
manotify sender list
manotify sender rm ci demo
```

## See also

[send](send.md#sender-and-badge) · [Senders guide](custom-icon.md)
