# Git

Config: [`git/.gitconfig`](../git/.gitconfig) → `~/.gitconfig`

## Identity and defaults

- `user.name` / `user.email` are set in the file.
- `init.defaultBranch = main`
- `core.editor = nvim`
- `core.pager = less -FRX`
- `core.autocrlf = input`, whitespace warnings for trailing space and
  space-before-tab.
- `color.ui = auto`, `column.ui = auto`
- `status.short = true`, `status.branch = true`
- `branch.sort = -committerdate`

## Workflow behaviour

| Setting | Effect |
| --- | --- |
| `push.default = simple` | Push current branch to its upstream |
| `push.autoSetupRemote = true` | First push sets the upstream automatically |
| `push.followTags = true` | Push annotated tags |
| `pull.rebase = true` | Pull rebases instead of merging |
| `fetch.prune = true` | Delete stale remote-tracking branches on fetch |
| `rebase.autoStash = true` | Stash/pop automatically before rebasing |
| `rebase.autoSquash = true` | Respect autosquash fixup/squash commits |
| `merge.conflictStyle = zdiff3` | More readable conflict markers |
| `rerere.enabled = true` | Reuse recorded resolutions |
| `diff.algorithm = histogram` | Better diff output |
| `diff.colorMoved = default` | Highlight moved code |
| `help.autocorrect = prompt` | Ask before running a suggested command |

A GitHub CLI credential helper snippet is included commented out.

## Aliases

| Alias | Command |
| --- | --- |
| `st` | `status` |
| `co` | `checkout` |
| `sw` | `switch` |
| `br` | `branch` |
| `cm` | `commit -m` |
| `ca` | `commit --amend --no-edit` |
| `aa` | `add -A` |
| `d` | `diff` |
| `ds` | `diff --staged` |
| `undo` | `reset --soft HEAD~1` |
| `unstage` | `restore --staged` |
| `last` | `log -1 --stat` |
| `lg` | `log --oneline --graph --decorate -20` |
| `lga` | `log --oneline --graph --decorate --all` |
| `cleanup` | Delete local branches already merged into the current branch (keeps `main`/`master`) |
