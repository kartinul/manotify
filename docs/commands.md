# manotify commands

Send native macOS notifications from the terminal.

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/sender-gallery.png" width="420" alt="five notifications from five senders, each with its own icon on the left">

## Synopsis

```
manotify [send] [<options>] [<title>]
manotify <command> [<options>]
manotify help [<command>]
manotify --help-all
manotify --version
```

## Description

manotify is a command-line tool inside a small hidden `.app`, because macOS only lets apps send notifications. Running `manotify` with no command runs [send](send.md).

The first send asks for permission. Don't press Ctrl-C while that prompt is up: macOS counts it as "Don't Allow". To fix it later, run [settings](settings.md).

## Commands

| Command | Description |
|---|---|
| [send](send.md) | Send a notification. The default command. |
| [list](list.md) | List pending and delivered notifications. |
| [remove](remove.md), `rm` | Remove notifications. |
| [badge](badge.md) | Set the app badge without sending a notification. |
| [sender](sender.md) | Manage senders, each with its own left icon. |
| [auth](auth.md) | Ask for notification permission. |
| [status](status.md), `doctor` | Show this app's notification settings. |
| [settings](settings.md) | Open System Settings > Notifications. |
| `help [<command>]` | Show help for a command. |

## Global options

| Option | Description |
|---|---|
| `-h, --help` | Show help. Works on every command. |
| `--version` | Print the version. |
| `--help-all` | Print every command's help in one read. |

## Exit status

| Code | Means |
|---|---|
| `0` | Success. With `send -w`: a button, reply or click. |
| `1` | Error, such as permission denied or a missing file. |
| `2` | `send -w` only: dismissed or timed out. |
| `64` | Bad usage, such as an unknown flag or a missing argument. |

## Files

| Path | What |
|---|---|
| `~/Library/Application Support/manotify/senders/<name>.app` | One app per [sender](sender.md). |

## Limits

- Needs a logged-in GUI session, so it can't send over SSH.
- `time-sensitive` and `critical` levels, critical alert sounds and communication (avatar) notifications need a paid Apple developer entitlement.
- macOS 13 or later.

## See also

[send](send.md) · [sender](sender.md) · [Troubleshooting](troubleshooting.md)
