# AI Agent Instructions for FitLife Hub

## Scope and starting point

- These instructions apply to the entire `FitLife_Hub` repository. This is the Advanced Database course project; do not confuse it with Huy's other coursework projects.
- Read [HANDOFF.md](HANDOFF.md) for the handoff state, then read the relevant report sections and inspect the actual files before editing. HANDOFF is a dated snapshot, not a replacement for source documents.
- Work from the repository root. If the chat opens in the parent `project` directory, paths in these instructions are still relative to `FitLife_Hub/`.
- Huy is a second-year IT student. Explain the evidence, assumptions, trade-offs, and limitations clearly so the team can understand and defend its design. Use simple explanations and avoid unsupported claims.
- Project deliverables are written in Vietnamese with diacritics; preserve existing table names, column names, and business-rule codes. Follow the user's requested language in conversation.

## Explanation and analysis style

- As requested by Huy on 05/11/2026, explanations and analysis must be clear and concise for both the person doing the work and readers who are not directly involved.
- State the main point first. Use simple words, short sentences, and brief definitions of necessary terms. Avoid rambling, repetition, and technical detail that does not help answer the question.
- When explaining a task, identify the owner, work, main step order, deliverables, and completion criteria. Include dependencies, BR/RB codes, or examples only when they help the reader act correctly or Huy requests them.
- Retain important evidence, assumptions, and limitations. When Huy requests a complete analysis, divide it into short, easy-to-find sections. If Huy wants to copy and paste, provide the content directly in chat; create or edit files only when requested or needed for the assigned task.

## Sources and priority

- The user's latest instructions and corrections take priority for working methods and team decisions.
- The [working report](docs/bao-cao/Bao_Cao_Template_FitLife_Hub.md) is the primary source for the current design and business rules. Despite `Template` in its name, this is the report the team is actively completing.
- The [business specification](docs/dac-ta/Dac_Ta_Nghiep_Vu_FitLife_Hub.md) provides detailed flows, exceptions, frequency formulas, and context. Where it differs from the report, do not revert the report to the specification's older approach.
- The [Phase 1 plan](docs/quan-ly/ke-hoach/Ke_Hoach_Do_An_CSDLNC_FitLife_Hub_v2.md) provides milestones, assignments, review practices, and assumptions not superseded by the report. A plan does not prove completion.
- [README](README.md) is an introduction; some descriptions of structure and progress may be outdated.
- The [official assignment](docs/bao-cao/template/2627-CSDLNC-DA.CLC.pdf) defines course requirements. Distinguish mandatory requirements from team assumptions or extensions. If the report differs from the assignment, identify the difference for review; do not assume the instructor has approved everything in the report.
- [Tham_Khao.md](docs/bao-cao/Tham_Khao.md) contains earlier AI drafts that may be wrong or outdated. Templates and previous cohorts' reports are references for structure and presentation, not authorities for FitLife Hub business rules.
- If report sections contradict each other, cite their locations, explain the impact, and propose a resolution. Do not silently select one approach and present it as an agreed decision.

## Report editing and AI draft rules

- When adding a new section to `Bao_Cao_Template_FitLife_Hub.md`, create only a scaffold: headings, brief instructions, empty tables, or suitable placeholders. Let team members complete it or Huy select material from `Tham_Khao.md`.
- By default, place fully drafted AI proposals in the corresponding section of `Tham_Khao.md`. If content already exists, edit the relevant area instead of duplicating it.
- Fill the report with complete content only when the user explicitly requests filling, copying, editing, or completing that section. Do not ask again when the request is specific.
- Do not delete or empty the team's existing work merely to turn the entire report into a template. Preserve content and existing changes outside the task scope.
- Do not automatically synchronize the entire specification, plan, and reference document after a report edit. Change only requested or necessary files and identify remaining inconsistencies.
- Distinguish proposed, documented in the report, team-confirmed, implemented, and tested states. Text in a file does not prove it has been reviewed or works correctly.
- Do not turn load assumptions, planned optimizations, sample results, or AI-written conclusions into the team's experimental findings.

## Official diagrams and repository copies

- Huy directly confirmed on 29/10/2026 that the official ERD and relational schema are on Google Drive.
- Repository `.drawio` files are copies provided for AI review or formatting when needed. Do not select an official version based on filename, modification date, or Git status.
- Clearly limit conclusions about local copies to those copies. Conclusions about official diagrams require access to the correct Drive file or the latest export supplied by Huy.
- Do not edit Drive, replace an official diagram, or synchronize both locations merely because a local copy was edited. Continue document work that does not depend on the Drive diagrams.
- `scripts/generate_drawio.py` generates a diagram from hard-coded data and overwrites `thiet-ke/erd/FitLife_Hub_ERD.drawio`. Do not run it to gather context or assume its output is the agreed design.

## Analysis and design conventions

- Use uppercase table names with underscores and the report's column names. Compare names, keys, types, NULL rules, and states precisely across sections. Do not bulk-normalize `SDT`/`Sdt` or rename columns without checking references.
- The report uses BR groups including `BR-MBR`, `BR-CHK`, `BR-PKG`, `BR-SPA`, `BR-PT`, `BR-SES`, `BR-INB`, `BR-REV`, `BR-GOAL`, `BR-BILL`, `BR-INV`, `BR-LOY`, `BR-ORG`, `BR-STAFF`, and `BR-REP`; RB groups are `RB-DOM`, `RB-ATT`, `RB-TUP`, and `RB-REL`.
- The older specification uses codes such as `BR2-01`, `RC2-01`, `E2-01`, and `BR-CN06-01`. Preserve codes in their source context; do not assume the two systems have an established mapping.
- Separate conceptual design, logical design, and proposed physical implementation. SQL examples in Markdown are not implemented scripts in `sql/`.
- For normalization, identify the full business-based functional dependencies and candidate keys. A single-column primary key does not automatically prove 2NF/3NF/BCNF; explain stored redundancy and derived attributes correctly.
- Each denormalization decision needs a problem-specific reason, data source, maintenance cost, consistency mechanism, and measurement criteria. Do not claim indexes or partitioning always improve performance without measurements.
- Predicate formulas, SQL statements, and influence tables must use attributes that exist in the schema. Distinguish transaction preconditions from post-transaction data invariants.
- Frequencies need formulas, units, branch/chain scope, and the source of assumptions. Distinguish request counts over time from concurrent sessions, and latency targets from measured results.
- The target DBMS is Microsoft SQL Server; the report currently specifies SQL Server 2022. Do not assume a database, edition, test machine, or application framework has been configured.

## Ownership and evidence

- Huy owns Members, Packages, Check-in, and Spa; Vỹ owns PT, Training Schedules, and InBody; Quyên owns Invoices, Retail, Inventory, and Loyalty; Mỹ owns Branches, Staff, and Reports.
- Reconcile shared entities across modules. Planned review pairs are Huy–Vỹ and Quyên–Mỹ; proposed changes to shared decisions should follow the team's Jira process.
- For physical-design Task 3, use Google Docs for assignments, progress, and review notes; keep detailed test descriptions in versioned Markdown alongside the SQL scripts. Huy confirmed this split on 08/11/2026. Do not add standalone preliminary-review note files to the repository.
- Team documents designate Jira as the progress-management tool. Do not invent task states, review outcomes, contributions, signatures, or completion percentages.
- The plan requires a four-column AI log: Task/Purpose, Prompt Input, Output, and Evaluation and Adjustments. When preparing log content, align members' actual evaluation with evidence; do not claim team confirmation without proof. Preserve the Vietnamese column labels in the project deliverable.

## Editing and verification workflow

- Before editing, inspect `git status` and relevant diffs. Preserve existing changes, including untracked files. Do not reset, clean, commit, push, or switch branches just to complete documentation work.
- Make small changes within scope. Do not build an application, generate data, run SQL, or edit diagrams for a documentation/context-only task.
- After testing or generating data, remove temporary and duplicate files created by the task. Keep the required scripts, handoff outputs, and verification evidence. Vỹ requested this cleanup on 23/11/2026.
- Web code uses only `web/frontend/` and `web/backend/`. Place each member's API under the corresponding `web/backend/src/modules/` directory and use the shared backend; do not create a separate backend folder for a task or member. Vỹ confirmed this structure on 23/11/2026.
- Use UTF-8 Markdown, file-relative links, and clear headings. When adding sections, check relevant links and the table of contents.
- For documentation changes, check paths, code fences, table/section counts, identifiers, and `git diff --check`. No application build/test command is established in the repository; do not invent test results.
- When decisions or progress change materially, update `HANDOFF.md` with the date, source, and actual status. Update durable rules in `AGENTS.md` only when working practices change.
- Finish by stating changed files, checks performed, remaining limitations, and an appropriate next step. Do not treat items needing review as new assignments from the user.
