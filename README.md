# earthtoernie.github.io — Personal Showcase & Ubuntu Build Guide

Personal engineering website and project showcase for **Ernie (`@earthtoernie`)**, published at **[https://earthtoernie.github.io/](https://earthtoernie.github.io/)**.

## Tech Stack

- **Static Site Generator:** [Hugo](https://gohugo.io/) (single static binary — **zero `node_modules` or npm dependencies**)
- **Content Format:** Standard Markdown (`.md`) with YAML frontmatter under `content/`
- **Templates & Styling:** Custom semantic HTML5 templates (`layouts/`) + native CSS (`assets/css/site.css`, content-hash fingerprinted via Hugo Pipes so deploys never hit stale browser CSS caches) + built-in Chroma syntax highlighting (`github`)
- **CI/CD Deployment:** GitHub Actions (`.github/workflows/deploy.yml`) building and deploying automatically to **GitHub Pages** on every push to `master`

---

## Ubuntu Installation & Setup

### 1. Install Hugo & Git via `apt` (Recommended on Ubuntu)

On Ubuntu (e.g. Ubuntu 26.10 ships `hugo 0.162+` right in the official `universe` repository), install everything with `apt`:

```bash
sudo apt update
sudo apt install -y hugo git
```

*(Optional — install GitHub CLI for HTTPS git credential integration and checking Actions runs):*

```bash
sudo apt install -y gh
gh auth login
```

Verify your installation:

```bash
hugo version
```

> **Note on `~/.local/bin/hugo` & Alternative Ubuntu Installs:**
> - **Ubuntu Snap (official upstream releases):** `sudo snap install hugo`
> - **Non-root / pinned binary helper:** `./scripts/install-hugo.sh` downloads a pinned upstream Hugo Extended release into `~/.local/bin/hugo` (also used by GitHub Actions CI). If you switch to the `apt` package and previously ran the helper script, remove `~/.local/bin/hugo` (`rm -f ~/.local/bin/hugo`) so `/usr/bin/hugo` from `apt` takes precedence.

---

## Daily Local Development Workflow

### Run the Live-Reload Dev Server

From the repository root:

```bash
hugo server -D
```

- Starts a local dev server at **`http://localhost:1313/`**.
- Live-reloads automatically whenever you edit any file in `content/`, `layouts/`, `assets/`, `static/`, or `hugo.toml`.
- `-D` (`--buildDrafts`) includes draft pages (`draft: true`) during local preview.
- Press `Ctrl+C` to stop.

### Build the Production Static Site Locally

```bash
hugo --minify
```

- Compiles the full static site into `./public/` (git-ignored) in ~10–50 ms.
- Run `hugo --minify --printPathWarnings` to check for template or asset path warnings.

---

## Repository Structure

```text
earthtoernie.github.io/
├── .github/
│   └── workflows/
│       └── deploy.yml          # Automated GitHub Actions build & GitHub Pages deploy
├── assets/
│   └── css/
│       └── site.css            # Light-theme stylesheet (minify + SHA-256 fingerprinted)
├── content/
│   ├── _index.md               # Homepage Markdown & frontmatter
│   └── projects/               # Individual project showcase Markdown pages
├── layouts/
│   ├── index.html              # Homepage template
│   ├── _default/
│   │   ├── baseof.html         # Global HTML shell (header, main, footer)
│   │   ├── single.html         # Single project / article page template
│   │   └── list.html           # Section listing template
│   └── partials/               # Reusable HTML components (cards, badges, banners)
├── scripts/
│   └── install-hugo.sh         # Fallback non-root Hugo Extended installer (used by CI)
├── static/
│   └── images/                 # Project photos & screenshots served at /images/...
├── _CNAME                      # Parked custom domain note (copy to static/CNAME to activate)
├── hugo.toml                   # Site configuration & Chroma syntax-highlighting settings
└── README.md                   # This Ubuntu build & authoring guide
```

---

## Adding or Updating Content

All site pages are Markdown files inside `content/`:

1. **Create a new page** (or scaffold one with `hugo new content projects/my-project.md`):
   ```markdown
   ---
   title: "My Hardware or Software Project"
   date: 2026-12-27
   draft: false
   category: "non-ai"          # "non-ai" (Built by Hand / Pre-AI) or "ai" (AI-Assisted)
   weight: 3                   # Display order within its section
   github_url: "https://github.com/earthtoernie/my-repo"
   tech: ["C", "RP2040 PIO", "KiCad"]
   description: "Short summary shown on the homepage card and page header."
   highlights:
     - "First bullet shown on the homepage card."
     - "Second bullet shown on the homepage card."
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

- Repository **Settings → Pages → Build and deployment → Source** is set to **GitHub Actions** (`build_type: workflow`).
- Pushing to `master` triggers [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml), which builds with Hugo (`hugo --minify`) and deploys `./public/` directly to **[https://earthtoernie.github.io/](https://earthtoernie.github.io/)**.
- Check recent deployment runs from Ubuntu terminal with:
  ```bash
  gh run list --limit 5
  ```

### Custom Domain (`earthtoernie.com`)

`_CNAME` in the repo root is intentionally prefixed with `_` so GitHub Pages serves at `https://earthtoernie.github.io/`. If you later point DNS for `earthtoernie.com` to GitHub Pages, copy `_CNAME` to `static/CNAME` and update `baseURL` in `hugo.toml`.
