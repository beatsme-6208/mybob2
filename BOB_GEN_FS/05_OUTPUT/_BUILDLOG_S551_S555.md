[2026-12-19 08:51:54] START  S551 SST867-Business-Rules-Wiki.md
[2026-12-19 08:58:22] DONE   S551 SST867-Business-Rules-Wiki.md
[2026-12-19 09:03:35] START  S551 SST867-User-Stories.md
[2026-12-19 09:04:36] DONE   S551 SST867-User-Stories.md
[2026-12-19 09:04:36] START  S551 SST867-ERD.md
[2026-12-19 10:28:49] DONE   S551 SST867-ERD.md
[2026-12-19 10:28:49] START  S551 SST867-Complete-Functional-Specification.md
[2026-12-19 10:32:47] DONE   S551 SST867-Complete-Functional-Specification.md
[2026-12-19 10:32:47] START  S552 SST567-Business-Rules-Wiki.md
[2026-12-19 11:02:49] DONE   S552 SST567-Business-Rules-Wiki.md
[2026-12-19 11:02:49] START  S552 SST567-User-Stories.md
[2026-12-19 11:03:37] DONE   S552 SST567-User-Stories.md
[2026-12-19 11:03:37] START  S552 SST567-ERD.md
[2026-12-19 11:04:54] DONE   S552 SST567-ERD.md
[2026-12-19 11:04:54] START  S552 SST567-Complete-Functional-Specification.md
[2026-12-19 17:52:13] DONE   S552 SST567-Complete-Functional-Specification.md
[2026-12-19 17:52:13] START  S553 SST965-Business-Rules-Wiki.md
[2026-12-19 17:58:09] DONE   S553 SST965-Business-Rules-Wiki.md
[2026-12-19 17:58:09] START  S553 SST965-User-Stories.md
[2026-12-19 17:59:05] DONE   S553 SST965-User-Stories.md
[2026-12-19 17:59:05] START  S553 SST965-ERD.md
[2026-12-19 18:00:21] DONE   S553 SST965-ERD.md
[2026-12-19 18:00:21] START  S553 SST965-Complete-Functional-Specification.md
[2026-12-19 18:20:57] DONE   S553 SST965-Complete-Functional-Specification.md
[2026-12-19 18:20:57] START  S554 SGM685-Business-Rules-Wiki.md
[2026-12-19 18:29:25] DONE   S554 SGM685-Business-Rules-Wiki.md
[2026-12-19 18:29:25] START  S554 SGM685-User-Stories.md
[2026-12-19 18:30:07] DONE   S554 SGM685-User-Stories.md
[2026-12-19 18:30:07] START  S554 SGM685-ERD.md
[2026-12-19 18:30:54] DONE   S554 SGM685-ERD.md
[2026-12-19 18:30:54] START  S554 SGM685-Complete-Functional-Specification.md
[2026-12-19 18:35:22] DONE   S554 SGM685-Complete-Functional-Specification.md
[2026-12-19 18:35:22] START  S555 SFC667-Business-Rules-Wiki.md
[2026-12-19 20:24:07] DONE   S555 SFC667-Business-Rules-Wiki.md
[2026-12-19 20:24:07] START  S555 SFC667-User-Stories.md
[2026-12-19 20:25:00] DONE   S555 SFC667-User-Stories.md
[2026-12-19 20:25:00] START  S555 SFC667-ERD.md
[2026-12-19 20:26:25] DONE   S555 SFC667-ERD.md
[2026-12-19 20:26:25] START  S555 SFC667-Complete-Functional-Specification.md
[2026-12-19 20:29:29] DONE   S555 SFC667-Complete-Functional-Specification.md

---

## Section 8 -- Batch Completion Report (S551-S555)

Generated: 2026-12-19 (local). All 20 Markdown deliverables written; build log START/DONE
lines complete for every file.

### 8.1 Per-Module Summary

| S No. | Module | Primary | BRW (B) | US (B) | ERD (B) | FS (B) | Auth pattern | Top findings | Not-found deps |
|---|---|---|---|---|---|---|---|---|---|
| S551 | New Intake Report Fr Student Class | SST867 | 20832 | 5705 | 8466 | 26435 | No SGM580/GETUSR in staged entry point; menu + object authority. SGM527 store authorisation COMMENTED OUT (29022), leaving an orphaned OUTCDA block | 12-month span cap via SUB 88 adjustment; OPNQRYF on SSTMTM (SSMCSD range, start not equal end); job NWI_RPT, MSGJOBQ NWI_INTAKE; reports SST870/SST871 on sorted WRKSSN/WRKSCN | SST872, SST869, SST870, SST871, their printer files; MBRGET/ADDMBR/ZAPMBR (utils staged in _SUBPROGRAMS only) |
| S552 | Intake Rpt By Student Cls Crt Date | SST567 | 18085 | 5665 | 6704 | 24648 | No SGM580/GETUSR in staged entry point; menu + object authority. SGM527 store authorisation ACTIVE on panel | 271117 amendment: batch filters (creation-date upper bound, start-date range, SMTETX matching) and REP2 path (SST570R2, error 21) commented out in SST568/JQ; extraction = forward walk of SSTMTML5 from SETLL WFRDT; MSGJOBQ INTAKE_RPT | SST569, SST570, printer files SST570RP/SST570R2 (OVRPRTF params only); MBRGET/ADDMBR/ZAPMBR |
| S553 | Intake Rpt By StudentCls Comm.Mth | SST965 | 17002 | 5383 | 7040 | 24341 | No SGM580/GETUSR in staged entry point; menu + object authority. SGM527 store authorisation ACTIVE (error 14 numbering, unlike S551's 15) | No 12-month span cap; OPNQRYF on SGMCLS (SCLASD range from YYYYMM * 100 +/- 01/31); per-class SETLL SSTMTML2 keeping entry types 11/12/22 ("NWI, RJN & COV"); job SST966JQ, MSGJOBQ SST966JQ; dual live printers SST967RP (180 CPI12) / SST967R2 (132 CPI10) | SST968, SST967, printer files SST967RP/SST967R2 (OVRPRTF params only); MBRGET/ADDMBR/ZAPMBR |
| S554 | Music School Enquiry | SGM685 | 10254 | 3533 | 4122 | 15075 | NO CLP staged; no auth program call in staged entry point SGM685; menu + object authority | Read-only enquiry; subfile = forward read of TBLSTR kept only where TBLSTX.STBSCI = 'Y'; detail via DAT512 (STSCEN/STSDAT) + DAT507; no error table defined; "Roll Keys to Page" legend with no ROLLUP handling; bank account (STBACT) exposed on detail screen | TBLSTX DDS; calling chain (no CLP) |
| S555 | Licenses/Satellite School Enquiry | SFC667 | 13646 | 5211 | 5966 | 21562 | SFC667CL calls panel with 999/999 defaults, no auth program; menu + object authority; per-user data filter via SFRUAL (user number from MENUPRF + franchise id, 010318) | Browse-all (999/999) vs select mode (specific franchise, X passes selection back via params); 290115 licensee 1-99 / community club 100-199 range logic fully commented out (dead code); detail enriches from SFCMST + SCHUSR with DAT507 dates | SFCSTR, SFCMST, SFRUAL, SCHUSR DDS (layouts from RPG usage only) |

### 8.2 Per-Document Durations (from log START/DONE timestamps)

| Module | BRW | US | ERD | FS |
|---|---|---|---|---|
| S551 | 6m 28s | 1m 01s | 1h 24m 13s | 3m 58s |
| S552 | 30m 02s | 0m 48s | 1m 17s | 6h 47m 19s (includes ECONNRESET pause) |
| S553 | 5m 56s | 0m 56s | 1m 16s | 20m 36s |
| S554 | 8m 28s | 0m 42s | 0m 47s | 4m 28s |
| S555 | 1h 48m 45s (includes server restart) | 0m 53s | 1m 25s | 3m 04s |

Batch total (wall clock, first START 08:51:54 to last DONE 20:29:29): 11h 37m 35s,
including two long interruptions (ECONNRESET between S552 ERD and S552 FS; server
restart during S555 BRW). Active working time estimate excluding those two gaps:
approximately 3h 20m.

### 8.3 Missing-Source Summary (affects all 5 modules)

- Batch report programs Not found in staging: SST872, SST869, SST870, SST871 (S551);
  SST569, SST570 (S552); SST968, SST967 (S553). Report page layouts: Unable to
  determine from source code.
- Printer file DDS Not found: SST570RP/SST570R2, SST967RP/SST967R2 and the S551
  report printers; only OVRPRTF geometry parameters are evidenced.
- CLP utilities MBRGET, ADDMBR, ZAPMBR: program sources Not found; staged copies
  exist in 01_SOURCE_FILE\_SUBPROGRAMS as reference utilities.
- DDS Not found: TBLSTX (S554), SFCSTR/SFCMST/SFRUAL/SCHUSR (S555), SGMCLS/SGMCCU/
  SGMCCT/SCHUAL (S551-S553, fields documented from RPG usage), enriched work file
  layouts of the S552/S553 batch chains.
- Staged and available: SST632, SST633, SGM525, SGM527, SGM525/DAT505/DAT506/DAT507/
  DAT508/DATGET/DATCHG/IDATE/DATE10, DAT512 (S554), MENU16, MSGJOBQ, MENUCTL,
  MENUPRF, TBLSTR, SSTMTM, SSTMTML2.
- S554 has no CLP staged; invocation path and any parameter passing: Unable to
  determine from source code.

### 8.4 Notes

- Markdown-only build per batch instructions: no .docx, no .jpg, no mermaid.ink,
  no web access, no live AS/400 access. Mermaid flowchart TD / erDiagram blocks are
  embedded in each doc for separate rendering.
- ASCII-only text; no '?' in diagram labels; ERD entities use UPPER_SNAKE business
  terms.
- S552 FS section 8/9/9A and all other FS sections 8/9/9A carry the FULL business
  rules, user stories and ERD content (no summary pointers).
- One duplicate S555 log pair (20:25:18) was removed as a retry artifact; durations
  above use the cleaned log.
