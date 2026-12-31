# Keep a macOS notification on screen until it's dismissed

Normal banners slide away after a few seconds. macOS decides that per app, not per notification, and each manotify [sender](sender.md) counts as its own app. So make one sender for the important stuff and switch only that one.

```sh
manotify -n urgent -sf exclamationmark.triangle.fill -c red -t "prod is down"
manotify settings
```

In System Settings > Notifications, pick **urgent** and set its alert style to **Persistent** (older macOS calls it **Alerts**). You do this once.

After that, everything sent with `-n urgent` stays until you deal with it, and your other senders still slide away:

```sh
choice=$(manotify -n urgent -t "deploy to prod?" -A yes:Deploy -A no:Skip -w)
```

To remove one yourself after a while, use `-T`:

```sh
manotify -n urgent -t "approve?" -A ok:OK -T 300
```

Reference: [sender](sender.md) · [send: Waiting and output](send.md#waiting-and-output)
