# Contributing

If you would like to contribute or make changes to this project, you're in luck:
it is fully free and open-source. Forks and contributions are more than welcome.
Here is what you'll need to know to make sense of it.

<!--toc:start-->

- [Development environment](#development-environment)
- [Agents](#agents)
- [Skills](#skills)
  - [Naming Convention](#naming-convention)
  - [Available Skills](#available-skills)
  - [Entry Point](#entry-point)
- [Tools](#tools)
  - [submit-report](#submit-report)
- [References](#references)

<!--toc:end-->

## Development environment

Dependencies and some of the environment configuration of this project is
managed with [devenv](https://devenv.sh/getting-started/), a solution that
leverages the Nix language to declaratively create and configure shell
environments. The project configuration can be found in
[devenv.nix](./devenv.nix).

Packages are version locked and updates should be done manually using the
`devenv update` command. Rollbacks can be easily managed using `git` by
reverting the `devenv.lock` file to previously committed versions.

## Agents

**Agents** are specialized AI assistants that can be configured for specific
tasks and workflows. They allow you to make use of custom prompts, models, and
tool access. Here we implement the "Learn" agent, meant to guide students
through specific laboratory exercises described as the agents' skill set (more
on that later).

Agents have a propensity to go out of their way to fulfill any request, to the
point that they might even imply a request from questions and take action
towards solving it. In our use case this is often detrimental, as students often
need to experience firsthand the step-by-step executions as part of their
learning experience. This is curtailed with explicit instructions to defer
action back to the student, and also imposing restrictive permission controls
that prevent the agent from making use of editing tools. For more information,
the agent configuration can be found [here](.opencode/agents/Learn.md) and more
information on configuring agents in general can be found in
[Opencode's documentation](https://opencode.ai/docs/agents).

The LLM model used for this agent was
[Deepseek V4 Flash](https://huggingface.co/deepseek-ai/DeepSeek-V4-Flash), as
identified in the agent's introduction. Its choice (among many) was motivated by
the its following characteristics:

1. It is Free and Open Source (FOSS), as is this project as a whole;
2. Double blind tests conducted by the LLM Arena show that, for coding taks,
   this model is
   [Pareto Optimal](https://web.archive.org/web/20260605131301/https://arena.ai/leaderboard/text/coding/pareto)
   in a price versus Elo ranking comparison;
3. Compared to the _state of the art_ Claude Opus 4.6 Thinking, this model has
   much smaller
   - Overall size[^1];
   - Price per 1M tokens processed;
   - Energy requirements;
4. It is freely available through OpenCode Zen, which is nice for doing tests at
   reduced costs but should be replaced in production for a paid version of it
   [^2].

[^1]: This model smaller size makes it unfit to deal with the variety of
    situations that bigger models are able, but since we are providing it with
    the relevant context to act upon its assigned role, this should not be of
    much concern.

[^2]: The price you pay for using it "for free" is sharing the contents of your
    conversation with the provider for training, which could be a _serious
    privacy concern_.

## Skills

This agent makes use of a **skill-based scaffolding** to deliver classes. A
skill is relevant context written in Markdown that the agent loads whenever
asked to perform a given task such as, in this case, offering guidance for a
specific class. Skills are modular, organized in a flat directory structure, and
_can be_ recursive: a skill intended to guide a student through a class can load
other skills relevant to the steps necessary to complete that class. As such,
content from previous classes can be loaded on demand in all following classes.

For compatibility with various different AI coding agent clients, all skills can
be found in the default folder for Claude Code: `.claude/skills`.

```
 .claude
└──  skills
    ├──  class-selection
    │   └──  SKILL.md
    ├──  cloud-data
    │   └──  SKILL.md
    ├──  introduction
    │   └──  SKILL.md
    ├──  lab01-01-rpi-imager
    │   └──  SKILL.md
    ├──  lab01-02-ssh-local
    │   └──  SKILL.md
    ├──  lab01-03-gpio-dht-setup
    │   └──  SKILL.md
    ├──  lab01-04-wrap-up
    │   └──  SKILL.md
    ├──  mobile-notifications
    │   └──  SKILL.md
    ├──  submit-report
    │   └──  SKILL.md
    ├──  web-server
    │   └──  SKILL.md
    ├──  zed-context
    │   └──  SKILL.md
    └──  zed-terminal
        └──  SKILL.md
```

It is important to think of skills as "onboarding documentation" for agents to
act their role, in alignment with the study plan objectives. Without it, agents
might provide guidance that, while correct, might overwhelm by introducing many
concepts at once or more advanced concepts before the adequate progression.

For consistent behavior, skills must provide context and progression as detailed
as possible. Where not specified, the agent can still fill in gaps and adapt to
the response of students, albeit in unpredictable and possibly unintended
manners.

### Naming Convention

Each lab skill is named following the pattern `labXX-YY-description`:

- `XX` — class/lab number (e.g. `01`)
- `YY` — step number within that class (e.g. `01`, `02`)
- `description` — a short hyphenated summary of the step

Non-lab skills (intro, routing, utilities) omit the `labXX-YY-` prefix.

### Available Skills

All skills live under [`.claude/skills/`](.claude/skills/):

| Skill                                                                          | Purpose                                                         |
| ------------------------------------------------------------------------------ | --------------------------------------------------------------- |
| [`introduction`](./.claude/skills/introduction/SKILL.md)                       | Greeting, consent, agent role introduction                      |
| [`class-selection`](./.claude/skills/class-selection/SKILL.md)                 | Present available classes to the student and route to the skill |
| [`lab01-01-rpi-imager`](./.claude/skills/lab01-01-rpi-imager/SKILL.md)         | Flashing the Raspberry Pi OS SD card                            |
| [`lab01-02-ssh-local`](./.claude/skills/lab01-02-ssh-local/SKILL.md)           | Connecting to the Raspberry Pi via SSH                          |
| [`lab01-03-gpio-dht-setup`](./.claude/skills/lab01-03-gpio-dht-setup/SKILL.md) | Wiring and reading the DHT11 temperature/humidity sensor        |
| [`lab01-04-wrap-up`](./.claude/skills/lab01-04-wrap-up/SKILL.md)               | Wrapping up the first class and guiding report submission       |
| [`web-server`](./.claude/skills/web-server/SKILL.md)                           | Setting up a web server on the Raspberry Pi                     |
| [`mobile-notifications`](./.claude/skills/mobile-notifications/SKILL.md)       | Push notifications to a mobile device                           |
| [`cloud-data`](./.claude/skills/cloud-data/SKILL.md)                           | Publishing sensor data to the cloud                             |
| [`submit-report`](./.claude/skills/submit-report/SKILL.md)                     | Submitting a session report to the report server                |

### Entry Point

The [introduction](.claude/skills/introduction/SKILL.md) skill is the starting
point from which all other skills are loaded. It delegates class selection to
the [class-selection](.claude/skills/class-selection/SKILL.md) skill, which in
turn routes to the appropriate `labXX-YY-*` skill.

## Tools

Agents make use of **tools** in order to take actions with adequate permissions.
This agent uses tools to discover interfaces, read files, validate results, and
submit reports. Custom tools are defined in
[`.opencode/tools/`](.opencode/tools/).

### submit-report

The only custom tool of this project, defined at
[submit-report.ts](./.opencode/tools/submit-report.ts). It builds a JSON payload
from the session transcript and submits it to the report server. The
configuration to the server that receives those reports can be found at
[de-abreu/report-server]().

## References

- [Agents](https://opencode.ai/docs/agents/)
- [Skills](https://opencode.ai/docs/skills/)
- [Tools](https://opencode.ai/docs/tools/)
- [Devenv](https://devenv.sh/getting-started/)
