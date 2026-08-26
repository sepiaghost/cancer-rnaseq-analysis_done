# Git & GitHub for Total Beginners — This Project, Step by Step

You said you have Git installed but have never used GitHub. This walks
through every command with an explanation of what it does and why.

## The mental model (read this first)

- **Git** = a program on your computer that tracks changes to files over
  time. It works entirely offline. Think of it as "save points" for your
  project that you control.
- **GitHub** = a website that hosts a copy of your Git project online, so
  you (or anyone) can view it, and so you have a backup off your laptop.
- **Repository ("repo")** = one project folder that Git is tracking.
- **Commit** = a saved snapshot of your files at a point in time, with a
  message describing what changed.
- **Remote** = the online address (on GitHub) that your local repo is
  connected to.
- **Push** = upload your local commits to GitHub.
- **Pull** = download commits from GitHub to your local machine.

You'll do almost everything in a terminal (Terminal on Mac, or Git Bash /
PowerShell on Windows), inside your project folder.

---

## Step 1: Create a GitHub account

1. Go to https://github.com and sign up (free tier is all you need).
2. Verify your email.

## Step 2: Tell Git who you are (one-time setup on your computer)

Git stamps every commit with a name and email. Run this once, ever, on
your machine:

```bash
git config --global user.name "Alondra Marrero Cabrera"
git config --global user.email "the-email-you-used-for-github@example.com"
```

Check it worked:
```bash
git config --global --list
```

## Step 3: Set up how you'll authenticate (HTTPS + a token)

GitHub no longer accepts your account password when pushing from the
command line. Easiest route for a beginner: **HTTPS + Personal Access
Token (PAT)**.

1. On GitHub: click your profile photo (top right) → **Settings**
2. Left sidebar, scroll down → **Developer settings**
3. **Personal access tokens** → **Tokens (classic)** → **Generate new
   token (classic)**
4. Give it a name like `laptop-cli`, set an expiration (90 days is fine
   to start), check the box for **repo** scope
5. Click **Generate token** and **copy it immediately** — GitHub only
   shows it once. Paste it somewhere safe temporarily (a password
   manager, not a file in this repo!).

You'll paste this token in as your "password" the first time you push —
more on that in Step 6. Git will remember it after that (via your OS's
credential manager) so you won't be asked every time.

## Step 4: Turn your local folder into a Git repository

You already have the `cancer-rnaseq-analysis/` folder with all the files.
From inside that folder:

```bash
cd path/to/cancer-rnaseq-analysis
git init
```

`git init` tells Git "start tracking this folder." You'll see a hidden
`.git/` folder appear — that's where all the history lives. Don't touch
it directly.

Check what Git sees:
```bash
git status
```
This will list all your files as "untracked" — Git sees them but isn't
saving them yet.

## Step 5: Make your first commit

**Stage** the files (tell Git "these are the changes I want to save
next"):
```bash
git add .
```
The `.` means "everything in this folder." (The `.gitignore` file we
included makes sure raw data, `.RData`, etc. get automatically excluded
from this — you don't need to manually avoid them.)

Check what's staged:
```bash
git status
```
Files should now show up in green as "Changes to be committed."

**Commit** (save the snapshot with a message):
```bash
git commit -m "Initial commit: project structure and analysis scripts"
```

## Step 6: Create the repo on GitHub and connect it

1. On GitHub, click the **+** icon (top right) → **New repository**
2. Name it `cancer-rnaseq-analysis`
3. Leave it **Public** (so it's visible on your portfolio/CV) or
   **Private** if you're not ready to share it yet
4. **Do NOT** check "Add a README" — you already have one locally, and
   this avoids a conflict
5. Click **Create repository**

GitHub will show you a page with commands. Use the "…or push an existing
repository" section, which looks like this:

```bash
git remote add origin https://github.com/<your-username>/cancer-rnaseq-analysis.git
git branch -M main
git push -u origin main
```

What each line does:
- `git remote add origin <url>` — tells your local repo "the online
  copy lives at this address, and call it `origin`" (that's just a
  conventional nickname)
- `git branch -M main` — makes sure your default branch is named `main`
  (GitHub's current default)
- `git push -u origin main` — uploads your commit(s) to GitHub. The `-u`
  links your local `main` branch to GitHub's `main` branch so future
  pushes can just be `git push`

The first time you push, a window (or terminal prompt) will ask for
your GitHub username and password. **For the password, paste the
Personal Access Token from Step 3**, not your actual account password.

Refresh your GitHub repo page in the browser — your files should now be
there.

## Step 7: Your everyday workflow from here on

Every time you make progress (finish a script, add results, update the
README), repeat this three-command cycle:

```bash
git add .
git commit -m "Add DESeq2 results and volcano plot"
git push
```

Write a short, specific commit message each time — future-you (and
anyone reviewing your GitHub for a PhD application) will thank you.
Good examples:
- `"Add QC step: filtering and PCA"`
- `"Fix gene ID mapping in enrichment script"`
- `"Add results section to README with figures"`

Bad example: `"update"` — says nothing about what changed.

## Common situations

**"I want to see my commit history"**
```bash
git log --oneline
```

**"I changed a file and want to undo it before committing"**
```bash
git checkout -- filename.R
```

**"I want to see what changed before I commit"**
```bash
git diff
```

**"I accidentally staged a file I didn't mean to"**
```bash
git restore --staged filename
```

**"I'm on a different computer and need to get the latest version"**
```bash
git pull
```

**"I get an error about the raw data / large files when pushing"**
Make sure `data/raw/` actually matches what's in `.gitignore` — check
with `git status` before committing. If a large file ever got committed
by mistake, that's a more advanced fix (`git filter-repo` or starting a
fresh repo) — just ask if that happens.

## Quick reference cheat sheet

| Command | What it does |
|---|---|
| `git status` | Show what's changed / staged |
| `git add .` | Stage all changes |
| `git add file.R` | Stage one specific file |
| `git commit -m "message"` | Save a snapshot with a message |
| `git push` | Upload commits to GitHub |
| `git pull` | Download commits from GitHub |
| `git log --oneline` | See commit history |
| `git diff` | See unstaged changes in detail |

---

## Doing all of this by clicking instead of typing

Everything above (Steps 5 onward) has a point-and-click equivalent in
RStudio and VS Code. Same underlying Git actions, no terminal required
once you're set up.

### Option A: RStudio's built-in Git panel

**1. Turn the folder into an RStudio Project (do this first)**
- File → New Project → Existing Directory → point it at your
  `cancer-rnaseq-analysis` folder
- This creates a `.Rproj` file. If a `.git` folder already exists (from
  running `git init` earlier), RStudio auto-detects it and adds a
  **Git tab** to the top-right pane (next to Environment/History).
- If you haven't run `git init` yet: Tools → Project Options →
  Git/SVN → Version control system: **Git** → RStudio initializes it and
  prompts you to restart the project.

**2. Staging changes (replaces `git add`)**
- The Git tab lists every changed/new file with checkboxes on the left
- Check the box next to each file to include it in the next commit
- Yellow **?** = untracked (new) file, blue **M** = modified file

**3. Committing (replaces `git commit -m`)**
- Click **Commit** — opens a popup showing a diff of every staged file
- Type your commit message in the box at top right
- Click **Commit**

**4. Pushing (replaces `git push`)**
- Click the green **Push** arrow in the Git tab toolbar
- First time only: prompts for your GitHub username + your Personal
  Access Token as the password (same token from Step 3 above)

**5. Pulling (replaces `git pull`)**
- Click the blue **Pull** arrow, right next to Push

**6. Viewing history**
- Click the clock icon ("History") in the Git tab toolbar — shows every
  past commit and lets you click into each to see what changed

Day-to-day loop: check boxes → Commit → Push. That's it.

### Option B: VS Code's Source Control panel

- **Source Control icon** in the left sidebar (branching icon) shows all
  changes automatically — no manual refresh needed
- Hover over a changed file and click **+** to stage it, or click **+**
  next to "Changes" to stage everything at once
- Type your commit message in the box at the top, then click **✓ Commit**
- The **...** menu (or the sync icon in the bottom-left status bar) gives
  you **Push** and **Pull**
- First push often opens a browser window for one-click GitHub sign-in
  (via VS Code's built-in GitHub Authentication), which can be even
  easier than pasting a token

For this project specifically, RStudio's Git panel is the more natural
fit since the analysis itself lives in R — one less app to switch
between.
