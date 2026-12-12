# Review instructions

## Passes
Run these passes and tag each finding with its pass. The checklists below are a starting default (Bugs from common correctness practice, Security grounded in OWASP's risk categories) — delete anything that doesn't apply to this project and add anything domain-specific that does. Don't leave them as one-line labels; a reviewer needs concrete things to check, not a category name.

### Bugs
- Boundary conditions: empty input, zero, max value, first/last item in a collection
- Null/undefined/None: is every value from outside this change's control checked before use?
- Error handling: are errors surfaced appropriately, or silently swallowed?
- Off-by-one / inverted logic: comparisons, loop bounds, boolean conditions
- Resource handling: files, connections, locks actually released on every path, including errors
- Concurrency: if shared state is touched, can two callers interleave badly?
- Does the diff actually satisfy spec.md's acceptance criteria, including the edge cases it lists?

### Security
(Categories drawn from the OWASP Top 10 — trim what doesn't apply, e.g. no injection risk if there's no query layer.)
- Injection: are external inputs parameterized/escaped, never concatenated into a query, command, or template?
- Broken authentication/authorization: are auth and permission checks enforced server-side, never trusted from client-provided data?
- Sensitive data exposure: secrets, tokens, or PII in logs, error messages, comments, tests, or fixtures
- Input validation: is untrusted input (user, API, file, webhook) validated before use, not just assumed well-formed?
- Broken access control: can an actor reach data or actions beyond what their role should allow?
- Insecure deserialization / unsafe eval of anything from outside this change's control
- Vulnerable dependencies: does a new or bumped dependency carry a known CVE, or come from an unmaintained/unfamiliar source? Is it pinned to an older-than-latest-stable version with no stated reason (per constitution.md 8a)?
- Prompt-injection (agent-specific, if this repo's agent reads external content): does the diff introduce a path where untrusted text (web content, tool output, issue text) could be interpreted as instructions? See constitution.md's "Protecting the agent" section — this pass checks the code doesn't create a new way around it.

### Compliance
- The diff matches spec.md, plan.md, and constitution.md

### Documentation
- If this diff changes a public API, user-facing behavior, or a setup/run step, the relevant doc (README.md, an API spec, etc.) is updated in the same diff — not left for later

## What Important means here
{{e.g. Reserve Important for findings that would break behavior, leak data, or breach a constitution principle. Style and naming are nits.}}

## Cap the nits
{{e.g. Report at most 5 nits per review; summarize the rest as a count.}}

## Do not report
{{e.g. generated paths, anything CI already enforces}}

Don't exclude a path just because it's inconvenient to review. Before adding a generated-code exclusion, decide how the generator itself (and its inputs) get checked — an exclusion should be a deliberate policy decision, not a shortcut around something hard to look at.
