# AGENTS.md

This file provides guidance to agents when working with code in this repository.

## Architectural Constraints — Non-Obvious Only

**OfficeCLI table creation is broken inside batch ops.** Tables added via `batch` always come out as 1x1. Architecture of every document section with a table MUST be: standalone `add` call -> separate `batch` for row fills. Plan for 2 tool calls per table, not 1.

**Table header cells require per-cell styling — not per-row.** Setting blue header style (`fill`/`bold`/`color`) on the row (`/body/tbl[N]/tr[1]`) is unsupported and errors. Every plan that builds a styled header row must loop over each `tc[M]` individually. Plan for N extra `set` calls per table header where N = column count.

**Image embed is always a 3-step operation:** (1) standalone `add image`, (2) wait for `paraId` in result, (3) separate batch to `set` width/height on the run + align on the paragraph. Any plan that embeds + resizes in one batch will fail silently (image embeds at default size with no error).

**mermaid.ink diagram size is bounded.** The base64-encoded Mermaid source must stay under ~950 characters. For complex diagrams (e.g. KSC502 with 12+ nodes), split into two diagrams or abbreviate node labels. Plan diagram scope before writing Mermaid syntax.

**Dependency availability is a 3-library search, not 1.** Planning must account for SCSRC, CTLSRC, and MMSRC in BIBASSRC. A program not found in SCSRC may still be available. Only mark "Not found" after all 3 are searched. This affects Appendix A completeness.

**Five deliverables are required per module** (from Session 9 onwards): Functional Spec DOCX, Business Rules Wiki DOCX + MD, User Stories DOCX, ERD DOCX. Any plan that produces fewer is incomplete. Standard diagram set is fig1-fig4 (process, component, call hierarchy, ERD).

**Source is on a live IBM i — network calls are real.** `read_member` calls go to a live AS/400. Plan for sequential reads; parallel `read_member` calls may be safe but reading large members (400+ lines) requires range parameters to stay efficient.

**Fixed-format RPG indicator tracing is non-linear.** Indicators like `*IN22` can be set by a DDS `CHANGE` keyword, by an RPG `SETON`, or implicitly by a `READ`/`CHAIN` operation result. Any plan to document conditional logic must trace ALL three paths before writing the analysis.

**v2 Business View is the current standard.** Plans must load `00_PROMPTS\BUSINESS_VIEW_PROMPT.md` before generating any new document. Documents that use program IDs as titles or include RPG indicator references in prose are non-compliant with the v2 standard.

**Source download state is tracked in `GENERATION_HANDOVER.md`.** Before planning a documentation run, check `GENERATION_HANDOVER.md` to confirm whether source files for the target module have already been downloaded. Batches 1-5 are COMPLETE — 39 modules have staged source in `01_SOURCE_FILE\` awaiting documentation.

**`01_SOURCE_FILE\_SUBPROGRAMS\` is mostly stubs.** This shared folder (created Session 15) holds 78 sub-program files. Only 4 have real content (SGM504, SGM505, SGM549, SGM612). Planning a documentation run must include a step to `read_member` live for each sub-program not in that confirmed list.

**Auth program varies by program family.** SGM580 is the standard school auth program, but the IU family (SGM672CL, SGM674CL, SGM679CL) uses `GETUSR` with `USRGRP=EDU, MINLVL=C`. Plans for IU modules must not assume SGM580-based auth flow.
