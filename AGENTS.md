# Project priorities

Contrapp is a Flutter application used to prepare maintenance contracts for Picquette. It stores commercial data and generates contractual PDFs. Prioritize saved-data compatibility, correct totals, predictable Markdown templates, and visually correct PDFs.

Apply KISS. Prefer explicit, readable code over speculative reuse, premature optimization, or architecture introduced only for style. Make the smallest focused change that solves the requested problem.

## Existing architecture to preserve

- `lib/main.dart` starts the app, loads data, and declares routes.
- `lib/pages/` owns route-level orchestration; `lib/skeleton/` composes major page sections.
- `lib/common_tiles/` contains reusable UI without feature-specific business logic; `lib/specific_tiles/` contains feature UI and delegates persistence and calculations.
- `lib/object/` owns domain models, serialization, and pure business logic.
- `lib/main_helpers/contract_state.dart` owns shared contract state, defaults, and normalization. `contract_storage.dart` owns persistence, paths, and recent-contract history.
- `lib/pdf/` separates template parsing/validation, PDF context/assets/styles, rendering, and user-facing PDF errors. `lib/create_pdf.dart` only orchestrates generation.
- `saved_value_picker.dart` is the canonical configurable-list picker for contractor addresses, durations, and signers. Do not create a specialized duplicate without a concrete functional difference.

Do not introduce new global state, a generic manager, or shared infrastructure unless it has a clearly project-wide responsibility. Move code into shared infrastructure only after it has real consumers in multiple areas.

## Sources of truth

- `variablesContrat` is the current shared contract state. Widgets must not become a second source for prices, calendar data, or persisted values.
- Keep contract calculations, VAT, complement coefficients, and defaults in one canonical owner. Do not duplicate them in widgets, Markdown templates, renderers, or tests.
- `template.md` at the application root is the editable template used first at runtime. `assets/template.md` is the bundled fallback; keep it compatible when changing built-in template syntax or commands.
- `pdf_template_parser.dart` owns template syntax, aliases, and validation; `pdf_template_context.dart` prepares data, styles, assets, and themes; `pdf_template_renderer.dart` owns PDF widget layout.
- Keep PDF layout and style values near their owning renderer. Centralize a value only when it is genuinely shared branding or behavior.

## Persistence and user files

- `.contrapp` stores application configuration and catalogs. `.cntrt` stores a contract that can be reopened and edited.
- A saved contract is stored in `Contrat/<client>/<contract>.cntrt`; its PDF and CGV are stored in `Contrat/<client>/<contract>/<contract>.pdf`.
- The CGV file is found at the application root from a filename containing `cgv`.
- For persisted data changes, add defaults and normalization for missing or legacy values. Do not rename or remove persisted keys without an explicit migration.
- Keep `toJson`, `fromJson`, normalization, and initial state consistent. Add or update a focused legacy-data test for persistence changes.
- `ReleaseV1.8/` is the latest build artifact: do not modify it during normal development. Update it only as part of producing a build.

## Contract and PDF changes

- Treat contract data, pricing, and template commands as human-facing interfaces: changes must remain easy to locate and understand.
- Do not hard-code commercial data in PDF layout code when it has a domain owner.
- When a PDF layout, template, or generated asset changes, verify the generated document visually as well as structurally.
- Keep parsing and error reporting out of action buttons and widgets.

## Code and comments

- Use existing naming and file-layout conventions. Keep user-facing application and contract text in French unless the surrounding feature establishes another language.
- Add short French comments for non-obvious blocks: explain intent, invariants, compatibility behavior, or a calculation relationship. Do not merely paraphrase code.
- Preserve useful comments and update them when behavior changes. Comment regular cohesive blocks when that helps a developer follow the flow, especially persistence, pricing, calendar synchronization, and PDF layout logic.
- Keep business logic out of widgets when practical. Avoid broad renames and unrelated refactors.
- Do not add dependencies without asking first. Use Windows PowerShell commands only.

## Validation

- Run the focused test matching the change: `test/main_logic_test.dart` for totals, persistence, paths, and history; `test/integration/contract_loading_integration_test.dart` for `.cntrt` compatibility; `test/integration/pdf_generation_integration_test.dart` for PDF generation; relevant widget tests for UI changes.
- For PDF changes, use the optional `CONTRAPP_PDF_PREVIEW` output when useful and inspect the affected pages visually.
- Run `flutter analyze` and relevant tests before handoff. Report anything that could not be tested.

## Scope and reporting

- Do not refactor unrelated files or change user data and generated contract artifacts unless the request requires it.
- Preserve compatibility with existing `.contrapp` and `.cntrt` files.
- Report the reason for a technical change, its canonical owner when relevant, and any manually tunable or non-obvious derived behavior.
