# AGENTS.md

This file provides guidance to agents when working with code in this repository.

## Documentation Context — Non-Obvious Facts

**`BOB_WORKFLOW.md` output paths are outdated.** It says `05_OUTPUT\docx\` and `05_OUTPUT\diagrams\` — but the actual convention (from Session 3 onwards) is per-module subfolders: `05_OUTPUT\01_Music_School_Administration\{NN}_{Module}\{PRIMARY}\diagrams\` etc.

**`01_SOURCE_FILE\` and `02_LIBRARY\` folders are for the original python pipeline** — not used in live-AS400 sessions. Source is retrieved directly via `read_member` from BIBASSRC on the live IBM i connection.

**`01_SOURCE_FILE\_SUBPROGRAMS\`** is a new shared folder (created Session 15) holding 78 sub-program source files. Most are 3-line placeholder stubs — only 4 have full source content saved (SGM504, SGM505, SGM549, SGM612). All others must be retrieved live via `read_member`.

**`YAMAHA_MODULE_REFERENCE.md` is in the workspace root** (not in `00_PROMPTS\`). This is the canonical list of all 52 modules and their primary programs — read this to identify what has been done and what comes next.

**`GENERATION_HANDOVER.md`** is the second most authoritative state file (after `prompts_to_remember.txt`). It tracks source batches (1-5 all COMPLETE — 39 modules staged), known gaps, and next steps. The "last updated" header still says "end of Batch 4" — ignore that; Batch 5 is confirmed complete per session notes.

**`prompts_to_remember.txt`** is the live session context file. It contains the actual completed module list, confirmed bugs, and next actions. It is more authoritative than AGENTS.md for current state.

**Business Rules Wiki naming convention:** `.md` files use hyphens (`{MODULE}-Business-Rules-Wiki.md`) but `.docx` files use underscores (`{MODULE}_Business_Rules_Wiki.docx`). Both are required since Session 9.

**OPM RPG is not ILE RPG.** All source in BIBASSRC/SCSRC is OPM (Original Program Model) — no modules, no service programs, no binding directory, no procedures. Only subroutines (BEGSR/ENDSR). The `rpg-opm-understanding` skill (not `rpg-primer-basics`) applies.

**Column 7 `*` rule:** A line is a comment ONLY when `*` appears in column 7. Patterns like `BO***C` in a fixed-format RPG listing have `B`,`O`,`*`,`*`,`*` in columns 1-5 (sequence area) and `C` in column 6 — these are ACTIVE calculation lines, not comments.

**v2 Business View standard:** From Session 14 onwards, new documents use `00_PROMPTS\BUSINESS_VIEW_PROMPT.md`. Titles are menu option names (e.g. "Course Base Administration") — not program IDs. No RPG technical terms in prose.

**SGM664CL auth quirk:** SGM664CL passes `PRGNM='SWS556'` (not `'SGM664'`) to SGM580 — this is intentional, not a source error.

**Auth is not always SGM580.** The IU family (SGM672CL, SGM674CL, SGM679CL, SST920CL, SST923CL, SST926CL, SST929CL, SST930CL) use `GETUSR` with `USRGRP=EDU` or `USRGRP=SCH`. Always read the CLP — do not assume auth program.

**Known documentation gaps (as of Session 15):**
- Module 05b (SGM535): `SGM535-Business-Rules-Wiki.md` is MISSING (only `.docx` exists)
- Module 02 (SPM577): ALL deliverables missing — no output folder in this workspace
