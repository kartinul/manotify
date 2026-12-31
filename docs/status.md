# manotify status

Show how macOS has set up notifications for manotify. Alias: `doctor`.

## Synopsis

```
manotify status [-j] [-n <sender>]
```

## Options

| Option | Description |
|---|---|
| `-j, --json` | Print JSON. |
| `-n, --sender <name>` | Show a [sender](sender.md)'s settings instead. Each sender has its own permission. |

## Example

```console
$ manotify status
alert: enabled
alertStyle: banner
authorization: authorized
badge: enabled
bundle: io.github.kartinul.manotify
contentExtensions: supported
critical: unsupported
directMessages: unsupported
lockScreen: enabled
notificationCenter: enabled
scheduledDelivery: unsupported
showPreviews: when unlocked
sound: enabled
timeSensitive: unsupported
version: 1.3.0
```

`authorization: denied` means notifications are off. Fix it with [settings](settings.md).

`scheduledDelivery` is the Scheduled Summary setting and `directMessages` the communication notifications setting: `enabled`, `disabled` or `unsupported`. `contentExtensions` says whether macOS supports a notification content extension for this app.

## See also

[auth](auth.md) · [settings](settings.md) · [Troubleshooting](troubleshooting.md)
