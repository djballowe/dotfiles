# Copying from Herdr over SSH

On the Herdr host, link `config.toml` to `~/.config/herdr/config.toml`
and `scrollback.vim` to `~/.vim/plugin/herdr-scrollback.vim`. The hook
uses Vim and the system `base64` command. It runs only for Herdr scrollback
files in Vim.

On each client, use a terminal that accepts OSC 52 clipboard writes.
If running tmux locally, load the updated tmux config or run
`tmux set -s set-clipboard on` for the current server. This lets programs
in any pane, including remote programs, overwrite the local clipboard.

Drag to copy, or press `Ctrl+A [` to open scrollback, select with `v` or
`V`, and press `y`. Use `:q` to return to the pane. Paste with the client
terminal's usual paste shortcut.
