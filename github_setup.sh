#!/bin/bash
# github_setup.sh: get this Mac ready to put your webpage folder on GitHub.
# Run it in Terminal from inside your webpage folder:
#
#   bash github_setup.sh
#
# 1. Checks that git is on this Mac (and starts Apple's installer if it isn't).
# 2. Downloads gh, GitHub's own Terminal app, into your home folder (once per Mac).
# 3. Signs you in to GitHub with a one-time code, and lets git use that sign-in.
# 4. Tells git your GitHub username, so your commits show it (not your real name).
# 5. Makes a .gitignore file: a list of files git should leave out.
# 6. Prints the commands that send this folder to GitHub, with your username in them.
#
# A line starting with # is a comment: a note for people. The computer skips it.

GH_VERSION=2.106.1
GH="$HOME/.local/bin/gh"      # where gh goes: a hidden folder in your home folder

# Are we in a webpage folder? (ls *.html lists the .html files; > /dev/null hides the list)
if ! ls *.html > /dev/null 2>&1; then
  echo "There's no .html file here. Go into your webpage folder first:"
  echo "type  cd  and a space, drag the folder from Finder into Terminal, press Return, then run this again."
  exit 1
fi

# 1. git comes with Apple's "Command Line Tools". xcode-select -p prints where they are, if they're here.
#    If they aren't, xcode-select --install opens Apple's installer for them (once per Mac, for everyone).
if ! xcode-select -p > /dev/null 2>&1; then
  if pgrep -f "Install Command Line Developer Tools" > /dev/null; then   # already installing?
    echo "git is still installing. Wait for the installer window to say it's done, then run  bash github_setup.sh  again."
    exit 1
  fi
  xcode-select --install > /dev/null 2>&1
  echo "git isn't on this Mac yet. A window is asking to install the \"command line developer tools\":"
  echo "click Install, then Agree. It takes about 5-10 minutes. When it says it's done,"
  echo "run  bash github_setup.sh  again. (No window, or it asks for a password? Raise your hand.)"
  exit 1
fi

# Some lab Macs also have an old git in /usr/local/bin made for Intel Macs, which can't run on this one.
# If plain "git" doesn't work, use Apple's git: put its folder first in PATH, the list of folders
# Terminal looks in for commands, here and (in .zshrc) in every new Terminal window.
CLT="/Library/Developer/CommandLineTools/usr/bin"
if ! git --version > /dev/null 2>&1 && "$CLT/git" --version > /dev/null 2>&1; then
  export PATH="$CLT:$PATH"
  grep -qF "$CLT" ~/.zshrc 2>/dev/null || echo "export PATH=\"$CLT:\$PATH\"    # Apple's git first" >> ~/.zshrc
  fixed_path=yes
fi

# 2. Download gh, if this Mac doesn't have it yet (! -x means "isn't a program you can run")
if [ ! -x "$GH" ]; then
  echo "Downloading gh, GitHub's Terminal app..."
  chip=$(uname -m)                              # arm64 on newer Macs, x86_64 on older ones
  if [ "$chip" = "x86_64" ]; then chip=amd64; fi
  name="gh_${GH_VERSION}_macOS_$chip"
  tmp=$(mktemp -d)                              # an empty folder to unzip into
  curl -sL -o "$tmp/gh.zip" "https://github.com/cli/cli/releases/download/v$GH_VERSION/$name.zip"
  unzip -q "$tmp/gh.zip" -d "$tmp"
  mkdir -p "$(dirname "$GH")"
  mv "$tmp/$name/bin/gh" "$GH"
  if [ ! -x "$GH" ]; then echo "Couldn't download gh. Are you online?"; exit 1; fi
fi

# 3. Sign in, unless you already are on this Mac
if ! "$GH" auth status > /dev/null 2>&1; then
  echo
  echo "Signing in to GitHub. When it shows a code like ABCD-1234:"
  echo "  press Return, and Chrome opens github.com/login/device (the code is already copied),"
  echo "  paste it there (Cmd+V), click Continue, then Authorize. If it asks a question here, press Return."
  echo
  "$GH" auth login --hostname github.com --git-protocol https --web --clipboard --insecure-storage
fi
"$GH" auth setup-git --hostname github.com      # git now asks gh for your sign-in when it talks to GitHub

# 4. Your GitHub username, and a private email GitHub makes for you, go on every commit
user=$("$GH" api user --jq .login)
id=$("$GH" api user --jq .id)
if [ -z "$user" ]; then echo "The sign-in didn't finish. Run  bash github_setup.sh  again."; exit 1; fi
git config --global user.name "$user"
git config --global user.email "$id+$user@users.noreply.github.com"
git config --global init.defaultBranch main     # call the main line of commits "main", like GitHub does

# 5. .gitignore: the shrink script's big originals, Mac clutter, and this script stay off GitHub.
#    >> adds a line to the end of the file (and makes the file if it isn't there).
for line in "media/originals/" ".DS_Store" "github_setup.sh"; do
  grep -qxF "$line" .gitignore 2>/dev/null || echo "$line" >> .gitignore
done
# GitHub refuses any file over 100 MB. find lists the big ones, and they go in .gitignore too.
find . -type f -size +95M -not -path "./.git/*" -not -path "./media/originals/*" | sed 's|^\./||' | while read -r big; do
  echo "Too big for GitHub, so it stays off your page: $big (make it smaller, or ask Mr. Sinusas)"
  grep -qxF "$big" .gitignore || echo "$big" >> .gitignore
done

page=$(ls *.html | head -1)
echo
echo "Ready! You're signed in as $user."
echo "Your page will be at:  https://$user.github.io/$page"
echo
echo "Next, in the guide: git init, add and commit, then make a repository named  $user.github.io"
echo "(Public, no README) at github.com/new, and send your folder to it with:"
echo "  git remote add origin https://github.com/$user/$user.github.io.git"
echo "  git push -u origin main"
if [ "$fixed_path" = yes ]; then
  echo
  echo "One more thing: type  exec zsh  and press Return, so this Terminal window uses Apple's git."
fi
