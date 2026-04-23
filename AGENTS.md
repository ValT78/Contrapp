# AGENTS.md

## Project
Contrapp is a Flutter application used to prepare maintenance contracts for Picquette.

The app lets the user enter client/company information, select equipment, machines and operations, configure visits, attach images, add complementary information, then generate a PDF contract from a Markdown template.

## Core Concepts
- `.contrapp` stores persistent application data between sessions.
- `.cntrt` stores one contract so it can be reopened and edited.
- `assets/template.md` is the source template used to generate the PDF.
- Generated contracts are saved in the `Contrat/` folder.
- The app currently relies on shared/global contract state, mostly exposed through `main_helpers`.

## Code Organization
- `lib/main.dart` = app entry point, routes, startup loading.
- `lib/pages/` = route-level pages.
- `lib/skeleton/` = larger page sections and composed widgets.
- `lib/common_tiles/` = reusable UI widgets.
- `lib/specific_tiles/` = feature-specific UI widgets.
- `lib/object/` = domain models and pure domain logic.
- `lib/main_helpers/` = contract state, persistence, totals, dialogs and orchestration helpers.
- `lib/pdf/` + `lib/create_pdf.dart` = PDF generation pipeline.

## Main Domain Areas
- Equipment catalog and selected equipment.
- Machines and operations.
- Visit calendar.
- Contract totals and pricing.
- Attachments/images.
- Annexes and complement/options pricing.
- PDF template parsing and rendering.

## Development Rules
- Use Windows PowerShell commands only.
- Prefer minimal, focused diffs.
- Do not refactor unrelated files.
- Do not add dependencies without asking first.
- Keep business logic out of widgets when practical.
- Preserve compatibility with existing `.contrapp` and `.cntrt` files when changing saved data.
- Add/update focused tests when changing business logic, persistence, calendar behavior, pricing, or PDF generation.
- Explain why a technical change is made and how it works.

## Commands
- Run app: `flutter run`
- Analyze: `flutter analyze`
- Tests: `flutter test`
- Run one test file: `flutter test test\main_logic_test.dart`
- File-to-file diff outside a Git worktree: `git diff --no-index path1 path2`

If a command fails because of PowerShell syntax, find the correct syntax and add it here.

## Done When
- Code compiles.
- Relevant tests pass.
- `flutter analyze` passes, or remaining issues are explained.
- Changes stay within the requested scope.