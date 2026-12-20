# manotify

<img src="Resources/AppIcon-preview.png" width="96" alt="manotify icon">

native macos notifications.... from ur terminal.... that look like they came from ur own app.

pick an icon and a name once, and every notification shows it on the left, like a real app would. plus buttons, text replies, scheduling, and `--wait` so ur scripts can actually ask u stuff. no electron, no osascript, no "Script Editor wants to send notifications" ahh popups. ~20ms a send.

full docs: [the wiki](https://github.com/kartinul/manotify/wiki).

```sh
manotify -n ci -sf hammer.fill -c orange -t "build done" -b "savecodex compiled in 3.2s"
choice=$(manotify -n ci -t "ship it?" -A yes:Yes -A no:No -w)
```

<img src="docs/ship.gif" width="700" alt="a script asks ship it?, you click Ship, it prints yes">

it's a proper wrapper, not a toy. pretty much everything apple's native `UserNotifications` framework can do from swift, u can do from the terminal: interruption levels, relevance, badges, attachments, action buttons with icons and options, text replies, custom dismiss actions, hidden-preview options, thread grouping, replacing by id, time and calendar triggers, repeats, and the delegate callbacks for clicks. all of it is one flag away, see [all the flags](#all-the-flags).

checked against the **macOS 27.3 SDK** (Swift 6.4, Dec 2026); runs on macOS 13+. everything's wrapped except what needs a paid apple dev account: critical alert sounds, communication notifications (the Intents avatar style), and push notifications (service extensions). bits macOS never shows are left out too: group summary text, hidden-preview placeholder, and thumbnail hide/crop/time options.

## Install

```sh
brew tap kartinul/tap
brew trust --formula kartinul/tap/manotify
brew install manotify
```

or build it urself (needs Xcode or the Command Line Tools):

```sh
scripts/bundle.sh
export PATH="$PWD/dist/manotify.app/Contents/MacOS:$PATH"   # put this in ur ~/.zshrc
```

<img src="docs/allow.gif" width="600" alt="macos asking to allow notifications">

first send asks for permission, click **Allow**. **don't ctrl-c while that prompt is up**, macos counts it as "Don't Allow" and there's no command to undo it. if it ever gets stuck off: `manotify settings` and flip it on.

## Ur own icon on the left (senders)

the icon on the left of a notification is always the sending app's icon. macos doesn't let apps change it per notification (i tried the private api too, it gets ignored). so manotify builds a tiny app for each icon u want. those are senders.

```sh
manotify -n ci -sf hammer.fill -c orange -t "build done"     # first time: creates the "ci" sender
manotify -n ci -t "deploy finished"                         # after that, just the name
manotify -n ci -sf server.rack -c green -t "x"               # the icon only counts the first time; use `sender edit` to change it
```

<img src="docs/build.gif" width="420" alt="build done notification with an orange hammer icon"> <img src="docs/deploy.gif" width="420" alt="deploy failed notification with a red flame icon">

each new sender asks for permission once, then it's instant. reuse names instead of making a new one per message.

```sh
manotify sender add ci -sf hammer.fill -c orange --display-name "CI Bot"   # or make it up front, with a display name
manotify sender edit ci -sf server.rack -c green
manotify sender list
manotify sender rm ci     # macos might keep its row in System Settings, nothing i can do about that
```

## The basics

```sh
manotify "hi"                                   # title only
manotify -t "deploy" -u "prod" -b "v1.2 live"   # title, subtitle, body
manotify -t "ding" -s Glass                     # any sound in /System/Library/Sounds
manotify -t "shh" -s none -l passive            # silent, goes straight to notification center
make 2>&1 | tail -1 | manotify -t make           # piped stdin becomes the body
```

## Thumbnail on the right

without `-n`, `-sf` and `-i` put a picture on the **right** of the notification instead.

```sh
manotify -t "hot" -sf flame.fill -c red
manotify -t "hot" -sf flame.fill -c "#ff9500" -C white --weight bold
manotify -t "wifi" -sf wifi --value 0.3
manotify -t "palette" -sf cloud.sun.rain.fill --style palette --palette white --palette yellow --palette cyan
manotify -t "cat" -i ~/Desktop/cat.png
```

colors take whatever u throw at it:

| Form | Example |
|---|---|
| name | `white` `red` `orange` `blue` `mint` `indigo` `pink` ... |
| hex | `fff` `ff9500` `ff950080` `'#ff9500'` |
| rgb | `255,0,0` `'(255,0,0)'` `'rgb(255,0,0)'` |

quote the `#` and `()` ones, ur shell eats them otherwise.

## Buttons, replies, waiting

```sh
choice=$(manotify -t "ship it?" -A yes:Yes -A no:No -w)     # prints yes / no / @CLICK / @DISMISS
reply=$(manotify -t "commit msg?" -r "type here" -w)        # prints what u typed
manotify -t "gone soon" -T 10                               # removes itself after 10s, prints @TIMEOUT
manotify -t "approve?" -A ok:OK -w -j                       # json: {"action": "ok", "id": "..."}
```

| `-w` exit code | Means |
|---|---|
| `0` | clicked or pressed a button |
| `2` | dismissed or timed out |
| `1` | error |
| `64` | bad usage |

<img src="docs/reply.gif" width="600" alt="typing a reply into a notification and the script printing it">

banners only show the first two buttons, macos rule not mine.

## Do stuff on click

```sh
manotify -t "PR ready" -o https://github.com/kartinul/manotify/pulls
manotify -t "download done" -x "open ~/Downloads"
manotify -t "back to work" --activate com.microsoft.VSCode
```

works even after `manotify` exits. macos relaunches it in the background when u click.

## Grouping and replacing

```sh
manotify -t "step 1/3" -g build -I progress
manotify -t "step 2/3" -g build -I progress   # same -I replaces the old one
manotify -t "step 3/3" -g build -I progress
```

<img src="docs/progress.gif" width="600" alt="one notification updating from 20% to 100%">

`-g` stacks them together in notification center.

## Scheduling

```sh
manotify -t "coffee" -d 10m                # in 10 minutes (90s, 5m, 2h, 1d)
manotify -t "standup" --at 10:00           # next 10:00
manotify -t "release" --at "2026-12-01 09:00"
manotify -t "water" -d 1h --repeat         # every hour
manotify -t "gym" --every tue@18:00        # every tuesday (or daily@18:00)
```

macos holds these, so they fire even if ur terminal is closed.

## From a JSON file

tired of flags? put them in a file. keys are the long flag names:

```json
{
  "$schema": "https://raw.githubusercontent.com/kartinul/manotify/main/schema/send.schema.json",
  "title": "build done",
  "body": "savecodex compiled in 3.2s",
  "sender": "ci",
  "action": ["yes:Ship", "no:Wait"],
  "wait": true
}
```

```sh
manotify -f note.json
manotify -f note.json -t "override"   # flags on the command line win
```

the `$schema` line gets u autocomplete in vs code & friends. [schema](schema/send.schema.json)

## Managing

```sh
manotify list                 # pending + delivered (--pending, --delivered, -j shows when they fire or fired)
manotify badge 3              # set the badge without a notification, 0 clears it (-n for a sender)
manotify rm <id>              # or --all
manotify status               # what macos thinks of manotify rn
manotify settings             # opens System Settings > Notifications
manotify -t x -sf bell -D     # dry run, prints the request, sends nothing
manotify help send            # every single flag
manotify --help-all           # every command's help at once (handy for agents)
```

## For scripts and agents

manotify is made to be driven by scripts and AI agents (Claude Code, Codex & friends), not just typed by hand. tell ur agent "run `manotify --help-all`, then ping me when the build's done" and it'll figure out the rest.

- **`manotify --help-all`** prints every command's full help in one go, so an agent learns the whole tool from a single read
- **`-w`** waits and prints one line, what u did: the button id, ur reply text, `@CLICK`, `@DISMISS` or `@TIMEOUT`. add `-j` for JSON
- **exit codes** are stable: `0` ok, `1` error, `2` dismissed or timed out with `-w`, `64` bad usage
- **`-j`** gives JSON on `send`, `list`, `status` and `sender list`
- **`-f note.json`** takes every `send` option from a JSON file, with a [JSON Schema](schema/send.schema.json), so no shell quoting fights
- **`-D`** is a dry run: prints the request as JSON, sends nothing

```sh
choice=$(manotify -n ci -t "deploy to prod?" -A yes:Deploy -A no:Skip -T 300 -w) || exit 1
[ "$choice" = yes ] && ./deploy.sh
```

## All the flags

| Short | Long | What |
|---|---|---|
| `-t` | `--title` | title (or just pass it as the first arg) |
| `-u` | `--subtitle` | subtitle |
| `-b` | `--body` | body (piped stdin is used automatically) |
| `-sf` | `--symbol` | sf symbol thumbnail |
| `-c` | `--color` | symbol color |
| `-C` | `--background` | thumbnail background |
| `-i` | `--image` | image thumbnail (ur file gets copied, not moved) |
| `-a` | `--attach` | extra audio / image / movie, repeatable |
| `-s` | `--sound` | `default`, `none`, or a sound name |
| `-g` | `--group` | stack notifications together |
| `-I` | `--id` | reuse to replace a notification |
| `-l` | `--level` | `passive`, `active`, `time-sensitive`, `critical` |
| `-n` | `--sender` | send from a sender (left icon) |
| `-A` | `--action` | button as `id:Title`, repeatable |
| `-r` | `--reply` | text reply field with this placeholder |
| `-o` | `--open` | url or path to open on click |
| `-x` | `--exec` | shell command to run on click |
| `-w` | `--wait` | wait and print what happened |
| `-T` | `--timeout` | auto remove after N seconds, implies `-w` |
| `-d` | `--in` | delay |
| `-j` | `--json` | json output |
| `-D` | `--dry-run` | print, don't send |
| `-f` | `--file` | read these flags from a json file |

long only, cuz nobody's remembering a letter for these: `--weight` `--scale` `--style` `--palette` `--value` `--relevance` `--badge` `--user-info` `--filter` `--action-opt` `--action-icon` `--report-dismiss` `--show-hidden-title` `--show-hidden-subtitle` `--attach-type` `--activate` `--at` `--repeat` `--every`

## How it works

macos only lets **apps** send notifications, a bare cli binary gets rejected. so `manotify` is a cli living inside a tiny hidden `.app` (`LSUIElement`, no dock icon), signed ad-hoc. you run the binary inside the bundle and `UNUserNotificationCenter` treats it like a real app.

| Problem | Fix |
|---|---|
| usernoted rejects bundles launchservices doesn't know about ("Failed to find or validate client") | manotify checks its own registration every run and re-registers itself with `lsregister` |
| `--wait` and click callbacks never arrived | the cli runs off the main thread so `NSApplication`'s run loop stays free for the delegate |
| no public api for a per-notification left icon | senders: generated `.app`s with a rendered `.icns`, the cli `exec`s into them |
| macos *moves* attachment files into its store | manotify hands it a copy so `-i photo.png` doesn't eat ur photo |
| clicks after the cli exited | macos relaunches the bundle with no args, manotify detects that and acts as a responder |
| a stdin left open made scripts hang forever | stdin is only read when it's an actual pipe or file, never a terminal |

## Limits

- `time-sensitive` and `critical` need entitlements apple only gives paid dev accounts. manotify still sends them, just as normal notifications, and warns u.
- same deal for critical alert sounds, communication notifications (avatars) and push notifications, so those aren't wrapped at all.
- needs a logged in gui session, so no sending over ssh.
- macos 13+.

## License

MIT
