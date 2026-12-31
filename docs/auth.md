# manotify auth

Ask for notification permission without sending anything.

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/allow.webp" width="400" alt="macOS asking to allow notifications, then Allow picked from Options">

## Synopsis

```
manotify auth [--provisional]
```

## Description

Shows macOS's permission prompt. [send](send.md) asks on its own the first time, so this is only needed to ask ahead of time, such as in an install script.

## Options

| Option | Description |
|---|---|
| `--provisional` | Skip the prompt. Notifications are delivered quietly to Notification Center until the user chooses. |

## See also

[status](status.md) · [settings](settings.md) · [Troubleshooting](troubleshooting.md)
