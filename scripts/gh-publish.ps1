<#
  gh-publish  [-Path <folder>] [-Message "what changed"] [-Name <repo name>] [-Private] [-Pages] [-Yes]

  First time:  makes it a git repo, creates the GitHub repo, pushes.
  After that:  commits your changes and pushes them.

  Safety: never force-pushes, never deletes anything on GitHub, and shows you
  what will be pushed and asks first unless you pass -Yes.
#>
param(
  [string]$Path = '.',
  [string]$Message,
  [string]$Name,
  [switch]$Private,
  [switch]$Pages,
  [switch]$Yes
)
$Path = (Resolve-Path $Path).Path
Set-Location $Path

foreach ($t in 'git','gh') {
  if (-not (Get-Command $t -ErrorAction SilentlyContinue)) { Write-Host "$t is not installed. Run the ESP32 Maker Kit installer." -ForegroundColor Red; exit 1 }
}
gh auth status 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { Write-Host "Not signed in to GitHub. Run:  gh auth login   (you do the sign-in yourself)" -ForegroundColor Red; exit 1 }
$me = gh api user --jq .login
if (-not (git config user.name) -or -not (git config user.email)) {
  Write-Host 'Git needs your name and email for commits. Run:' -ForegroundColor Red
  Write-Host '  git config --global user.name "Your Name"'
  Write-Host '  git config --global user.email "you@example.com"'
  exit 1
}

if (-not (Test-Path (Join-Path $Path '.git'))) {
  git init -b main | Out-Null
  if (-not (Test-Path '.gitignore')) { "build/`r`n.pio/`r`n.vscode/" | Set-Content .gitignore -Encoding UTF8 }
  Write-Host "Started a new git repo in $Path"
}

git add -A
$changes = git status --porcelain
$hasRemote = [bool](git remote 2>$null | Select-String -SimpleMatch 'origin')
$branch = git rev-parse --abbrev-ref HEAD 2>$null
if (-not $branch -or $branch -eq 'HEAD') { $branch = 'main' }
$ahead = $false
if ($hasRemote) {
  git fetch origin 2>$null | Out-Null
  $ahead = [bool](git log "origin/$branch..HEAD" --oneline 2>$null)
}
if (-not $changes -and $hasRemote -and -not $ahead) { Write-Host "Nothing new to push - everything is already on GitHub." -ForegroundColor Green; exit 0 }

if (-not $Message) { $Message = if ($hasRemote) { 'Update project' } else { 'First version' } }
if (-not $Name)    { $Name = Split-Path $Path -Leaf }

Write-Host ""
Write-Host "About to publish as $me" -ForegroundColor Cyan
if ($hasRemote) { Write-Host "  to:      $(git remote get-url origin)" } else { Write-Host "  new repo: $me/$Name  ($(if ($Private) {'private'} else {'public'}))" }
Write-Host "  message: $Message"
Write-Host "  files:"
git status --short | Select-Object -First 30 | ForEach-Object { Write-Host "    $_" }
if (-not $Yes) {
  $ans = Read-Host "Push this to GitHub? [y/N]"
  if ($ans -notmatch '^[yY]') { Write-Host "Cancelled - nothing was pushed."; exit 0 }
}

if ($changes) { git commit -m $Message | Out-Null }

if (-not $hasRemote) {
  $vis = if ($Private) { '--private' } else { '--public' }
  gh repo create "$me/$Name" $vis --source . --remote origin --push
  if ($LASTEXITCODE -ne 0) { Write-Host "Could not create $me/$Name (maybe the name is taken?). Try -Name another-name" -ForegroundColor Red; exit 1 }
} else {
  git push origin $branch
  if ($LASTEXITCODE -ne 0) {
    Write-Host "Push was rejected - GitHub has changes you don't have. Pulling them in first..." -ForegroundColor Yellow
    git pull --rebase origin $branch
    if ($LASTEXITCODE -ne 0) { Write-Host "Merge conflict. Fix the files git lists, then run gh-publish again. (Nothing was overwritten.)" -ForegroundColor Red; exit 1 }
    git push origin $branch
  }
}

if ($Pages) {
  $repo = (gh repo view --json nameWithOwner -q .nameWithOwner 2>$null)
  if (-not $repo) { $repo = "$me/$Name" }
  gh api -X POST "repos/$repo/pages" -f "source[branch]=$branch" -f "source[path]=/" 2>$null | Out-Null
  $owner, $rname = $repo.Split('/')
  Write-Host "GitHub Pages: https://$($owner.ToLower()).github.io/$rname/  (can take a minute to appear)"
}

$url = gh repo view --json url -q .url 2>$null
Write-Host "PUBLISHED: $url" -ForegroundColor Green
