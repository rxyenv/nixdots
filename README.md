# nixdots

NixOS configuration for `byte`, an AMD gaming and workstation desktop.

Built with [flake-parts](https://flake.parts) and [import-tree](https://github.com/vic/import-tree). Host configs live in `modules/hosts/<name>/`; new hosts are auto-discovered, no `flake.nix` edits needed.

## Repository layout

- `modules/hosts/` contains machine configurations. Each host imports its own `_hardware-configuration.nix`, which `import-tree` skips because of the leading underscore.
- `modules/nixos/` contains shared system configuration. `profiles/` contains modules selected by each host.
- `modules/home-manager/` contains user configuration and application modules under `programs/`. Programs with separate config files keep them in a `config/` directory beside `default.nix`.
- `modules/desktop/` contains compositor, theming, and desktop session configuration.
- `modules/flake/` contains the module registry and development shells.
- `assets/wallpapers/` contains wallpaper images.

---

## Fresh install

### 1. Boot

Boot the [NixOS minimal ISO](https://nixos.org/download) and connect to the internet.

### 2. Clone the repo

```bash
sudo -i
nix-shell -p git
git clone https://github.com/rxyenv/nixdots.git /tmp/nixdots
cd /tmp/nixdots
```

### 3. Identify the SSDs

List the disks and their stable device paths:

```bash
lsblk -d -o NAME,SIZE,MODEL,SERIAL
ls -l /dev/disk/by-id/
```

Use paths such as `/dev/disk/by-id/nvme-Samsung_SSD_...`. Do not select a
partition path ending in `-part1`.

### 4. Partition and mount

For a blank system SSD, use a GPT partition table with a 1 GiB EFI System
Partition and an XFS root partition. If you use a secondary SSD, give it its own
XFS partition for `/data`.

Formatting erases the selected partitions. For an existing XFS installation,
mount the existing filesystems and skip the format commands.

Replace the partition paths below with the ones you identified using `lsblk`.

```bash
esp=/dev/disk/by-id/YOUR_SYSTEM_SSD-part1
root=/dev/disk/by-id/YOUR_SYSTEM_SSD-part2
mkfs.fat -F 32 "$esp"
mkfs.xfs "$root"
mount "$root" /mnt
mkdir -p /mnt/boot
mount "$esp" /mnt/boot
```

For an optional secondary SSD:

```bash
data=/dev/disk/by-id/YOUR_DATA_SSD-part1
mkfs.xfs "$data"
mkdir -p /mnt/data
mount "$data" /mnt/data
```

Verify the mounted devices and filesystem types with `findmnt -R /mnt`.

### 5. Generate the hardware configuration

```bash
nixos-generate-config --root /mnt
cp /mnt/etc/nixos/hardware-configuration.nix modules/hosts/byte/_hardware-configuration.nix
```

### 6. Install

```bash
nixos-install --flake "/tmp/nixdots#byte" --no-root-passwd
```

Set the `aman` user password inside the installed system, then reboot:

```bash
nixos-enter --root /mnt -c 'passwd aman'
reboot
```

Remove the live ISO when the machine restarts.

### 7. Post-install

Log in as `aman`, clone the repo to the expected path, and switch:

```bash
git clone git@github.com:rxyenv/nixdots.git ~/nixdots
nh os switch ~/nixdots
```

Home-manager activates automatically during the switch. If you installed a
secondary SSD, create a user-owned directory with
`sudo install -d -o aman /data/aman`. The boot menu waits five seconds for
you to pick an older generation.

---

## Day-to-day usage

```bash
# Rebuild and switch
nh os switch ~/nixdots

# Home-manager only
nh home switch ~/nixdots

# Update all flake inputs
nix flake update ~/nixdots

# Garbage collect (auto-managed, but manual trigger):
nix-collect-garbage -d
```

---

## Development

Run `nix develop .#rust` or `nix develop .#backend` from this checkout for the
Rust or backend toolchain. On workstation hosts, run `podman info` and
`podman compose` as your regular user.

## Backups

To enable Restic for `byte`:

1. On Debian, create a dedicated SSH account with write access to a repository
   directory. Use a separate repository per NixOS host. Authorize a dedicated
   backup SSH key and verify the server's host key before adding it to root's
   known hosts on the NixOS host.
2. Generate an age key on the NixOS host at `/var/lib/sops-nix/key.txt`,
   owned by root and readable only by root. Use the public recipient to encrypt
   `secrets/byte.yaml` with SOPS. The YAML needs these three encrypted values:

   - `restic_repository` uses a URI like
     `sftp:restic@debian.example:/srv/restic/byte`.
   - `restic_password` holds the independent repository password.
   - `restic_ssh_key` holds the dedicated SSH private key as a multiline value.

3. Add the encrypted YAML to Git and rebuild. Check the first run with
   `sudo systemctl start restic-backups-homelab.service` and
   `sudo journalctl -u restic-backups-homelab.service`. List snapshots with
   `sudo restic-homelab snapshots` and test a restore with
   `sudo restic-homelab restore latest --target /tmp/restic-restore`.

The timer backs up `/home/aman` and `/data` when mounted. It keeps seven daily,
four weekly, and six monthly snapshots. Keep an independent copy of the
repository password for recovery.

## Adding a new host

1. Create `modules/hosts/<name>/` with `default.nix` and `_hardware-configuration.nix`
2. Follow the same pattern as `byte` in `default.nix`
3. The `import-tree` input auto-discovers the new module — no changes to `flake.nix` needed
