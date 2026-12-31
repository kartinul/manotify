# manotify send

Send a notification. `send` is the default command, so `manotify send -t hi` and `manotify -t hi` are the same.

## Synopsis

```
manotify [send] [<options>] [<title>]
```

## Description

Sends one notification through macOS's `UserNotifications` framework and exits, unless `-w` makes it wait for a response.

**Icon rule.** With `-n`, the icon flags (`-sf`, `-c`, `-C`, `-i`, …) set that sender's **left** icon, and create the sender the first time. Without `-n`, they put a thumbnail on the **right** and the left icon stays manotify's own.

> `-sf` is one flag. It is not `-s -f`.

**On this page:** [Content](#content) · [Icon](#icon) · [Attachments](#attachments) · [Sound](#sound) · [Grouping](#grouping) · [Level and Focus](#level-and-focus) · [Sender and badge](#sender-and-badge) · [Buttons and replies](#buttons-and-replies) · [Hidden previews](#hidden-previews) · [Click actions](#click-actions) · [Waiting and output](#waiting-and-output) · [Scheduling](#scheduling) · [JSON file](#json-file)

## Arguments

| Argument | Description |
|---|---|
| `<title>` | The title. Same as `-t`. A title that starts with `-` works when quoted: `-t "-c red"`. |

## Options

### Content

| Option | Description |
|---|---|
| `-t, --title <text>` | Title. |
| `-u, --subtitle <text>` | Subtitle. Needs a title or body too. |
| `-b, --body <text>` | Body. Use `-` to read stdin. Piped stdin is read automatically when `-b` is missing. |

| Flags | Looks like |
|---|---|
| `manotify hi` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/title-only.png" width="400" alt="a notification with only a title, shown as manotify plus the text"> |
| `-t … -b …` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/title-body.png" width="400" alt="title and body"> |
| `-t … -u … -b …` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/title-subtitle.png" width="400" alt="title, subtitle and body"> |

A title on its own shows as the body, under the app name. Long bodies wrap:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/long-body.png" width="400" alt="a notification with a long body wrapping onto four lines">

Hover and click the arrow to show the rest:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/expand-long.webp" width="400" alt="expanding a notification to show its whole body">

### Icon

| Option | Description |
|---|---|
| `-sf, --symbol <name>` | SF Symbol name, such as `hammer.fill`. |
| `-c, --color <color>` | Symbol color. Default: `white`. See [colors](#colors). |
| `-C, --background <color>` | Background color. Default: near black. |
| `--weight <weight>` | `ultralight` `thin` `light` `regular` `medium` `semibold` `bold` `heavy` `black`. Default: `regular`. |
| `--scale <scale>` | `small` `medium` `large`. Default: `medium`. |
| `--style <style>` | `mono` `hierarchical` `palette` `multicolor`. Default: `mono`. |
| `--palette <color>` | A palette color, used with `--style palette`. Repeatable. |
| `--value <0..1>` | Value for variable symbols, such as `wifi`. |
| `-i, --image <path>` | An image used instead of a symbol. The file is copied, never moved. |

| Flags | Looks like |
|---|---|
| `--style mono` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/style-mono.png" width="400" alt="mono style"> |
| `--style hierarchical` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/style-hier.png" width="400" alt="hierarchical style"> |
| `--style palette` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/style-palette.png" width="400" alt="palette style"> |
| `--style multicolor` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/style-multi.png" width="400" alt="multicolor style"> |

| Flags | Looks like |
|---|---|
| `--value 0 / 0.5 / 1` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/value.png" width="400" alt="wifi symbol at value 0, 0.5 and 1"> |
| `-C white -c black` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/background.png" width="400" alt="black moon on a white background"> |
| `-i sunset.png` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/image.png" width="400" alt="a picture as the thumbnail"> |

#### Colors

| Form | Example |
|---|---|
| name | `white` `red` `orange` `blue` `mint` `indigo` `pink` |
| hex | `fff` `ff9500` `ff950080` `'#ff9500'` |
| rgb | `255,0,0` `'(255,0,0)'` `'rgb(255,0,0)'` |

Quote forms that contain `#` or `()`, or the shell eats them.

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/colors.png" width="360" alt="the same heart in red, ff9500, #34c759 and 0,122,255">

### Attachments

| Option | Description |
|---|---|
| `-a, --attach <path>` | Extra audio, image or movie. Repeatable. |
| `--attach-type <uti>` | Type of the `-i` and `-a` files, such as `public.jpeg`, when the extension is missing or wrong. |

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/attach-image.png" width="400" alt="a notification with a picture attached">

Expanded, the picture shows full size:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/expand-image.webp" width="400" alt="expanding a notification to show the attached picture large">

### Sound

| Option | Description |
|---|---|
| `-s, --sound <sound>` | `default`, `none`, or a sound name from `/System/Library/Sounds`, such as `Glass`. Default: `default`. |

### Grouping

| Option | Description |
|---|---|
| `-g, --group <name>` | Stack notifications with the same group together. |
| `-I, --id <id>` | Notification ID. Reusing an ID replaces that notification and alerts again. |
| `--relevance <0..1>` | Sort order inside the stack. |

Three `-g builds` notifications stack in Notification Center and expand on click:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/group.webp" width="420" alt="a stack of three build notifications expanding and collapsing">

Reusing `-I` updates the same notification:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/replace.png" width="400" alt="one notification updating from 40% to 100%">

### Level and Focus

| Option | Description |
|---|---|
| `-l, --level <level>` | `passive` `active` `time-sensitive` `critical`. `time-sensitive` and `critical` need a paid Apple entitlement; without it they are sent as `active` with a warning. |
| `--filter <criteria>` | Focus filter criteria. |

`-l passive` skips the banner and sound; it only shows in Notification Center:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/passive.png" width="420" alt="a passive notification sitting in Notification Center">

### Sender and badge

| Option | Description |
|---|---|
| `-n, --sender <name>` | Send from this [sender](sender.md), which shows its icon on the left. With `-sf` or `-i`, creates the sender if missing. |
| `--badge <n>` | Set the red number on the sender's Dock icon (shows only if the sender app is in the Dock). To set it without a notification, use [badge](badge.md). |
| `--user-info <json>` | JSON stored on the notification and returned by `--json`. |

### Buttons and replies

| Option | Description |
|---|---|
| `-A, --action <id:title>` | Add a button. Repeatable. Shown on hover, in an **Options** menu. |
| `--action-opt <id:opts>` | Button options, comma separated: `destructive`, `auth`, `foreground`. |
| `--action-icon <id:symbol>` | Button icon, as an SF Symbol. |
| `-r, --reply <placeholder>` | Add a text reply field with this placeholder. |
| `--report-dismiss` | Report when the notification is explicitly dismissed. |

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/buttons.webp" width="400" alt="hovering a notification shows the close button and Options">

Banners on macOS 27.3 show neither `--action-icon` icons nor the red of `destructive` in that menu:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/action-icons.webp" width="400" alt="Options menu with Restart, Ignore and Roll back, all plain">

### Hidden previews

Used when the user has set previews to hidden.

| Option | Description |
|---|---|
| `--show-hidden-title` | Keep the title visible. |
| `--show-hidden-subtitle` | Keep the subtitle visible. |

### Click actions

These work after manotify has exited. macOS relaunches it in the background on click.

| Option | Description |
|---|---|
| `-o, --open <url-or-path>` | Open a URL or path. |
| `-x, --exec <command>` | Run a shell command. |
| `--activate <bundle-id>` | Bring an app to the front, such as `com.microsoft.VSCode`. |

### Waiting and output

| Option | Description |
|---|---|
| `-w, --wait` | Wait, then print what the user did (see below). |
| `-T, --timeout <seconds>` | Remove the notification after this many seconds. Implies `-w`. |
| `-j, --json` | Print JSON. Without `-w`, only the notification ID: `{"id" : "…"}`. |
| `-D, --dry-run` | Print the request as JSON without sending it. |

With `-w`, manotify prints one line:

| Output | Means |
|---|---|
| `<action-id>` | A button from `-A` was pressed. |
| the typed text | A reply from `-r` was sent. |
| `@CLICK` | The notification itself was clicked. |
| `@DISMISS` | It was dismissed. |
| `@TIMEOUT` | `-T` ran out. |

| Output | Looks like |
|---|---|
| `@CLICK` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/click.webp" width="400" alt="clicking the notification"> |
| `@DISMISS` | <img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/dismiss.webp" width="400" alt="clicking the X to dismiss it"> |

`-T 5` removes it after 5 seconds:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/timeout.png" width="400" alt="a notification disappearing after 5 seconds">

With `-w -j`, the same result as JSON. `reply` and `userInfo` appear only when set:

```json
{"action": "yes", "id": "…", "reply": "…", "userInfo": "…"}
```

Without `-w`, `-j` prints only the ID:

```json
{"id": "5A33DDFD-34C0-47CE-8304-5707381CF2BD"}
```

### Scheduling

macOS holds scheduled notifications, so they fire even after the terminal is closed.

| Option | Description |
|---|---|
| `-d, --in <delay>` | Delay: `90s`, `5m`, `2h`, `1d`. |
| `--at <time>` | `HH:MM` (next occurrence) or `'yyyy-MM-dd HH:mm'`. |
| `--repeat` | Repeat `--in` (60s or more) or `--at HH:MM`. |
| `--every <when>` | Recurring: `14:00`, `daily@14:00` or `tue@14:00`. |

`-d 5s` arrives 5 seconds later:

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/delay.png" width="400" alt="nothing, then a notification arriving 5 seconds later">

### JSON file

| Option | Description |
|---|---|
| `-f, --file <path>` | Read options from a JSON object. Keys are the long option names. Flags on the command line win. |

```sh
manotify -f note.json
```

See [JSON input](json-input.md) for the format and schema.

## Examples

Send from a sender, making it the first time:

```sh
manotify -n ci -sf hammer.fill -c orange -t "build done" -b "savecodex compiled in 3.2s"
```

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/sender.png" width="420" alt="build done notification with an orange hammer on the left">

Ask a question from a script:

```sh
choice=$(manotify -n ci -t "ship it?" -A yes:Ship -A no:Wait -w)
```

Pipe a command's output into the body:

```sh
make 2>&1 | tail -1 | manotify -t make
```

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/stdin.png" width="400" alt="a notification whose body came from piped stdin">

Remind every Tuesday at 18:00:

```sh
manotify -t gym --every tue@18:00
```

## Exit status

| Code | Means |
|---|---|
| `0` | Sent; with `-w`, a button, reply or click. |
| `1` | Error. |
| `2` | With `-w`: dismissed or timed out. |
| `64` | Bad usage, such as an unknown flag. |

## See also

[sender](sender.md) · [badge](badge.md) · [list](list.md) · [remove](remove.md)
