# pi-safe

Optional bubblewrap (`bwrap`) sandbox launcher for the [pi coding agent](https://github.com/earendil-works/pi).

It gives pi read-write access to the current working directory while hiding common
secret locations and `.env` files from the tools pi runs.

## What it masks

- `~/.ssh`
- `~/.gnupg`
- `~/.aws`
- `~/.config/gh`
- `~/.netrc`
- `~/.git-credentials`
- `~/.pi/agent/pi.env` (sourced by the launcher before entering the sandbox)
- `.env` and `.env.*` files in the working directory (up to depth 4)

The working directory is bound read-write; `/nix/store` and the rest of the
filesystem are read-only; `/tmp` and `/dev/shm` are fresh tempfs mounts; the
running user's `/run/user/<uid>` is bound read-write for Wayland/PipeWire/D-Bus.

## Requirements

- Linux with bubblewrap (`bwrap`)
- `HOME` set
- `pi` on `PATH` or `PI_SAFE_CMD` set

## Usage

```sh
pi-safe [pi arguments...]
```

Environment overrides:

- `PI_SAFE_CMD`: command to launch inside the sandbox (default: `pi`)
- `PI_SAFE_BWRAP`: bubblewrap binary (default: `bwrap`)

Example:

```sh
cd ~/project/untrusted-repo
pi-safe
```

## Limitations

- **Not a complete secret boundary.** Environment variables sourced from
  `~/.pi/agent/pi.env` remain inherited by pi and by commands it spawns.
- Network access is shared with the host; this wrapper isolates filesystem
  visibility, not networking.
- Masking `~/.ssh` and `~/.config/gh` means `git push` over SSH and `gh` will
  not work inside the sandbox. Run those outside, or use HTTPS credentials
  deliberately if needed.
- `~/.pi` sessions, npm packages, voice cache, and common caches
  (`.cache`, `.gradle`, `.m2`, `.npm`) are bound read-write if present.
- Project-local `.env` scanning inspects filenames only, never contents.

## Test

```sh
./tests/test-safe.sh
```

The test creates a temporary fake home and repository under `/tmp`; it never
touches real secrets.
