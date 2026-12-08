[CmdletBinding()]
param(
    [ValidateSet('Watch', 'Enable', 'Disable')]
    [string]$Action = 'Watch'
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
Set-Location -LiteralPath $root
$marker = Join-Path $root '.vscode/.git-sync-enabled'

if ($Action -eq 'Disable') {
    if (Test-Path -LiteralPath $marker) { Remove-Item -LiteralPath $marker }
    Write-Host 'AgriMarket Git Sync is disabled.'
    return
}
if ($Action -eq 'Enable') {
    New-Item -ItemType Directory -Path (Split-Path -Parent $marker) -Force | Out-Null
    [IO.File]::WriteAllText($marker, 'Enabled')
}
if (!(Test-Path -LiteralPath $marker)) {
    Write-Host 'Git Sync is disabled. Run AgriMarket Git Sync: Enable to start it.'
    return
}

$git = (Get-Command git.exe -CommandType Application).Source
$utf8 = [Text.UTF8Encoding]::new($false, $true)
[Console]::OutputEncoding = $utf8
$gitDirectory = & $git rev-parse --absolute-git-dir
if ($LASTEXITCODE -ne 0) { throw 'The AgriMarket folder must be a Git repository.' }
$env:GIT_TERMINAL_PROMPT = '0'
$env:GCM_INTERACTIVE = 'never'

# Explicitly limit uploads to project source, configuration, docs, and images.
$sourceRoots = '^(lib|test|integration_test|android|ios|linux|macos|windows|web|scripts|docu)/'
$textExtensions = '\.(dart|kts|kt|java|xml|gradle|properties|swift|m|mm|h|cc|cpp|rc|cmake|plist|xcconfig|xcsettings|xcscheme|xcworkspacedata|pbxproj|storyboard|html|css|js|json|yaml|yml|md|ps1|sh|svg|txt|entitlements|manifest)$'
$imageExtensions = '\.(avif|gif|ico|jpe?g|png|webp)$'
$localPaths = '(^|/)(\.dart_tool|\.gradle|\.kotlin|\.idea|\.pub-cache|\.git|build|coverage|ephemeral|Pods|node_modules|oracleJdk-[^/]*|jdk-[^/]*|android-sdk|flutter-sdk)(/|$)|^flutter/|^android/app/(debug|profile|release)/'
$sensitivePaths = '(^|/)(\.env[^/]*|\.npmrc|\.netrc|\.pypirc|\.git-credentials|local\.properties|key\.properties|google-services\.json|GoogleService-Info\.plist|[^/]*(credential|secret|private[-_.]?key|service[-_.]?account|access[-_.]?token|keystore)[^/]*|id_(rsa|ed25519)[^/]*)(/|$)|\.(jks|keystore|pem|key|p12|pfx|mobileprovision)$'
$secretPattern = @'
-----BEGIN (?:[A-Z0-9 ]+ )?PRIVATE KEY-----|(?:AKIA|ASIA)[A-Z0-9]{16}\b|AIza[0-9A-Za-z_-]{35}\b|gh[pousr]_[0-9A-Za-z]{30,}\b|github_pat_[0-9A-Za-z_]{25,}\b|xox[baprs]-[A-Za-z0-9-]{12,}|(?:sk_live_|rk_live_)[0-9A-Za-z]{16,}|(?:https?://)[^\s/@:]+:[^\s/@]+@|(?im)\b(?:api[_-]?key|access[_-]?token|client[_-]?secret|password|storePassword|keyPassword)\b\s*[:=]\s*["'][^"'\r\n]{8,}["']
'@

function Test-ProjectPath([string]$file) {
    if ($file -match $localPaths -or $file -match $sensitivePaths) { return $false }
    if ($file -match '^(\.gitignore|\.gitattributes|\.metadata|README\.md|pubspec\.(yaml|lock)|analysis_options\.yaml|\.vscode/tasks\.json)$') {
        return $true
    }
    if ($file -match '^(assets|android|ios|macos|windows|web)/' -and $file -match $imageExtensions) {
        return $true
    }
    return $file -match $sourceRoots -and ($file -match $textExtensions -or $file -match '(^|/)\.gitignore$')
}

function Get-GitPaths([string[]]$arguments) {
    $output = & $git @arguments
    if ($LASTEXITCODE -ne 0) { throw "Git could not read the project paths." }
    [string]::Join("`n", @($output)).Split([char[]]@([char]0), [StringSplitOptions]::RemoveEmptyEntries)
}

function Get-ContentFingerprint([string[]]$files) {
    # Hash the saved contents so edits to an already-modified file restart the timer.
    $fingerprint = @(foreach ($file in $files) {
        if (Test-Path -LiteralPath $file -PathType Leaf) {
            $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash
            "$file`t$hash"
        } else {
            "$file`tdeleted"
        }
    })
    return [string]::Join("`n", $fingerprint)
}

function Get-Snapshot {
    $files = @(Get-GitPaths @('ls-files', '-z', '--modified', '--deleted', '--others', '--exclude-standard') |
        Where-Object { Test-ProjectPath $_ } | Sort-Object -CaseSensitive -Unique)
    $branch = & $git branch --show-current
    if ($LASTEXITCODE -ne 0) { throw 'Git could not read the current branch.' }
    $head = & $git rev-parse --verify HEAD
    if ($LASTEXITCODE -ne 0) { throw 'Git Sync requires an existing commit.' }
    $index = @(& $git diff --cached --raw --no-renames)
    if ($LASTEXITCODE -ne 0) { throw 'Git could not read the index.' }
    $content = Get-ContentFingerprint $files
    return @{
        Files = $files
        Branch = $branch
        Head = $head
        HasStaged = $index.Count -gt 0
        Content = $content
        Fingerprint = [string]::Join("`n", (@($branch, $head) + $index + @($content)))
    }
}

function Confirm-NoSecrets([string[]]$files) {
    foreach ($file in $files) {
        if (!(Test-Path -LiteralPath $file -PathType Leaf)) { continue }
        $item = Get-Item -LiteralPath $file -Force
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Review linked file before syncing: $file"
        }
        if ($file -match $imageExtensions) { continue }
        $content = [IO.File]::ReadAllText($item.FullName, $utf8)
        if ($content.Contains([char]0) -or $content -match $secretPattern) {
            throw "Possible sensitive data or binary content in $file. Nothing was pushed."
        }
    }
}

function Invoke-Synchronization($snapshot) {
    if ($snapshot.Branch -ne 'main') { throw 'Git Sync only runs on main.' }
    if ($snapshot.HasStaged) { throw 'Review or unstage the existing staged changes before Git Sync can run.' }
    foreach ($operation in @('MERGE_HEAD', 'CHERRY_PICK_HEAD', 'REVERT_HEAD', 'rebase-merge', 'rebase-apply', 'sequencer', 'BISECT_START')) {
        if (Test-Path -LiteralPath (Join-Path $gitDirectory $operation)) {
            throw 'Finish the in-progress Git operation before syncing.'
        }
    }
    $upstream = & $git rev-parse --verify --quiet refs/remotes/origin/main
    if ($LASTEXITCODE -ne 0 -or $upstream -ne $snapshot.Head) {
        throw 'Local main must match origin/main before Git Sync can commit. Review and synchronize the branches manually.'
    }

    Confirm-NoSecrets $snapshot.Files
    Write-Host 'Running flutter analyze...'
    & flutter analyze --no-fatal-infos --no-fatal-warnings
    if ($LASTEXITCODE -ne 0) { throw 'Flutter analysis did not pass. No commit was made.' }

    # Discard this analysis if a save, branch switch, or staging operation happened meanwhile.
    $current = Get-Snapshot
    if ($current.Fingerprint -ne $snapshot.Fingerprint -or !(Test-Path -LiteralPath $marker)) { return }
    $files = $snapshot.Files
    & $git --literal-pathspecs add -- @files
    if ($LASTEXITCODE -ne 0) { throw 'Git could not stage the project files. Review the index.' }

    $staged = @(Get-GitPaths @('diff', '--cached', '--no-renames', '--name-only', '-z'))
    if ($staged.Count -eq 0) { return }
    $unexpected = @($staged | Where-Object { $files -cnotcontains $_ })
    if ($unexpected.Count -gt 0) { throw 'Unexpected files were staged. Review the index before committing.' }
    & $git --literal-pathspecs diff --quiet -- @files
    if ($LASTEXITCODE -ne 0 -or (Get-ContentFingerprint $files) -cne $snapshot.Content) {
        throw 'Files changed during staging. Review the staged files before committing.'
    }
    Confirm-NoSecrets $staged
    if (!(Test-Path -LiteralPath $marker)) { return }
    if ((& $git branch --show-current) -ne 'main' -or (& $git rev-parse HEAD) -ne $snapshot.Head) {
        throw 'The branch changed during staging. Review the index before committing.'
    }

    $expectedTree = & $git write-tree
    if ($LASTEXITCODE -ne 0) { throw 'Git could not verify the staged tree.' }
    & $git commit -m "Auto-sync AgriMarket ($(Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))"
    if ($LASTEXITCODE -ne 0) { throw 'Git commit failed. Review the index before retrying.' }
    $commit = & $git rev-parse HEAD
    if ($LASTEXITCODE -ne 0) { throw 'Could not identify the new commit.' }
    if ((& $git rev-list --parents -n 1 $commit) -ne "$commit $($snapshot.Head)" -or
        (& $git rev-parse "${commit}^{tree}") -ne $expectedTree) {
        throw 'The resulting commit differed from the verified changes. It stays local for review.'
    }
    $committedFiles = @(Get-GitPaths @('diff-tree', '--no-commit-id', '--no-renames', '--name-only', '-r', '-z', $commit))
    if ($committedFiles.Count -ne $staged.Count -or @($committedFiles | Where-Object { $staged -cnotcontains $_ }).Count -gt 0) {
        throw 'The resulting commit included an unexpected path. It stays local for review.'
    }
    if (!(Test-Path -LiteralPath $marker)) {
        Write-Host "Git Sync was disabled before pushing. The commit $commit stays local."
        return
    }
    # Push the exact commit without force, so a newer remote branch is never overwritten.
    & $git push origin "${commit}:refs/heads/main"
    if ($LASTEXITCODE -ne 0) { throw "Push failed. Commit $commit stays local for manual review and retry." }
    Write-Host 'AgriMarket synchronized with origin/main.'
}

$sha256 = [Security.Cryptography.SHA256]::Create()
try {
    $identity = [BitConverter]::ToString($sha256.ComputeHash($utf8.GetBytes($root.ToUpperInvariant()))).Replace('-', '')
} finally {
    $sha256.Dispose()
}
$mutex = [Threading.Mutex]::new($false, "Local\AgriMarketGitSync_$identity")
$ownsMutex = $false
try {
    try { $ownsMutex = $mutex.WaitOne(0) }
    catch [Threading.AbandonedMutexException] { $ownsMutex = $true }
    if (!$ownsMutex) {
        Write-Host 'AgriMarket Git Sync is already running.'
        return
    }
    Write-Host 'Watching saved AgriMarket files. Sync runs after 60 seconds without changes.'
    $observed = $null
    $attempted = $false
    $quiet = [Diagnostics.Stopwatch]::StartNew()
    while (Test-Path -LiteralPath $marker) {
        try {
            $snapshot = Get-Snapshot
            if ($snapshot.Fingerprint -cne $observed) {
                $observed = $snapshot.Fingerprint
                $attempted = $false
                $quiet.Restart()
            } elseif (!$attempted -and $snapshot.Files.Count -gt 0 -and $quiet.Elapsed.TotalSeconds -ge 60) {
                $attempted = $true
                Invoke-Synchronization $snapshot
            }
        } catch {
            Write-Warning $_.Exception.Message
        }
        Start-Sleep -Seconds 2
    }
} finally {
    if ($ownsMutex) { $mutex.ReleaseMutex() }
    $mutex.Dispose()
}
