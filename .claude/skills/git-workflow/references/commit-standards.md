# Commit standards

1. Inspect staged, unstaged, and untracked files for secrets, generated artifacts, and unrelated edits. Never stage or commit a file known to contain a secret.
2. Commit one outcome at a time. Directly supporting tests may accompany their feature or fix; independent test-only work uses a separate `test:` commit. Separate other independent feature, fix, documentation, test, or refactor changes.
3. Stage explicit task paths. Never use `git add .`, `git add -A`, or equivalents. Review `git diff --cached` and `git diff --cached --check`; do not create empty commits.
4. Use an imperative summary in one of these forms:

   ```text
   <type>: <summary>
   <TICKET> <type>: <summary>
   ```

   Include a ticket only when supplied; never invent one. Examples:

   ```text
   feat: add recommendation owner workflow
   fix: resolve report filter issue
   refactor: simplify audit validation
   test: add recommendation tracker tests
   docs: update API documentation
   IAMS-123 feat: add recommendation owner workflow
   ```

5. If a requested message violates this standard or repository rules, explain and ask to use a compliant message.
6. Commit only the reviewed staged scope. Show the commit hash and remaining worktree state afterward.
