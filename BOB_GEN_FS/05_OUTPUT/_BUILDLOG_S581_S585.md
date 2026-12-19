# Build Log -- S581 to S585 (LMS family)
[2026-12-19 08:49:57] START  S581 SGM733-Business-Rules-Wiki.md
[2026-12-19 08:56:24] DONE   S581 SGM733-Business-Rules-Wiki.md
[2026-12-19 08:56:24] START  S581 SGM733-User-Stories.md
[2026-12-19 08:57:54] DONE   S581 SGM733-User-Stories.md
[2026-12-19 08:57:54] START  S581 SGM733-ERD.md
[2026-12-19 08:59:01] DONE   S581 SGM733-ERD.md
[2026-12-19 08:59:01] START  S581 SGM733-Complete-Functional-Specification.md
[2026-12-19 09:04:38] DONE   S581 SGM733-Complete-Functional-Specification.md
[2026-12-19 09:04:38] START  S582 SGM735-Business-Rules-Wiki.md
[2026-12-19 10:31:40] DONE   S582 SGM735-Business-Rules-Wiki.md
[2026-12-19 10:31:40] START  S582 SGM735-User-Stories.md
[2026-12-19 10:32:56] DONE   S582 SGM735-User-Stories.md
[2026-12-19 10:32:56] START  S582 SGM735-ERD.md
[2026-12-19 10:33:50] DONE   S582 SGM735-ERD.md
[2026-12-19 10:33:50] START  S582 SGM735-Complete-Functional-Specification.md
[2026-12-19 16:15:25] DONE   S582 SGM735-Complete-Functional-Specification.md
[2026-12-19 16:15:25] START  S583 SLM500-Business-Rules-Wiki.md
[2026-12-19 17:46:39] DONE   S583 SLM500-Business-Rules-Wiki.md
[2026-12-19 17:46:39] START  S583 SLM500-User-Stories.md
[2026-12-19 17:48:03] DONE   S583 SLM500-User-Stories.md
[2026-12-19 17:48:03] START  S583 SLM500-ERD.md
[2026-12-19 17:49:27] DONE   S583 SLM500-ERD.md
[2026-12-19 17:49:28] START  S583 SLM500-Complete-Functional-Specification.md
[2026-12-19 18:02:01] DONE   S583 SLM500-Complete-Functional-Specification.md
[2026-12-19 18:02:01] START  S584 SGM734-Business-Rules-Wiki.md
[2026-12-19 18:16:27] DONE   S584 SGM734-Business-Rules-Wiki.md
[2026-12-19 18:16:27] START  S584 SGM734-User-Stories.md
[2026-12-19 18:20:48] DONE   S584 SGM734-User-Stories.md
[2026-12-19 18:20:48] START  S584 SGM734-ERD.md
[2026-12-19 18:22:13] DONE   S584 SGM734-ERD.md
[2026-12-19 18:22:13] START  S584 SGM734-Complete-Functional-Specification.md
[2026-12-19 18:36:01] DONE   S584 SGM734-Complete-Functional-Specification.md
[2026-12-19 18:36:01] START  S585 SGM737-Business-Rules-Wiki.md
[2026-12-19 18:38:05] DONE   S585 SGM737-Business-Rules-Wiki.md
[2026-12-19 18:38:05] START  S585 SGM737-User-Stories.md
[2026-12-19 20:25:01] DONE   S585 SGM737-User-Stories.md
[2026-12-19 20:25:01] START  S585 SGM737-ERD.md
[2026-12-19 20:26:10] DONE   S585 SGM737-ERD.md
[2026-12-19 20:26:10] START  S585 SGM737-Complete-Functional-Specification.md
[2026-12-19 20:30:15] DONE   S585 SGM737-Complete-Functional-Specification.md

---

## 8. Batch Report -- S581 to S585

### 8.1 Deliverables Summary

All 20 Markdown deliverables (4 per module) are complete. Markdown only; mermaid source
blocks in-document; no .docx, no rendered images, no live AS/400 access used.

| S No | Module | BR Wiki (bytes) | User Stories (bytes) | ERD (bytes) | Functional Spec (bytes) | Auth Pattern | Top Findings | Not-Found Dependencies |
|---|---|---|---|---|---|---|---|---|
| S581 | LMS Course Unit ID Enquiry (SGM733) | 18,863 | 9,984 | 6,892 | 42,238 | None in CLP (no SGM580/GETUSR); menu + IBM i object authority | Dual enquiry/selection mode (flag 'I'); status filter defaults to Active; SETLL browse of SLMCCT; 15-row subfile; TBLF04 partition SZSTSF; no error messages | None (selection-mode calling maintenance program not staged) |
| S582 | LMS Course Unit Book Enquiry (SGM735) | 20,723 | 10,799 | 6,907 | 45,416 | None in CLP (no SGM580/GETUSR); menu + IBM i object authority | Detail must 4-field exact match (blueprint + status + start month + book number) because book records share an LMS Course Unit ID; selection mode returns ID + book number to caller; near-identical to SGM733 | None (selection-mode calling maintenance program not staged) |
| S583 | LMS Active Student Listing (SLM500) | 20,554 | 10,850 | 5,737 | 43,122 | SGM580 called from SLM500CL: group 'SCH', MINLVL=1, PRGNM='SLM500' | 11 validation rules over 7-message ERR table; submits SLM501JQ as background (optionally deferred) job; job queue from system option 8228 via MENU16; screen label 'Adm Fee Listing' inherited from another module; CF02 defined but unhandled | SLM501JQ (batch report program) |
| S584 | Print LMS Course Unit List (SGM734) | 16,340 | 6,952 | 5,569 | 35,992 | None -- no CLP staged; menu calls SBMPGM driver; no auth call in staged entry point | Full unfiltered SLMCCT dump (SETLL *LOVAL), 6 attributes per line, codes printed as-is; report O-spec and printer file not staged | SGM734RP (printer file definition); SLMCCT PF |
| S585 | Print LMS Course Unit Book List (SGM737) | 19,077 | 7,812 | 7,590 | 41,759 | None -- no CLP staged; menu calls SBMPGM driver; no auth call in staged entry point | Full unfiltered SLMCCBL1 dump with per-record SLMCCT description chain (blank on miss); reads report file SLMCCBL1, NOT the SLMCCB register used by SGM735; distinct program from SGM734 (64 vs 62 lines, own printer file SGM737RP) | SLMCCBL1 (file definition); SGM737RP (printer file definition); SLMCCT PF |

Output locations:
- 05_OUTPUT\01_Music_School_Administration\581_LMS_Course_Unit_ID_Enquiry\SGM733\
- 05_OUTPUT\01_Music_School_Administration\582_LMS_Course_Unit_Book_Enquiry\SGM735\
- 05_OUTPUT\01_Music_School_Administration\583_LMS_Active_Student_Listing\SLM500\
- 05_OUTPUT\01_Music_School_Administration\584_Print_LMS_Course_Unit_List\SGM734\
- 05_OUTPUT\01_Music_School_Administration\585_Print_LMS_Course_Unit_Book_List\SGM737\

Each module folder contains: {PROG}-Business-Rules-Wiki.md, {PROG}-User-Stories.md,
{PROG}-ERD.md, {PROG}-Complete-Functional-Specification.md (FS sections 8/9/9A embed the
full business rules, user stories, and ERD -- not pointers).

### 8.2 Per-Document Durations (from START/DONE log lines above)

| Module | File | Start | Done | Duration |
|---|---|---|---|---|
| S581 | SGM733-Business-Rules-Wiki.md | 08:49:57 | 08:56:24 | 6m 27s |
| S581 | SGM733-User-Stories.md | 08:56:24 | 08:57:54 | 1m 30s |
| S581 | SGM733-ERD.md | 08:57:54 | 08:59:01 | 1m 07s |
| S581 | SGM733-Complete-Functional-Specification.md | 08:59:01 | 09:04:38 | 5m 37s |
| S582 | SGM735-Business-Rules-Wiki.md | 09:04:38 | 10:31:40 | 1h 27m 02s (connection retries) |
| S582 | SGM735-User-Stories.md | 10:31:40 | 10:32:56 | 1m 16s |
| S582 | SGM735-ERD.md | 10:32:56 | 10:33:50 | 0m 54s |
| S582 | SGM735-Complete-Functional-Specification.md | 10:33:50 | 16:15:25 | 5h 41m 35s (connection retries) |
| S583 | SLM500-Business-Rules-Wiki.md | 16:15:25 | 17:46:39 | 1h 31m 14s (connection retries) |
| S583 | SLM500-User-Stories.md | 17:46:39 | 17:48:03 | 1m 24s |
| S583 | SLM500-ERD.md | 17:48:03 | 17:49:27 | 1m 24s |
| S583 | SLM500-Complete-Functional-Specification.md | 17:49:28 | 18:02:01 | 12m 33s |
| S584 | SGM734-Business-Rules-Wiki.md | 18:02:01 | 18:16:27 | 14m 26s |
| S584 | SGM734-User-Stories.md | 18:16:27 | 18:20:48 | 4m 21s |
| S584 | SGM734-ERD.md | 18:20:48 | 18:22:13 | 1m 25s |
| S584 | SGM734-Complete-Functional-Specification.md | 18:22:13 | 18:36:01 | 13m 48s |
| S585 | SGM737-Business-Rules-Wiki.md | 18:36:01 | 18:38:05 | 2m 04s |
| S585 | SGM737-User-Stories.md | 18:38:05 | 20:25:01 | 1h 46m 56s (server restart) |
| S585 | SGM737-ERD.md | 20:25:01 | 20:26:10 | 1m 09s |
| S585 | SGM737-Complete-Functional-Specification.md | 20:26:10 | 20:30:15 | 4m 05s |

Note: durations marked with connection retries / server restart include idle time lost
to ECONNRESET write failures and one server restart; they are not continuous working
time.

### 8.3 Batch Total

- First START: 2026-12-19 08:49:57 (S581 SGM733-Business-Rules-Wiki.md)
- Last DONE: 2026-12-19 20:30:15 (S585 SGM737-Complete-Functional-Specification.md)
- Total elapsed: 11h 40m 18s (including connection-retry and restart gaps)

### 8.4 Missing-Source Summary

| Item | Status | Affected Modules |
|---|---|---|
| SLM501JQ (batch report program) | Not found -- not staged | S583 (report content, selection, Excel/email mechanism undocumented) |
| SGM734RP (printer file definition) | Not found -- not staged | S584 (printed layout) |
| Report O-spec section (WRITEHEADER/WRITEDETAIL/WRITEFOOTER) | Not present in staged SGM734.rpg | S584 (printed layout) |
| SGM737RP (printer file definition) | Not found -- not staged | S585 (printed layout) |
| Report O-spec section (WRITEHEADER/WRITEDETAIL/WRITEFOOTER) | Not present in staged SGM737.rpg | S585 (printed layout) |
| SLMCCBL1 (book report file definition) | Not found -- not staged | S585 (exact report population and key structure) |
| PF definitions (SLMCCT, SLMCCB, SLMCCT via SCHUSR, MENUCTL, OPTIONX, SCHUSR) | Not staged in module folders | S581-S585 (field types inferred from RPG/DSPF usage and flagged) |
| Selection-mode calling maintenance programs | Not staged | S581, S582 (caller screens/behaviour) |
| Menu option numbers | Not present in staged source | S581-S585 |

All unprovable areas are marked "Unable to determine from source code." in the
documents; no business logic was guessed.

### 8.5 Compliance Notes

- S584/S585 (SBMPGM-driven, no CLP): documented as having no auth program call in the
  staged entry point; access attributed to the calling menu + IBM i object authority.
  No auth program was assumed.
- S585 was written from its own staged source (SGM737.rpg, 64 lines) and is NOT a copy
  of S584: different data source (SLMCCBL1 vs SLMCCT), an added SLMCCT description chain,
  different working fields, different printer file (SGM737RP), different creation date
  (13/08/2026 vs 12/08/2026).
- S583 is the only module with an in-module auth gate (SGM580 from SLM500CL).
- ASCII-only document text; mermaid source blocks included in the BR wiki (process flow),
  ERD (erDiagram), and FS (figs 1-3); no `?` or `( )` in mermaid node labels.

*End of build log -- S581 to S585 batch complete.*
