# normal enforcement contract

<process>
Required ordered steps for V2. These fenced TOML records are read by the PowerShell guard. They supplement the human-readable AIDD profiles.
</process>

```toml

[[step]]
id = "initialize"
required = "true"
command = "/aidd:init"
kind = "artifact"
approval = ""
evidence = "init"
next = "git_bootstrap"

[[step]]
id = "git_bootstrap"
required = "true"
command = "/git-repository-bootstrap"
kind = "git"
approval = ""
evidence = "bootstrap"
next = "base_branch"

[[step]]
id = "base_branch"
required = "true"
command = "/git-workflow"
kind = "git"
approval = ""
evidence = "branch"
next = "init_commit_push"

[[step]]
id = "init_commit_push"
required = "true"
command = "/git-workflow"
kind = "git"
approval = ""
evidence = "commit_push"
next = "design"

[[step]]
id = "design"
required = "true"
command = "/superpowers:brainstorming"
kind = "artifact"
approval = "approve"
evidence = "design"
next = "design_commit_push"

[[step]]
id = "design_commit_push"
required = "true"
command = "/git-workflow"
kind = "git"
approval = ""
evidence = "commit_push"
next = "phase_branch"

[[step]]
id = "phase_branch"
required = "true"
command = "/git-workflow"
kind = "git"
approval = ""
evidence = "branch"
next = "plan"

[[step]]
id = "plan"
required = "true"
command = "/aidd:plan"
kind = "artifact"
approval = "approve"
evidence = "plan"
next = "apply"

[[step]]
id = "apply"
required = "true"
command = "/aidd:apply"
kind = "artifact"
approval = "approve"
evidence = "apply"
next = "regression"

[[step]]
id = "regression"
required = "true"
command = "run the full test suite"
kind = "test"
approval = ""
evidence = "test"
next = "custom_tests"

[[step]]
id = "custom_tests"
required = "true"
command = "custom-test decision"
kind = "decision"
approval = "custom"
evidence = "custom"
next = "unify"

[[step]]
id = "unify"
required = "true"
command = "/aidd:unify"
kind = "artifact"
approval = ""
evidence = "summary"
next = "code_review"

[[step]]
id = "code_review"
required = "true"
command = "/phase-code-review"
kind = "artifact"
approval = "approve"
evidence = "review"
next = "subphase_commit"

[[step]]
id = "subphase_commit"
required = "true"
command = "/git-workflow"
kind = "git"
approval = ""
evidence = "commit"
next = "phase_decision"

[[step]]
id = "phase_decision"
required = "true"
command = "next plan or phase end, decided from ROADMAP.md (no approval)"
kind = "decision"
approval = ""
evidence = "decision"
next = "security"

[[step]]
id = "security"
required = "true"
command = "/phase-security-review"
kind = "artifact"
approval = "approve"
evidence = "security"
next = "security_commit"

[[step]]
id = "security_commit"
required = "true"
command = "/git-workflow"
kind = "git"
approval = ""
evidence = "commit"
next = "graphify"

[[step]]
id = "graphify"
required = "true"
command = "graphify update . (first build: graphify extract .)"
kind = "graphify"
approval = ""
evidence = "graphify"
next = "graphify_commit"

[[step]]
id = "graphify_commit"
required = "true"
command = "/git-workflow"
kind = "git"
approval = ""
evidence = "commit"
next = "documentation"

[[step]]
id = "documentation"
required = "true"
command = "/generate-documentation"
kind = "artifact"
approval = "approve"
evidence = "documentation"
next = "transition"

[[step]]
id = "transition"
required = "true"
command = "AIDD phase transition"
kind = "artifact"
approval = ""
evidence = "transition"
next = "transition_commit"


[[step]]
id = "transition_commit"
required = "true"
command = "/git-workflow"
kind = "git"
approval = ""
evidence = "commit"
next = "phase_push"

[[step]]
id = "phase_push"
required = "true"
command = "/git-workflow"
kind = "git"
approval = ""
evidence = "push"
next = "pr_handoff"

[[step]]
id = "pr_handoff"
required = "true"
command = "manual PR handoff"
kind = "artifact"
approval = ""
evidence = "handoff"
next = "merge"

[[step]]
id = "merge"
required = "true"
command = "human confirms PR merge"
kind = "decision"
approval = "approve"
evidence = "merge"
next = "boundary"

[[step]]
id = "boundary"
required = "true"
command = "check pending switch"
kind = "boundary"
approval = ""
evidence = "boundary"
next = "end"
```

