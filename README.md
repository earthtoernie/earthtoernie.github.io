# earthtoernie.github.io — Personal Showcase & Build Guide

Personal engineering website and project showcase for **Ernie (`@earthtoernie`)**, published at **[https://earthtoernie.github.io/](https://earthtoernie.github.io/)**.

## Tech Stack

- **Static Site Generator:** [Hugo Extended](https://gohugo.io/) (`v0.173.2`, single static Linux binary — **zero `node_modules` / npm packages**)
- **Content Format:** Standard Markdown (`.md`) with YAML frontmatter under `content/`
- **Templates & Styling:** Custom semantic HTML5 templates (`layouts/`) + modern native CSS (`static/css/site.css`) + built-in Chroma code syntax highlighting (`github-dark`)
- **CI/CD Deployment:** GitHub Actions (`.github/workflows/deploy.yml`) building and deploying automatically to **GitHub Pages** on every push to `master`

---

## Ubuntu Setup & Build Guide

### 1. Prerequisites on Ubuntu

Only standard base utilities (`git`, `tar`, and `wget` or `curl`) are required. Verify or install them on Ubuntu with:

```bash
sudo apt update && sudo apt install -y git wget tar ca-certificates
```

*(Optional, for authenticating `git push` over HTTPS via GitHub CLI):*

```bash
sudo apt install -y gh
gh auth login
```

### 2. Install Hugo Extended (Pinned Version, No `sudo` Required)

This repository includes a self-contained bootstrap script (similar in spirit to `./gradlew`) that downloads the exact pinned **Hugo Extended `v0.173.2`** binary into `~/.local/bin/hugo`:

```bash
./scripts/install-hugo.sh
```

Verify `hugo` is on your `PATH`:

```bash
hugo version
# Expected: hugo v0.173.2-... linux/amd64
```

> **Tip:** Ubuntu automatically adds `~/.local/bin` to `PATH` on login when the directory exists. If a current shell doesn't see `hugo` yet, run:
> ```bash
> export PATH="$HOME/.local/bin:$PATH"
> ```
> *(Why use `./scripts/install-hugo.sh` instead of `sudo apt install hugo`? Ubuntu's `apt` package often lags several versions behind upstream Hugo releases; the bootstrap script keeps your local machine on the exact same Hugo version as GitHub Actions CI.)*

---

## Daily Local Development Workflow

### Run the Live-Reload Dev Server

From the repository root:

```bash
hugo server -D
```

- Opens a local dev server at **`http://localhost:1313/`**.
- Automatically live-reloads the browser whenever you edit any file in `content/`, `layouts/`, `static/`, or `hugo.toml`.
- `-D` (`--buildDrafts`) includes draft pages (`draft: true`) while previewing locally.
- Press `Ctrl+C` to stop the server.

### Build the Production Static Site Locally

```bash
hugo --minify
```

- Compiles the entire site into `./public/` (git-ignored) in ~10–50 ms.
- Use `--printPathWarnings` (`hugo --minify --printPathWarnings`) if debugging template or asset paths.

---

## Repository Structure

```text
earthtoernie.github.io/
├── .github/
│   └── workflows/
│       └── deploy.yml          # Automated GitHub Actions build & GitHub Pages deploy
├── content/
│   ├── _index.md               # Homepage Markdown & frontmatter
│   └── projects/               # Individual project showcase Markdown pages (Phase 2+)
├── layouts/
│   ├── index.html              # Homepage template
│   ├── _default/
│   │   ├── baseof.html         # Global HTML shell (header, main, footer)
│   │   ├── single.html         # Single project / article page template
│   │   └── list.html           # Section listing template
│   └── partials/               # Reusable HTML components (cards, badges, banners)
├── scripts/
│   └── install-hugo.sh         # One-command Ubuntu installer for pinned Hugo Extended
├── static/
│   ├── css/
│   │   └── site.css            # Custom dark-mode engineering stylesheet
│   └── images/                 # Project photos & screenshots served at /images/...
├── _CNAME                      # Parked custom domain note (move to static/CNAME to activate)
├── hugo.toml                   # Site configuration & Chroma syntax-highlighting settings
└── README.md                   # This Ubuntu build & authoring guide
```

---

## Adding or Updating Content

All site pages are Markdown files inside `content/`:

1. **Create a new page** (or generate one with `hugo new content projects/my-project.md`):
   ```markdown
   ---
   title: "My Hardware or Software Project"
   date: 2026-12-27
   draft: false
   category: "non-ai"          # "non-ai" or "ai"
   not_ai_banner: true         # Renders oversized "THIS IS NOT AN AI PROJECT" callout
   github_url: "https://github.com/earthtoernie/my-repo"
   tech: ["C", "RP2040 PIO", "KiCad"]
   summary: "One-line summary shown on project showcase cards."
   ---

   Write full Markdown documentation, images (`![Board](/images/board.jpg)`), and fenced code blocks here.
   ```
2. **Preview locally** with `hugo server -D`.
3. **Publish** by committing and pushing to `master`:
   ```bash
   git add -A
   git commit -m "Add my-project showcase"
   git push origin master
   ```

---

## Automated GitHub Pages Deployment

- Repository **Settings → Pages → Build and deployment → Source** is configured to **GitHub Actions** (`build_type: workflow`).
- Every push to `master` triggers [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml), which:
  1. Installs the pinned Hugo Extended version via `./scripts/install-hugo.sh`.
  2. Runs `hugo --minify`.
  3. Publishes `./public/` directly to **[https://earthtoernie.github.io/](https://earthtoernie.github.io/)**.
- Monitor live workflow runs from the CLI at any time with:
  ```bash
  gh run list --limit 5
  ```

### Custom Domain (`earthtoernie.com`)

The `_CNAME` file in the repo root is intentionally prefixed with `_` so GitHub Pages serves at `https://earthtoernie.github.io/` by default. If you later point DNS for `earthtoernie.com` to GitHub Pages, copy `_CNAME` to `static/CNAME` and update `baseURL` in `hugo.toml`.
