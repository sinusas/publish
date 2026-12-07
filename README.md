# Publish Your Page

The guide students in New Media use to put their webpage folder on GitHub with git and online with GitHub Pages: https://sinusas.github.io/publish/

`github_setup.sh` signs a student in with the GitHub CLI (gh, device code) and makes a `.gitignore`. Style and `script.js` come from https://github.com/sinusas/3d-scene-to-web.

## git-arm64.tgz
Apple's git 2.54.0 (Apple Git-157, arm64), copied from a Mac's Command Line Tools (bin/git,
libexec/git-core, share/git-core). The lab Macs' Command Line Tools installer reports success but
nothing stays installed, so github_setup.sh unpacks this into ~/.local/git when git doesn't work.
git is GPL-2.0; Apple's source: https://github.com/apple-oss-distributions/Git
