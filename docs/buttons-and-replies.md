# macOS notifications with buttons and text replies

Ask a question from a script and use the answer.

## Yes or no

```sh
choice=$(manotify -n release -t "ship it?" -A yes:Ship -A no:Wait -w)
[ "$choice" = yes ] && ./deploy.sh
```

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/ship.webp" width="420" alt="hovering a notification, opening Options and clicking Ship">

`-w` waits and prints the button's ID. Buttons show on hover, in an **Options** menu:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/options.webp" width="420" alt="the Options menu open with Ship, Wait, Rollback and Later">

## Text reply

```sh
msg=$(manotify -n commit -t "commit message?" -r "type here" -w)
git commit -m "$msg"
```

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/reply.webp" width="420" alt="clicking Reply and typing into the notification">

## Handle no answer

`-w` exits with `2` when the notification is dismissed or times out:

```sh
if ! choice=$(manotify -t "approve?" -A ok:OK -T 30); then
  echo "no answer"
fi
```

## JSON

```sh
manotify -t "approve?" -A ok:OK -w -j
# {"action": "ok", "id": "..."}
```

Without `-w`, `-j` prints only `{"id": "..."}`.

Reference: [send: Buttons and replies](send.md#buttons-and-replies) · [send: Waiting and output](send.md#waiting-and-output)
