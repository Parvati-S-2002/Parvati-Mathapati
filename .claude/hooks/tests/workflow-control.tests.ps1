$ErrorActionPreference = 'Stop'

$templateRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\..'))
$workspaceRoot = Split-Path -Parent $templateRoot
$testRoot = Join-Path (Join-Path $workspaceRoot '.tmp') ('aidd-hook-' + [guid]::NewGuid().ToString('N'))
$projectRoot = Join-Path $testRoot 'project'

function Write-State([string]$step, [string]$revision = '1', [string]$pending = 'none') {
    $workflow = if ($step -in @('cr_plan','dummy1','cr_apply','cr_regression','cr_custom_tests','dummy2','cr_unify','restore')) { 'cr-test' } else { 'normal' }
    $runtime = Join-Path $projectRoot '.aidd\workflow-runtime'
    New-Item -ItemType Directory -Path $runtime -Force | Out-Null
    @(
        'schema = "2"'
        "revision = `"$revision`""
        "workflow = `"$workflow`""
        "step = `"$step`""
        "pending = `"$pending`""
        'suspended = "none"'
        'phase = "1"'
        'approval_step = "none"'
        'approval_revision = "none"'
        'approved_decision = "none"'
        'receipt_step = "none"'
        'receipt_kind = "none"'
        'workflow_id = "none"'
    ) | Set-Content -LiteralPath (Join-Path $runtime 'state.toml') -Encoding utf8
}

function Invoke-Control([string[]]$arguments, [hashtable]$payload = $null) {
    $script = Join-Path $projectRoot '.claude\hooks\workflow-control.ps1'
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    if ($null -eq $payload) {
        $output = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script @arguments 2>&1
    } else {
        $json = $payload | ConvertTo-Json -Depth 10 -Compress
        $output = $json | & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $script @arguments 2>&1
    }
    $code = $LASTEXITCODE
    $ErrorActionPreference = $previousPreference
    return @{ Code = $code; Output = ($output -join "`n") }
}

function Assert-Allowed([string]$step, [string]$path) {
    Write-State $step
    $result = Invoke-Control @('-Action','Hook','-Event','PreToolUse') @{tool_name='Edit';tool_input=@{file_path=(Join-Path $projectRoot $path)}}
    if ($result.Code -ne 0) { throw "Expected $step to allow $path, got: $($result.Output)" }
}

function Assert-CommandAllowed([string]$step, [string]$command) {
    Write-State $step
    $result = Invoke-Control @('-Action','Hook','-Event','PreToolUse') @{tool_name='PowerShell';tool_input=@{command=$command}}
    if ($result.Code -ne 0) { throw "Expected $step to allow command '$command', got: $($result.Output)" }
}

function Assert-CommandBlocked([string]$step, [string]$command) {
    Write-State $step
    $result = Invoke-Control @('-Action','Hook','-Event','PreToolUse') @{tool_name='PowerShell';tool_input=@{command=$command}}
    if ($result.Code -ne 2) { throw "Expected $step to block command '$command', got exit code $($result.Code)" }
}

function Write-TestFile([string]$path, [string]$content = 'test evidence') {
    $full = Join-Path $projectRoot $path
    New-Item -ItemType Directory -Path (Split-Path -Parent $full) -Force | Out-Null
    Set-Content -LiteralPath $full -Value $content -Encoding utf8
}

try {
    Copy-Item -LiteralPath $templateRoot -Destination $projectRoot -Recurse

    $initWithoutGate = Invoke-Control @('-Action','Hook','-Event','UserPromptSubmit') @{prompt='/aidd:init'}
    if ($initWithoutGate.Code -ne 0) { throw '/aidd:init could not start prerequisite preparation' }

    Write-TestFile '.aidd\STATE.md'
    $initializeWithoutGate = Invoke-Control @('-Action','Initialize')
    if ($initializeWithoutGate.Code -ne 2) { throw 'Runtime initialization was accepted before the pre-init gate existed' }

    Write-TestFile '.brd\final-brd.pdf'
    Write-TestFile 'docs\architecture\sample\architecture.md'
    $preInitGate = @'
# Pre-Init Gate
brd_status = "complete"
brd_path = ".brd/final-brd.pdf"
architecture_status = "complete"
architecture_path = "docs/architecture/sample/architecture.md"
ui_design_status = "skipped"
ui_design_path = "none"
'@
    Write-TestFile '.AIDD-PRE-INIT-GATE.md' $preInitGate
    $initWithGate = Invoke-Control @('-Action','Hook','-Event','UserPromptSubmit') @{prompt='/aidd:init'}
    if ($initWithGate.Code -ne 0) { throw "Valid prerequisites did not allow /aidd:init: $($initWithGate.Output)" }

    $initializeWithGate = Invoke-Control @('-Action','Initialize')
    if ($initializeWithGate.Code -ne 0) { throw "Valid prerequisites did not allow runtime initialization: $($initializeWithGate.Output)" }
    if (-not (Test-Path -LiteralPath (Join-Path $projectRoot '.aidd\PRE-BOOTSTRAP-GATE.md'))) { throw 'Validated pre-init gate was not archived under .aidd' }
    $registryPath = Join-Path $projectRoot '.aidd\SOURCE-ARTIFACTS.md'
    if (-not (Test-Path -LiteralPath $registryPath)) { throw 'SOURCE-ARTIFACTS.md was not created' }
    $registry = Get-Content -Raw -LiteralPath $registryPath
    foreach ($expected in @('.brd/final-brd.pdf','docs/architecture/sample/architecture.md','UI design | skipped')) {
        if ($registry -notmatch [regex]::Escape($expected)) { throw "SOURCE-ARTIFACTS.md missing $expected" }
    }

    Write-State 'initialize'
    Write-TestFile '.aidd\PROJECT.md'
    $legacyInit = Invoke-Control @('-Action','Advance','-Evidence','.aidd/PROJECT.md')
    if ($legacyInit.Code -ne 2) { throw 'Initialize accepted legacy PROJECT.md evidence without the pre-bootstrap gate' }

    Write-State 'initialize'
    Write-TestFile 'docs\requirements\final-brd.md'
    Write-TestFile 'docs\architecture\sample\architecture.md'
    $gate = @'
# Pre-Bootstrap Gate
brd_status = "complete"
brd_path = "docs/requirements/final-brd.md"
architecture_status = "complete"
architecture_path = "docs/architecture/sample/architecture.md"
ui_design_status = "skipped"
ui_design_path = "none"
'@
    Write-TestFile '.aidd\PRE-BOOTSTRAP-GATE.md' $gate
    $validInit = Invoke-Control @('-Action','Advance','-Evidence','.aidd/PRE-BOOTSTRAP-GATE.md')
    if ($validInit.Code -ne 0) { throw "Valid pre-bootstrap gate was rejected: $($validInit.Output)" }

    Write-State 'initialize'
    $missingArchitectureGate = $gate -replace 'docs/architecture/sample/architecture.md','docs/architecture/missing/architecture.md'
    Write-TestFile '.aidd\PRE-BOOTSTRAP-GATE.md' $missingArchitectureGate
    $missingArchitecture = Invoke-Control @('-Action','Advance','-Evidence','.aidd/PRE-BOOTSTRAP-GATE.md')
    if ($missingArchitecture.Code -ne 2) { throw 'Initialize accepted a missing architecture artifact' }

    Write-State 'initialize'
    $missingUiApprovalGate = $gate -replace 'ui_design_status = "skipped"','ui_design_status = "complete"' -replace 'ui_design_path = "none"','ui_design_path = "design/approvals.json"'
    Write-TestFile '.aidd\PRE-BOOTSTRAP-GATE.md' $missingUiApprovalGate
    $missingUiApproval = Invoke-Control @('-Action','Advance','-Evidence','.aidd/PRE-BOOTSTRAP-GATE.md')
    if ($missingUiApproval.Code -ne 2) { throw 'Initialize accepted completed UI design without approval evidence' }

    Write-State 'apply' '23'
    $request = Invoke-Control @('-Action','Request')
    if ($request.Code -ne 0) { throw "CR request failed: $($request.Output)" }
    if ($request.Output -notmatch 'workflow approve apply 24') {
        throw "CR request did not report the fresh approval command. Output: $($request.Output)"
    }
    $staleApproval = Invoke-Control @('-Action','Hook','-Event','UserPromptSubmit') @{prompt='workflow approve apply 23'}
    if ($staleApproval.Code -ne 2) { throw 'Stale approval revision 23 was not blocked' }
    $approval = Invoke-Control @('-Action','Hook','-Event','UserPromptSubmit') @{prompt='workflow approve apply 24'}
    if ($approval.Code -ne 0) { throw "Fresh approval was rejected: $($approval.Output)" }

    Write-State 'apply' '23'
    $promptRequest = Invoke-Control @('-Action','Hook','-Event','UserPromptSubmit') @{prompt='/cr-test'}
    if ($promptRequest.Code -ne 0 -or $promptRequest.Output -notmatch 'workflow approve apply 24') {
        throw "The /cr-test prompt did not report the fresh approval command. Output: $($promptRequest.Output)"
    }

    Assert-Allowed 'plan' '.aidd\ROADMAP.md'
    Assert-Allowed 'plan' '.aidd\aidd.toml'
    Assert-Allowed 'plan' '.aidd\ledger.toml'
    Assert-Allowed 'apply' '.aidd\aidd.toml'
    Assert-Allowed 'apply' '.aidd\ledger.toml'
    Assert-Allowed 'unify' '.aidd\ROADMAP.md'
    Assert-Allowed 'code_review' '.aidd\phases\01-core-crud\01-test-log.md'
    Assert-Allowed 'cr_apply' '.aidd\test-artifacts\cr-test-proof-note.md'

    foreach ($command in @(
        'npm install',
        'npm ci',
        'pnpm install',
        'yarn install',
        'python -m pip install -r requirements.txt',
        'python -m pip install -e .',
        'poetry install',
        'uv sync',
        'python -m pytest',
        'mvn test',
        '.\mvnw.cmd package',
        '.\gradlew.bat build',
        'dotnet restore',
        'cargo fetch',
        'go mod download',
        'go test ./...',
        'composer install',
        'bundle install',
        'mix deps.get'
    )) { Assert-CommandAllowed 'apply' $command }
    Assert-CommandBlocked 'apply' 'npm install; Remove-Item -Recurse .'
    Assert-CommandBlocked 'apply' 'Remove-Item -Recurse .'
    # 2.4.0 big-gates guard: everyday commands allowed at every step
    foreach ($command in @('npm install','ls','cat README.md','mkdir docs','cd backend && npm test 2>&1','git status','git fetch origin','git log --oneline -5','graphify query "auth"')) { Assert-CommandAllowed 'plan' $command }
    foreach ($command in @('git add .','git commit -m "x"','git push','git switch -c feat','graphify update .','graphify extract .','git reset --hard','echo x > .aidd\FLOW-STATE.md','Set-Content .aidd\workflow-runtime\state.toml x','rm -rf .git','graphify claude install')) { Assert-CommandBlocked 'plan' $command }
    Assert-CommandAllowed 'subphase_commit' 'git add -A && git commit -m "feat: reset button"'
    Assert-CommandBlocked 'subphase_commit' 'git push'
    Assert-CommandAllowed 'phase_push' 'git push -u origin feature/x'
    Assert-CommandBlocked 'phase_push' 'git push --force'
    Assert-CommandBlocked 'subphase_commit' 'git stash'
    foreach ($command in @('graphify extract .','graphify extract . --code-only','graphify update .','graphify . --update')) { Assert-CommandAllowed 'graphify' $command }
    Assert-CommandBlocked 'graphify' 'graphify install --platform claude'
    Assert-CommandBlocked 'cr_apply' 'git add .'
    Write-State 'plan'
    $otherTool = Invoke-Control @('-Action','Hook','-Event','PreToolUse') @{tool_name='WebSearch';tool_input=@{query='x'}}
    if ($otherTool.Code -ne 0) { throw "Other tools must be allowed at every step: $($otherTool.Output)" }
    Write-State 'plan'
    $planCode = Invoke-Control @('-Action','Hook','-Event','PreToolUse') @{tool_name='Write';tool_input=@{file_path=(Join-Path $projectRoot 'src\app.js')}}
    if ($planCode.Code -ne 2) { throw 'Code edits must stay blocked during PLAN' }

    # 2.4.0 simple approvals
    Write-State 'plan' '5'
    $simple = Invoke-Control @('-Action','Hook','-Event','UserPromptSubmit') @{prompt='approve'}
    if ($simple.Code -ne 0) { throw "Simple approve was rejected: $($simple.Output)" }
    $stateText = Get-Content -Raw -LiteralPath (Join-Path $projectRoot '.aidd\workflow-runtime\state.toml')
    if ($stateText -notmatch 'approval_step = "plan"' -or $stateText -notmatch 'approval_revision = "6"') { throw "Simple approve did not record plan at revision 6: $stateText" }
    Write-State 'regression'
    $noApproval = Invoke-Control @('-Action','Hook','-Event','UserPromptSubmit') @{prompt='approve'}
    if ($noApproval.Code -ne 2 -or $noApproval.Output -notmatch 'Nothing to approve') { throw "Approve at a step without approval must give the friendly message: $($noApproval.Output)" }
    Write-State 'phase_decision'
    $noDecisionApproval = Invoke-Control @('-Action','Hook','-Event','UserPromptSubmit') @{prompt='approve phase'}
    if ($noDecisionApproval.Code -ne 2 -or $noDecisionApproval.Output -notmatch 'Nothing to approve') { throw "The phase decision must not need an approval: $($noDecisionApproval.Output)" }
    Write-State 'phase_decision'
    $autoMore = Invoke-Control @('-Action','Advance','-Decision','more')
    $stateText = Get-Content -Raw -LiteralPath (Join-Path $projectRoot '.aidd\workflow-runtime\state.toml')
    if ($autoMore.Code -ne 0 -or $stateText -notmatch 'step = "plan"') { throw "The phase decision 'more' must advance to plan without an approval: $($autoMore.Output)" }
    Write-State 'phase_decision'
    $badDecision = Invoke-Control @('-Action','Advance','-Decision','none')
    if ($badDecision.Code -ne 2) { throw 'The phase decision accepted a decision other than more or phase' }
    Write-State 'custom_tests'
    $wrongChoice = Invoke-Control @('-Action','Hook','-Event','UserPromptSubmit') @{prompt='approve more'}
    if ($wrongChoice.Code -ne 2) { throw 'custom_tests accepted the wrong choice word' }
    Write-State 'custom_tests'
    $legacy = Invoke-Control @('-Action','Hook','-Event','UserPromptSubmit') @{prompt='workflow approve custom_tests 1 none'}
    if ($legacy.Code -ne 0) { throw "Legacy approval form was rejected: $($legacy.Output)" }

    # 2.4.0 receipts with chained commands and graphify extract
    Write-State 'regression'
    $receipt = Invoke-Control @('-Action','Hook','-Event','PostToolUse') @{tool_name='PowerShell';tool_input=@{command='cd backend && python -m pytest -q'}}
    $stateText = Get-Content -Raw -LiteralPath (Join-Path $projectRoot '.aidd\workflow-runtime\state.toml')
    if ($receipt.Code -ne 0 -or $stateText -notmatch 'receipt_kind = "test"') { throw "Chained test command did not record a test receipt: $stateText" }
    Write-State 'graphify'
    $receipt = Invoke-Control @('-Action','Hook','-Event','PostToolUse') @{tool_name='PowerShell';tool_input=@{command='graphify extract . --code-only'}}
    $stateText = Get-Content -Raw -LiteralPath (Join-Path $projectRoot '.aidd\workflow-runtime\state.toml')
    if ($stateText -notmatch 'receipt_kind = "graphify"') { throw "graphify extract did not record a receipt: $stateText" }
    Write-State 'phase_push'
    $receipt = Invoke-Control @('-Action','Hook','-Event','PostToolUse') @{tool_name='PowerShell';tool_input=@{command='git fetch origin && git push -u origin feature/x'}}
    $stateText = Get-Content -Raw -LiteralPath (Join-Path $projectRoot '.aidd\workflow-runtime\state.toml')
    if ($stateText -notmatch 'receipt_kind = "git"') { throw "Chained git push did not record a receipt: $stateText" }

    $artifactWorkflowChecks = @(
        @{ Path = '.claude\aidd-framework\workflows\plan-phase.md'; Pattern = '<source_artifacts>' },
        @{ Path = '.claude\aidd-framework\workflows\plan-phase.md'; Pattern = 'design/design-system.json' },
        @{ Path = '.claude\aidd-framework\workflows\apply-phase.md'; Pattern = '<source_artifacts>' },
        @{ Path = '.claude\aidd-framework\workflows\apply-phase.md'; Pattern = 'design/prototype/' },
        @{ Path = '.claude\aidd-framework\workflows\unify-phase.md'; Pattern = 'Source artifact conformance' },
        @{ Path = '.claude\skills\phase-code-review\SKILL.md'; Pattern = 'UI design conformance' }
    )
    foreach ($check in $artifactWorkflowChecks) {
        $content = Get-Content -Raw -LiteralPath (Join-Path $projectRoot $check.Path)
        if ($content -notmatch [regex]::Escape($check.Pattern)) { throw "Missing artifact-consumption rule '$($check.Pattern)' in $($check.Path)" }
    }
    Write-Output 'PASS: workflow-control regression suite'
} finally {
    if (Test-Path -LiteralPath $testRoot) { Remove-Item -LiteralPath $testRoot -Recurse -Force }
}
