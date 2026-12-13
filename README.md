# NixOS & Nix-Darwin Dendritic Configuration

A dendritic NixOS configuration using [den](https://den.denful.dev/), an aspect-oriented framework for composable, cross-platform Nix configurations.

## Structure

```
.
├── flake.nix               # Entrypoint — delegates everything to modules/
├── flake.lock
├── modules/
│   ├── den.nix             # Den flake module + home-manager wiring
│   ├── defaults.nix        # Global defaults applied to all hosts and users
│   ├── hosts.nix           # Host and user entity declarations
│   │
│   ├── hosts/              # Per-host aspects and hardware config
│   │   ├── x1gland/        # ThinkPad X1 Carbon (laptop)
│   │   ├── workgland/      # Workstation
│   │   ├── minigland/      # Mini PC
│   │   └── ECS-196025/     # MacBook (nix-darwin, aarch64-darwin)
│   │
│   ├── kandread.nix    # User aspect — composes all user-facing aspects
│   ├── audio.nix       # Pipewire audio
│   ├── calendar.nix    # Khal + vdirsyncer
│   ├── comms.nix       # Zulip, Zoom
│   ├── davmail.nix     # DavMail Exchange gateway (home-manager service)
│   ├── devel.nix       # Development tools
│   ├── emacs.nix       # Emacs (emacs-git-pgtk + packages)
│   ├── email.nix       # mu + mbsync + account config
│   ├── fish.nix        # Fish shell + plugins
│   ├── fonts.nix       # System fonts (Nerd Fonts, Fira, etc.)
│   ├── git.nix         # Git config
│   ├── gpg.nix         # GPG agent + pinentry
│   ├── kitty.nix       # Kitty terminal
│   ├── llm.nix         # LLM tools (Ollama, etc.)
│   ├── locale.nix      # Timezone and locale
│   ├── media.nix       # Multimedia tools
│   ├── networking.nix  # NetworkManager
│   ├── pdf.nix         # PDF tools
│   ├── rift.nix        # Rift tiling window manager (darwin only)
│   ├── searx.nix       # SearXNG metasearch (workgland)
│   ├── sops.nix        # Secrets management via sops-nix + GPG
│   ├── ssh.nix         # SSH client config
│   ├── tailscale.nix   # Tailscale VPN
│   ├── utilities.nix   # CLI utilities
│   └── writing.nix     # LaTeX, Typst, Pandoc
└── secrets/                # sops-encrypted secrets (secrets.yaml)
```

## Design

This configuration uses [den](https://den.denful.dev/)'s aspect-oriented model rather than traditional NixOS module files. The key ideas:

**Aspects** are the primary unit of configuration. Each aspect bundles NixOS, home-manager, and user-level config for a single concern in one place. For example, `emacs.nix` sets the nixpkgs overlay (NixOS), installs the package and extraPackages (home-manager), all in one file.

**Composition** happens through `includes`. The `kandread` user aspect includes all user-facing aspects. Host aspects include desktop environment and hardware aspects. Cross-cutting concerns like fonts and tailscale are in `den.default.includes` and applied everywhere.

**Platform branching** happens in `kandread.nix`, which is parametric on `host`: Linux/Wayland-specific aspects (sway, river, niri, waybar, foot, ...) sit in a `linuxOnly` list and are skipped on darwin hosts, while `rift` is added only on darwin. Move an aspect out of `linuxOnly` once it has been checked on darwin.

**Entities** are declared in `hosts.nix` — hosts and their users. Each host's `default.nix` declares host-specific aspects (desktop environment, hardware-specific services).

## Hosts

| Host | Platform | Description |
|------|----------|-------------|
| `x1gland` | `x86_64-linux` | ThinkPad X1 Carbon, GNOME |
| `workgland` | `x86_64-linux` | Workstation, NVIDIA |
| `minigland` | `x86_64-linux` | Mini PC |
| `ECS-196025` | `aarch64-darwin` | MacBook, nix-darwin + home-manager, Rift WM |

### Darwin notes

- Host aspects use a `darwin` class (instead of `nixos`) — see `modules/hosts/ECS-196025/default.nix`.
- Nix itself is managed by Determinate Nix, so `nix.enable = false` and nix-darwin leaves the daemon alone.
- GUI apps without a cached darwin build (e.g. Zotero, DavMail) are installed as Homebrew casks via nix-darwin's `homebrew` module. `onActivation.cleanup` is intentionally unset so existing casks aren't removed.
- Rift needs manual steps nix can't do (Accessibility permission, "Displays have separate Spaces"); see the comments in `modules/rift.nix`.

## Adding a New Host

1. Add the host declaration in `modules/hosts.nix`:
   ```nix
   den.hosts.x86_64-linux.newhostname.users.kandread = { };
   # or, for a Mac:
   den.hosts.aarch64-darwin.newhostname.users.kandread = { };
   ```

2. Create `modules/hosts/newhostname/hardware.nix` with hardware config (from `nixos-generate-config`), wrapped in a den aspect:
   ```nix
   { den, ... }:
   {
     den.aspects.newhostname.nixos = { ... }: {
       # hardware config here
     };
   }
   ```

3. Create `modules/hosts/newhostname/default.nix` with host-specific aspects:
   ```nix
   { den, ... }:
   {
     den.aspects.newhostname.nixos = { ... }: {
       networking.hostName = "newhostname";
       # other host-specific config
     };
   }
   ```

   For a darwin host, use the `darwin` class instead of `nixos` and set `nixpkgs.hostPlatform` and `system.stateVersion`; no `hardware.nix` is needed.

## Adding a New Aspect

Create a file in `modules/` — `import-tree` picks it up automatically:

```nix
{ ... }:
{
  den.aspects.myfeature = {
    nixos = { pkgs, ... }: {
      # NixOS config
    };
    homeManager = { pkgs, ... }: {
      # home-manager config
    };
  };
}
```

Then include it where needed — in `kandread.nix` for user-facing features, in a host's `default.nix` for host-specific features, or in `defaults.nix` for everything.

## Secrets

Secrets are managed with [sops-nix](https://github.com/Mic92/sops-nix) using GPG encryption. The encrypted `secrets/secrets.yaml` is committed to the repo; plaintext never is.

To edit secrets:
```bash
sops secrets/secrets.yaml
```

To add a new host key to the secrets, add its GPG fingerprint to `secrets/.sops.yaml` and re-encrypt:
```bash
sops updatekeys secrets/secrets.yaml
```

## Applying

```bash
# Build and switch (current host)
nixos-rebuild switch --flake .#

# Build without switching
nixos-rebuild build --flake .#

# macOS (nix-darwin)
darwin-rebuild switch --flake .#ECS-196025

# Check evaluation
nix flake check
```

**Disclaimer: The README file was generated using an LLM, the code was written the old-fashioned way: ~stealing~ inspired by others' configurations.**
