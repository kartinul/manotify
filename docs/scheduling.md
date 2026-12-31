# Schedule macOS notifications from the terminal

macOS holds scheduled notifications, so they fire even after the terminal is closed.

```sh
manotify -t "coffee" -d 10m                       # in 10 minutes
manotify -t "standup" --at 10:00                  # next 10:00
manotify -t "release" --at "2026-12-31 09:00"     # a date
manotify -t "water" -d 1h --repeat                # every hour
manotify -t "gym" --every tue@18:00               # every tuesday
```

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/delay.png" width="400" alt="a notification arriving 5 seconds after it was sent">

See what's waiting, and cancel:

```sh
manotify list --pending
manotify rm --all --pending
```

Reference: [send: Scheduling](send.md#scheduling) · [list](list.md) · [remove](remove.md)
