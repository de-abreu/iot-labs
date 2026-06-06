---
name: zed-terminal
description: Activated at the first mention of executing a CLI command. If ZED_LOCAL is set, reminds the student about Zed's embedded terminal.
compatibility: claude
---

## What I do

Remind the student about Zed's built-in terminal when they first mention
running a CLI command, so they don't leave the editor.

## When to use me

At the first mention of executing a CLI command (e.g., "run", "build",
"compile", "make", "cmake", "flash", any shell command) during a session.

---

### If `ZED_LOCAL` is set

> [!TIP]
>
> You can open an embedded terminal in Zed with `Ctrl+'`. This lets you
> run commands without leaving the editor.

### If `ZED_LOCAL` is not set

Do nothing — the student is using a different interface and this hint is
not relevant.
