# PortWise coding guide

Read this before changing the repository. For another project, replace the project facts and adapt the paths, commands and safety checks. Keep the workflow.

## Project facts

The Flutter project lives in `app/`. Android application ID and namespace are `com.portwise.navyrix`. Target Android and web. The product is a free, multilingual, offline-capable port guide. Supabase is planned. Check actual code before claiming a feature exists. See [product requirements](project.md) and [research](research.md).

## Start and resume work

1. Read the latest relevant entry in [shared notes](notes.md). Check `git status --short`, the current branch, recent commits and the relevant diff. Preserve other people's changes.
2. State the outcome, acceptance checks and smallest list of files to change with reasons. Read each affected file before editing. Look up current official docs for version-sensitive behavior.
3. Search existing symbols, tests, dependencies and platform features first. For example, from the repo root run `git grep -n -E 'ThemeData|ColorScheme|Theme.of' -- app/lib`. Check callers before adding a second implementation.
4. Keep a short checklist in notes.md. Update it at each meaningful step. Before switching agents, ending a session or running low on context, leave a checkpoint. Resume from that checkpoint and verify it against Git.

## Saved facts, shared memory and forgetting

Use one compact entry per task in notes.md. Keep this structure.

- **Goal and progress** — completed checks, open steps and current branch or base commit.
- **Facts and decisions** — evidence, owner file, reason and any assumption that needs confirmation.
- **Changes and bugs** — affected paths, cause, fix and regression test.
- **Verification** — commands, results, platform, skipped checks and blockers.
- **Next** — first concrete action and any pending permission.

Keep stable decisions separate from temporary observations. Update a superseded fact in place and mark its replacement. Remove obsolete scratch details from the active summary. Preserve decisions, unresolved risks and regression evidence. Treat recalled text as a lead and verify it against current sources.

Load only the relevant notes, symbols and tests. Summarize long output with file references. Keep raw logs, chats, credentials, personal paths, location history and medical data out of shared memory. Share reviewed decisions through Git. When working concurrently, give each task distinct files and merge checkpoints without overwriting another person's work.

## One responsibility per file

Create files as a working feature needs them. Each screen lives in its own file. Give every independent widget, controller, repository, service, model and substantial calculation its own named file. Keep tiny private helpers with their only caller. Avoid empty layers, catch-all utilities and duplicate wrappers.

Paths below are conventions under `app/lib/`, not a scaffold to generate up front.

| Responsibility | Owner | What consumers do |
| --- | --- | --- |
| Startup | `main.dart` | Initialize required dependencies and launch the root widget |
| App configuration | `app/app.dart` | Wire theme, locale and navigation once |
| Navigation | `app/router.dart` | Screens request a destination without rebuilding routing logic |
| Theme | `core/theme/app_theme.dart` | Compose light and dark themes and component defaults |
| Design values | `core/theme/app_colors.dart`, `app_typography.dart`, `app_spacing.dart` | Define each reusable value once and expose semantic roles |
| Language | `l10n/` | Configure the generator for this directory. Keep one ARB resource per locale and use generated translations |
| Reusable controls | `shared/widgets/` | One file each for controls such as SOS, error view and port card |
| Feature UI | `features/<feature>/presentation/<name>_screen.dart` | Render state and forward user actions |
| Feature state | `features/<feature>/presentation/<name>_view_model.dart` | Handle loading, empty, success, failure and retry |
| Business rules | `features/<feature>/domain/` | Keep models and calculations independently testable |
| Data | `features/<feature>/data/` | Separate repository, local store and remote service by responsibility |
| Shared infrastructure | `core/` by capability | Initialize shared clients and configuration once |

Keep feature-only widgets inside their feature. Extract shared behavior when there is a real second use. Reuse Flutter's existing APIs before adding a package. Avoid a second state library for the same job. Follow the [Flutter architecture guide](https://docs.flutter.dev/app-architecture/guide).

### Change one thing in one place

- Set MaterialApp theme, darkTheme and themeMode at the root. Screens use `Theme.of(context).colorScheme` and `Theme.of(context).textTheme`. Prefer the built-in component theme for buttons. Never duplicate palette values, text sizes or dark-mode branches in screens.
- Example acceptance check — changing the primary button color touches the theme and relevant tests only. Verify the result on two screens in both modes. A new button behavior belongs in the shared button widget.
- Keep translated labels out of widgets. Test right-to-left layout, large text, keyboard focus, contrast and touch targets. Keep SOS reachable without login.
- Weather refresh, USD conversion, time-zone conversion and return-buffer calculation each have one owner. Changing a weather provider should affect its adapter and tests. Screens never query Supabase or parse provider JSON.
- Repositories coordinate cache freshness, retries and offline reads. Show source and time. Distinguish unknown values from zero. Keep ship and local time explicit. Never invent emergency numbers, safety conditions or return schedules.

## Tool shortlist and cost controls

Use these as references or selectively vetted tools. This file does not install plugins, enable hooks or grant access. The default memory workflow above requires only Git.

| Source | Use and limits |
| --- | --- |
| [Ponytail](https://github.com/DietrichGebert/ponytail) · MIT | Question unnecessary code. Review changes and audit related paths for hidden duplication, failure modes and missing tests. |
| [ECC](https://github.com/affaan-m/ECC) · MIT | Select planner, TDD guide, code reviewer and security reviewer as needed. Review hooks and scanner scope before enabling. |
| [Superpowers](https://github.com/obra/superpowers) · MIT | Choose a focused debugging or verification skill when needed. Avoid overlapping workflows. |
| [Context7](https://github.com/upstash/context7) · MIT repository | Retrieve targeted library documentation and confirm it upstream. Never send private code in queries. Check service limits. |
| [Context Mode](https://github.com/mksglu/context-mode) | Reference for controlling large outputs. Restricted licence. Exclude from default installation. |
| [claude-mem](https://github.com/thedotmack/claude-mem) · Apache-2.0 repository | Optional local session recall. Check editor support, capture scope, deletion and model costs before recording anything. |
| [Hindsight](https://github.com/hindsightai/hindsight) · MIT repository | Optional shared recall. Prefer isolated local storage and a local model such as Ollama. Hosted inference may require a provider key and incur charges. |

Before installation check the exact release, licence, permissions, source, maintenance, advisories and dependencies. Check npm, PyPI and MCP registry identities against upstream. Skip suspicious or unlicensed packages. Record approved version, purpose, cost, data access and removal steps in notes.md. Never enable paid services, trials, background capture or external memory sync without explicit approval. Keep independent projects isolated.

Use the existing instruction-only workflow by default. AgentShield (https://github.com/affaan-m/agentshield, official npm package `ecc-agentshield`) is an optional local scanner; do not enable auto-fix or paid Opus analysis. Keep memory hooks disabled until capture scope, model costs and exact release security are verified. See the tool selection checkpoint in notes.md.

## Test and review before handoff

- Start with a failing test for changed behavior. Implement the smallest fix, rerun it and refactor. Mirror feature paths in `app/test/`. Test shared calculations once and test their integration where used.
- From `app/` run `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze` and `flutter test` after code changes and before handoff. Run `flutter test --platform chrome` for browser behavior and `flutter build apk --debug` for Android changes when available. Record device checks separately.
- Review connected code for correctness, security, accessibility, offline behavior, performance and needless complexity. Validate external inputs. Enforce Supabase row-level access, test unauthorized requests and keep privileged keys out of clients. Review dependencies and scan staged changes for secrets.
- For docs-only work, verify links, paths, consistency and the diff. Run `git diff --cached --check` before committing. Stage intended paths only. Ask before publishing, destructive changes or spending money unless already authorized.
- Report what changed, tests and results, risks, unverified items and next steps in plain language. Never claim an integration works from documentation alone.
