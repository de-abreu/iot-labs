---
name: zed-context
description: Activated at the first mention of writing code. If ZED_LOCAL is set, reminds the student they can share files with the agent using @.
compatibility: claude
---

## What I do

Remind the student they can share their code with the agent directly from
Zed, so the agent can review and assist with it.

## When to use me

At the first mention of writing code (e.g., "write", "code", "implement",
"create a file", "edit", any code-writing activity) during a session.

---

### If `ZED_LOCAL` is set

> [!TIP]
>
> You can share a file with me by typing `@` in the chat and selecting the
> file you'd like me to work with. This gives me direct access to your
> code for review and editing.

### If `ZED_LOCAL` is not set

Do nothing — the student is using a different interface and this hint is
not relevant.
