# Hook: check-maven-dependency-security.ps1
# Fires after every Edit/Write tool call. If pom.xml was modified and new
# <dependency> blocks were added, injects a security research instruction
# into the Claude Code conversation before the agent continues.

$stdin = [Console]::In.ReadToEnd()
if ([string]::IsNullOrWhiteSpace($stdin)) { exit 0 }

try {
    $data = $stdin | ConvertFrom-Json
} catch {
    exit 0
}

$toolName = $data.tool_name
if ($toolName -notin @('Edit', 'Write')) { exit 0 }

$filePath = $data.tool_input.file_path
if (-not $filePath -or $filePath -notlike '*pom.xml') { exit 0 }

# Get the new content that was written
$newContent = if ($toolName -eq 'Write') {
    $data.tool_input.content
} else {
    $data.tool_input.new_string
}

if (-not $newContent -or $newContent -notmatch '<dependency>') { exit 0 }

# Extract dependency coordinates from the added XML
$depPattern = '(?s)<dependency>\s*<groupId>\s*(.*?)\s*</groupId>\s*<artifactId>\s*(.*?)\s*</artifactId>(?:.*?<version>\s*(.*?)\s*</version>)?'
$depMatches = [regex]::Matches($newContent, $depPattern)

if ($depMatches.Count -eq 0) { exit 0 }

$deps = @()
foreach ($m in $depMatches) {
    $groupId    = $m.Groups[1].Value.Trim()
    $artifactId = $m.Groups[2].Value.Trim()
    $version    = if ($m.Groups[3].Value.Trim()) { $m.Groups[3].Value.Trim() } else { 'version-managed' }
    if ($groupId -and $artifactId) {
        $deps += "${groupId}:${artifactId}:${version}"
    }
}

if ($deps.Count -eq 0) { exit 0 }

$plural   = if ($deps.Count -gt 1) { "$($deps.Count) new Maven dependencies were" } else { "A new Maven dependency was" }
$depLines = ($deps | ForEach-Object { "  - $_" }) -join "`n"

Write-Output @"
SECURITY CHECK REQUIRED: $plural added to pom.xml.

Added:
$depLines

Before continuing, research the security status of each dependency above:
1. OSV vulnerability database - https://osv.dev/list?ecosystem=Maven
2. NVD/CVE search - https://nvd.nist.gov/vuln/search
3. GitHub Security Advisories for the project repo
4. Maven Central publisher trust - https://central.sonatype.com

For each dependency report:
- Any known CVEs, their severity (Critical / High / Medium / Low), and affected versions
- Whether the exact version added is affected
- Whether a patched or safer version exists
- Verdict: SAFE | UPGRADE to <version> | AVOID - use <alternative> instead

Do not proceed with implementation until this security report is complete.
"@

exit 0
