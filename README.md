# Below Boil for Claude Code

A Claude Code plugin that tells Claude when this Mac's memory is slow, so it can run heavy work (builds, large
scripts, containers, several subagents) one thing at a time, pick a lighter approach, or wait. It runs on a Mac and
does nothing elsewhere.

It works without the Below Boil app. On its own it only advises: it never blocks or holds a tool call, and Claude
decides what to do. That part is a shell script you can read, `plugin/bin/belowboil`.

The plugin is the part Claude hears. The [Below Boil app](https://belowboil.com/?utm_source=github&utm_medium=readme&utm_campaign=plugin) is the part you see: a menu bar
panel with your Mac's memory, your Claude sessions and their token use, and the controls for what Claude does when
memory is slow. See [With the Below Boil app](#with-the-below-boil-app).

## Install

```bash
claude plugin marketplace add sudhanshujha1999/below-boil-plugin
```

```bash
claude plugin install below-boil@below-boil
```

Sessions started after that have it.

If you have the Below Boil app, connect Claude Code from its Settings instead. It installs this same plugin from inside
the app, and Claude Code keeps only one of the two: adding this repo after the app's is refused, and connecting the app
after this repo switches the plugin over to the app's copy.

## When it speaks

It runs at session start, on each prompt, and before `Agent`, `Task`, `Workflow` and `Bash` tool calls. Most of the
time it says nothing.

Without the app, memory counts as slow when macOS reports critical memory pressure, or when it is reading data back
from swap at 20 MB a second or more. Claude is told once, again every 15 minutes while it lasts, and once more when
memory has been fine for a minute.

The swap rate comes from comparing two readings no more than two minutes apart. The first call after a longer quiet
spell goes by the pressure level alone. A single reading can call memory slow, so a short spike can produce a note.

## With the Below Boil app

On its own the plugin can only tell Claude. With the [app](https://belowboil.com/?utm_source=github&utm_medium=readme&utm_campaign=plugin) installed you also get:

- A menu bar panel: memory, CPU, temperature and fans at a glance, and which apps are using the most memory, with
  Quit and Force Quit.
- Your Claude Code sessions and their token use by day, priced at API list prices.
- A choice of what Claude does when memory is slow: inform (what the plugin does now), hold heavy work until there
  is room, or deny it.
- Codex can be connected too, from the same Settings.
- A Mac notification when memory stays slow.

You don't need to reinstall anything. Once the app is in Applications, this plugin hands every call to it, and the
app's Settings shows Claude Code as connected.

### How the two work together

When the app is installed, the plugin runs the command inside the app. While the app is running, Claude gets its
reading (which names the app using the most memory) and follows the mode you chose in its Settings: inform, hold or
deny. If you have an older version of the app installed and it is not running, the plugin says nothing until you
update the app.

The app's command reads the app's status file, `~/Library/Application Support/Below Boil/status.json`, and for a `Bash`
call it sorts the command into a class (build, test, install, container, media or none) and then drops it. The command
is never stored or printed.

## What it reads without the app

- The kernel's memory pressure level (`sysctl`) and its running count of swap-ins (`vm_stat`).
- The JSON Claude Code passes to each hook, checked to be valid and read only for the session id. The tool name and
  the command are not read from it.

It makes no network calls.

## What it writes

Without the app, everything goes in the plugin's data folder, which Claude Code names and keeps under
`~/.claude/plugins/data/`:

- `swap-samples`: a few recent times and swap-in counts.
- `sessions/`: what each session was last told, so a note is not repeated. Made only once there is something to say,
  and entries older than two days are removed.

If the plugin data folder is not known, for example when you run the command yourself, the same files go in
`~/Library/Caches/Below Boil`. There is no log.

With the app, the command keeps session records in `~/Library/Caches/Below Boil` and adds to a log,
`gate-log.jsonl`, next to the app's status file.

## Remove it

```bash
claude plugin uninstall below-boil@below-boil
```

```bash
claude plugin marketplace remove below-boil
```

Without the app, you can also delete `~/Library/Caches/Below Boil`, and `below-boil-below-boil` under
`~/.claude/plugins/data/`, if they are still there.
