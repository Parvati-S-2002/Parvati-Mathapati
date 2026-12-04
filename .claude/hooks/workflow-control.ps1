param(

    [ValidateSet('Hook','Initialize','Status','Advance','Activate','Restore','Request','UpdateCheck')]

    [string]$Action = 'Hook',

    [ValidateSet('PreToolUse','PostToolUse','UserPromptSubmit','UserPromptExpansion','Stop','SessionStart')]

    [string]$Event = 'PreToolUse',

    [string]$Evidence = '',

    [string]$Decision = ''

)
 
$ErrorActionPreference = 'Stop'

$projectRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))

$runtimeDir = Join-Path $projectRoot '.aidd\workflow-runtime'

$statePath = Join-Path $runtimeDir 'state.toml'

$journalPath = Join-Path $runtimeDir 'ledger.toml'

$projectionPath = Join-Path $projectRoot '.aidd\FLOW-STATE.md'
 
function Refuse([string]$reason) {

    [Console]::Error.WriteLine("WORKFLOW BLOCKED: $reason")

    exit 2

}

function Unquote([string]$value) { return $value.Trim().Trim('"') }

function Read-State {

    if (-not (Test-Path -LiteralPath $statePath)) { return $null }

    $map = @{}

    foreach ($line in (Get-Content -LiteralPath $statePath)) {

        if ($line -match '^([a-z_]+)\s*=\s*"(.*)"\s*$') { $map[$matches[1]] = $matches[2] }

    }

    foreach ($key in @('schema','revision','workflow','step','pending','suspended','phase','approval_step','approval_revision','approved_decision','receipt_step','receipt_kind','workflow_id')) {

        if (-not $map.ContainsKey($key)) { throw "Invalid runtime state: missing $key" }

    }

    if ($map.schema -ne '2') { throw 'Unsupported workflow state schema' }

    return $map

}

function Get-Steps([string]$workflow) {

    if ($workflow -notin @('normal','cr-test')) { throw "Unknown workflow $workflow" }

    $path = Join-Path $projectRoot ".claude\aidd-framework\contracts\$workflow.md"

    $raw = Get-Content -Raw -LiteralPath $path

    $chunks = [regex]::Split($raw,'(?m)^\[\[step\]\]\s*$')

    $steps = @()

    foreach ($chunk in ($chunks | Select-Object -Skip 1)) {

        $m = @{}

        foreach ($line in ($chunk -split "\r?\n")) {

            if ($line -match '^([a-z_]+)\s*=\s*"(.*)"\s*$') { $m[$matches[1]]=$matches[2] }

        }

        foreach ($key in @('id','required','command','kind','approval','evidence','next')) {

            if (-not $m.ContainsKey($key)) { throw "Invalid $workflow contract: missing $key" }

        }

        if ($m.required -ne 'true') { throw "V2 contract step $($m.id) must be required" }

        $steps += ,$m

    }

    if ($steps.Count -eq 0 -or @($steps.id | Select-Object -Unique).Count -ne $steps.Count) { throw "Invalid $workflow contract steps" }

    return $steps

}

function Current-Step($state) {

    $steps = @(Get-Steps $state.workflow)

    $found = @($steps | Where-Object { $_.id -eq $state.step })

    if ($found.Count -ne 1) { throw "Step $($state.step) missing from $($state.workflow) contract" }

    return $found[0]

}

function Approval-Hint($state,$step) {
    $full = "workflow approve $($state.step) $($state.revision)"
    switch ($step.approval) {
        'custom' { return "type 'approve none' (no custom tests) or 'approve requested' (run custom tests). Full form: $full <none|requested>" }
        'phase' { return "type 'approve more' (another plan in this phase) or 'approve phase' (phase complete). Full form: $full <more|phase>" }
        default { return "type 'approve'. Full form: $full" }
    }
}

function Stop-Prompt([string]$message) {
    [Console]::Error.WriteLine($message)
    exit 2
}

function Next-Instruction($state) {

    $step = Current-Step $state

    if ($step.approval -ne '' -and $state.approval_step -ne $state.step) {

        return "Approval required: $(Approval-Hint $state $step)"

    }

    return "Next: $($step.command)"

}

function Q([string]$value) { return '"' + ($value -replace '"','') + '"' }

function Persist-State($state, [string]$eventName, [string]$evidencePath, [string[]]$extra = @()) {

    New-Item -ItemType Directory -Path $runtimeDir -Force | Out-Null

    $state.revision = ([int]$state.revision + 1).ToString()

    $lines = @()

    foreach ($key in @('schema','revision','workflow','step','pending','suspended','phase','approval_step','approval_revision','approved_decision','receipt_step','receipt_kind','workflow_id')) {

        $lines += "$key = $(Q $state[$key])"

    }

    $temp = Join-Path $runtimeDir ('state-' + [guid]::NewGuid().ToString('N') + '.tmp')

    [IO.File]::WriteAllLines($temp,$lines,[Text.UTF8Encoding]::new($false))

    Move-Item -LiteralPath $temp -Destination $statePath -Force

    $record = @('', '[[transition]]', "revision = $(Q $state.revision)", "event = $(Q $eventName)", "workflow = $(Q $state.workflow)", "step = $(Q $state.step)", "evidence = $(Q $evidencePath)") + $extra + @("at = $(Q ([DateTimeOffset]::Now.ToString('o')))")

    [IO.File]::AppendAllText($journalPath, (($record -join "`n") + "`n"), [Text.UTF8Encoding]::new($false))

    $step = Current-Step $state

    $projection = @(

        '# Workflow State',

        '',

        '<purpose>Human-readable projection of the validated V2 runtime. Use the control command to advance.</purpose>',

        '',

        '## Active Workflow',

        '',

        "- ID: $($state.workflow)",

        "- Profile: .aidd/$($state.workflow.ToUpper())-FLOW.md",

        '- Status: active',

        "- Current step: $($state.step)",

        "- Next action: $($step.command)",

        '',

        '## Pending Switch',

        '',

        "- ID: $($state.pending)",

        '- Activate after: phase-pr-merged',

        '',

        '## Suspended Workflow',

        '',

        "- ID: $($state.suspended)",

        '',

        '## Active Workflow Steps',

        '',

        '| Step | Status | Evidence |',

        '|---|---|---|',

        "| $($state.step) | active | $evidencePath |",

        '',

        '## Enforcement',

        '',

        "- Revision: $($state.revision)",

        "- Runtime: .aidd/workflow-runtime/state.toml",

        "- Last event: $eventName",

        '- Next action is enforced by Claude hooks.'

    )

    [IO.File]::WriteAllLines($projectionPath,$projection,[Text.UTF8Encoding]::new($false))

}

function Get-Approver {
    $name = ''
    $email = ''
    try { $name = ('' + (@(& git -C $projectRoot config user.name) -join ' ')).Trim() } catch { $name = '' }
    try { $email = ('' + (@(& git -C $projectRoot config user.email) -join ' ')).Trim() } catch { $email = '' }
    if ($name -eq '' -and $email -eq '') { return "$env:USERNAME (no Git user)" }
    if ($email -eq '') { return $name }
    if ($name -eq '') { return "<$email>" }
    return "$name <$email>"
}

function Record-Approval($state, [string]$choice) {
    $approver = "$env:USERNAME (no Git user)"
    try { $approver = Get-Approver } catch { $approver = "$env:USERNAME (no Git user)" }
    $choiceText = if ($choice) { $choice } else { 'none' }
    Persist-State $state "human-approved:$($state.step)" '' @("approved_by = $(Q $approver)", "choice = $(Q $choiceText)")
    $approvalsPath = Join-Path $projectRoot '.aidd\APPROVALS.md'
    try {
    if (-not (Test-Path -LiteralPath $approvalsPath)) {
        $header = @('# Approvals', '', 'Written by the AIDD process guard on every human approval. Do not edit by hand.', '', '| Time | Workflow | Phase | Step | Choice | Approved by | Revision |', '|---|---|---|---|---|---|---|')
        [IO.File]::WriteAllText($approvalsPath, (($header -join "`n") + "`n"), [Text.UTF8Encoding]::new($false))
    }
    $choiceCell = if ($choice) { $choice } else { '-' }
    $row = "| $([DateTimeOffset]::Now.ToString('yyyy-MM-dd HH:mm zzz')) | $($state.workflow) | $($state.phase) | $($state.step) | $choiceCell | $($approver -replace '\|','/') | $($state.revision) |"
    [IO.File]::AppendAllText($approvalsPath, ($row + "`n"), [Text.UTF8Encoding]::new($false))
    } catch { [Console]::Error.WriteLine("Warning: approval recorded in the ledger, but .aidd/APPROVALS.md could not be updated: $($_.Exception.Message)") }
    return $approver
}

function Get-Relative([string]$path) {

    if ([string]::IsNullOrWhiteSpace($path)) { return '' }

    $candidate = if ([IO.Path]::IsPathRooted($path)) { $path } else { Join-Path $projectRoot $path }

    $full = [IO.Path]::GetFullPath($candidate)

    if (-not $full.StartsWith(($projectRoot.TrimEnd('\') + '\'),[StringComparison]::OrdinalIgnoreCase)) { Refuse 'Target is outside the project' }

    return $full.Substring($projectRoot.Length).TrimStart('\').Replace('\','/')

}

function Verify-PreInitGate([string]$path) {
        $relative = Get-Relative $path
        if ($relative -notin @('.AIDD-PRE-INIT-GATE.md','.aidd/PRE-BOOTSTRAP-GATE.md')) { Refuse 'Invalid AIDD prerequisite gate path' }
        $full = Join-Path $projectRoot $relative
        if (-not (Test-Path -LiteralPath $full -PathType Leaf) -or (Get-Item -LiteralPath $full).Length -eq 0) { Refuse 'Pre-bootstrap gate evidence is missing or empty' }
        $gate = @{}
        foreach ($line in (Get-Content -LiteralPath $full)) {
            if ($line -match '^([a-z_]+)\s*=\s*"(.*)"\s*$') { $gate[$matches[1]] = $matches[2] }
        }
        foreach ($key in @('brd_status','brd_path','architecture_status','architecture_path','ui_design_status','ui_design_path')) {
            if (-not $gate.ContainsKey($key)) { Refuse "Pre-bootstrap gate is missing $key" }
        }
        if ($gate.brd_status -ne 'complete') { Refuse 'Final BRD is required before /aidd:init' }
        if ($gate.architecture_status -ne 'complete') { Refuse 'Approved architecture is required before /aidd:init' }
        $brd = Get-Relative $gate.brd_path
        $architecture = Get-Relative $gate.architecture_path
        if ($brd -notmatch '^(?:\.brd|docs/requirements)/.+\.(md|docx|pdf)$') { Refuse 'BRD evidence must be a .md, .docx, or .pdf file under .brd or docs/requirements' }
        if ($architecture -notmatch '^docs/architecture/.+/architecture\.md$') { Refuse 'Architecture evidence must be an approved architecture.md under docs/architecture' }
        foreach ($artifact in @($brd,$architecture)) {
            $artifactPath = Join-Path $projectRoot $artifact
            if (-not (Test-Path -LiteralPath $artifactPath -PathType Leaf) -or (Get-Item -LiteralPath $artifactPath).Length -eq 0) { Refuse "Required artifact missing or empty: $artifact" }
        }
        if ($gate.ui_design_status -eq 'complete') {
            $ui = Get-Relative $gate.ui_design_path
            if ($ui -ne 'design/approvals.json') { Refuse 'Completed UI design requires design/approvals.json' }
            $uiPath = Join-Path $projectRoot $ui
            if (-not (Test-Path -LiteralPath $uiPath -PathType Leaf) -or (Get-Item -LiteralPath $uiPath).Length -eq 0) { Refuse 'UI design approval evidence is missing or empty' }
        } elseif ($gate.ui_design_status -eq 'skipped') {
            if ($gate.ui_design_path -ne 'none') { Refuse 'Skipped UI design must use ui_design_path = "none"' }
        } else { Refuse 'UI design must be complete or explicitly skipped' }
        return $relative
}

function Write-SourceArtifactsRegistry([string]$gatePath) {
    $gate = @{}
    foreach ($line in (Get-Content -LiteralPath $gatePath)) {
        if ($line -match '^([a-z_]+)\s*=\s*"(.*)"\s*$') { $gate[$matches[1]] = $matches[2] }
    }
    $uiDetails = if ($gate.ui_design_status -eq 'complete') {
        'design/ (approvals.json, design-system.json, pages.json, design-decisions.md, prototype/)'
    } else { 'none' }
    $content = @(
        '# AIDD Source Artifacts',
        '',
        'Generated from the validated pre-init gate. These are authoritative inputs for PLAN, APPLY, UNIFY, and phase code review.',
        '',
        '| Source | Status | Authoritative path |',
        '|---|---|---|',
        "| BRD | $($gate.brd_status) | $($gate.brd_path) |",
        "| Architecture | $($gate.architecture_status) | $($gate.architecture_path) |",
        "| UI design | $($gate.ui_design_status) | $uiDetails |",
        '',
        'Approved artifacts must be read when relevant. Any intentional conflict or redesign requires explicit approval and a recorded deviation.'
    ) -join "`r`n"
    [IO.File]::WriteAllText((Join-Path $projectRoot '.aidd\SOURCE-ARTIFACTS.md'),$content,[Text.UTF8Encoding]::new($false))
}

function Verify-Evidence($state,$step,[string]$path) {

    if ($step.evidence -eq 'init') {
        return Verify-PreInitGate $path
    }

    if ($step.kind -eq 'boundary') {

        if ($state.pending -ne 'none') { Refuse "Pending $($state.pending) must activate before the next phase" }

        return 'boundary-cleared'

    }

    if ($step.kind -eq 'restore') { Refuse 'Use -Action Restore for the suspended workflow' }

    if ($step.kind -in @('git','test','graphify')) {

        if ($state.receipt_step -ne $step.id -or $state.receipt_kind -ne $step.kind) { Refuse "No successful $($step.kind) tool receipt for $($step.id)" }

        if ($step.kind -eq 'test') {

            $logFiles = @(Get-ChildItem -LiteralPath (Join-Path $projectRoot '.aidd\phases') -Recurse -Filter '*-test-log.md' -File -ErrorAction SilentlyContinue | Where-Object Length -gt 0)

            if ($logFiles.Count -eq 0) { Refuse 'A nonempty phase test log is required after regression' }

        }

        return "tool-receipt:$($step.id)"

    }

    if ($step.approval -ne '') {

        if ($state.approval_step -ne $step.id -or $state.approval_revision -ne $state.revision) { Refuse "Human approval for $($step.id) at revision $($state.revision) is required" }

        if ($step.kind -eq 'decision' -and $state.approved_decision -ne $Decision) { Refuse "Decision must match the human-approved choice: $($state.approved_decision)" }

    }

    if ($step.kind -eq 'decision') {

        if ($step.id -eq 'phase_decision' -and $Decision -notin @('more','phase')) { Refuse 'Decision must be more or phase' }

        if ($step.approval -eq 'custom' -and $Decision -notin @('none','requested')) { Refuse 'Custom test decision must be none or requested' }

        if ($step.approval -eq 'custom' -and $Decision -eq 'requested' -and ($state.receipt_step -ne $step.id -or $state.receipt_kind -ne 'test')) { Refuse 'Requested custom tests require a successful test run before advancing' }

        if ($step.approval -eq '') { return "auto-decision:$Decision" }
        return "human-decision:$Decision"

    }

    if ($step.kind -eq 'dummy') {

        if ($state.step -eq 'dummy2' -and -not (Test-Path -LiteralPath (Join-Path $runtimeDir 'apply-success.md'))) { Refuse 'Successful CR APPLY receipt is missing' }

    }

    if ($step.evidence -eq 'documentation') {

        foreach ($doc in @('docs\technical\TECHNICAL-GUIDE.md','docs\business\PRODUCT-GUIDE.md')) {

            $docPath = Join-Path $projectRoot $doc

            if (-not (Test-Path -LiteralPath $docPath -PathType Leaf) -or (Get-Item -LiteralPath $docPath).Length -eq 0) { Refuse "Documentation missing or empty: $doc" }

        }

    }

    $relative = Get-Relative $path

    $allowed = switch ($step.evidence) {

        'init' { '^\.aidd/PRE-BOOTSTRAP-GATE\.md$' }

        'design' { '^docs/.+\.md$' }

        'plan' { '^\.aidd/phases/.+-PLAN\.md$' }

        'apply' { '^\.aidd/phases/.+-APPLY\.md$' }

        'summary' { '^\.aidd/phases/.+-SUMMARY\.md$' }

        'review' { '^\.aidd/phases/.+code-review\.md$' }

        'security' { '^\.aidd/phases/.+/(security-issues|security-log|issue|log)\.md$' }

        'transition' { '^\.aidd/STATE\.md$' }

        'handoff' { '^\.aidd/phases/.+PR-HANDOFF\.md$' }

        'documentation' { '^docs/(technical/TECHNICAL-GUIDE|business/PRODUCT-GUIDE)\.md$' }

        'before' { '^\.aidd/test-artifacts/.+-before-aidd-apply\.md$' }

        'after' { '^\.aidd/test-artifacts/.+-after-aidd-apply\.md$' }

        default { '^$' }

    }

    if ($relative -notmatch $allowed) { Refuse "Expected $($step.evidence) evidence for $($step.id)" }

    $full = Join-Path $projectRoot $relative

    if (-not (Test-Path -LiteralPath $full -PathType Leaf) -or (Get-Item -LiteralPath $full).Length -eq 0) { Refuse "Evidence missing or empty: $relative" }

    return $relative

}

function Remove-QuotedText([string]$text) {
    return (($text -replace '"[^"]*"','"Q"') -replace "'[^']*'","'Q'")
}

function Get-ToolCalls([string]$command,[string]$tool) {
    $plain = Remove-QuotedText $command
    $found = @()
    $pattern = '(?i)(?:^|[\s;&|(){}])' + $tool + '(?:\.exe)?(?=\s|$)([^;&|\r\n]*)'
    foreach ($m in [regex]::Matches($plain,$pattern)) { $found += $m.Groups[1].Value.Trim() }
    return $found
}

function Get-GitCall([string]$argText) {
    $tokens = @($argText -split '\s+' | Where-Object { $_ -ne '' })
    $sub = ''
    $rest = @()
    $i = 0
    while ($i -lt $tokens.Count) {
        $t = [string]$tokens[$i]
        if ($sub -eq '') {
            if ($t -in @('-C','-c','--git-dir','--work-tree','--namespace')) { $i += 2; continue }
            if ($t.StartsWith('-')) {
                if ($t -match '^(--version|--help|-h|--exec-path|--html-path|--man-path|--info-path)$') { $sub = 'version' }
                $i += 1
                continue
            }
            $sub = $t.ToLowerInvariant()
        } else { $rest += $t }
        $i += 1
    }
    return @{ sub = $sub; rest = ($rest -join ' ') }
}

function Get-GitAccess([string]$sub,[string]$rest) {
    $readOnly = @('','version','help','status','log','diff','show','rev-parse','ls-remote','ls-files','ls-tree','blame','annotate','fetch','describe','shortlog','grep','cat-file','check-ref-format','check-ignore','check-attr','merge-base','name-rev','for-each-ref','show-ref','show-branch','whatchanged','count-objects','var','rev-list','diff-tree','diff-files','diff-index','range-diff','cherry','verify-commit','verify-tag')
    if ($sub -in $readOnly) { return 'read' }
    if ($sub -in @('reset','clean')) { return 'never' }
    switch ($sub) {
        'stash' { if ($rest -match '^(list|show)\b') { return 'read' }; return 'never' }
        'push' { if ($rest -match '(^|\s)(--force\S*|--mirror|--delete|--prune|-[a-zA-Z]*[fd][a-zA-Z]*)(\s|$)|(^|\s)\+\S') { return 'never' }; return 'write' }
        'config' {
            if ($rest -match '(^|\s)(--unset\S*|--add|--replace-all|--remove-section|--rename-section|--edit|-e)(\s|$)') { return 'write' }
            if ($rest -match '(^|\s)(--get\S*|--list|-l|--show-origin|--show-scope)(\s|$)') { return 'read' }
            if (@($rest -split '\s+' | Where-Object { $_ -ne '' -and -not $_.StartsWith('-') }).Count -le 1) { return 'read' }
            return 'write'
        }
        'remote' { if ($rest -match '^((-v|--verbose)\s*)?$|^(show|get-url)\b') { return 'read' }; return 'write' }
        'branch' {
            if ($rest -match '(^|\s)(-[dDmMcCfut]|--delete|--move|--copy|--force|--set-upstream-to\S*|--unset-upstream|--edit-description|--track\S*)(\s|$)') { return 'write' }
            if ($rest -match '^(--list|-l)\b|(^|\s)(--contains|--no-contains|--merged|--no-merged|--points-at)\b') { return 'read' }
            if (@($rest -split '\s+' | Where-Object { $_ -ne '' -and -not $_.StartsWith('-') }).Count -eq 0) { return 'read' }
            return 'write'
        }
        'tag' { if ($rest -match '^((-l|--list|-n\d*)(\s|$)|$)') { return 'read' }; return 'write' }
        'worktree' { if ($rest -match '^list\b') { return 'read' }; return 'write' }
        'reflog' { if ($rest -match '^(expire|delete)\b') { return 'never' }; return 'read' }
        default { return 'write' }
    }
}

function Get-StepGitWrites($step) {
    if ($step.kind -ne 'git') { return @() }
    switch ($step.evidence) {
        'bootstrap' { return @('init','config','remote') }
        'branch' { return @('switch','branch') }
        'commit_push' { return @('add','commit','push') }
        'commit' { return @('add','commit') }
        'push' { return @('push') }
        default { return @() }
    }
}

function Get-CommandBlock($state,$step,[string]$command) {
    $cmd = $command.Trim()
    if ($cmd -eq '') { return '' }
    if ($cmd -match '(?i)\b(powershell|pwsh)(\.exe)?\b[^;&|\r\n]*\s-(e|ec|en|enc|encodedcommand)(\s|$)') { return 'Encoded PowerShell commands are not allowed. Run the command as plain text.' }

    if ($cmd -match '(?i)workflow-control\.ps1') {
        $core = ($cmd -replace '(?i)^\s*(cd|Set-Location|sl|pushd)\s+("[^"]*"|''[^'']*''|\S+)\s*(&&|;)\s*','') -replace '\s*2>&1\s*$',''
        if ($core -match '(?i)^(Get-Content|cat|type|rg|grep|Select-String|Test-Path|Get-Item|Get-ChildItem|ls|dir)\s' -and $core -notmatch '(;|&|\||>|<|\$\()') { return '' }
        if ($core -match '(;|&&|\|\||\||>|<|\$\()' -or $core -match "[\r\n]") { return 'Run the workflow control command on its own, without chaining, pipes or redirection.' }
        if ($core -match '(?i)\s-(Action\s+Hook|Event)\b' -or $core -notmatch '(?i)\s-Action\s+(Status|Initialize|Advance|Request|Activate|Restore|UpdateCheck)\b') { return 'From the shell, the workflow control script runs only these actions: Status, Initialize, Advance, Request, Activate, Restore, UpdateCheck.' }
        return ''
    }

    if ($cmd -match '(?i)(\bformat(\.com)?\s+[a-z]:|\bdiskpart\b|\bshutdown\b|\bRestart-Computer\b|\bStop-Computer\b|\bmkfs|\bClear-Disk\b|\bInitialize-Disk\b|\bRemove-Partition\b)') { return 'This command can damage the computer and is never allowed.' }
    $deleteVerb = '(?i)\b(Remove-Item|rm|del|erase|rmdir|rd|ri)\b[^;&|\r\n]*?\s["'']?'
    if ($cmd -match ($deleteVerb + '(\.git|\.aidd|\.claude)[\\/]?["'']?(\s|$)')) { return 'Deleting the .git, .aidd or .claude folder is never allowed.' }
    if ($cmd -match ($deleteVerb + '(\.|\.[\\/]\*?|\*|[\\/]\*?|~[\\/]?\*?|[A-Za-z]:[\\/]?\*?)["'']?(\s|$)')) { return 'Deleting the whole project folder, the home folder or a drive is never allowed.' }

    $protectedPath = '(?i)(workflow-runtime|FLOW-STATE\.md|APPROVALS\.md|AIDD-UPDATES\.md|update-backups|NORMAL-FLOW\.md|CR-TEST-FLOW\.md|SPECIAL-FLOWS\.md|\.claude[\\/]|(^|[\s"''\\/=,])CLAUDE\.md'
    if ($step.id -ne 'initialize') { $protectedPath += '|PRE-INIT-GATE\.md|PRE-BOOTSTRAP-GATE\.md' }
    $protectedPath += ')'
    $withoutMessages = $cmd -replace '(?i)(\s-m\s*|\s--message[=\s])("[^"]*"|''[^'']*'')',' '
    $writeVerb = '(?i)((?<![\d>=-])>|\b(Set-Content|Add-Content|Out-File|Clear-Content|Remove-Item|Move-Item|Rename-Item|Copy-Item|New-Item|Tee-Object|Set-ItemProperty|sc|ac|ni|ri|mi|cpi|rni|rm|del|erase|rmdir|rd|mv|cp|move|copy|ren|tee|sed|perl|truncate|touch|attrib|icacls)\b|WriteAll|AppendAll|\bopen\(|\.write)'
    if ($withoutMessages -match $protectedPath -and $withoutMessages -match $writeVerb) { return 'Process files (the .claude folder, runtime state, FLOW-STATE, CLAUDE.md, gate files) cannot be changed from the shell. Reading them is fine.' }

    $gitWrites = @(Get-StepGitWrites $step)
    foreach ($argText in @(Get-ToolCalls $cmd 'git')) {
        $call = Get-GitCall $argText
        $access = Get-GitAccess $call.sub $call.rest
        if ($access -eq 'read') { continue }
        if ($access -eq 'never') { return "git $($call.sub) with these options is never allowed in this process (no reset, clean, stash or force push)." }
        if ($state.workflow -eq 'cr-test') { return 'Git changes are not part of the CR test workflow.' }
        if ($call.sub -notin $gitWrites) {
            if ($step.kind -eq 'git') { return "git $($call.sub) is not part of this Git step. Allowed here: git $($gitWrites -join ', git ') (Git reads are always fine)." }
            return "git $($call.sub) changes the repository and runs only at its Git step. Git reads (status, log, diff, fetch) are fine at any step."
        }
    }

    foreach ($argText in @(Get-ToolCalls $cmd 'graphify')) {
        $tokens = @($argText -split '\s+' | Where-Object { $_ -ne '' })
        $sub = if ($tokens.Count -gt 0) { ([string]$tokens[0]).ToLowerInvariant() } else { '' }
        if ($argText -match '(?i)(^|\s)(install|uninstall)(\s|$)') { return 'Graphify install commands are not allowed in this process; the Graphify hooks are already set up.' }
        if ($sub -in @('','query','path','explain','help','--help','-h','--version','version')) { continue }
        if ($step.kind -ne 'graphify' -or $state.workflow -eq 'cr-test') { return 'Graphify builds and updates run only at the Graphify step. graphify query, path and explain are fine at any step.' }
    }

    return ''
}

function Is-AllowedCommand($state,$step,[string]$command) {
    return ((Get-CommandBlock $state $step $command) -eq '')
}

function Check-Tool($state,$payload) {

    $step = Current-Step $state

    $name = [string]$payload.tool_name

    $input = $payload.tool_input

    if ($name -match '^(Bash|PowerShell)$') {

        $command = [string]$input.command

        $blockReason = Get-CommandBlock $state $step $command

        if ($blockReason -ne '') { Refuse "$blockReason Current step: $($step.id). Next: $($step.command)" }

        return

    }

    if ($name -match '^(Write|Edit|MultiEdit|NotebookEdit)$') {

        $path = [string]$input.file_path

        if (-not $path) { $path = [string]$input.path }

        $relative = Get-Relative $path

        if ($step.kind -eq 'git' -and $relative -eq '.gitignore') { return }

        if ($state.step -eq 'initialize' -and $relative -in @('.aidd/NORMAL-FLOW.md','.aidd/CR-TEST-FLOW.md')) {

            if (Test-Path -LiteralPath (Join-Path $projectRoot $relative)) { Refuse "Initialization profile already exists: $relative" }

            return

        }

        if ($relative -match '^\.claude/|^\.aidd/(workflow-runtime/|update-backups/|FLOW-STATE\.md$|APPROVALS\.md$|AIDD-UPDATES\.md$|SPECIAL-FLOWS\.md$|NORMAL-FLOW\.md$|CR-TEST-FLOW\.md$)') { Refuse "Protected workflow file: $relative" }

        if ($relative -match '^\.aidd/') {

            $needed = switch ($step.id) {

                'initialize' { '^\.aidd/(STATE|PROJECT|ROADMAP|aidd|ledger|PRE-BOOTSTRAP-GATE\.md$)' }

                'plan' { '^\.aidd/phases/.+-PLAN\.md$|^\.aidd/(STATE|ROADMAP)\.md$|^\.aidd/(aidd|ledger)\.toml$' }

                'cr_plan' { '^\.aidd/phases/.+-PLAN\.md$|^\.aidd/STATE\.md$' }

                'apply' { '^\.aidd/(phases/|STATE\.md$|aidd\.toml$|ledger\.toml$)' }

                'cr_apply' {
    '^\.aidd/phases/|^\.aidd/STATE\.md$|^\.aidd/test-artifacts/.+\.md$'
}

                'unify' { '^\.aidd/(phases/|STATE\.md$|ROADMAP\.md$|aidd\.toml$|ledger\.toml$)' }

                'cr_unify' { '^\.aidd/(phases/|STATE\.md$)' }

                'code_review' { '^\.aidd/phases/.+-(code-review|test-log)\.md$' }
                'security' { '^\.aidd/phases/.+/(security-issues|security-log|issue|log)\.md$' }

                'regression' { '^\.aidd/phases/.+-test-log\.md$' }

                'cr_regression' { '^\.aidd/phases/.+-test-log\.md$' }

                'custom_tests' { '^\.aidd/phases/.+-test-log\.md$' }

                'cr_custom_tests' { '^\.aidd/phases/.+-test-log\.md$' }

                'transition' { '^\.aidd/(STATE|ROADMAP|PROJECT|aidd|ledger)' }

                'pr_handoff' { '^\.aidd/phases/.+PR-HANDOFF\.md$' }

                'dummy1' { '^\.aidd/test-artifacts/.+-before-aidd-apply\.md$' }

                'dummy2' { '^\.aidd/test-artifacts/.+-after-aidd-apply\.md$' }

                default { '^$' }

            }

            if ($relative -notmatch $needed) { Refuse "File $relative is not writable at $($step.id). Next: $($step.command)" }

        } elseif ($step.id -eq 'documentation') {
            if ($relative -notmatch '^docs/(technical/TECHNICAL-GUIDE|business/PRODUCT-GUIDE)\.md$') { Refuse "At the documentation step only docs/technical/TECHNICAL-GUIDE.md and docs/business/PRODUCT-GUIDE.md can be changed. Next: $($step.command)" }
        } elseif ($step.id -notin @('apply','cr_apply','initialize','design','security','graphify','code_review')) {

            Refuse "Code and project file edits are not allowed at $($step.id). Next: $($step.command)"

        }

        return

    }

    # Every other tool (Read, search, web, tasks, sub-agents, MCP) is allowed at every step.
    return

}
 
# ---------- AIDD updates (/aidd:update) ----------
# Claude may only check for updates. Files are replaced by this guard, one item at a time,
# and only after the developer types "approve update <number>" themselves.

function Get-UpdateWorkDir {
    $md5 = [Security.Cryptography.MD5]::Create()
    $hash = ([BitConverter]::ToString($md5.ComputeHash([Text.Encoding]::UTF8.GetBytes($projectRoot.ToLowerInvariant())))).Replace('-','').Substring(0,12)
    return (Join-Path ([IO.Path]::GetTempPath()) ('aidd-update-' + $hash))
}

function Read-UpdateSource {
    $path = Join-Path $projectRoot '.claude\aidd-framework\update-source.toml'
    $src = @{ repo = ''; branch = 'main' }
    if (Test-Path -LiteralPath $path) {
        foreach ($line in (Get-Content -LiteralPath $path)) {
            if ($line -match '^\s*(repo|branch)\s*=\s*"([^"]*)"') { $src[$matches[1]] = $matches[2].Trim() }
        }
    }
    if ($src.branch -eq '') { $src.branch = 'main' }
    return $src
}

function Get-LocalProcessVersion {
    $path = Join-Path $projectRoot '.claude\skills\VERSIONS.md'
    if (Test-Path -LiteralPath $path) {
        $m = [regex]::Match((Get-Content -Raw -LiteralPath $path), '\*\*Process version:\*\*\s*v?(\d+\.\d+\.\d+)')
        if ($m.Success) { return $m.Groups[1].Value }
    }
    return '0.0.0'
}

function Invoke-Git([string[]]$gitArgs) {
    $ErrorActionPreference = 'Continue'
    $env:GIT_TERMINAL_PROMPT = '0'
    $out = & git @gitArgs 2>&1
    $code = $LASTEXITCODE
    return @{ code = $code; output = ((@($out) | ForEach-Object { "$_" }) -join ' ') }
}

function Get-AppliedUpdates {
    $path = Join-Path $projectRoot '.aidd\AIDD-UPDATES.md'
    $applied = @{}
    if (Test-Path -LiteralPath $path) {
        foreach ($line in (Get-Content -LiteralPath $path)) {
            if (-not $line.Trim().StartsWith('|')) { continue }
            $cells = @($line.Trim().Trim('|') -split '\|' | ForEach-Object { $_.Trim() })
            if ($cells.Count -lt 3 -or $cells[2] -notmatch '^\d+\.\d+\.\d+$') { continue }
            $key = $cells[1].ToLowerInvariant()
            if (-not $applied.ContainsKey($key) -or [version]$cells[2] -gt [version]$applied[$key]) { $applied[$key] = $cells[2] }
        }
    }
    return $applied
}

function Get-UpdateItems([string]$notesText, [string]$localVersion, [string]$latestVersion) {
    $rank = @{ 'anytime' = 1; 'boundary' = 2; 'new-projects' = 3 }
    $items = [ordered]@{}
    $current = $null
    foreach ($line in ($notesText -split "\r?\n")) {
        $heading = [regex]::Match($line, '^\s*##\s+v?(\d+\.\d+\.\d+)\s*$')
        if ($heading.Success) { $current = $heading.Groups[1].Value; continue }
        if ($null -eq $current) { continue }
        if (-not ([version]$current -gt [version]$localVersion -and [version]$current -le [version]$latestVersion)) { continue }
        if ($line -notmatch '^\s*\|') { continue }
        $cells = @($line.Trim().Trim('|') -split '\|' | ForEach-Object { $_.Trim() })
        if ($cells.Count -lt 4 -or $cells[0] -eq 'Item' -or $cells[0] -match '^:?-+:?$') { continue }
        $name = $cells[0]
        $key = $name.ToLowerInvariant()
        $level = $cells[2].ToLowerInvariant()
        if (-not $rank.ContainsKey($level)) { throw "UPGRADE-NOTES.md: unknown level '$($cells[2])' for $name in version $current (use anytime, boundary or new-projects)" }
        $paths = @($cells[1] -split ',' | ForEach-Object { $_.Trim().Trim('`').Trim() } | Where-Object { $_ -ne '' })
        if (-not $items.Contains($key)) { $items[$key] = @{ name = $name; version = $current; level = $level; paths = @(); change = @(); versions = @() } }
        $entry = $items[$key]
        if ([version]$current -gt [version]$entry.version) { $entry.version = $current }
        if ($rank[$level] -gt $rank[$entry.level]) { $entry.level = $level }
        foreach ($p in $paths) { if ($entry.paths -notcontains $p) { $entry.paths += $p } }
        $entry.change += ('{0}: {1}' -f $current, $cells[3])
        if ($entry.versions -notcontains $current) { $entry.versions += $current }
    }
    return $items
}

function Test-UpdatePath([string]$rel) {
    $p = $rel.Replace('\','/')
    if ($p -match '(^/|^[A-Za-z]:|\.\.|^~)') { return $false }
    if ($p -match '(?i)^\.claude/(settings\.local\.json|skills/VERSIONS\.md)$') { return $false }
    return ($p -match '^\.claude/.+' -or $p -in @('CLAUDE.md','.aidd/SPECIAL-FLOWS.template.md','.aidd/WORKFLOW-USAGE.md'))
}

function Get-UpdateBlockReason($state, [string]$level) {
    if ($null -eq $state) { return '' }
    switch ($level) {
        'anytime' { return '' }
        'boundary' {
            if ($state.workflow -eq 'normal' -and $state.step -in @('boundary','phase_branch')) { return '' }
            return 'allowed only at a phase boundary (after the phase is merged, before the next phase starts)'
        }
        default { return 'for new projects only (before /aidd:init sets up the workflow)' }
    }
}

function Get-SkillMeta([string]$skillMdPath) {
    $meta = @{ version = ''; note = ''; level = '' }
    if (-not (Test-Path -LiteralPath $skillMdPath)) { return $meta }
    $fm = [regex]::Match([IO.File]::ReadAllText($skillMdPath), '(?s)\A\uFEFF?---\r?\n(.*?)\r?\n---')
    if (-not $fm.Success) { return $meta }
    $head = $fm.Groups[1].Value
    $m = [regex]::Match($head, '(?m)^\s+version:\s*["'']?(\d+\.\d+\.\d+)')
    if ($m.Success) { $meta.version = $m.Groups[1].Value }
    $m = [regex]::Match($head, '(?m)^\s+update_note:\s*(.*?)\s*$')
    if ($m.Success) { $meta.note = $m.Groups[1].Value.Trim('"').Trim("'").Trim() }
    $m = [regex]::Match($head, '(?m)^\s+update_level:\s*["'']?([A-Za-z-]+)')
    if ($m.Success) { $meta.level = $m.Groups[1].Value.ToLowerInvariant() }
    return $meta
}

function Get-SkillItems([string]$headDir) {
    $list = @()
    $skillsDir = Join-Path $headDir '.claude\skills'
    if (-not (Test-Path -LiteralPath $skillsDir)) { return $list }
    foreach ($dir in @(Get-ChildItem -LiteralPath $skillsDir -Directory | Sort-Object Name)) {
        if ($dir.Name -notmatch '^[A-Za-z0-9_.-]+$') { continue }
        $remote = Get-SkillMeta (Join-Path $dir.FullName 'SKILL.md')
        if ($remote.version -eq '') { continue }
        $localMeta = Get-SkillMeta (Join-Path $projectRoot ".claude\skills\$($dir.Name)\SKILL.md")
        $localVersion = if ($localMeta.version -ne '') { $localMeta.version } else { '0.0.0' }
        if ([version]$remote.version -le [version]$localVersion) { continue }
        $level = $remote.level
        if ($level -notin @('anytime','boundary','new-projects')) {
            $level = if ($localMeta.version -ne '' -and ([version]$remote.version).Major -gt ([version]$localVersion).Major) { 'new-projects' } else { 'anytime' }
        }
        $from = if ($localMeta.version -ne '') { $localMeta.version } else { 'not installed' }
        $note = if ($remote.note -ne '') { $remote.note } else { 'No description given.' }
        $list += ,@{ name = "skill:$($dir.Name)"; skill = $dir.Name; kind = 'skill'; source = 'head'; from = $from; version = $remote.version; level = $level; paths = @(".claude/skills/$($dir.Name)/"); change = @($note); versions = @() }
    }
    return $list
}

function Invoke-UpdateCheck($state) {
    $src = Read-UpdateSource
    if ($src.repo -eq '') { Write-Output 'AIDD updates are not set up: the repository link in .claude/aidd-framework/update-source.toml is empty. Ask your AIDD maintainer.'; return }
    $local = Get-LocalProcessVersion
    $work = Get-UpdateWorkDir
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
    New-Item -ItemType Directory -Path $work -Force | Out-Null
    $headDir = Join-Path $work 'head'
    $releaseDir = Join-Path $work 'release'
    $r = Invoke-Git @('clone','--quiet','--depth','1','--branch',$src.branch,$src.repo,$headDir)
    if ($r.code -ne 0) { Write-Output "Could not reach the AIDD update repository ($($src.repo), branch $($src.branch)). Check the network and your Bitbucket access. Details: $($r.output)"; return }
    $latestPath = Join-Path $headDir 'LATEST'
    $notesPath = Join-Path $headDir 'UPGRADE-NOTES.md'
    if (-not (Test-Path -LiteralPath $latestPath) -or -not (Test-Path -LiteralPath $notesPath)) { Write-Output 'The update repository has no LATEST or UPGRADE-NOTES.md file. Ask your AIDD maintainer.'; return }
    $latest = (Get-Content -Raw -LiteralPath $latestPath).Trim().TrimStart('v')
    if ($latest -notmatch '^\d+\.\d+\.\d+$') { Write-Output "The LATEST file in the update repository is not a version number ($latest). Ask your AIDD maintainer."; return }
    $processNewer = ([version]$latest -gt [version]$local)
    $list = @()
    $versions = @()
    $processForThisProject = ($processNewer -and $null -eq $state)
    if ($processForThisProject) {
        $r = Invoke-Git @('clone','--quiet','--depth','1','--branch',"v$latest",$src.repo,$releaseDir)
        if ($r.code -ne 0) { Write-Output "The update repository has no release tag v$latest. Ask your AIDD maintainer. Details: $($r.output)"; return }
        $notesText = Get-Content -Raw -LiteralPath $notesPath
        foreach ($h in [regex]::Matches($notesText, '(?m)^\s*##\s+v?(\d+\.\d+\.\d+)\s*$')) {
            $v = $h.Groups[1].Value
            if ([version]$v -gt [version]$local -and [version]$v -le [version]$latest -and $versions -notcontains $v) { $versions += $v }
        }
        if ($versions -notcontains $latest) { $versions += $latest }
        $items = Get-UpdateItems $notesText $local $latest
        $applied = Get-AppliedUpdates
        foreach ($key in @($items.Keys)) {
            $entry = $items[$key]
            if ($applied.ContainsKey($key) -and [version]$applied[$key] -ge [version]$entry.version) { continue }
            $entry.kind = 'process'
            $entry.source = 'release'
            $list += ,$entry
        }
    }
    foreach ($skillItem in @(Get-SkillItems $headDir)) {
        $covered = $false
        foreach ($p in @($list | ForEach-Object { $_.paths })) {
            $norm = ([string]$p).Replace('\','/').TrimEnd('/')
            if ($norm -eq ".claude/skills/$($skillItem.skill)" -or $norm.StartsWith(".claude/skills/$($skillItem.skill)/")) { $covered = $true }
        }
        if (-not $covered) { $list += ,$skillItem }
    }
    $number = 0
    foreach ($entry in $list) { $number += 1; $entry.number = $number }
    $plan = @{ format = 2; latest = $latest; installed = $local; head = $headDir; release = $releaseDir; versions = $versions; items = $list }
    [IO.File]::WriteAllText((Join-Path $work 'plan.json'), (ConvertTo-Json -InputObject $plan -Depth 6), [Text.UTF8Encoding]::new($false))
    if ($processForThisProject) { Write-Output "AIDD update available: installed $local, latest $latest." }
    elseif ($processNewer) { Write-Output "AIDD $latest is available for new projects. This project stays on AIDD ${local}: new AIDD versions are applied only before /aidd:init. Only skill updates are offered here." }
    else { Write-Output "AIDD process is up to date (installed $local, latest $latest)." }
    if ($list.Count -eq 0) {
        if ($processForThisProject) { Write-Output "All update items up to $latest are already applied. All skills are up to date." }
        else { Write-Output 'All skills are up to date. Nothing to update.' }
        return
    }
    foreach ($entry in $list) {
        $why = Get-UpdateBlockReason $state $entry.level
        $status = if ($why -eq '') { 'ALLOWED NOW' } else { "NOT NOW: $why" }
        if ($entry.kind -eq 'skill') { Write-Output ('{0}. {1} skill {2} -> {3} (level {4}) - {5} - {6}' -f $entry.number, $entry.skill, $entry.from, $entry.version, $entry.level, $status, ($entry.change -join '; ')) }
        else { Write-Output ('{0}. {1} (to {2}, level {3}) - {4} - {5}' -f $entry.number, $entry.name, $entry.version, $entry.level, $status, ($entry.change -join '; ')) }
    }
    Write-Output 'To apply one item, the developer types: approve update <number>. Ask before each item; never type this for the developer.'
}

function Update-VersionsFile($item, [string]$who, $plan, [string]$backupRoot, [string]$processBefore) {
    $path = Join-Path $projectRoot '.claude\skills\VERSIONS.md'
    if (-not (Test-Path -LiteralPath $path)) { return }
    $bk = Join-Path $backupRoot '.claude\skills\VERSIONS.md'
    if (-not (Test-Path -LiteralPath $bk)) {
        New-Item -ItemType Directory -Path (Split-Path -Parent $bk) -Force | Out-Null
        Copy-Item -LiteralPath $path -Destination $bk -Force
    }
    $text = [IO.File]::ReadAllText($path)
    $nl = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.AddRange([string[]]($text -split "\r?\n"))
    $today = Get-Date -Format 'yyyy-MM-dd'
    $whoText = $who -replace '\|','/'
    $history = @()
    $skills = @()
    foreach ($p in @($item.paths)) {
        $m = [regex]::Match(([string]$p).Replace('\','/'), '^\.claude/skills/([A-Za-z0-9_.-]+)(/|$)')
        if ($m.Success -and $skills -notcontains $m.Groups[1].Value) { $skills += $m.Groups[1].Value }
    }
    foreach ($s in $skills) {
        $meta = Get-SkillMeta (Join-Path $projectRoot ".claude\skills\$s\SKILL.md")
        if ($meta.version -eq '') { continue }
        $rowIdx = -1
        $lastRow = -1
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match '^\|\s*Skill\s*\|\s*Version\s*\|') {
                $j = $i + 2
                while ($j -lt $lines.Count -and $lines[$j].StartsWith('|')) {
                    if ($lines[$j] -match ('^\|\s*`' + [regex]::Escape($s) + '`\s*\|')) { $rowIdx = $j }
                    $lastRow = $j
                    $j++
                }
                break
            }
        }
        if ($rowIdx -ge 0) {
            $cells = $lines[$rowIdx].Split('|')
            if ($cells.Count -ge 4) { $cells[2] = " $($meta.version) "; $lines[$rowIdx] = $cells -join '|' }
        } elseif ($lastRow -ge 0) {
            $lines.Insert($lastRow + 1, ('| `{0}` | {1} | Added with /aidd:update. |' -f $s, $meta.version))
        }
        $why = if ($item.kind -eq 'skill') { (@($item.change) -join '; ') } else { "From AIDD $($item.version) (update item $($item.name))." }
        $history += ('| {0} | `{1}` | {2} | Updated with /aidd:update (approved by {3}). {4} |' -f $today, $s, $meta.version, $whoText, ($why -replace '\|','/'))
    }
    if ($item.kind -ne 'skill') {
        $applied = Get-AppliedUpdates
        $blocked = $null
        foreach ($it in @($plan.items | Where-Object { $_.kind -ne 'skill' })) {
            $k = ([string]$it.name).ToLowerInvariant()
            if ($applied.ContainsKey($k) -and [version]$applied[$k] -ge [version]$it.version) { continue }
            $minV = @(@($it.versions) | Where-Object { [string]$_ -match '^\d+\.\d+\.\d+$' } | ForEach-Object { [version][string]$_ } | Sort-Object) | Select-Object -First 1
            if ($null -eq $minV) { $minV = [version][string]$it.version }
            if ($null -eq $blocked -or $minV -lt $blocked) { $blocked = $minV }
        }
        $candidates = @(@($plan.versions) | Where-Object { [string]$_ -match '^\d+\.\d+\.\d+$' } | ForEach-Object { [version][string]$_ } | Where-Object { $null -eq $blocked -or $_ -lt $blocked } | Sort-Object -Descending)
        $processNow = $processBefore
        if ($candidates.Count -gt 0 -and $candidates[0] -gt [version]$processBefore) { $processNow = $candidates[0].ToString() }
        $pIdx = -1
        for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '^\*\*Process version:\*\*') { $pIdx = $i; break } }
        if ($pIdx -ge 0) {
            if ($processNow -ne $processBefore) {
                $lines[$pIdx] = "**Process version:** $processNow"
                $history += ('| {0} | Process | {1} | Updated with /aidd:update: all update items up to {1} are applied (last approved by {2}). |' -f $today, $processNow, $whoText)
            }
            for ($i = $lines.Count - 1; $i -ge 0; $i--) {
                if ($lines[$i] -match '^\*\*Updates applied since this version:\*\*') {
                    $lines.RemoveAt($i)
                    if ($i -lt $lines.Count -and $lines[$i].Trim() -eq '') { $lines.RemoveAt($i) }
                }
            }
            $since = @()
            foreach ($k in @($applied.Keys | Sort-Object)) {
                if ($k.StartsWith('skill:')) { continue }
                if ([version]$applied[$k] -gt [version]$processNow) { $since += "$k ($($applied[$k]))" }
            }
            if ($since.Count -gt 0) {
                $lines.Insert($pIdx + 1, '')
                $lines.Insert($pIdx + 2, ('**Updates applied since this version:** {0}. Details: `.aidd/AIDD-UPDATES.md`.' -f ($since -join ', ')))
            }
        }
    }
    if ($history.Count -gt 0) {
        for ($i = 0; $i -lt $lines.Count; $i++) {
            if ($lines[$i] -match '^\|\s*Date\s*\|\s*Skill / process\s*\|') {
                $at = $i + 2
                foreach ($h in $history) { $lines.Insert($at, $h); $at++ }
                break
            }
        }
    }
    [IO.File]::WriteAllText($path, ($lines -join $nl), [Text.UTF8Encoding]::new($false))
}

function Write-ContextNotice($payload) {
    # 2.4.12: when the conversation grows large, suggest a fresh session. Read-only; never blocks; silent on any problem.
    try {
        $tp = [string]$payload.transcript_path
        if (-not $tp -or -not (Test-Path -LiteralPath $tp)) { return }
        $fs = [IO.File]::Open($tp, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
        try {
            $take = [int][Math]::Min($fs.Length, 2MB)
            [void]$fs.Seek(-$take, [IO.SeekOrigin]::End)
            $buf = New-Object byte[] $take
            $n = $fs.Read($buf, 0, $take)
        } finally { $fs.Dispose() }
        $text = [Text.Encoding]::UTF8.GetString($buf, 0, $n)
        $at = $text.LastIndexOf('"usage":{')
        if ($at -lt 0) { return }
        $u = $text.Substring($at, [Math]::Min(1500, $text.Length - $at))
        $size = 0L
        foreach ($field in @('input_tokens','cache_creation_input_tokens','cache_read_input_tokens')) {
            if ($u -match ('"' + $field + '":\s*(\d+)')) { $size += [long]$matches[1] }
        }
        if ($size -lt 200000) { return }
        $band = [int][Math]::Floor($size / 100000)
        $markPath = Join-Path $runtimeDir 'context-notice.txt'
        $mark = "$tp|$band"
        if ((Test-Path -LiteralPath $markPath) -and (([IO.File]::ReadAllText($markPath)).Trim() -eq $mark)) { return }
        if (Test-Path -LiteralPath $markPath) {
            $old = ([IO.File]::ReadAllText($markPath)).Trim()
            if ($old -match '^(.*)\|(\d+)$' -and $matches[1] -eq $tp -and [int]$matches[2] -ge $band) { return }
        }
        New-Item -ItemType Directory -Path $runtimeDir -Force | Out-Null
        [IO.File]::WriteAllText($markPath, $mark, [Text.UTF8Encoding]::new($false))
        $rounded = ([Math]::Round($size / 1000) * 1000).ToString('N0', [Globalization.CultureInfo]::InvariantCulture)
        $msg = "AIDD tip: this conversation is now about $rounded tokens, and every reply re-reads all of it. At the next saved point (after a task, an approval or a commit), type /clear, then /aidd:resume to continue in a fresh, smaller session."
        $out = @{
            systemMessage = $msg
            hookSpecificOutput = @{
                hookEventName = 'UserPromptSubmit'
                additionalContext = "AIDD context notice (from the process guard, already shown to the developer): the conversation is about $rounded tokens. At the next saved point, remind the developer in one line to type /clear, then /aidd:resume. Never stop, rush or leave unsaved work for this."
            }
        }
        Write-Output (ConvertTo-Json -InputObject $out -Depth 5 -Compress)
    } catch { return }
}

function Get-UpdateNoticePath { return ((Get-UpdateWorkDir) + '-notice.json') }

function Get-UpdateNotice($state) {
    # Builds the one-line notice from the last check (cached), re-reading what is already applied.
    $cachePath = Get-UpdateNoticePath
    if (-not (Test-Path -LiteralPath $cachePath)) { return '' }
    $cache = Get-Content -Raw -LiteralPath $cachePath | ConvertFrom-Json
    if ([string]$cache.status -ne 'ok') { return '' }
    $applied = Get-AppliedUpdates
    $allowed = @()
    $notNow = @()
    foreach ($it in @($cache.items)) {
        $isSkill = ([string]$it.kind -eq 'skill')
        if ($isSkill) {
            $localMeta = Get-SkillMeta (Join-Path $projectRoot ".claude\skills\$($it.skill)\SKILL.md")
            if ($localMeta.version -ne '' -and [version]$localMeta.version -ge [version]$it.version) { continue }
            $label = "$($it.skill) skill $($it.version)"
        } else {
            $key = ([string]$it.name).ToLowerInvariant()
            if ($applied.ContainsKey($key) -and [version]$applied[$key] -ge [version]$it.version) { continue }
            if ($null -ne $state) { continue }
            $label = "$($it.name) (AIDD $($it.version))"
        }
        $why = Get-UpdateBlockReason $state ([string]$it.level)
        if ($why -eq '') { $allowed += $label }
        elseif ([string]$it.level -eq 'boundary') { $notNow += "${label}: at the phase boundary" }
        else { $notNow += "${label}: new projects only" }
    }
    $local = Get-LocalProcessVersion
    if ($null -ne $state -and [string]$cache.latest -match '^\d+\.\d+\.\d+$' -and [version]$cache.latest -gt [version]$local) { $notNow += "AIDD $($cache.latest): new projects only" }
    if ($allowed.Count -eq 0 -and $notNow.Count -eq 0) { return '' }
    $parts = @()
    if ($allowed.Count -gt 0) { $parts += ('{0} allowed now ({1})' -f $allowed.Count, ($allowed -join ', ')) }
    if ($notNow.Count -gt 0) { $parts += ('{0} not now ({1})' -f $notNow.Count, ($notNow -join ', ')) }
    return ('AIDD updates available: ' + ($parts -join ' | ') + '. Run /aidd:update to review.')
}

function Invoke-UpdateNotice($state) {
    # Session-start notice: checks the update repository at most every 6 hours (1 hour after a failed check), never applies anything.
    $src = Read-UpdateSource
    if ($src.repo -eq '') { return }
    $cachePath = Get-UpdateNoticePath
    $fresh = $false
    if (Test-Path -LiteralPath $cachePath) {
        try {
            $old = Get-Content -Raw -LiteralPath $cachePath | ConvertFrom-Json
            $age = ([DateTimeOffset]::UtcNow - [DateTimeOffset]::Parse([string]$old.checkedAt)).TotalHours
            $limit = if ([string]$old.status -eq 'ok') { 6 } else { 1 }
            if ([string]$old.repo -eq $src.repo -and $age -ge 0 -and $age -lt $limit) { $fresh = $true }
        } catch { $fresh = $false }
    }
    if (-not $fresh) {
        # Record a failed check first: if the repository hangs and the hook is stopped, the next try waits an hour.
        $pending = @{ checkedAt = [DateTimeOffset]::UtcNow.ToString('o'); repo = $src.repo; status = 'failed'; latest = ''; items = @() }
        [IO.File]::WriteAllText($cachePath, (ConvertTo-Json -InputObject $pending -Depth 5), [Text.UTF8Encoding]::new($false))
        $out = @(Invoke-UpdateCheck $state | ForEach-Object { "$_" })
        $planPath = Join-Path (Get-UpdateWorkDir) 'plan.json'
        $ok = ($out.Count -gt 0 -and ($out[0] -match '^AIDD (update available|process is up to date|\d+\.\d+\.\d+ is available)') -and (Test-Path -LiteralPath $planPath))
        $record = @{ checkedAt = [DateTimeOffset]::UtcNow.ToString('o'); repo = $src.repo; status = $(if ($ok) { 'ok' } else { 'failed' }); latest = ''; items = @() }
        if ($ok) {
            $plan = Get-Content -Raw -LiteralPath $planPath | ConvertFrom-Json
            $record.latest = [string]$plan.latest
            $record.items = @(@($plan.items) | ForEach-Object { @{ kind = [string]$_.kind; name = [string]$_.name; skill = [string]$_.skill; version = [string]$_.version; level = [string]$_.level } })
        }
        [IO.File]::WriteAllText($cachePath, (ConvertTo-Json -InputObject $record -Depth 5), [Text.UTF8Encoding]::new($false))
    }
    $message = Get-UpdateNotice $state
    if ($message -eq '') { return }
    $payload = @{
        systemMessage = $message
        hookSpecificOutput = @{
            hookEventName = 'SessionStart'
            additionalContext = "AIDD update notice (from the process guard, already shown to the developer): $message In your first reply, mention it in one short line. Never apply updates yourself; the developer runs /aidd:update and approves each item."
        }
    }
    Write-Output (ConvertTo-Json -InputObject $payload -Depth 5 -Compress)
}

function Invoke-UpdateApply($state, [int]$number) {
    $planPath = Join-Path (Get-UpdateWorkDir) 'plan.json'
    if (-not (Test-Path -LiteralPath $planPath)) { Stop-Prompt 'No update list found. Run /aidd:update first to check for updates.' }
    $plan = Get-Content -Raw -LiteralPath $planPath | ConvertFrom-Json
    if ([string]$plan.format -ne '2') { Stop-Prompt 'The update tool was just updated. Run /aidd:update again to refresh the list, then approve the item again. Nothing was changed.' }
    $item = @($plan.items) | Where-Object { [int]$_.number -eq $number } | Select-Object -First 1
    if ($null -eq $item) { Stop-Prompt "There is no update item $number. Run /aidd:update to see the current list." }
    $key = ([string]$item.name).ToLowerInvariant()
    $isSkill = ([string]$item.kind -eq 'skill')
    $label = if ($isSkill) { "$($item.skill) skill" } else { [string]$item.name }
    $applied = Get-AppliedUpdates
    if ($applied.ContainsKey($key) -and [version]$applied[$key] -ge [version]$item.version) { Stop-Prompt "$label is already updated to $($item.version)." }
    if ($isSkill) {
        $localMeta = Get-SkillMeta (Join-Path $projectRoot ".claude\skills\$($item.skill)\SKILL.md")
        if ($localMeta.version -ne '' -and [version]$localMeta.version -ge [version]$item.version) { Stop-Prompt "$label is already at version $($localMeta.version)." }
    }
    if (-not $isSkill -and $null -ne $state) { Stop-Prompt "$label is part of a new AIDD version. New AIDD versions are applied only to new projects (before /aidd:init); this project keeps its AIDD version. Nothing was changed." }
    $why = Get-UpdateBlockReason $state ([string]$item.level)
    if ($why -ne '') { Stop-Prompt "$label can't be updated now: it is $why." }
    $release = if ($isSkill) { [string]$plan.head } else { [string]$plan.release }
    if ($release -eq '' -or -not (Test-Path -LiteralPath $release)) { Stop-Prompt 'The downloaded update is missing. Run /aidd:update again.' }
    $processBefore = Get-LocalProcessVersion
    $paths = @($item.paths | ForEach-Object { [string]$_ })
    if ($paths.Count -eq 0) { Stop-Prompt "Update item $($item.name) lists no files." }
    foreach ($p in $paths) {
        if (-not (Test-UpdatePath $p)) { Stop-Prompt "Update item $($item.name) lists a path that updates may not change: $p" }
        if (-not (Test-Path -LiteralPath (Join-Path $release $p))) { Stop-Prompt "The release does not contain $p. Ask your AIDD maintainer." }
    }
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backupRel = ".aidd\update-backups\$stamp-" + ($item.name -replace '[^A-Za-z0-9_.-]','_')
    $backupRoot = Join-Path $projectRoot $backupRel
    foreach ($p in $paths) {
        $rel = $p.Replace('/','\').TrimEnd('\')
        $srcPath = Join-Path $release $rel
        $dstPath = Join-Path $projectRoot $rel
        if (Test-Path -LiteralPath $dstPath) {
            $bk = Join-Path $backupRoot $rel
            New-Item -ItemType Directory -Path (Split-Path -Parent $bk) -Force | Out-Null
            Copy-Item -LiteralPath $dstPath -Destination $bk -Recurse -Force
        }
        New-Item -ItemType Directory -Path (Split-Path -Parent $dstPath) -Force | Out-Null
        if (Test-Path -LiteralPath $srcPath -PathType Container) {
            $staging = $dstPath + '.aidd-new'
            if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force }
            Copy-Item -LiteralPath $srcPath -Destination $staging -Recurse -Force
            if (Test-Path -LiteralPath $dstPath) { Remove-Item -LiteralPath $dstPath -Recurse -Force }
            Move-Item -LiteralPath $staging -Destination $dstPath
        } else {
            Copy-Item -LiteralPath $srcPath -Destination $dstPath -Force
        }
    }
    $who = "$env:USERNAME (no Git user)"
    try { $who = Get-Approver } catch { $who = "$env:USERNAME (no Git user)" }
    $updatesPath = Join-Path $projectRoot '.aidd\AIDD-UPDATES.md'
    if (-not (Test-Path -LiteralPath $updatesPath)) {
        New-Item -ItemType Directory -Path (Split-Path -Parent $updatesPath) -Force | Out-Null
        $header = @('# AIDD updates', '', 'Written by the AIDD process guard when a developer approves an update item. Do not edit by hand.', '', '| Time | Item | Version | Level | Approved by |', '|---|---|---|---|---|')
        [IO.File]::WriteAllText($updatesPath, (($header -join "`n") + "`n"), [Text.UTF8Encoding]::new($false))
    }
    $row = "| $([DateTimeOffset]::Now.ToString('yyyy-MM-dd HH:mm zzz')) | $($item.name) | $($item.version) | $($item.level) | $($who -replace '\|','/') |"
    [IO.File]::AppendAllText($updatesPath, ($row + "`n"), [Text.UTF8Encoding]::new($false))
    $versionsNote = ''
    try { Update-VersionsFile $item $who $plan $backupRoot $processBefore } catch { $versionsNote = " Warning: .claude/skills/VERSIONS.md could not be updated ($($_.Exception.Message))." }
    if ($null -ne $state) {
        if ($state.approval_step -eq $state.step) { $state.approval_revision = ([int]$state.revision + 1).ToString() }
        Persist-State $state "aidd-update:$($item.name)" '' @("version = $(Q ([string]$item.version))", "level = $(Q ([string]$item.level))", "approved_by = $(Q $who)")
    }
    $applied = Get-AppliedUpdates
    $left = @(@($plan.items) | Where-Object { -not ($applied.ContainsKey(([string]$_.name).ToLowerInvariant()) -and [version]$applied[([string]$_.name).ToLowerInvariant()] -ge [version]$_.version) } | ForEach-Object { if ([string]$_.kind -eq 'skill') { "$($_.number). $($_.skill) skill" } else { "$($_.number). $($_.name)" } })
    $leftText = if ($left.Count -gt 0) { 'Items still waiting: ' + ($left -join ', ') + '.' } else { 'All listed update items are now applied.' }
    Write-Output "Updated $label to $($item.version) (approved by $who). Previous files backed up in $backupRel. $leftText$versionsNote"
    exit 0
}

try {

    if ($Action -eq 'Hook' -and $Event -eq 'SessionStart') {

        # Update notice only. It must never block or break a session: any problem means no notice.
        try { Invoke-UpdateNotice (Read-State) } catch { }

        exit 0

    }

    $state = Read-State

    if ($Action -eq 'Initialize') {

        if ($null -ne $state) { Refuse 'Workflow runtime is already initialized' }

        if (-not (Test-Path -LiteralPath (Join-Path $projectRoot '.aidd\STATE.md'))) { Refuse 'Run /aidd:init before initializing V2' }

        Verify-PreInitGate '.AIDD-PRE-INIT-GATE.md' | Out-Null
        Copy-Item -LiteralPath (Join-Path $projectRoot '.AIDD-PRE-INIT-GATE.md') -Destination (Join-Path $projectRoot '.aidd\PRE-BOOTSTRAP-GATE.md') -Force
        Write-SourceArtifactsRegistry (Join-Path $projectRoot '.AIDD-PRE-INIT-GATE.md')

        $state = @{schema='2';revision='0';workflow='normal';step='initialize';pending='none';suspended='none';phase='1';approval_step='none';approval_revision='none';approved_decision='none';receipt_step='none';receipt_kind='none';workflow_id='none'}

        Persist-State $state 'initialized' ''

        Write-Output 'Workflow enforcement initialized. Next: finish initialization evidence.'

        exit 0

    }

    if ($Action -eq 'UpdateCheck') {

        Invoke-UpdateCheck $state

        exit 0

    }

    $updatePattern = '(?i)^\s*approve\s+update\s+(\d+)\s*[.!]?\s*$'

    if ($Action -eq 'Hook' -and $null -eq $state) {

        if ($Event -eq 'UserPromptSubmit') {

            $rawPrompt = [Console]::In.ReadToEnd()

            $promptPayload = if ($rawPrompt.Trim()) { $rawPrompt | ConvertFrom-Json } else { @{} }

            if ([string]$promptPayload.prompt -match $updatePattern) { Invoke-UpdateApply $null ([int]$matches[1]) }

            exit 0

        }

        if ($Event -in @('PreToolUse','UserPromptExpansion') -and (Test-Path -LiteralPath $projectionPath)) {

            if ($Event -eq 'PreToolUse') {

                $rawBefore = [Console]::In.ReadToEnd()

                if ($rawBefore -match '(?i)workflow-control\.ps1.+-Action\s+Initialize\b') { exit 0 }

            }

            Refuse 'V2 runtime missing. Run workflow-control.ps1 -Action Initialize after AIDD init.'

        }

        exit 0

    }

    if ($null -eq $state) { Refuse 'Run /aidd:init and initialize V2 workflow runtime first' }

    $step = Current-Step $state

    if ($Action -eq 'Status') {

        Write-Output "Workflow: $($state.workflow); step: $($state.step); pending: $($state.pending); revision: $($state.revision); next: $($step.command)"

        if ($step.approval -ne '' -and $state.approval_step -ne $state.step) { Write-Output "Human approval required: $(Approval-Hint $state $step)" }

        exit 0

    }

    if ($Action -eq 'Request') {

        if ($state.workflow -ne 'normal') { Refuse 'CR request is accepted only while normal is active' }

        if ($state.pending -ne 'none') { Write-Output "Already pending: $($state.pending). $(Next-Instruction $state)"; exit 0 }

        $state.pending = 'cr-test'; $state.workflow_id = 'cr-' + [DateTimeOffset]::Now.ToUnixTimeSeconds()

        Persist-State $state 'cr-requested' ''

        Write-Output "CR test pending as $($state.workflow_id). $(Next-Instruction $state)"

        exit 0

    }

    if ($Action -eq 'Activate') {

        if ($state.workflow -ne 'normal' -or $state.step -ne 'boundary' -or $state.pending -ne 'cr-test') { Refuse 'CR activation requires a pending request at the merged phase boundary' }

        if ($state.approval_step -ne 'merge' -and -not (Test-Path -LiteralPath (Join-Path $runtimeDir 'merge-confirmed.md'))) { Refuse 'Human PR merge confirmation missing' }

        $handoffDir=Join-Path $projectRoot '.aidd\handoffs'

        New-Item -ItemType Directory -Path $handoffDir -Force | Out-Null

        $handoff=Join-Path $handoffDir "NORMAL-before-$($state.workflow_id).md"

        [IO.File]::WriteAllLines($handoff,@('# Normal Workflow Handoff','',"- Workflow ID: $($state.workflow_id)","- Completed phase: $($state.phase)",'- Resume at: phase_branch','- Pending workflow: cr-test'),[Text.UTF8Encoding]::new($false))

        $state.suspended = 'normal'; $state.workflow='cr-test'; $state.step='cr_plan'; $state.pending='none'

        $state.approval_step='none';$state.approval_revision='none';$state.approved_decision='none';$state.receipt_step='none';$state.receipt_kind='none'

        Persist-State $state 'cr-activated' ''

        Write-Output 'CR active. Next: /aidd:plan'

        exit 0

    }

    if ($Action -eq 'Restore') {

        if ($state.workflow -ne 'cr-test' -or $state.step -ne 'restore' -or $state.suspended -ne 'normal') { Refuse 'CR UNIFY and suspended normal are required before restore' }

        if (-not (Test-Path -LiteralPath (Join-Path $projectRoot ".aidd\handoffs\NORMAL-before-$($state.workflow_id).md"))) { Refuse 'Normal workflow handoff missing' }

        $mergeMarker = Join-Path $runtimeDir 'merge-confirmed.md'

        if (Test-Path -LiteralPath $mergeMarker) { Remove-Item -LiteralPath $mergeMarker }

        $state.workflow='normal';$state.step='phase_branch';$state.suspended='none';$state.phase=([int]$state.phase+1).ToString()

        Persist-State $state 'normal-restored' ''

        Write-Output 'Normal restored. Next: phase branch.'

        exit 0

    }

    if ($Action -eq 'Advance') {

        $verified = Verify-Evidence $state $step $Evidence

        if ($step.id -in @('apply','cr_apply')) {

            New-Item -ItemType Directory -Path $runtimeDir -Force | Out-Null

            [IO.File]::WriteAllText((Join-Path $runtimeDir 'apply-success.md'),"step=$($step.id); evidence=$verified",[Text.UTF8Encoding]::new($false))

        }

        if ($step.id -eq 'merge') {

            [IO.File]::WriteAllText((Join-Path $runtimeDir 'merge-confirmed.md'),"human approval revision=$($state.revision)",[Text.UTF8Encoding]::new($false))

        }

        if ($step.id -eq 'phase_decision') { if ($Decision -eq 'more') { $state.step='plan' } else { $state.step='security' } }

        elseif ($step.id -eq 'boundary') {

            $mergeMarker = Join-Path $runtimeDir 'merge-confirmed.md'

            if (Test-Path -LiteralPath $mergeMarker) { Remove-Item -LiteralPath $mergeMarker }

            $state.step='phase_branch';$state.phase=([int]$state.phase+1).ToString()

        }

        else { $state.step = $step.next }

        if ($state.step -eq 'end') { Refuse 'Workflow reached undefined end state' }

        $state.approval_step='none';$state.approval_revision='none';$state.approved_decision='none';$state.receipt_step='none';$state.receipt_kind='none'

        Persist-State $state "completed:$($step.id)" $verified

        Write-Output "Accepted $($step.id). Next: $((Current-Step $state).command)"

        exit 0

    }

    $inputRaw = [Console]::In.ReadToEnd()

    $payload = if ($inputRaw.Trim()) { $inputRaw | ConvertFrom-Json } else { @{} }

    if ($Event -eq 'PreToolUse') { Check-Tool $state $payload; exit 0 }

    if ($Event -eq 'UserPromptSubmit') {

        $prompt = [string]$payload.prompt

        if ($prompt -match $updatePattern) { Invoke-UpdateApply $state ([int]$matches[1]) }

        if ($prompt -match '(?i)^\s*/cr-test\s*$') {

            if ($state.workflow -eq 'normal' -and $state.pending -eq 'none') { $state.pending='cr-test';$state.workflow_id='cr-'+[DateTimeOffset]::Now.ToUnixTimeSeconds();Persist-State $state 'cr-requested' '' }

            Write-Output "CR test is pending; current required step remains $($state.step). $(Next-Instruction $state)"

            exit 0

        }

        $simplePattern = '(?i)^\s*approved?(?:\s+(none|requested|more|phase))?\s*[.!]?\s*$'

        if ($prompt -match $simplePattern) {

            $choice = if ($matches[1]) { $matches[1].ToLowerInvariant() } else { '' }

            if ($step.approval -eq '') { Stop-Prompt "Nothing to approve right now: the current step ($($state.step)) does not need your approval. Next: $($step.command)" }

            if ($step.approval -eq 'custom' -and $choice -notin @('none','requested')) { Stop-Prompt "This step needs a choice: type 'approve none' (no custom tests) or 'approve requested' (run custom tests)." }

            if ($step.approval -eq 'phase' -and $choice -notin @('more','phase')) { Stop-Prompt "This step needs a choice: type 'approve more' (another plan in this phase) or 'approve phase' (phase complete)." }

            if ($step.approval -eq 'approve' -and $choice -ne '') { Stop-Prompt "This step needs a plain approval: type 'approve' (no choice word)." }

            $state.approval_step=$state.step;$state.approval_revision=([int]$state.revision+1).ToString();$state.approved_decision=if($choice){$choice}else{'none'}

            $approver = Record-Approval $state $choice

            Write-Output "Approval recorded for $($state.step)$(if($choice){" ($choice)"}) by $approver. Claude can now finish this step."

            exit 0

        }

        $approvalPattern = '^\s*workflow approve ([a-z_]+) ([0-9]+)(?: (none|requested|more|phase))?\s*$'

        if ($prompt -match $approvalPattern) {

            if ($matches[1] -ne $state.step -or $matches[2] -ne $state.revision) { Refuse 'Approval does not match the active step and revision' }

            $state.approval_step=$state.step;$state.approval_revision=([int]$state.revision+1).ToString();$state.approved_decision=if($matches[3]){$matches[3]}else{'none'}

            $approver = Record-Approval $state $(if($matches[3]){$matches[3]}else{''})

            Write-Output "Approval recorded for $($state.step) by $approver. Use -Action Advance after evidence is present."

        }

        if ($prompt -notmatch $approvalPattern) { Write-ContextNotice $payload }

        exit 0

    }

    if ($Event -eq 'UserPromptExpansion') {

        $cmd = [string]$payload.prompt

        if ($cmd -match '^\s*/aidd:(plan|apply|unify)\b') {

            $requested=$matches[1]

            $valid=@{plan=@('plan','cr_plan');apply=@('apply','cr_apply');unify=@('unify','cr_unify')}

            if ($state.step -notin $valid[$requested]) { Refuse "Required step is $($state.step); cannot run /aidd:$requested" }

        }

        exit 0

    }

    if ($Event -eq 'PostToolUse') {

        $name=[string]$payload.tool_name

        $command=[string]$payload.tool_input.command

        if ($name -match '^(Bash|PowerShell)$' -and (Is-AllowedCommand $state $step $command)) {

            $verified=$false

            if ($step.kind -eq 'git') {

                $receiptSubs = switch ($step.evidence) {

                    'bootstrap' { @('init','config','remote') }

                    'branch' { @('switch') }

                    'commit_push' { @('push') }

                    'commit' { @('commit') }

                    'push' { @('push') }

                    default { @() }

                }

                foreach ($argText in @(Get-ToolCalls $command 'git')) {

                    if ((Get-GitCall $argText).sub -in @($receiptSubs)) { $verified=$true }

                }

            }

            if (($step.kind -eq 'test' -or ($step.kind -eq 'decision' -and $step.approval -eq 'custom')) -and $command -match '(?i)\b(test|tests|pytest|jest|vitest|mocha|phpunit|rspec|unittest|ctest)\b') { $verified=$true }

            if ($step.kind -eq 'graphify') {

                foreach ($argText in @(Get-ToolCalls $command 'graphify')) {

                    if ($argText -match '(?i)^(update|extract)\s+\S|^\.(\s|$)') { $verified=$true }

                }

            }

            if ($verified) {

                $state.receipt_step=$step.id

                $state.receipt_kind=if($step.kind -eq 'decision'){'test'}else{$step.kind}

                if ($state.approval_step -eq $step.id) { $state.approval_revision=([int]$state.revision+1).ToString() }

                Persist-State $state "tool-succeeded:$($step.id)" $command

            }

        }

        exit 0

    }

    if ($Event -eq 'Stop') {

        if ([bool]$payload.stop_hook_active) { exit 0 }

        $last=[string]$payload.last_assistant_message

        if ($last -match '(?i)\b(workflow|phase|plan|cr test)\b.{0,45}\b(complete|done|finished)\b' -and $state.step -ne 'boundary') {

            Refuse "Do not claim completion while $($state.step) remains required. State the current next action or blocker."

        }

    }

    exit 0

} catch {

    Refuse $_.Exception.Message

}

 
