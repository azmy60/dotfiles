# dotfiles

## Spec

For light programming (nvim) and browsing (firefox), you just need 4GB RAM + 32GB disk minimum.

For heavy gaming & heavy programming, I can personally sit comfortably with 16GB RAM + 512GB disk.

## Full installation

To automate the process of setting up a new machine:

1. Boot [archlinux](https://archlinux.org/download/) live ISO (v2026.11.01)
2. Run this

```bash
curl -fsSL azmy60.github.io/dotfiles/install.sh | bash
```

## Manual installation

On an existing machine, just inspect the config files manually.

## Development

You can develop and test this in any environment. You don't need arch.

Just make sure you have [mise](https://mise.jdx.dev), [quickemu](https://github.com/quickemu-project/quickemu),
`docker` and `genisoimage` installed.

After that, run:

```bash
mise trust
mise install
mise run dev
```

In the live ISO, run `./dotfiles/install.dev.sh`. There `dotfiles` links to this folder, so edits show up right away.

To go through the prompts without running archinstall, add `--dry-run` to the end.

It only asks for the disk; everything else takes its default.

Once installed and logged in, edits to `.config` reload in the VM as you save them.
`mise run dev` starts the watcher; if the VM is already running, start it with `mise exec -- ./watch.dev.mjs`.
