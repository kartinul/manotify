# Send a macOS notification from a JSON file

Put `send` options in a JSON file instead of a long line of flags.

```json
{
  "$schema": "https://raw.githubusercontent.com/kartinul/manotify/main/schema/send.schema.json",
  "title": "ship it?",
  "body": "savecodex compiled in 3.2s",
  "sender": "ci",
  "symbol": "hammer.fill",
  "color": "orange",
  "action": ["yes:Ship", "no:Wait"],
  "action-opt": ["no:destructive"],
  "user-info": {"build": 42},
  "wait": true
}
```

```sh
choice=$(manotify -f ship.json)
```

## Format

Keys are the long option names from [send](send.md), without the dashes: `title`, `attach-type`, `in`, `repeat`, and so on. `-sf` is `symbol`.

| Value | Becomes |
|---|---|
| `"text"` or `5` | `--key=text`, so values that start with `-` are fine |
| `true` | `--key` |
| `false` or `null` | left out |
| `["a", "b"]` | the option once per item, for `action`, `attach`, `palette`, … |
| `user-info` object or array | stored as its JSON text |

An unknown key fails like an unknown flag:

```
Error: Unknown option '--bogus'. Did you mean '--body'?
```

## Schema

[`schema/send.schema.json`](https://github.com/kartinul/manotify/blob/main/schema/send.schema.json) lists every key with its type. Add the `$schema` line above and VS Code and other editors autocomplete keys and flag typos.

## Mixing with flags

Flags on the command line win over the file. Repeatable ones like `-A` add to the file's list.

```sh
manotify -f ship.json -t "ship v2?"   # same file, new title
manotify -f ship.json -D              # print the request, send nothing
```

## Limits

- Paths (`image`, `attach`, `open`) are relative to the current directory, not to the JSON file.
- A flag set in the file can't be turned off on the command line, since there is no `--no-wait`.
- Don't also pass the title as a bare argument when the file has `title`: use `-t` to override.
- `--repeat` on the command line needs `--in` or `--at` there too, even if the file has `in`.
- `-f` reads a path, not stdin.

Reference: [send: JSON file](send.md#json-file)
