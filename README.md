# manotify

<img src="Resources/AppIcon-preview.png" width="96" alt="manotify icon">

quick and easy native macos notifications from the terminal / command line.... pick an sf symbol, that's ur icon. done.

```sh
manotify -n ci -sf hammer.fill -c orange -t "build done"
```

<img src="docs/post/icons.png" width="480" alt="five macos notifications, each with a different sf symbol as its icon">

- **any sf symbol is an icon.** apple's whole set is already on ur mac, so no image files to find. any color too. browse them in apple's free [sf symbols app](https://developer.apple.com/sf-symbols/), or use ur own image
- buttons and typed replies come back on stdout, so scripts (and claude code) can ask u stuff
- no electron, no "Script Editor wants to send notifications" ahh popups. ~20ms a send, macos 13+

why not osascript or terminal-notifier? osascript shows up as Script Editor, no buttons or replies. terminal-notifier does those now, but ur own icon means building a custom copy of the app. here it's one flag.

why i made it and what broke along the way: [the write-up on dev.to](https://dev.to/kartinul/i-made-a-better-way-to-send-macos-notifications-from-the-terminal-5h26).

<img src="docs/ship.gif" width="700" alt="a script asks ship it?, you click Ship, it prints yes">

```sh
brew install kartinul/tap/manotify
```

## What it's for

<table>
<tr>
<td width="50%"><img src="docs/post/claude.gif" width="100%" alt="allowing a Claude Code command from a notification, then a Claude's done notification"><br><b>claude code</b>, answer from the banner and it keeps going (<a href="#add-to-claude-code">plugin</a>)</td>
<td width="50%"><img src="docs/post/reply.gif" width="100%" alt="typing a reply into a notification"><br><b>type a reply</b>, ur script gets the text</td>
</tr>
<tr>
<td><img src="docs/post/progress.gif" width="100%" alt="one notification updating from 20% to 100%"><br><b>live progress</b>, one banner that updates in place</td>
<td><img src="docs/post/build.png" width="100%" alt="build done notification with an orange hammer icon"><br><b>build done</b>, with ur own icon on the left</td>
</tr>
</table>

## Add to Claude Code

same cli, wired into claude code as hooks. [install manotify](#install) first, then in claude code:

```
/plugin marketplace add kartinul/manotify
/plugin install manotify@manotify
```

then run this once and click **Allow**, so macos lets it through:

```sh
manotify -n claude-code -sf sparkle -c '#D97757' "claude code is hooked up"
```

- **permissions**: allow, always allow or deny right from the banner. or type "no, use pnpm" and claude gets that as the reason. commands too long to read in a banner don't get an allow button.
- **questions**: when claude asks u to pick something, the options are buttons. or type ur own answer.
- **plans**: approve it, keep planning, or type what to change.
- **done**: claude's last message and a reply box. type the next thing and it keeps going.
- just a ping, nothing to answer: api errors, usage limits, background agents, mcp forms.

the terminal prompt stays open too, answer wherever. if u answer there the banner goes away. it stays quiet while a terminal is in front (Terminal, iTerm2, Ghostty, VS Code, Cursor, Warp), so it only pings when u actually walked off. no banner while screen recording? that's macos, see [troubleshooting](https://manotify.kartinul.me/docs/troubleshooting.html).

## It does everything

every notification option macos lets a normal app use has a flag. checked against apple's own `UserNotifications` headers. left out: stuff macos ignores, plus critical alerts and messages-style avatars, which need special apple entitlements.

- **looks**: title, subtitle, body, ur own icon, sf symbols, images, audio and video
- **answers**: buttons with styles and icons, typed replies, clicks, dismisses, timeouts
- **behavior**: sounds, stacking, replacing in place, dock badge, quiet ones, focus filters, hidden previews
- **time**: delays, exact times, repeats
- **after sending**: list, remove, check permissions

| | terminal-notifier | NotifiCLI | alerter | manotify |
|---|---|---|---|---|
| buttons and typed replies | yes | yes | yes | yes |
| answer on stdout | yes | yes | yes | yes, plus exit codes and json |
| click opens a url | yes | yes | no | yes, `-o` |
| click runs a command or opens an app | yes | no | no | yes, `-x` and `--activate` |
| ur own icon | build a copy of the app | any app's icon | private api | any image or sf symbol, one flag |
| stays on screen | macos setting | macos setting | yes | [macos setting, per sender](https://manotify.kartinul.me/docs/stay-on-screen.html) |
| updates in place | yes | no | yes | yes, `-I` |
| schedule | once | no | once, keeps running | once or repeating, terminal closed |
| options from a json file | no | no | no | yes, `-f` |

from each tool's own readme, december 2026. more detail: [all the ways compared](https://manotify.kartinul.me/docs/send-macos-notifications-from-terminal.html)

`time-sensitive` (breaks through focus) is there too, but apple locks it behind a paid dev account: sign ur own build with that entitlement and `-l time-sensitive` is already wired up. not tested with a real entitlement yet.

[every flag](https://manotify.kartinul.me/docs/send.html)

## Install

`brew install kartinul/tap/manotify` (see top). if brew says the formula isn't trusted (newer homebrew asks once per third-party tap): `brew trust --formula kartinul/tap/manotify`

or build it urself (needs Xcode or the Command Line Tools):

```sh
scripts/bundle.sh
export PATH="$PWD/dist/manotify.app/Contents/MacOS:$PATH"   # put this in ur ~/.zshrc
```

<img src="docs/allow.gif" width="600" alt="macos asking to allow notifications">

first send asks for permission: click **Allow**, don't ctrl-c it (macos counts that as "Don't Allow"; fix with `manotify settings`).

everything below is the cli itself. full docs: [every command](https://manotify.kartinul.me/docs/commands.html).

## The basics

```sh
manotify "hi"                                   # title only
manotify -t "deploy" -u "prod" -b "v1.2 live"   # title, subtitle, body
manotify -t "ding" -s Glass                     # any sound in /System/Library/Sounds
manotify -t "shh" -s none -l passive            # silent, goes straight to notification center
make 2>&1 | tail -1 | manotify -t make           # piped stdin becomes the body
```

## Your own icon on the left (senders)

the icon on the left of a notification is always the sending app's icon. macos doesn't let apps change it per notification (i tried the private api too, it gets ignored). so manotify builds a tiny app for each icon u want. those are senders.

```sh
manotify -n ci -sf hammer.fill -c orange -t "build done"     # first time: creates the "ci" sender
manotify -n ci -t "deploy finished"                         # after that, just the name
manotify -n ci -sf server.rack -c green -t "x"               # the icon only counts the first time; use `sender edit` to change it
```

<img src="docs/deploy.gif" width="420" alt="deploy failed notification with a red flame icon">

each new sender asks for permission once, then it's instant. reuse names instead of making a new one per message.

add, rename, re-icon or remove them: [senders guide](https://manotify.kartinul.me/docs/custom-icon.html).

## Buttons, replies, waiting

```sh
choice=$(manotify -t "ship it?" -A yes:Yes -A no:No -w)     # prints yes / no / @CLICK / @DISMISS
reply=$(manotify -t "commit msg?" -r "type here" -w)        # prints what u typed
manotify -t "gone soon" -T 10                               # removes itself after 10s, prints @TIMEOUT
manotify -t "approve?" -A ok:OK -w -j                       # json: {"action": "ok", "id": "..."}
```

`-w` exits `0` on a click or button, `2` on dismiss or timeout, `1` on error. banners only show the first two buttons, macos rule not mine.

## For scripts and agents

tell ur agent "run `manotify --help-all`, then ping me when the build's done" and it figures out the rest. `-w` output and exit codes are stable, `-j` gives json, `-f note.json` skips quoting fights.

## More

the rest lives in [the docs](https://manotify.kartinul.me/docs/commands.html):

- [thumbnails](https://manotify.kartinul.me/docs/thumbnails.html): sf symbol or image on the right, any color u throw at it
- [click actions](https://manotify.kartinul.me/docs/send.html#click-actions): open a url, run a command or focus an app on click, even after manotify exits
- [stay on screen](https://manotify.kartinul.me/docs/stay-on-screen.html): banners that wait till u dismiss them
- [progress updates](https://manotify.kartinul.me/docs/progress.html): one banner that replaces itself in place
- [scheduling](https://manotify.kartinul.me/docs/scheduling.html): `-d 10m`, `--at 10:00`, `--every tue@18:00`, fires with the terminal closed
- [json input](https://manotify.kartinul.me/docs/json-input.html): put the flags in a file, with a schema for autocomplete
- [list](https://manotify.kartinul.me/docs/list.html), [rm](https://manotify.kartinul.me/docs/remove.html), [badge](https://manotify.kartinul.me/docs/badge.html), [status](https://manotify.kartinul.me/docs/status.html): managing what's out there
- [all the flags](https://manotify.kartinul.me/docs/send.html): every option `send` takes
- [troubleshooting](https://manotify.kartinul.me/docs/troubleshooting.html): nothing shows up, ctrl-c'd the prompt, ssh

<details><summary><b>how it works</b></summary>

macos only lets **apps** send notifications, a bare cli binary gets rejected. so `manotify` is a cli living inside a tiny hidden `.app` (`LSUIElement`, no dock icon), signed ad-hoc. you run the binary inside the bundle and `UNUserNotificationCenter` treats it like a real app.

| Problem | Fix |
|---|---|
| usernoted rejects bundles launchservices doesn't know about ("Failed to find or validate client") | manotify checks its own registration every run and re-registers itself with `lsregister` |
| `--wait` and click callbacks never arrived | the cli runs off the main thread so `NSApplication`'s run loop stays free for the delegate |
| no public api for a per-notification left icon | senders: generated `.app`s with a rendered `.icns`, the cli `exec`s into them |
| macos *moves* attachment files into its store | manotify hands it a copy so `-i photo.png` doesn't eat the photo |
| clicks after the cli exited | macos relaunches the bundle with no args, manotify detects that and acts as a responder |
| a stdin left open made scripts hang forever | stdin is only read when it's an actual pipe or file, never a terminal |

</details>

## Limits

macos 13+, needs a logged in gui session (no ssh). without apple's entitlement `time-sensitive` goes out as a normal notification with a warning. `critical` (ignores do not disturb) always does, apple has to approve u for that one.

## License

MIT
