# Project overview

This repository contains my personal flake-based NixOS configuration.

## Environment

- Main host: astuf
- Laptop: ASUS TUF Gaming A14 FA401GM
- Window manager: Niri
- Terminal: Foot
- Keyboard layout: Colemak

## Configuration rules

- Prefer declarative configuration.
- Follow the existing repository structure.
- Reuse existing modules where possible.
- Avoid unnecessary dependencies.
- Do not use imperative workarounds when a declarative
  solution exists.
- Check option availability against the pinned nixpkgs
  and Home Manager versions.
- Explain why each significant change is necessary.
- Do not update flake.lock unless explicitly requested.
- Do not modify unrelated configuration files.
- Never push or commit
- Main inspiration is https://github.com/joinemm/nix-infra / `~/documents/development/nix-infra`

## Validation

- Check changes using nix flake check.
- Build the astuf configuration before suggesting deployment.
- Never execute sudo or nixos-rebuild switch automatically.
- Never reboot the system automatically.
- Do not read or expose secrets, private keys or credentials.
- Show a summary of changes and potential side effects.
- Primarily using nh (like `nh os switch ~/documents/development/flakentsov#astuf`)
- Never push or commit
