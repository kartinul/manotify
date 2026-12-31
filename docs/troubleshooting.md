# macOS notifications not showing from the terminal

## Nothing shows up

1. Run `manotify status`. If `authorization` is `denied`, run `manotify settings` and turn it on.
2. Check Focus / Do Not Disturb. It holds banners back.
3. Screen recording or sharing hides banners. Turn on **Allow notifications when mirroring or sharing the display** in System Settings > Notifications.
4. Look in Notification Center (click the clock). If it's there, set the alert style to **Banners** for that app.

## A sender never asked for permission

Each [sender](sender.md) has its own row in System Settings > Notifications. Turn it on there.

## I pressed Ctrl-C during the permission prompt

macOS counts that as "Don't Allow". Run `manotify settings` and turn it on.

## Over SSH

manotify needs a logged-in GUI session, so it can't send from an SSH session.

Reference: [status](status.md) · [auth](auth.md) · [settings](settings.md)
