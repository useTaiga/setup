#!/bin/bash
# Sets up a new Mac: installs Homebrew and the Brewfile, then signs in. Safe to re-run.
set -euo pipefail

load_brew() {
  local brew
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [ -x "$brew" ]; then
      eval "$("$brew" shellenv)"
      return 0
    fi
  done
  return 1
}

if ! load_brew; then
  echo "==> Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew
  echo "eval \"\$($(command -v brew) shellenv)\"" >> "$HOME/.zprofile"
fi

echo "==> Installing tools"
brewfile="$(mktemp)"
trap 'rm -f "$brewfile"' EXIT
curl -fsSL https://raw.githubusercontent.com/useTaiga/setup/main/Brewfile -o "$brewfile"
brew bundle --no-upgrade --file="$brewfile"

echo "==> Signing in"
gh auth status >/dev/null 2>&1 || gh auth login
[ -f "$HOME/.config/stripe/config.toml" ] || stripe login

cat <<'MSG'

Done. Two things left:
  1. Open 1Password, sign in, and turn on
     Settings > Developer > Integrate with 1Password CLI.
  2. Open a new terminal, clone your team's repo, and follow its setup docs.
MSG
