# jvscripts

Personal collection of utility scripts and systemd user services for Linux.

## Contents

- [Systemd Services](#systemd-services) - Automated background services
- [Shell Scripts](#shell-scripts) - Command-line utilities
- [Bash Configuration](#bash-configuration) - Shell environment setup

---

## Systemd Services

User-level systemd services for automated workflows. No root/admin privileges required.

Located in: `systemd/services/`

### NAS Backup Service

Automated hourly backup to NAS (office LAN only, skips VPN).

**Features:**
- Runs every hour automatically
- Only backs up when on office LAN (detects Cloudflare VPN)
- Uses rsync over SSH with compression
- Logs all activity

**Quick Start:**
```bash
# Configure settings
nano systemd/services/nas-backup.sh

# Install and enable
mkdir -p ~/.config/systemd/user
ln -sf ~/jvscripts/systemd/services/nas-backup.{service,timer} ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now nas-backup.timer
```

[Full documentation →](systemd/services/README.md#nas-backup-service)

### Git Auto-Save Service

Automatically saves uncommitted work to backup branches on logout.

**Features:**
- Runs on logout/shutdown
- Creates dated branches: `$USER/automations/backup/YYYY-MM-DD_BRANCH`
- Respects `.gitignore`
- Excludes binary files and files > 1MB
- Preserves working directory state (untracked files stay untracked)

**Quick Start:**
```bash
# Configure search directories
nano systemd/services/git-autosave.sh

# Install and enable
mkdir -p ~/.config/systemd/user
ln -sf ~/jvscripts/systemd/services/git-autosave.service ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now git-autosave.service
```

[Full documentation →](systemd/services/README.md#git-auto-save-service)

---

## Shell Scripts

### asymptote-eqn

Calculate exponential-saturation and tanh equations that reach a requested
fraction of their asymptote at a given x-coordinate. The equations are scaled
by `A`, the desired asymptote value.

```bash
# Reach 99.9% of the asymptote at x = 256
asymptote-eqn 256 3
```

The second argument is the number of 9s: `1` means 90%, `2` means 99%, and
`3` means 99.9%.

### ssh-askpass-secretspec

SSH askpass helper that reads per-user passwords from SecretSpec and falls back
to `systemd-ask-password` on Linux, or a controlling terminal elsewhere, for
missing credentials or nonstandard prompts.

Configure a SecretSpec manifest at
`~/.config/opencode/ssh-secretspec.toml` with keys such as
`SSH_PASSWORD_ALICE` and `SSH_PASSWORD_ROOT`, then launch OpenCode with:

```bash
# Example manifest for 1Password-backed credentials:
[providers]
infra = "onepassword://Infrastructure"

[profiles.default]
SSH_PASSWORD_ALICE = { ref = { item = "SSH Passwords", field = "alice" }, providers = ["infra"] }
SSH_PASSWORD_ROOT = { ref = { item = "SSH Passwords", field = "root" }, providers = ["infra"] }
```

```bash
export SSH_ASKPASS="$HOME/jvscripts/ssh-askpass-secretspec"
export SSH_ASKPASS_REQUIRE=force
opencode
```

### Home Manager

```nix
{
  imports = [ inputs.jvscripts.homeManagerModules.ssh-askpass-secretspec ];

  programs.sshAskpassSecretspec.enable = true;
}
```

The module installs the helper with `secretspec` and `systemd-ask-password` in
its runtime environment, then exports the required `SSH_ASKPASS` variables. Configure a shared password with
`programs.sshAskpassSecretspec.key`, or change the default per-user key prefix
with `programs.sshAskpassSecretspec.prefix`.

Use `SSH_ASKPASS_SECRETSPEC_KEY=SSH_PASSWORD` when all users share one
credential. Set `SSH_ASKPASS_NO_FALLBACK=1` to fail instead of prompting.

Run `~/jvscripts/ssh-askpass-secretspec --self-test` to check local parsing.

### omnimv

Intelligent move command that automatically uses `git mv` for tracked files, regular `mv` otherwise.

**Usage:**
```bash
# Add to PATH or create alias
alias mv="~/jvscripts/omnimv"

# Works like regular mv, but git-aware
mv tracked-file.txt new-location/
mv untracked-file.txt another-location/
```

**Features:**
- Detects git repositories automatically
- Uses `git mv` for tracked files (preserves history)
- Uses regular `mv` for untracked files
- Supports all standard mv flags
- Drop-in replacement for mv

### plantpreview

Watch PlantUML files and display live terminal previews using `timg`.

**Usage:**
```bash
# Watch current directory
~/jvscripts/plantpreview

# Watch specific directory
~/jvscripts/plantpreview ~/diagrams/
```

**Features:**
- Watches for `.puml` file changes
- Automatically renders to PNG
- Displays in terminal using timg
- Shows all existing diagrams on startup

**Dependencies:**
- `inotifywait` (inotify-tools)
- `plantuml`
- `timg`

### list_cpp_includes.sh

List all unique `#include` statements from C++ source files in directories.

**Usage:**
```bash
# List all includes
~/jvscripts/list_cpp_includes.sh src/ include/

# Global includes only (<...>)
~/jvscripts/list_cpp_includes.sh -g src/

# Local includes only ("...")
~/jvscripts/list_cpp_includes.sh -l src/

# Filter out STL headers
~/jvscripts/list_cpp_includes.sh --no-stl src/

# Headers only (from .h/.hpp files)
~/jvscripts/list_cpp_includes.sh -H src/
```

**Features:**
- Scans `.cpp`, `.hpp`, `.h`, `.cc`, `.cxx` files
- Separates global and local includes
- Can filter out STL headers
- Useful for dependency analysis

### replace_in_files

Parallel sed-style find-and-replace across multiple files using ripgrep for discovery.

**Usage:**
```bash
# Modify Python files in place
replace_in_files -t py 's/foo/bar/g' src/ lib/

# Dry-run: show what would change in Markdown files
replace_in_files -t md -d 's/old/new/g' docs/

# Multiple file types
replace_in_files -t py -t js 's/TODO/FIXME/g' .

# Create backup files before modifying
replace_in_files -b .bak 's/foo/bar/g' ./

# Limit to 4 parallel jobs
replace_in_files -j 4 's/foo/bar/g' src/
```

**Options:**
- `-t, --type TYPE` - Filter by file type (ripgrep types: py, js, rs, md, etc.)
- `-j, --jobs NUM` - Max parallel jobs (default: nproc)
- `-b, --backup EXT` - Create backup files with extension (e.g., .bak, .orig)
- `-d, --dry-run` - Preview changes without modifying files
- `-h, --help` - Show help message

**Features:**
- Modifies files in place by default (use `-d` for dry-run)
- Automatically skips binary files
- Parallel processing (up to nproc jobs)
- Ripgrep-based file type filtering
- Optional backup files before modification
- Shows diffs in dry-run mode

**Dependencies:**
- `ripgrep` (rg)
- `sed`
- `xargs`

### find-git-repos

Recursively find all git repositories within specified directories.

**Usage:**
```bash
# Find all git repos in a directory
~/jvscripts/find-git-repos ~/projects

# Search multiple directories
~/jvscripts/find-git-repos ~/work ~/personal ~/src

# Use in scripts
for repo in $(~/jvscripts/find-git-repos ~/projects); do
  echo "Repository: $repo"
  git -C "$repo" status -s
done
```

**Features:**
- Recursively searches for `.git` directories
- Outputs repository root paths (not `.git` paths)
- Supports multiple search paths
- Fast and simple
- Useful for batch operations across repositories

### my-prs

Display pull requests you authored or merged during a time window as Markdown.

**Usage:**
```bash
# PRs from the last week (default)
~/jvscripts/my-prs

# Use a duration or an inclusive date
~/jvscripts/my-prs --since 30d
~/jvscripts/my-prs --since 2026-01-01

# Machine-readable output
~/jvscripts/my-prs --since 1w --json
```

### git-is-merged

Check if a git branch has been merged into another branch, detecting regular merges, squash merges, and rebase merges.

**Usage:**
```bash
# Check if current branch is merged into default branch
~/jvscripts/git-is-merged

# Check specific branch against default
~/jvscripts/git-is-merged feature/my-branch

# Check if one branch is merged into another
~/jvscripts/git-is-merged feature/my-branch main

# Exit code indicates status (0 = merged, 1 = not merged)
~/jvscripts/git-is-merged feature/my-branch && echo "Safe to delete!"
```

**Features:**
- Detects regular merge commits (fast-forward and merge commits)
- Detects squash merges (via patch-id matching)
- Detects rebase merges (via patch-id matching)
- Auto-detects repository default branch
- Clear visual output with ✓/✗ indicators
- Useful for cleaning up old branches

**Detection Methods:**
1. **Regular merge:** Checks if merge-base equals source commit
2. **Rebase merge:** Compares patch-ids of all commits
3. **Squash merge:** Matches cumulative diff against target commits

### git-squash-wip

Squash consecutive `wip:` commits into the following non-`wip` commit.

```bash
# Infer the range from the current branch upstream or origin default branch
git-squash-wip

# Explicitly select a range
git-squash-wip --commits origin/main..HEAD
```

The working tree must be clean. Rewritten history is backed up under
`refs/backup/git-squash-wip/`.

### merge-lockfile

Semantic git merge driver for common lock files. Auto-merges disjoint edits
(each branch touches different packages/inputs/plugins) and prompts
interactively when both sides change the same entry. Falls back to exit 1
without modifying the file in non-interactive contexts (CI, IDE).

**Supported formats:**

| File | Key unit |
|---|---|
| `flake.lock` | `.nodes[key]` (Nix flake inputs) |
| `lazy-lock.json` | top-level plugin entry (Neovim lazy.nvim) |
| `Cargo.lock` | `[[package]]` block by name + version |
| `uv.lock` | `[[package]]` block by name + version |

**Setup (in each repo that wants the driver):**

```ini
# .gitattributes
flake.lock      merge=lockfile
lazy-lock.json  merge=lockfile
Cargo.lock      merge=lockfile
uv.lock         merge=lockfile
```

```bash
# git config (local or global)
git config merge.lockfile.driver 'merge-lockfile %O %A %B %P'
```

**Collision resolution:**

When both branches genuinely change the same entry, the driver shows a diff
and prompts:

```
--- Conflict: nixpkgs ---
--- ours
+++ theirs
...

Keep [o]urs / [t]heirs / [a]bort?
```

Choosing `a` (abort) leaves the file completely untouched and exits 1 so
normal git conflict markers are preserved. Choosing `o` or `t` stages that
resolution; the file is only written after all collisions in the file are
resolved.

**Test:**

```bash
./scripts/test-merge-lockfile.sh
```

---

## Bash Configuration

### mybashrc.sh

Personal bash configuration with useful aliases and settings.

**Usage:**
```bash
# Source in your ~/.bashrc
echo "source ~/jvscripts/mybashrc.sh" >> ~/.bashrc
```

**Features:**

**History:**
- Extended history (20,000 lines)
- Immediate history append
- No duplicate lines

**Aliases:**
- `ll`, `la`, `l` - ls variants
- `make` - Parallel make with `nproc` jobs
- `bush` - Tree view of files (using rg and tree)
- `mv` - Aliased to omnimv
- `e` - Opens `$EDITOR`
- `alert` - Desktop notifications for long commands

**Shell options:**
- `globstar` - `**` recursive glob patterns
- `histappend` - Append to history
- `checkwinsize` - Auto-update terminal size
- Color support for ls, grep, etc.

---

## Requirements

### Core
- Bash 4.0+
- Linux with systemd (for services)

### Optional Dependencies
- **asymptote-eqn:** `python3`
- **NAS Backup:** `rsync`, `ssh`
- **Git Auto-Save:** `git`
- **plantpreview:** `inotifywait`, `plantuml`, `timg`
- **mybashrc bush alias:** `ripgrep`, `tree`

---

## License

Personal scripts - use at your own risk.

---

## Contributing

These are personal scripts, but feel free to fork and adapt to your needs!

For issues or suggestions, open an issue or PR.
