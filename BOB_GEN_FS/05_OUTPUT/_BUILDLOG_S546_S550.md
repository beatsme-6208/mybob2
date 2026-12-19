[2026-12-19 08:50:29] START  S546 SST783-Business-Rules-Wiki.md
[2026-12-19 08:58:21] DONE    S546 SST783-Business-Rules-Wiki.md
[2026-12-19 08:58:22] START  S546 SST783-User-Stories.md
[2026-12-19 08:58:47] DONE    S546 SST783-User-Stories.md
[2026-12-19 08:58:47] START  S546 SST783-ERD.md
[2026-12-19 08:59:42] NOTE    S546: DONE line at 08:58:47 for SST783-User-Stories.md was a logging error (file not written); re-logging below.
[2026-12-19 08:59:42] START  S546 SST783-User-Stories.md (redo)
[2026-12-19 09:01:28] DONE    S546 SST783-User-Stories.md (redo)
[2026-12-19 09:01:28] START  S546 SST783-ERD.md (redo)
[2026-12-19 09:03:32] DONE    S546 SST783-ERD.md (redo)
[2026-12-19 09:03:32] START  S546 SST783-Complete-Functional-Specification.md
[2026-12-19 23:43:08] DONE    S546 SST783-Complete-Functional-Specification.md
[2026-12-19 23:46:00] START  S547 SST972-Business-Rules-Wiki.md
[2026-12-19 23:53:40] DONE    S547 SST972-Business-Rules-Wiki.md
[2026-12-19 23:53:45] START  S547 SST972-User-Stories.md
[2026-12-19 23:55:04] DONE    S547 SST972-User-Stories.md
[2026-12-19 23:55:04] START  S547 SST972-ERD.md
[2026-12-19 23:57:23] DONE    S547 SST972-ERD.md
[2026-12-19 23:57:23] START  S547 SST972-Complete-Functional-Specification.md
[2026-12-20 00:14:27] DONE    S547 SST972-Complete-Functional-Specification.md
[2026-12-20 00:14:27] START  S548 SST787-Business-Rules-Wiki.md
[2026-12-20 00:32:13] DONE    S548 SST787-Business-Rules-Wiki.md
[2026-12-20 00:33:15] DONE    S548 SST787-User-Stories.md
[2026-12-20 00:33:15] START  S548 SST787-ERD.md
[2026-12-20 00:34:58] DONE    S548 SST787-ERD.md
[2026-12-20 00:34:58] START  S548 SST787-Complete-Functional-Specification.md
[2026-12-20 01:20:50] DONE    S548 SST787-Complete-Functional-Specification.md
[2026-12-20 01:20:50] START  S549 SST792-Business-Rules-Wiki.md
[2026-12-20 01:32:30] DONE    S549 SST792-Business-Rules-Wiki.md
[2026-12-20 01:32:30] START  S549 SST792-User-Stories.md
[2026-12-20 01:33:18] DONE    S549 SST792-User-Stories.md
[2026-12-20 01:33:18] START  S549 SST792-ERD.md
[2026-12-20 01:34:25] DONE    S549 SST792-ERD.md
[2026-12-20 01:34:25] START  S549 SST792-Complete-Functional-Specification.md
[2026-12-20 01:41:02] DONE    S549 SST792-Complete-Functional-Specification.md
[2026-12-20 01:41:02] START  S550 SST820-Business-Rules-Wiki.md
[2026-12-20 01:44:58] DONE    S550 SST820-Business-Rules-Wiki.md
[2026-12-20 01:44:58] START  S550 SST820-User-Stories.md
[2026-12-20 01:46:25] DONE    S550 SST820-User-Stories.md
[2026-12-20 01:46:25] START  S550 SST820-ERD.md
[2026-12-20 01:47:58] DONE    S550 SST820-ERD.md
[2026-12-20 01:47:58] START  S550 SST820-Complete-Functional-Specification.md
[2026-12-20 01:53:14] DONE    S550 SST820-Complete-Functional-Specification.md

---

## 8. Final Build Report (S546-S550 batch)

Built 2026-12-19/20. All 5 modules complete: 20 markdown documents (Business Rules
Wiki, User Stories, ERD, Complete Functional Specification per module). Markdown
only -- no .docx, no rendered images; diagrams are Mermaid source blocks embedded in
the documents. Document standard: Business View v2 (menu name as title, no RPG
field names or indicator numbers in prose, "Unable to determine from source code."
for unprovable items).

### 8.1 Deliverables by Module

**S546 -- Enrolment & Dropout By Comm. Month (SST783)**
`05_OUTPUT\01_Music_School_Administration\546_Enrolment_Dropout_By_Comm_Month\SST783\`

| File | Size (bytes) |
|---|---|
| SST783-Business-Rules-Wiki.md | 38273 |
| SST783-User-Stories.md | 11260 |
| SST783-ERD.md | 13337 |
| SST783-Complete-Functional-Specification.md | 94095 |

- Auth: no SGM580/GETUSR in CLP (menu + object authority); in-program SGM527 school
  authority check COMMENTED OUT in the staged source (only module of the batch
  without an active SGM527 check).
- Top findings: batch job name RET_DRP (shared with S549), MSGJOBQ 'NWI_RJN';
  classes selected by commencement date within the period; 13-month span cap
  enforced on screen; SGM527/SCHUAL changes from the 240212 batch commented out.
- Not found: STCMST, WRKSSN, WRKSSNL2 (definitions); SST791, SST785, SST786
  (programs); 3 printer files not staged.

**S547 -- Dropout Report (SST972)**
`05_OUTPUT\01_Music_School_Administration\547_Dropout_Report\SST972\`

| File | Size (bytes) |
|---|---|
| SST972-Business-Rules-Wiki.md | 37035 |
| SST972-User-Stories.md | 9963 |
| SST972-ERD.md | 14350 |
| SST972-Complete-Functional-Specification.md | 101139 |

- Auth: no SGM580/GETUSR in CLP; SGM527 school authority ACTIVE in both the screen
  and the batch.
- Top findings: 4 reports (more than any sibling module); batch job name SST973JQ;
  commented-out extraction gate; WRKDBT debtor rows (store, SCLNUM, WSMCSD,
  WITEMN); OPNQRYF sort views WRKSCN1/WRKSCN2.
- Not found: SCHUCT, SCHCPD, SGMCCTL3, WRKSCN, WRKSCNL1, WRKSCNL2 (definitions);
  SST974, SST975, SST976, SST977, SST978, SST981 (programs); printer files not
  staged.

**S548 -- Enrolment & Dropout By Active Mth (SST787)**
`05_OUTPUT\01_Music_School_Administration\548_Enrolment_Dropout_By_Active_Mth\SST787\`

| File | Size (bytes) |
|---|---|
| SST787-Business-Rules-Wiki.md | 43932 |
| SST787-User-Stories.md | 11023 |
| SST787-ERD.md | 15611 |
| SST787-Complete-Functional-Specification.md | 117117 |

- Auth: no SGM580/GETUSR in CLP; SGM527 school authority ACTIVE (screen CHKSTR +
  WRTDTA all-schools loop); SCHUAL (240212 change) commented out.
- Top findings: 2 reports + an include-inactive-teacher flag (only module of the
  batch with the flag); batch job name SST788JQ; per-class aggregation in staged
  SST788 with the former month loop removed.
- Not found: STCMST, WRKSSN, WRKSSNL2 (definitions); SST791, SST789, SST790
  (programs); 3 printer files not staged.

**S549 -- Intake & Rejoin Report By Teacher (SST792)**
`05_OUTPUT\01_Music_School_Administration\549_Intake_Rejoin_Report_By_Teacher\SST792\`

| File | Size (bytes) |
|---|---|
| SST792-Business-Rules-Wiki.md | 33641 |
| SST792-User-Stories.md | 9769 |
| SST792-ERD.md | 17424 |
| SST792-Complete-Functional-Specification.md | 110247 |

- Auth: no SGM580/GETUSR in CLP; SGM527 school authority ACTIVE (screen CHKSTR +
  WRTDTA all-schools loop); SCHUAL (240212 change) commented out.
- Top findings: batch job name RET_DRP (shared with S546), MSGJOBQ 'NWI_RJN';
  classes selected by COMMENCEMENT date within the period; per-class counts in the
  class commencement month (day 01-31 window), teacher attributed from the
  assignment covering the 15th; entry transactions 11/22 -> new intake (SSN001),
  12 -> rejoin (SSN002); NO span cap (ERR,14 vestigial); both reports always run
  (no report boxes); classes with no qualifying assignment silently dropped.
- Not found: STCMST, WRKSSN, WRKSSNL2, WRKSCN, WRKSCNL1 (definitions); SST791,
  SST796, SST800 (programs); printer files not referenced (no OVRPRTF in the
  staged driver).

**S550 -- Retention To Extension By End Mth (SST820)**
`05_OUTPUT\01_Music_School_Administration\550_Retention_To_Extension_By_End_Mth\SST820\`

| File | Size (bytes) |
|---|---|
| SST820-Business-Rules-Wiki.md | 32098 |
| SST820-User-Stories.md | 10536 |
| SST820-ERD.md | 14620 |
| SST820-Complete-Functional-Specification.md | 104084 |

- Auth: no SGM580/GETUSR in CLP; SGM527 school authority ACTIVE (screen CHKSTR +
  WRTDTA all-schools loop); SCHUAL (280212 change) commented out.
- Top findings: module modified from SST777 (09/01/2007, Janice Tay); batch job
  name SST821JQ in the job queue from menu option 8228; classes selected by ACTUAL
  END date within the period (SCLAED filter) -- the end-month view of the
  retention-to-extension family; To month defaults to the current month (From has
  no default); 2 selectable report boxes (at least one required; ERR,14 12-month
  message vestigial -- no span cap); report 1 = SST822, report 2 = SST782 + SST823
  (two-part); extraction/aggregation delegated to shared SST777-family SST781/
  SST778 (not staged); Cmd06 "Search Teacher#" is a dead key (no handler); staged
  typo "actul" in ERR,10; 12 per-run members zeroed at end.
- Not found: STCMST, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN (definitions); SST781,
  SST778, SST822, SST782, SST823 (programs); printer files not referenced (no
  OVRPRTF in the staged driver).

### 8.2 Per-Document Durations (from this log)

| Module | BR Wiki | User Stories | ERD | FS (complete) |
|---|---|---|---|---|
| S546 SST783 | 07:52 | 01:46 (redo; first pass had a logging error) | 02:04 (redo) | 14:39:36 (spans an overnight session gap) |
| S547 SST972 | 07:40 | 01:19 | 02:19 | 17:04 |
| S548 SST787 | 17:46 | ~01:02 (START line missing; estimated from prior DONE) | 01:43 | 45:52 |
| S549 SST792 | 11:40 | 00:48 | 01:07 | 06:37 |
| S550 SST820 | 03:56 | 01:27 | 01:33 | 05:16 |

### 8.3 Batch Total

- Earliest START: 2026-12-19 08:50:29 (S546 SST783-Business-Rules-Wiki.md)
- Latest DONE: 2026-12-20 01:53:14 (S550 SST820-Complete-Functional-Specification.md)
- Wall-clock batch total: 17 hours 02 minutes 45 seconds (includes overnight and
  session gaps; active writing time is far less, per the per-document table).

### 8.4 Missing Source (not found in BIBASSRC staged mirror)

- **Programs (18):** SST778, SST781, SST782, SST785, SST786, SST789, SST790,
  SST791, SST796, SST800, SST822, SST823, SST974, SST975, SST976, SST977, SST978,
  SST981 (extraction, aggregation, and print programs of the report family).
- **File definitions (12, +1 base file):** STCMST (teacher master), SCHUCT,
  SCHCPD, SGMCCTL3 (S547 lookups), WRKSSN, WRKSSNL2 (aggregation rows), WRKSCN,
  WRKSCNL1, WRKSCNL2 (S547 sort views), WRKDBA, WRKPST, WRKEAN (S550 companion
  work files); plus the base file SGMCLJ (staged only as logical SGMCLJL1).
- **Printer files:** not referenced or staged for any of the 5 modules (no OVRPRTF
  in any staged driver; report layouts undocumentable).
- **D-spec sections:** the staged copies of this report family lack D-spec
  sections; local working fields are documented from usage, with the declaration
  location marked "Unable to determine from source code." in each document.

*End of build log S546-S550.*
