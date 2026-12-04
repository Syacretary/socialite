<p align="center">
  <img src="assets/expressive_icon.svg" width="88" alt="Material 3 Expressive icon">
</p>

<h1 align="center">Material 3 Expressive Skill</h1>

<p align="center">
  A production-minded Agent Skill for designing, implementing, modernizing, and reviewing<br>
  Material 3 Expressive interfaces across native and cross-platform projects.
</p>

<p align="center">
  <a href="https://github.com/asimawdah/material-expressive-skill/actions/workflows/validate.yml"><img src="https://github.com/asimawdah/material-expressive-skill/actions/workflows/validate.yml/badge.svg" alt="Validate skill"></a>
  <a href="https://agentskills.io/"><img src="https://img.shields.io/badge/Agent%20Skills-compatible-5B6DCD" alt="Agent Skills compatible"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-green.svg" alt="MIT License"></a>
</p>

> **Express with intent.** Improve hierarchy, recognition, feedback, and comprehension without sacrificing semantics, accessibility, platform conventions, or product usability.

## Capabilities

- Design new screens and complete flows from a user task and information hierarchy.
- Implement and modernize interfaces while preserving an existing codebase.
- Apply semantic themes, color, typography, shape, elevation, spacing, and expressive treatments.
- Select components based on behavior and verified platform availability.
- Adapt layouts for phones, tablets, foldables, desktop windows, and Wear OS.
- Review screenshots and source code using an evidence-based checklist.
- Consider loading, empty, error, success, disabled, focus, hover, pressed, selected, and recovery states.
- Include accessibility, keyboard/pointer/touch support, reduced motion, localization, and RTL.
- Analyze a project with a dependency-free local helper and optionally calculate a review score from evidence.

## Install

Recommended:

~~~bash
npx skills add asimawdah/material-expressive-skill
~~~

Manual installation:

~~~bash
# OpenAI Codex
git clone https://github.com/asimawdah/material-expressive-skill.git \
  ~/.codex/skills/material-expressive-skill

# Claude Code
git clone https://github.com/asimawdah/material-expressive-skill.git \
  ~/.claude/skills/material-expressive-skill
~~~

For other clients, use their documented Agent Skills directory and refresh the client if necessary.

## Use

Ask your agent naturally:

- "Design an expressive Material 3 dashboard for a personal finance app."
- "Implement this screen in Jetpack Compose using stable Material 3 Expressive APIs."
- "Modernize this Flutter screen without adding unsupported Material APIs."
- "Review this UI screenshot and its code for hierarchy, accessibility, and Material consistency."
- "Adapt this flow for tablet and desktop windows."
- "Audit this interface and fix the highest-impact issues."

The root [SKILL.md](SKILL.md) is the decision engine. Focused references are loaded only when needed to keep default context small.

## Optional project analyzer

The analyzer indexes common project manifests, frameworks, UI/theme signals, dependencies, and scripts. It is read-only and emits JSON by default.

~~~bash
python scripts/analyze_project.py /path/to/project
python scripts/analyze_project.py /path/to/project --format text
~~~

It is a reconnaissance aid, not a full parser or a replacement for inspecting source files and resolved dependencies.

## Optional evidence-based design score

Provide a JSON file containing statuses and evidence for each review category:

~~~bash
python scripts/score_design.py templates/design-review-evidence.json
~~~

The score is only as trustworthy as its evidence. The tool does not inspect screenshots or source code itself and never treats missing evidence as a pass.

## Platform support model

| Target | Guidance |
| --- | --- |
| Android / Jetpack Compose | Primary native M3 Expressive implementation path; verify artifact version and API stability. |
| Wear OS | Separate Wear Compose Material 3 library and wearable-first patterns. |
| Android Views | Use Material Components and supported View APIs; do not assume Compose parity. |
| Flutter | Verify the active Material package and its actual M3E coverage; upstream package work is evolving. |
| Web | Use semantic HTML, accessible controls, responsive CSS, and mapped design tokens. |
| React Native / SwiftUI / other | Adapt principles to native controls and the project's actual component library. |

This is a design and implementation skill, not a component library. It does not bundle UI packages or claim that every M3 Expressive component exists on every platform.

## Documentation

- [Skill workflow](SKILL.md)
- [Expressive principles](references/expressive-principles.md)
- [Design foundations](references/design-foundations.md)
- [Components and patterns](references/components-and-patterns.md)
- [API and version matrix](references/api-version-matrix.md)
- [Jetpack Compose recipes](references/compose-recipes.md)
- [Flutter recipes and support status](references/flutter-recipes.md)
- [Web recipes](references/web-recipes.md)
- [Wear OS guidance](references/wear-os-guidance.md)
- [Visual review](references/visual-review.md)
- [Project analysis](references/project-analysis.md)
- [Design scoring](references/design-scoring.md)
- [Adaptive layouts](references/adaptive-layouts.md)
- [Motion and feedback](references/motion-and-feedback.md)
- [Accessibility and internationalization](references/accessibility-and-internationalization.md)
- [Implementation workflow](references/implementation-workflow.md)
- [Review checklist](references/review-checklist.md)
- [Official sources](references/official-sources.md)
- [Visual gallery and reference links](examples/visual-gallery.md)

## Validate locally

Requires Python 3.10+ and no third-party Python dependencies.

~~~bash
python scripts/validate_skill.py
python -m unittest discover -s tests -v
~~~

GitHub Actions runs the same validation and tests on pushes and pull requests.

## Source policy

Official Material guidance, library release notes, API references, and platform documentation are the sources of truth. Version facts in the matrix include a review date and must be rechecked before implementation. Examples are deliberately conservative; use the current target project's resolved dependencies.

Material Design and related names are trademarks of Google. This independent project is not affiliated with or endorsed by Google.

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md). Corrections to version claims should include an official source and the date checked.

## License

MIT. See [LICENSE](LICENSE).
