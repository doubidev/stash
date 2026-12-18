# Push to GitHub

Repo: https://github.com/doubidev/stash (create it first if it does not exist, default branch `main`)

## Option A: PAT

Create a token at https://github.com/settings/tokens with the `repo` scope only:

```bash
GH_TOKEN=ghp_xxxxxxxx bash push.sh
```

Delete the token on that page once the push is done.

## Option B: gh login

```bash
gh auth login          # GitHub.com -> HTTPS -> browser login
bash push.sh
```

## Option C: manually

```bash
git remote add origin https://github.com/doubidev/stash.git
git push -u origin main
```

## After pushing

1. In the repo settings enable GitHub Pages (branch `main`, root `/`).
2. Open the Actions page; `validate` runs once (YAML syntax, rule sets, node leak check).
3. Stash URL: `https://doubidev.github.io/stash/stash-cn-return/config.yaml`
