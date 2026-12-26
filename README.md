# Joshka Tap

## How do I install these formulae?

Install a formula directly from the tap:

```sh
brew trust --formula joshka/tap/jk
brew install joshka/tap/jk
```

Or tap the repository first:

```sh
brew tap joshka/tap
brew trust --formula joshka/tap/jk
brew install jk
```

Or, in a `brew bundle` `Brewfile`:

```ruby
tap "joshka/tap"
brew "<formula>"
```

## Formulae

- [`betamax`](https://www.joshka.net/betamax/) - Rust-first terminal capture CLI
  for generating screenshots, GIFs, videos, and terminal test artifacts from tape
  files. Installs shell completions and man pages.
- [`jk`](https://github.com/joshka/jk) - Log-first terminal UI for Jujutsu.
- [`wirewolf`](https://github.com/joshka/wirewolf) - Network diagnostics you can point a browser at:
  whether the network is broken, where, and since when. `brew services start wirewolf` keeps it
  running in the background.

## Casks

- [`qwertty-term`](https://github.com/joshka/qwertty-term) - Terminal emulator for Macs with Apple
  silicon. Install it with `brew install --cask joshka/tap/qwertty-term`. It isn't notarized, so
  macOS blocks it the first time: open it, close the warning, then click Open Anyway in System
  Settings > Privacy & Security.
- [`wirewolf-app`](https://github.com/joshka/wirewolf/blob/main/docs/app.md) - wirewolf as a Mac app,
  for Apple silicon and Intel. Install it with `brew install --cask joshka/tap/wirewolf-app`. It
  isn't notarized either, so allow it the same way. It doesn't need the `wirewolf` formula, which is
  the command-line program and server.

## Maintainer automation

The `Bump package` workflow opens or updates a checked PR for supported formula
and cask updates.

Trigger a Betamax formula update from a release workflow:

```sh
gh workflow run bump-package.yml \
  --repo joshka/homebrew-tap \
  --field package=betamax \
  --field version=0.1.13 \
  --field tag=betamax-v0.1.13
```

Trigger a jk formula update from a release workflow:

```sh
gh workflow run bump-package.yml \
  --repo joshka/homebrew-tap \
  --field package=jk \
  --field version=0.2.3
```

The `qwertty-term` cask works the same, once the app is uploaded to its GitHub
release:

```sh
gh workflow run bump-package.yml \
  --repo joshka/homebrew-tap \
  --field package=qwertty-term \
  --field version=0.5.1
```

Trigger a wirewolf formula update once all four archives are on its GitHub
release:

```sh
gh workflow run bump-package.yml \
  --repo joshka/homebrew-tap \
  --field package=wirewolf \
  --field version=0.3.1
```

The `wirewolf-app` cask is updated separately, once `Wirewolf_<version>_universal.dmg`
is on the release:

```sh
gh workflow run bump-package.yml \
  --repo joshka/homebrew-tap \
  --field package=wirewolf-app \
  --field version=0.3.2
```

The workflow requires `HOMEBREW_TAP_TOKEN` so the generated PR branch can run the
normal required checks. By default it enables auto-merge on the PR after CI
passes.

## Documentation

`brew help`, `man brew` or check [Homebrew's documentation](https://docs.brew.sh).
