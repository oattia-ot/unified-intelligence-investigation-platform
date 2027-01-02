# Publish to GitHub

[← Back to README](../README.md)

Run from the repository root. Before committing, check that `git status` lists no `.env`, `.env.bak` or `.venv`.

## Set the version

Use the version from [`VERSION.md`](../VERSION.md).

```bash
export VERSION="v0r2m13"
```

## First time only

```bash
git init
git remote add origin https://github.com/oattia-ot/unified-intelligence-investigation-platform.git
git branch -M main
```

## Every release

```bash
git add .
git status
git commit -m "${VERSION}"
git push -u origin main
```

> [!CAUTION]
> `git push -f origin main` overwrites the history on GitHub. Use it only when you mean to.
