# cr-test enforcement contract

<process>
Required ordered steps for V2. These fenced TOML records are read by the PowerShell guard. They supplement the human-readable AIDD profiles.
</process>

```toml

[[step]]
id = "cr_plan"
required = "true"
command = "/aidd:plan"
kind = "artifact"
approval = "approve"
evidence = "plan"
next = "dummy1"

[[step]]
id = "dummy1"
required = "true"
command = "/dummy1"
kind = "dummy"
approval = ""
evidence = "before"
next = "cr_apply"

[[step]]
id = "cr_apply"
required = "true"
command = "/aidd:apply"
kind = "artifact"
approval = "approve"
evidence = "apply"
next = "dummy2"



[[step]]
id = "dummy2"
required = "true"
command = "/dummy2"
kind = "dummy"
approval = ""
evidence = "after"
next = "cr_unify"

[[step]]
id = "cr_unify"
required = "true"
command = "/aidd:unify"
kind = "artifact"
approval = ""
evidence = "summary"
next = "restore"

[[step]]
id = "restore"
required = "true"
command = "restore normal workflow"
kind = "restore"
approval = ""
evidence = "restore"
next = "end"
```

