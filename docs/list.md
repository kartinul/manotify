# manotify list

List pending (scheduled) and delivered notifications.

## Synopsis

```
manotify list [--pending | --delivered] [-j] [-n <sender>]
```

## Description

Prints one line per notification: its state, ID and title, separated by tabs. With neither filter, lists both.

Lists manotify's own notifications. Add `-n` for a [sender](sender.md)'s.

## Options

| Option | Description |
|---|---|
| `--pending` | Only scheduled notifications. |
| `--delivered` | Only delivered notifications. |
| `-j, --json` | Print JSON (see below). |
| `-n, --sender <name>` | Act as this [sender](sender.md), for notifications it sent. |

## Examples

```console
$ manotify list
delivered	EFEE5283-FC57-4ACA-9E37-C202AB1BB5E9	hot
```

With `-j`, an object with a `pending` and a `delivered` array:

```console
$ manotify list -j
{
  "delivered" : [
    {
      "body" : "cpu at 97°C",
      "date" : "2026-12-21T09:14:02Z",
      "group" : "",
      "id" : "EFEE5283-FC57-4ACA-9E37-C202AB1BB5E9",
      "subtitle" : "",
      "title" : "hot"
    }
  ],
  "pending" : [

  ]
}
```

`date` is when it fired, or for pending ones when it next fires. Pending `-d` delays have no `date`.

## See also

[remove](remove.md) · [send](send.md#scheduling)
