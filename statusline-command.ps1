# Claude Code status line (PowerShell): two lines, ANSI colored, no network calls.
$ErrorActionPreference = 'SilentlyContinue'

$raw = [Console]::In.ReadToEnd()
try { $j = $raw | ConvertFrom-Json } catch { $j = $null }

$e        = [char]27
$RESET    = "$e[0m"
$DIM      = "$e[2m"
$C_MODEL  = "$e[36m"   # cyan
$C_MODE   = "$e[35m"   # magenta
$C_CTX    = "$e[33m"   # yellow
$C_COST   = "$e[32m"   # green
$C_DIR    = "$e[34m"   # blue
$C_GITCLN = "$e[92m"   # bright green (clean)
$C_GITDRT = "$e[91m"   # bright red   (dirty)
$SEP      = "$DIM | $RESET"

$model = if ($j.model.display_name) { $j.model.display_name } else { 'unknown' }
$mode  = if ($j.output_style.name)  { $j.output_style.name }  else { 'default' }

# Context usage percent: prefer the precomputed field, else derive from tokens vs window.
$used = $null
if ($null -ne $j.context_window.used_percentage) {
    $used = [math]::Round([double]$j.context_window.used_percentage)
} elseif ($j.context_window.total_input_tokens -and $j.context_window.context_window_size) {
    $tok = [double]$j.context_window.total_input_tokens
    $win = [double]$j.context_window.context_window_size
    if ($win -gt 0) { $used = [math]::Round(($tok / $win) * 100) }
}

# Session cost from stdin JSON, if present.
$cost = $null
if ($null -ne $j.cost.total_cost_usd) {
    $cost = '${0:F4}' -f [double]$j.cost.total_cost_usd
}

# Directory (folder name only).
$dir = if ($j.workspace.current_dir) { $j.workspace.current_dir } elseif ($j.cwd) { $j.cwd } else { $null }
$folder = if ($dir) { Split-Path -Leaf $dir } else { '' }

# Line 1: model | mode | context% | cost
$line1 = "$C_MODEL$model$RESET"
$line1 += "$SEP${C_MODE}mode: $mode$RESET"
if ($null -ne $used) { $line1 += "$SEP${C_CTX}context: $used%$RESET" }
if ($cost)           { $line1 += "$SEP${C_COST}usage: $cost$RESET" }

# Line 2: folder | git branch (dirty/clean), only inside a repo
$line2 = "${C_DIR}dir: $folder$RESET"
if ($dir) {
    git -C "$dir" --no-optional-locks rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $branch = (git -C "$dir" --no-optional-locks rev-parse --abbrev-ref HEAD 2>$null)
        $porcelain = (git -C "$dir" --no-optional-locks status --porcelain 2>$null)
        if ($porcelain) {
            $line2 += "$SEP${C_GITDRT}branch: $branch *$RESET"
        } else {
            $line2 += "$SEP${C_GITCLN}branch: $branch$RESET"
        }
    }
}

Write-Output ("{0}`n{1}" -f $line1, $line2)
