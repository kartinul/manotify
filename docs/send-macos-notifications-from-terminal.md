---
description: "Five ways to send a macOS notification from the command line: osascript, terminal-notifier, NotifiCLI, alerter and manotify, with commands to copy."
---

# How to send macOS notifications from the terminal

The quickest way needs no install. Paste this into Terminal:

```sh
osascript -e 'display notification "Build finished" with title "Done"'
```

That's enough for a simple ping. If you want buttons, a reply box, your own icon or a schedule, you need a small tool. This page covers the five main options. I make one of them, [manotify](https://github.com/kartinul/manotify), so I've listed where the others are the better pick.

## Which one to use

| | osascript | terminal-notifier | NotifiCLI | alerter | manotify |
|---|---|---|---|---|---|
| Install | built in | `brew install` | Homebrew tap | Homebrew tap | Homebrew tap |
| Icon shown | Script Editor | its own | any app's icon | any image, through a private API | any image or SF Symbol |
| Buttons and replies | no | yes | yes | yes | yes |
| Action on click | no | URL, command or app | URL | no, prints the click | URL, command or app |
| Scheduling | no | delay or time | no | delay or time, while it keeps running | delay, time or repeating |
| macOS | any | 10.14+ | not stated | 13+ | 13+ |

- **Just a ping on any Mac, or a script you'll share:** osascript.
- **The best-known tool, straight from Homebrew:** terminal-notifier.
- **Using an installed app's icon by name, or Keyboard Maestro:** NotifiCLI.
- **Ignoring Do Not Disturb, or borrowing another app's icon:** alerter.
- **A quick notification with an SF Symbol as its icon, a different icon per job, repeating reminders or JSON input:** manotify.

Checked in December 2026 against terminal-notifier 3.1.0, NotifiCLI 1.4.2, alerter 26.5 and manotify 1.4.1.

## osascript

It comes with macOS and runs AppleScript from the shell. You can add a subtitle and a sound:

```sh
osascript -e 'display notification "All 42 tests passed" with title "Tests" subtitle "main" sound name "Glass"'
```

Sound names are the files in `/System/Library/Sounds`.

Putting a shell variable inside that string breaks as soon as it contains a quote. Pass it as an argument instead:

```sh
osascript -e 'on run argv' \
  -e 'display notification (item 2 of argv) with title (item 1 of argv)' \
  -e 'end run' "$title" "$body"
```

The limits: it shows up as Script Editor, clicking it does nothing useful, and there are no buttons. If nothing appears, check that Script Editor is allowed in System Settings > Notifications.

## terminal-notifier

```sh
brew install terminal-notifier
terminal-notifier -title "Build" -message "Finished in 42s" -sound default
```

Open a page on click, or ask a question and read the answer:

```sh
terminal-notifier -message "Build failed" -open "https://example.com/build/42"
answer=$(terminal-notifier -message "Deploy?" -action "Yes,No" -timeout 30)
```

Older guides use `-sender` and `-appIcon` to change the icon. Version 3 removed both, because macOS always shows the icon of the app that sent the notification. To get your own icon you build a copy of the app with `make icon`.

[terminal-notifier on GitHub](https://github.com/julienXX/terminal-notifier)

## NotifiCLI

```sh
brew tap saihgupr/notificli
brew install --cask notificli
answer=$(notificli -title "Deploy?" -message "v1.4 is ready" -actions "Deploy,Cancel")
```

It can use any installed app's icon by name with `-icon`, and it has a Keyboard Maestro action. Its `-persistent` flag sends from a second app entry, which you set to stay on screen once in System Settings.

[NotifiCLI on GitHub](https://github.com/saihgupr/NotifiCLI)

## alerter

It started as a fork of terminal-notifier for notifications that wait for an answer:

```sh
brew install vjeantet/tap/alerter
answer=$(alerter --title "Deploy" --message "Deploy now?" --actions "Now,Later" --timeout 30)
```

It can set the icon with `--app-icon` and ignore Do Not Disturb with `--ignore-dnd`. Its docs warn that both use private APIs that may break in a future macOS.

[alerter on GitHub](https://github.com/vjeantet/alerter)

## manotify

```sh
brew install kartinul/tap/manotify
manotify -t "Build" -b "Finished in 42s"
```

It's built to be quick: name any [SF Symbol](https://developer.apple.com/sf-symbols/) with `-sf` and that's the icon, with no image file to find. The first line makes a sender called `ci`, and after that you only need the name:

```sh
manotify -n ci -sf hammer.fill -c orange -t "build done"
manotify -n ci -t "deploy finished"
```

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/sender.png" width="420" alt="A macOS notification with a custom orange hammer icon, sent from the terminal">

Ask something and use the answer:

```sh
choice=$(manotify -t "ship it?" -A yes:Ship -A no:Wait -w)
```

<img src="https://raw.githubusercontent.com/wiki/kartinul/manotify/img/buttons.webp" width="420" alt="Hovering a macOS notification to show its buttons">

The limits: it's the newest of the five, it isn't in the main Homebrew repository, and macOS asks for permission once for every new icon.

More: [custom icons](custom-icon.md), [buttons and replies](buttons-and-replies.md), [scheduling](scheduling.md), [staying on screen](stay-on-screen.md).

Open a page, run a command or bring an app forward on click:

```sh
manotify -t "build failed" -o "https://example.com/build/42"
manotify -t "logs ready" -x "open -a Console /tmp/build.log"
manotify -t "tests passed" --activate com.microsoft.VSCode
```

## Get notified when a command finishes

Put the notification after the command with `;`, so it's sent whether the command worked or not:

```sh
make; manotify -t "make finished" -b "exit code $?"
```

Use `&&` to hear only about success, and `||` to hear only about failure:

```sh
make || manotify -t "make failed" -s Basso
```

The same works with osascript or terminal-notifier in place of manotify.

## Why your notification doesn't show up

- **Permission.** The app that sends it must be allowed in System Settings > Notifications. For osascript, that's Script Editor.
- **Focus.** Do Not Disturb and other Focus modes hold banners back. Look in Notification Center.
- **Screen sharing or recording.** macOS hides banners unless you allow them in the same settings page.
- **SSH.** Notifications belong to a logged-in desktop session, so these tools don't work over plain SSH.

There's more in [troubleshooting](troubleshooting.md).
