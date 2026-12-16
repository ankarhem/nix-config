# agy (Antigravity CLI)

Spawn agy as an interactive child terminal through Herdr's `hc`:

```sh
hc run --bg --outlive-parent --no-notify --cwd <dir> --name <name> -- \
  agy --dangerously-skip-permissions --mode plan -i "$(cat <prompt.md>)"
```

- `-i` keeps the TUI alive: Herdr shows it as an agent with working/idle state, and it takes follow-ups.
- `--dangerously-skip-permissions` always, or agy asks for every tool.
- `--mode plan` for reviews and other read-only work; drop it when agy should edit. `--add-dir <dir>` gives it more folders.
- The parent defaults to `$HC_TERMINAL_ID`, so agy appears under the current session. `--outlive-parent` changes only its lifetime. Never start agents with `herdr-app do tab.new` (top-level sessions) or the old `herdr` CLI / `herdr server` (invisible).
- A new folder first shows a folder-trust prompt (`hc ls` says "blocked (auth)"): `hc keys <name> enter`.

Drive it:

- Wait: `hc wait <name> --timeout 3500` returns when agy goes idle; run it in a monitor command that echoes a sentinel. Several: `hc wait --children any|all`.
- Read: `hc read <name> --lines 400 > <file>`. Plain `hc read` prints only the visible screen and cuts the top off a long report.
- Follow up in the same context: `hc send <name> "<text>"`.
- Status: `hc get <name>`, `hc ls`. Done: `hc kill <name>`.

Never `agy -p` (print mode): without skip-permissions it denies tools and exits 0 with empty output, and either way there is no agent pane and no follow-up.
