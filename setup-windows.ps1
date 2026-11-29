# ==============================================================================
#  mrblindside07-rocky-ai: Windows Setup Script
#  - Creates Directory Junction from repo to ~/.gemini/config/skills (No Admin required!)
#  - Syncs GEMINI.md, config.json, & mcp_config.json
# ==============================================================================

$repoDir = $PSScriptRoot
$configDir = "$env:USERPROFILE\.gemini\config"
$claudeDir = "$env:USERPROFILE\.claude"

Write-Host "Setting up mrblindside07-rocky-ai on Windows (Antigravity + Claude Code)..." -ForegroundColor Cyan

if (!(Test-Path $configDir)) { New-Item -ItemType Directory -Path $configDir -Force | Out-Null }
if (!(Test-Path $claudeDir)) { New-Item -ItemType Directory -Path $claudeDir -Force | Out-Null }

function Set-LiveJunction($target, $source) {
    if (Test-Path $target) { Remove-Item $target -Recurse -Force }
    New-Item -ItemType Junction -Path $target -Target $source -Force | Out-Null
    Write-Host "Junction: $target -> $source" -ForegroundColor Green
}

# 1. Live Junctions for Antigravity & Claude Code (skills, context, memory, decisions)
Set-LiveJunction "$configDir\skills" "$repoDir\skills"
Set-LiveJunction "$claudeDir\skills" "$repoDir\skills"
foreach ($dir in @("context", "memory", "decisions")) {
    if (Test-Path "$repoDir\$dir") {
        Set-LiveJunction "$claudeDir\$dir" "$repoDir\$dir"
    }
}

# 2. Copy rules & config
Copy-Item "$repoDir\GEMINI.md" "$configDir\GEMINI.md" -Force
Copy-Item "$repoDir\CLAUDE.md" "$configDir\CLAUDE.md" -Force
Copy-Item "$repoDir\CLAUDE.md" "$claudeDir\CLAUDE.md" -Force
if (Test-Path "$repoDir\rules\DESIGN.md") { Copy-Item "$repoDir\rules\DESIGN.md" "$configDir\DESIGN.md" -Force }
Copy-Item "$repoDir\config\config.json" "$configDir\config.json" -Force
Copy-Item "$repoDir\mcp\mcp_config.windows.json" "$configDir\mcp_config.json" -Force

# 3. Copy & install notion mcp
$notionDir = "$configDir\mcp-servers\notion"
if (!(Test-Path $notionDir)) { New-Item -ItemType Directory -Path $notionDir -Force | Out-Null }
Copy-Item "$repoDir\mcp\notion\*" $notionDir -Recurse -Force
if (!(Test-Path "$notionDir\node_modules") -and (Test-Path "$notionDir\package.json")) {
    Push-Location $notionDir; npm install --silent --no-audit; Pop-Location
}

# 4. Sync MCP servers into ~/.claude.json for Claude Code
$claudeJson = "$env:USERPROFILE\.claude.json"
$nodeSync = @"
const fs = require('fs');
const cj = '$($claudeJson.Replace('\','\\'))';
const data = fs.existsSync(cj) ? JSON.parse(fs.readFileSync(cj, 'utf8')) : {};
data.mcpServers = {
  ...(data.mcpServers || {}),
  'youtube-transcript': { command: 'cmd', args: ['/c', 'npx', '-y', '@coyasong/youtube-mcp-server'] },
  'puppeteer': { command: 'cmd', args: ['/c', 'npx', '-y', 'puppeteer-mcp-server'] },
  'filesystem': { command: 'cmd', args: ['/c', 'npx', '-y', '@modelcontextprotocol/server-filesystem', '$($env:USERPROFILE.Replace('\','\\'))'] },
  'memory': { command: 'cmd', args: ['/c', 'npx', '-y', '@modelcontextprotocol/server-memory'] },
  'chrome-devtools': { command: 'cmd', args: ['/c', 'npx', '-y', 'chrome-devtools-mcp@latest'] },
  'notion': { command: 'node', args: ['$($notionDir.Replace('\','\\'))\\run.mjs'] }
};
fs.writeFileSync(cj, JSON.stringify(data, null, 2) + '\n', 'utf8');
"@
$tmpJs = [System.IO.Path]::GetTempFileName() + ".js"
[System.IO.File]::WriteAllText($tmpJs, $nodeSync, [System.Text.UTF8Encoding]::new($false))
node $tmpJs
Remove-Item $tmpJs -Force

Write-Host "`nWindows Setup Complete! Antigravity & Claude Code synced to $repoDir" -ForegroundColor Green
