# Contributing

If you are a (human) professor or teaching assistant giving a class on the topic
of Internet of Things that would like to make changes to this project, you're in
luck: it is fully free and open-source. Forks and contributions are more than
welcome. Here is what you'll need to know to make sense of it.

## Agents

**Agents** are specialized AI assistants that can be configured for specific
tasks and workflows. They allow you to make use of custom prompts, models, and
tool access.

## Skills

This agent makes use of a **skill-based scaffolding** to deliver classes. A
skill is relevant context written in Markdown that the agent loads whenever
asked to perform a given task, such as offering guidance for a specific class.
Skills can be loaded recursively, so that a skill intended to guide a student
through a class can load other skills relevant to the steps necessary to
complete that class. Because skills are modular, content from previous classes
can be loaded on demand in all following classes.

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
[submit-report.ts](./.opencode/tools/submit-report.ts). The configuration to the
server that receives those reports can be found at [de-abreu/report-server]()

## Development environment

The dependencies required by the project and the classes it covers are managed
through `devenv`, a solution that leverages the Nix language to declaratively
create shell environments and, within those, install dependencies, set
environment variables, add scripts to the PATH. By default, all packages are
version locked to ensure reproducibility.

## References

- [Agents](https://opencode.ai/docs/agents/)
- [Skills](https://opencode.ai/docs/skills/)
- [Tools](https://opencode.ai/docs/tools/)
- [Devenv](https://devenv.sh/getting-started/)
