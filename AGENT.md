# AGENT.md — NixOS/Home-Manager-Repo

Persönliche NixOS- und Home-Manager-Config für mehrere Hosts, als Nix Flake aufgebaut.
Diese Datei soll zukünftigen AI-Sessions helfen, sich schnell im Repo zurechtzufinden.

## Repo-Layout

```
flake.nix            # Flake-Definition: Inputs, Hosts, Outputs
host/                 # NixOS-Module pro Host
  common/             # gemeinsame Module (siehe unten)
  vividesk/           # Desktop, x86_64, AMD + ROCm, Zen-Kernel, systemd-boot
  vivibook/           # Laptop, x86_64, Intel, Hibernate
  crapbook/           # Laptop, x86_64, Intel
  seniorbook/         # Laptop, x86_64
  sopinian/           # (Name mit "i", nicht "y" — Vorsicht bei Typos)
home/
  common/
    global/           # Home-Manager-Grundlage (username, FLAKE-Env-Var, ...)
    features/         # feature-basierte Module: cli, gui, work, social,
                      # virtualisation, extra, gui-plasma
  vivian/             # je ein <hostname>.nix pro Host (User vivian)
modules/
  nixos/              # importiert als outputs.nixosModules (derzeit leer)
  home-manager/       # importiert als outputs.homeManagerModules (derzeit leer)
overlays/             # Nixpkgs-Overlays (outputs.overlays)
pkgs/                 # eigene Pakete (outputs.packages)
```

## Wie das Flake funktioniert

- `flake.nix` deklariert die Hosts in einem `hosts`-Attribut:
  jeder Eintrag hat `arch` (alle `x86_64-linux`) und `users` (alle `[ "vivian" ]`).
- `nixosConfigurations` wird über `lib.nixosSystem` generiert und importiert
  jeweils `./host/<hostname>` als Modul.
- `homeConfigurations` erzeugt für jeden Host+User eine HM-Config namens
  `<username>@<hostname>` und importiert `./home/<username>/<hostname>.nix`.
- `specialArgs` enthält `inputs` und `outputs` — in allen Host- und Home-Modulen
  stehen daher `inputs` und `outputs` als Argumente zur Verfügung.
- Alle Inputs folgen `nixpkgs` (nixos-26.11): `hardware`, `sops-nix`,
  `home-manager`, `firefox-addons` (NUR-Expressions).

## Wichtige Konventionen

- **Modul-Importe:** Hosts importieren Module relativ, z. B.
  `../common/global`, `../common/optional/gnome.nix`.
  Host-spezifische Dateien liegen direkt im Host-Verzeichnis
  (z. B. `storage.nix`, `networking.nix`, `hibernate.nix`).
- **Optionale Features** liegen unter `host/common/optional/` und werden
  gezielt pro Host importiert — nicht automatisch.
- **Home-Features** liegen unter `home/common/features/<feature>/` und werden
  in `home/vivian/<hostname>.nix` importiert.
- **Hardware-Module:** AMD-Hosts (vividesk) nutzen `common-cpu-amd`,
  `common-gpu-amd`, ROCm-Pakete, CoreCtrl, `linux_zen`.
  Intel-Hosts nutzen `common-cpu-intel`.
- **Kernel:** Die meisten Hosts laufen mit `pkgs.linuxKernel.packages.linux_zen`
  und `systemd-boot` (EFI). `stateVersion` ist `24.05`.
- **Secrets:** `sops-nix` ist ein Flake-Input; sensible Werte gehören
  nicht in Plaintext in die Module (git ist öffentliches Wissen).

## Häufige Aufgaben / schnelle Orientierung

| Aufgabe | Wo hingehen |
|---|---|
| Paket für einen Host ändern | `host/<host>/<thema>.nix` |
| Gemeinsames NixOS-Feature für mehrere Hosts | `host/common/optional/<feature>.nix` + in den Host-Modulen importieren |
| Home-Manager-Änderung (z. B. Git, SSH, Firefox) | `home/common/features/<feature>/...` |
| Host-spezifisches HM | `home/vivian/<hostname>.nix` |
| Neues Paket overlay | `overlays/default.nix` |
| Eigenes Paket | `pkgs/default.nix` |
| Host hinzufügen | `hosts`-Attribut in `flake.nix` + `host/<name>/default.nix` + `home/vivian/<name>.nix` |

## Nützliche Befehle

```sh
# Flake neu evaluieren
nix flake check
nix flake show

# NixOS-Config für einen Host bauen
nix build .#nixosConfigurations.vividesk

# Home-Manager-Config für einen User@Host bauen
nix build .#homeConfigurations.vivian@vividesk

# Host aktualisieren (mit sops-nix-Workflow, wenn secrets beteiligt sind)
# (typisch: sops-nix host update, siehe sops-nix-Repo)
```

## Hinweise / Stolperfallen

- Der Host heißt **sopinian** (i), nicht "sopinin".
- `modules/nixos` und `modules/home-manager` sind aktuell leere Platzhalter —
  echte Logik steht in `host/` und `home/`.
- `home/common/global` setzt `home.username` und `home.homeDirectory`
  mit `mkDefault`, sodass einzelne Hosts das überschreiben können.
- `nixpkgs.config.allowUnfree = true` und `permittedInsecurePackages`
  sind in `home/common/global` gesetzt.
- `vividesk` hat PipeWire-Configs für HDMI-Monitore und deaktiviert
  die AMD-Grafikkarte in WirePlumber — bei Audio-Änderungen dort reinschauen.
