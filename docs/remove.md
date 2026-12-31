# manotify remove

Remove notifications. Alias: `rm`.

## Synopsis

```
manotify remove <id>... [-n <sender>]
manotify remove --all [--pending | --delivered] [-n <sender>]
```

## Description

Removes the notifications with the given IDs, or every one in scope with `--all`. Pending ones are unscheduled; delivered ones disappear from Notification Center.

Get IDs from [list](list.md), or set your own with `send -I`.

## Arguments

| Argument | Description |
|---|---|
| `<id>...` | IDs to remove. |

## Options

| Option | Description |
|---|---|
| `--pending` | Only scheduled notifications. |
| `--delivered` | Only delivered notifications. |
| `--all` | Remove everything in scope. |
| `-n, --sender <name>` | Act as this [sender](sender.md), for notifications it sent. |

## Examples

```sh
manotify rm build-progress
manotify rm --all --pending      # cancel everything scheduled
manotify rm --all -n ci          # clear what the ci sender sent
```

## See also

[list](list.md) · [send](send.md#grouping)
