# Custom icon for macOS notifications

Show ur own icon and name on the left of a notification. Any SF Symbol works by name with `-sf`, and they're already on ur mac. Browse them in Apple's free [SF Symbols app](https://developer.apple.com/sf-symbols/), or use an image with `-i`.

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/sender.png" width="420" alt="build done notification with an orange hammer on the left">

## Make one and use it

```sh
manotify -n ci -sf hammer.fill -c orange -t "build done" -b "savecodex compiled in 3.2s"
```

The first time, macOS asks for permission for `ci`. Click **Allow**.

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/allow.webp" width="400" alt="macOS asking to allow notifications for a new sender">

After that, just use the name:

```sh
manotify -n ci -t "deploy finished"
```

Give each job its own sender:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/sender-gallery.png" width="420" alt="five notifications from five senders: hammer, flame, box, branch and cup icons">

## Give it a nicer name

```sh
manotify sender add ci -sf hammer.fill -c orange --display-name "CI Bot"
```

## Change the icon

The icon flags only count the first time. To change it later:

```sh
manotify sender edit ci -sf server.rack -c green
```

## Tips

- Reuse a few senders. Each new one asks for permission.
- Without `-n`, `-sf` puts a thumbnail on the right instead. See [Thumbnails](thumbnails.md).

Reference: [sender](sender.md) · [send -n](send.md#sender-and-badge)
