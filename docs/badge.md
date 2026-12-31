# manotify badge

Set the app badge without sending a notification.

The badge is the red number on the sender's Dock icon. Senders aren't in the Dock by default: drag the sender app from `~/Library/Application Support/manotify/senders/` into the Dock to see it.

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/badge.png" width="120" alt="the ci sender in the Dock with a red 3 badge">

## Synopsis

```
manotify badge <count> [-n <sender>]
```

## Arguments

| Argument | Description |
|---|---|
| `<count>` | Badge number, 0 or more. `0` clears it. |

## Options

| Option | Description |
|---|---|
| `-n, --sender <name>` | Badge this [sender](sender.md) instead of manotify. |

## Examples

```sh
manotify badge 3
manotify badge 0 -n ci
```

## See also

[send](send.md#sender-and-badge) (`--badge` sets it while sending)
