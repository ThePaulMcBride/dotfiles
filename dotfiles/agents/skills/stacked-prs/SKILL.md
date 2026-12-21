---
name: stacked-prs
description: Default for implementation tasks in Git repositories. Plan small PRs, review each with a subagent and tuicr, then publish approved drafts using GitHub's native gh stack.
---

# Deliver one reviewed PR at a time

Use this workflow for implementation, not for read-only questions or reviews. A reviewer must not start another review.

## Plan before editing

1. Read `git-safety`. Check the working tree, target branch, repository instructions and any existing stack. Preserve unrelated work.
2. Estimate additions plus deletions, including tests. Aim for at most **300 changed lines per PR**.
3. Use one PR for small tasks. For larger tasks, outline a GitHub stack in dependency order. Report the plan without waiting for approval.
4. Give each PR one independently testable outcome. Include its tests. Split oversized changes at behavior boundaries. Explain any unavoidable overage.
5. Use a clean branch based on the target for the first PR. Each later branch starts at the preceding approved commit. For stacks, use GitHub's `gh stack init --base <target> <first-branch>` and later `gh stack add <next-branch>`. Do not use commit flags. Reuse a branch only if its HEAD equals the immediate parent commit.

## Prepare only the current PR

- Implement and test this slice. Do not commit, push, create a PR or implement the next slice yet.
- Before review and commit, stop if `git rev-parse HEAD` differs from the intended parent commit. Working-tree reviews exclude existing commits.
- Compare with the immediate parent, not the stack's trunk. Use `git diff --numstat HEAD` and `git diff --check HEAD`.
- Include new files in both reviews. For new task files only, use `git add -N -- <paths>` so the working-tree diff includes them. Report binary changes separately.
- If the diff includes unrelated changes, isolate the task before review. Never discard or stash user work to clean the diff.

## Review before every commit, including a single PR

1. Delegate the complete current diff to a separate read-only subagent. Provide the task, parent, checks and `code-review` skill. Ask for concrete findings with severity, paths and lines. Do not let the reviewer edit, publish or launch tuicr.
2. If no delegation tool exists in Pi, pipe the scoped patch to a fresh reviewer. For a clean parent checkout:

   ```sh
   git diff HEAD | pi --model 'openai-codex/gpt-6.3-astra' --no-session --no-extensions --no-mcp --tools read,grep,find,ls -p \
     'Read ~/.agents/skills/code-review/SKILL.md. Review the supplied patch only. Report actionable findings with severity, paths and lines. Do not delegate.'
   ```

   Add the task and check results to the prompt. If no reviewer works, report the blocker and stop. Do not substitute a self-review.
3. Resolve valid findings and rerun checks. If the patch changes, repeat the independent review. Summarize findings and remaining risks outside tuicr.
4. Follow the `tuicr` skill. Open the current working-tree diff (`-w`) in Zellij for the user. Verify the session matches the current patch. If unavailable, give the manual command and wait.
5. **Stop here.** Report the diff size, checks, review outcome and proposed commit message. Name the remote, branch and draft base. Ask: “Approve this diff for commit, push and draft PR creation?” Wait for an explicit answer for this PR only.
6. Read tuicr comments when the user finishes. Closing tuicr, completing review or leaving no comments is not approval. If the diff changes, repeat checks and both reviews. Prior approval does not cover a revised diff.

## After approval

- Follow `commit-prep` and `git-safety`. Confirm the patch still matches the review. Commit only approved files. Before pushing, verify the commit parent and diff match the review. Perform only the operations the user authorized.
- For a single PR, push the approved branch and use `gh pr create --draft` with the intended base and head.
- For a stack, check `gh stack view` first. `gh stack submit --auto` pushes all active branches and creates drafts. Stop if this would publish unapproved work or update unrelated PRs. Never use `--open`.
- Verify the draft status, base and URL with `gh pr view`. Check the stack order with `gh stack view`. Do not silently replace native stacking with chained PRs.
- Report the PR link, size and checks. Only then start the next slice and repeat both reviews. Finish with links in dependency order.
