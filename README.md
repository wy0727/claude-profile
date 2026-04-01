# claude-profile

A lightweight shell tool for managing multiple **Claude Code profiles** on one machine.

It lets you maintain separate environments such as `default`, `work`, and `personal`, each with its own:

- `settings.json`
- `env.sh`
- `description.txt`

You can switch the default profile or launch Claude Code with a specific profile on demand.

---

## Features

- Multi-profile management
- Default initialization with `default`, `work`, and `personal`
- Switch current default profile
- Launch Claude Code with a specific profile
- Edit profile files
- Clone, rename, and delete profiles
- Add profile descriptions
- Validate profile integrity
- Bash and Zsh completion support
- One-line installer

---

## Directory Layout

Each profile lives in its own directory:

```text
~/.claude/
├── profiles/
│   ├── default/
│   │   ├── settings.json
│   │   ├── env.sh
│   │   └── description.txt
│   ├── work/
│   │   ├── settings.json
│   │   ├── env.sh
│   │   └── description.txt
│   └── personal/
│       ├── settings.json
│       ├── env.sh
│       └── description.txt
├── settings.json
├── active_profile
└── claude-profile.sh
```

### File roles

- `profiles/<name>/settings.json`  
  Claude Code config for that profile
- `profiles/<name>/env.sh`  
  Environment variables injected when launching with that profile
- `profiles/<name>/description.txt`  
  Human-readable description for the profile
- `~/.claude/settings.json`  
  Symlink pointing to the active profile's `settings.json`
- `~/.claude/active_profile`  
  Stores the current default profile name

---

## Installation

### Install from local repository

```bash
chmod +x install.sh
./install.sh
```

Then reload your shell:

```bash
source ~/.bashrc
# or
source ~/.zshrc
```

---

## Quick Start

### List profiles

```bash
claude-profile list
```

### Show current default profile

```bash
claude-profile current
# or
claudecurrent
```

### Switch default profile

```bash
claudeuse work
claudeuse personal
```

### Launch Claude Code with a specific profile

```bash
claudep work
claudep personal
claudep default
```

Using `claudep` is recommended because it launches Claude Code with the correct profile environment injected for that process.

---

## Commands

### Initialize default profiles

```bash
claude-profile init
```

Creates:

- `default`
- `work`
- `personal`

---

### List profiles

```bash
claude-profile list
```

---

### Show current profile

```bash
claude-profile current
```

---

### Create a new profile

```bash
claude-profile create staging
```

---

### Switch current default profile

```bash
claude-profile use work
```

Shortcut:

```bash
claudeuse work
```

---

### Execute a command with a specific profile

If no command is provided, `claude` is used by default.

```bash
claude-profile exec work
claude-profile exec personal -- claude
claude-profile exec work -- env | grep ANTHROPIC
```

Shortcut:

```bash
claudep work
```

---

### Edit profile files

```bash
claude-profile edit work settings
claude-profile edit work env
claude-profile edit work desc
```

Targets:

- `settings`
- `env`
- `desc`

---

### Clone a profile

```bash
claude-profile clone work work-readonly
```

---

### Rename a profile

```bash
claude-profile rename personal private
```

---

### Delete a profile

```bash
claude-profile delete staging
```

Notes:

- `default` cannot be deleted

---

### Describe a profile

Write description:

```bash
claude-profile describe work "Work environment with production key"
```

Read description:

```bash
claude-profile describe work
```

---

### Show profile summary

```bash
claude-profile show work
```

Displays:

- whether the profile is active
- description content
- whether required files exist

---

### Validate profiles

Validate all:

```bash
claude-profile validate
```

Validate one:

```bash
claude-profile validate work
```

Checks:

- `settings.json` exists
- `env.sh` exists
- `env.sh` has a proper shebang
- `description.txt` exists

---

### Show profile paths

```bash
claude-profile path work
```

---

### Print env file

```bash
claude-profile print-env work
```

---

## Profile File Examples

### `settings.json`

```json
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "env": {},
  "permissions": {
    "allow": [
      "Bash(git status)",
      "Bash(ls *)"
    ],
    "deny": [
      "Read(./.env)",
      "Read(./.env.*)"
    ]
  }
}
```

### `env.sh`

Direct API key example:

```bash
#!/usr/bin/env bash
export ANTHROPIC_API_KEY="your-key"

unset ANTHROPIC_AUTH_TOKEN
unset ANTHROPIC_BASE_URL
unset ANTHROPIC_CUSTOM_MODEL_OPTION
unset ANTHROPIC_CUSTOM_MODEL_OPTION_NAME
unset ANTHROPIC_CUSTOM_MODEL_OPTION_DESCRIPTION
```

Gateway / proxy example:

```bash
#!/usr/bin/env bash
unset ANTHROPIC_API_KEY

export ANTHROPIC_BASE_URL="https://your-proxy.example.com"
export ANTHROPIC_AUTH_TOKEN="your-token"
export ANTHROPIC_CUSTOM_MODEL_OPTION="gateway/claude-opus"
export ANTHROPIC_CUSTOM_MODEL_OPTION_NAME="Gateway Opus"
export ANTHROPIC_CUSTOM_MODEL_OPTION_DESCRIPTION="Proxy route"
```

---

## Recommended Usage

### Recommended: launch per use

```bash
claudep work
claudep personal
```

Advantages:

- explicit profile on every launch
- less chance of mixing environments
- ideal when switching often

### Optional: switch default, then launch

```bash
claudeuse work
claude
```

Good when you stay in one profile for a long terminal session.

---

## Verifying Profile Switching

### Show current default profile

```bash
claude-profile current
```

### Check the active symlink

```bash
ls -l ~/.claude/settings.json
```

### Show whether a profile is active

```bash
claude-profile show work
```

### Verify injected environment variables

```bash
claude-profile exec work -- env | grep ANTHROPIC
claude-profile exec personal -- env | grep ANTHROPIC
```

If the output differs, the environments are isolated correctly.

---

## Shell Integration

The installer adds these helpers:

- `claudep <profile>`  
  Launch Claude with a specific profile
- `claudeuse <profile>`  
  Switch default profile
- `claudecurrent`  
  Show current profile

It also enables completion for:

- Bash
- Zsh

---

## Design

This tool uses one directory per profile:

- `settings.json` for Claude Code config
- `env.sh` for runtime environment variables
- `description.txt` for human-readable notes

When switching the default profile, the tool updates:

```bash
~/.claude/settings.json
```

to point at the selected profile's `settings.json`.

When executing a command with a given profile, the tool:

1. unsets common Claude-related environment variables
2. sources that profile's `env.sh`
3. executes the command in that environment

This reduces cross-profile contamination.

---

## Security Notes

- Keep `default` as a safe fallback profile
- `env.sh` may contain sensitive values
- Do not commit real secrets
- Commit only templates or examples
- Add local runtime files to `.gitignore` if needed

---

## Suggested Repository Layout

```text
.
├── claude-profile
├── claude-profile.sh
├── install.sh
├── examples/
│   ├── settings.json
│   ├── env.work.sh
│   └── env.personal.sh
├── README.md
├── CHANGELOG.md
├── LICENSE
└── .gitignore
```

---

## Roadmap

Possible future improvements:

- prompt indicator for current profile
- colored output
- `doctor` command
- import/export profiles
- project-local automatic switching

---

## License

MIT
