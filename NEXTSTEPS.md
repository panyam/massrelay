# Next steps

Where each line of work left off. Work items live in GitHub issues; this file points at them.
Maintained by /checkpoint: one thread per branch, pruned when the branch merges.

## At a glance

- 2026-12-10: CI runs through `make ci-<group>` on panyam/ci-actions local-ci v0.5.0 (PR #88). The repo is still in github mode; switching to `CI_MODE=local` (local-ci-serve on this Mac runs it) waits on the owner's OK.
- No open branch threads. v0.3.6 released 2026-11-08 (GitHub release, npm `latest`, Go proxy): oneauth v0.3.2, so Keycloak user tokens report their client (PR #77). v0.3.4 and v0.3.5 shipped token refresh and revocation the same day.
- No active mission, by choice (retriage 2026-11-08): massrelay waits until mcpkit or a deployment turns up the next gap. The queue is P3 (#39 tracing, #36) and `waiting` (#75, #64, #4, #6). If a relay gets hosted again, `make exercise-prod` against its URL is the first check.
- This run: no branch threads to prune (only `main` on the remote); dropped the duplicate #64 line, which the queue line already covers.

## Across threads

- None. mcpkit pins massrelay v0.3.6 and oneauth v0.3.2 (checked 2026-11-08).
