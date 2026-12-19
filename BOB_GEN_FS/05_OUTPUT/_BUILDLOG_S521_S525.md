[2026-12-19 08:59:05] START  S521 SCH500-Business-Rules-Wiki.md
[2026-12-19 09:01:37] DONE   S521 SCH500-Business-Rules-Wiki.md
[2026-12-19 09:01:37] START  S521 SCH500-User-Stories.md
[2026-12-19 09:02:56] DONE   S521 SCH500-User-Stories.md
[2026-12-19 09:02:56] START  S521 SCH500-ERD.md
[2026-12-19 09:04:15] DONE   S521 SCH500-ERD.md
[2026-12-19 09:04:15] START  S521 SCH500-Complete-Functional-Specification.md
[2026-12-19 10:34:35] DONE   S521 SCH500-Complete-Functional-Specification.md
[2026-12-19 10:34:35] START  S522 SCH504-Business-Rules-Wiki.md
[2026-12-19 11:02:19] DONE   S522 SCH504-Business-Rules-Wiki.md
[2026-12-19 11:02:19] START  S522 SCH504-User-Stories.md
[2026-12-19 11:03:12] DONE   S522 SCH504-User-Stories.md
[2026-12-19 11:03:12] START  S522 SCH504-ERD.md
[2026-12-19 11:04:23] DONE   S522 SCH504-ERD.md
[2026-12-19 11:04:23] START  S522 SCH504-Complete-Functional-Specification.md
[2026-12-19 20:39:07] DONE   S522 SCH504-Complete-Functional-Specification.md
[2026-12-19 20:39:07] START  S523 SCH506-Business-Rules-Wiki.md
[2026-12-19 21:06:33] DONE   S523 SCH506-Business-Rules-Wiki.md
[2026-12-19 21:06:33] START  S523 SCH506-User-Stories.md
[2026-12-19 21:07:26] DONE   S523 SCH506-User-Stories.md
[2026-12-19 21:07:26] START  S523 SCH506-ERD.md
[2026-12-19 21:08:42] DONE   S523 SCH506-ERD.md
[2026-12-19 21:08:42] START  S523 SCH506-Complete-Functional-Specification.md
[2026-12-19 23:41:16] DONE   S523 SCH506-Complete-Functional-Specification.md
[2026-12-19 23:41:16] START  S524 SCI500-Business-Rules-Wiki.md
[2026-12-19 23:45:15] DONE   S524 SCI500-Business-Rules-Wiki.md
[2026-12-19 23:45:15] START  S524 SCI500-User-Stories.md
[2026-12-19 23:46:52] DONE   S524 SCI500-User-Stories.md
[2026-12-19 23:46:52] START  S524 SCI500-ERD.md
[2026-12-19 23:47:11] DONE   S524 SCI500-ERD.md
[2026-12-19 23:47:11] START  S524 SCI500-Complete-Functional-Specification.md
[2026-12-19 23:52:05] DONE   S524 SCI500-Complete-Functional-Specification.md
[2026-12-19 23:53:03] START  S525 SCH504-Business-Rules-Wiki.md
[2026-12-19 23:53:28] DONE   S525 SCH504-Business-Rules-Wiki.md
[2026-12-19 23:53:28] START  S525 SCH504-User-Stories.md
[2026-12-19 23:53:50] DONE   S525 SCH504-User-Stories.md
[2026-12-19 23:53:50] START  S525 SCH504-ERD.md
[2026-12-19 23:54:10] DONE   S525 SCH504-ERD.md
[2026-12-19 23:54:10] START  S525 SCH504-Complete-Functional-Specification.md
[2026-12-19 23:54:44] DONE   S525 SCH504-Complete-Functional-Specification.md

---
## Section 8 -- Batch Report (S521-S525)
Generated: 2026-12-19 (end of batch). All times local (2026-12-19).

### 8.1 Per-Module Summary

| S No | Module | Program (entry) | Wiki (bytes) | User-Stories (bytes) | ERD (bytes) | FS (bytes) | Auth pattern | Top findings | Not-found deps |
|---|---|---|---|---|---|---|---|---|---|
| S521 | Maint School Transaction Code | SCH500 (NO CLP) | 17026 | 7418 | 7910 | 38665 | No CLP staged; no auth program call in the staged entry point; access via calling menu + IBM i object authority | Wave/txn-type maintenance of SCHGLI, two screens, audit fields, two-press delete | SCH501, SCH502, GL0087 |
| S522 | Maint G/L Interface Number | SCH504 (NO CLP) | 16603 | 7239 | 7887 | 38851 | No CLP staged; no auth program call in the staged entry point; access via calling menu + IBM i object authority | Interface no + wave + debit/credit GL accounts; six-branch account validation tree; two-press delete; 16 Nov 2015 key move (Cmd 03 to Cmd 05) | SCH503, SCH501, SCH505, GL0087 |
| S523 | Post SCH Transactions to G/L | SCH506CL (CLP) + SCH506 + SCH506JQ | 15633 | 6457 | 5201 | 43497 | CLP staged but contains NO auth program call; access via calling menu + IBM i object authority | Run-at date defaults to today with zero time, so bare Cmd 07 fails error 07 unless cleared; same-month/year date rule; SCH_GL_INT job scheduled or immediate; posting engine SCH507 not staged; no accept confirmation | SCH501, SCH507, GETJQ |
| S524 | Course Income Analysis Inquiry | SCI500CL (CLP) + SCI500 | 15609 | 6747 | 6511 | 40154 | CLP staged but contains NO auth program call; instead in-program registered-user check (MENUPRF chain + SCICTL chain) plus calling menu + IBM i object authority | Stale SOE072 header comment (no such call in code); 10-member ALCOBJ workfile pool (SCIA0001-SCIA0010) with MBRGET+ALCMBR dynamic overflow + 7 alias members; &MULTI resolved but unused in CLP; cleanup only on normal return path | SCI501, SOE072 (comment only), ALCMBR |
| S525 | Maint G/L Interface Number | SCH504 (NO CLP) | 16773 | 7409 | 8011 | 39146 | As S522 (same program, two S Nos) | Copy+adapt of the S522 set per instructions 10.1; S-No metadata updated to S525; provenance lines added; FS verified to still contain ## 9A | SCH503, SCH501, SCH505, GL0087 (as S522) |

### 8.2 Per-Document Durations (from START/DONE log lines above)

| Doc | START | DONE | Duration |
|---|---|---|---|
| S521 SCH500-Business-Rules-Wiki.md | 08:59:05 | 09:01:37 | 0:02:32 |
| S521 SCH500-User-Stories.md | 09:01:37 | 09:02:56 | 0:01:19 |
| S521 SCH500-ERD.md | 09:02:56 | 09:04:15 | 0:01:19 |
| S521 SCH500-Complete-Functional-Specification.md | 09:04:15 | 10:34:35 | 1:30:20 (incl. idle) |
| S522 SCH504-Business-Rules-Wiki.md | 10:34:35 | 11:02:19 | 0:27:44 |
| S522 SCH504-User-Stories.md | 11:02:19 | 11:03:12 | 0:00:53 |
| S522 SCH504-ERD.md | 11:03:12 | 11:04:23 | 0:01:11 |
| S522 SCH504-Complete-Functional-Specification.md | 11:04:23 | 20:39:07 | 9:34:44 (incl. long interruption) |
| S523 SCH506-Business-Rules-Wiki.md | 20:39:07 | 21:06:33 | 0:27:26 |
| S523 SCH506-User-Stories.md | 21:06:33 | 21:07:26 | 0:00:53 |
| S523 SCH506-ERD.md | 21:07:26 | 21:08:42 | 0:01:16 |
| S523 SCH506-Complete-Functional-Specification.md | 21:08:42 | 23:41:16 | 2:32:34 (incl. ~2.3h machine sleep) |
| S524 SCI500-Business-Rules-Wiki.md | 23:41:16 | 23:45:15 | 0:03:59 |
| S524 SCI500-User-Stories.md | 23:45:15 | 23:46:52 | 0:01:37 |
| S524 SCI500-ERD.md | 23:46:52 | 23:47:11 | 0:00:19 |
| S524 SCI500-Complete-Functional-Specification.md | 23:47:11 | 23:52:05 | 0:04:54 |
| S525 SCH504-Business-Rules-Wiki.md | 23:53:03 | 23:53:28 | 0:00:25 (copy+adapt) |
| S525 SCH504-User-Stories.md | 23:53:28 | 23:53:50 | 0:00:22 (copy+adapt) |
| S525 SCH504-ERD.md | 23:53:50 | 23:54:10 | 0:00:20 (copy+adapt) |
| S525 SCH504-Complete-Functional-Specification.md | 23:54:10 | 23:54:44 | 0:00:34 (copy+adapt) |

### 8.3 Batch Totals

- Batch wall clock: 08:59:05 to 23:54:44 = 14:55:39 (includes two long idle
  interruptions: ~9.5h during S522 FS, ~2.5h during S523 FS).
- 20 files written (5 modules x 4 docs). Total bytes: 352748
  (S521 71020, S522 70580, S523 70788, S524 69021, S525 71339).
- All FS documents verified to contain the full section 8 (BR list), section 9
  (user stories) and section 9A (embedded ERD).

### 8.4 Missing-Source Summary (Not found across the batch)

- Programs: SCH501 (S521/S522/S523/S525), SCH502 (S521), SCH503 (S522/S525),
  SCH505 (S522/S525), SCH507 (S523 posting engine), GL0087 (S521/S522/S525),
  GETJQ (S523), SCI501 (S524 inquiry dispatcher), SOE072 (S524, header comment
  only -- no call in code), ALCMBR (S524 dynamic member creation).
- Physical file definitions: SCHGLI, SCHGLR, GLMSTR (+ aliases), TBLFLD (S521),
  GLMSTR (S522/S525), SCHGLI (S523), SCICTL, SCIINQ (+ SCIINQL1-L7), SCHDET (S524).
- Unprovable behaviour is marked "Unable to determine from source code." in the
  relevant documents (notably: SCH507 journal member naming/content, SCI501
  downstream inquiry screens, workfile layouts).

### 8.5 Rules Compliance Notes

- Markdown only; no .docx/.jpg/mermaid.ink/AS-400/compile actions taken in this batch.
- Mermaid blocks embedded in all .md (flowchart TD / erDiagram); no '?' or '( )' in
  node labels; ASCII only in document text.
- No-CLP modules (S521, S522, S525) state explicitly that no auth program call exists
  in the staged entry point and access is enforced by the calling menu + IBM i object
  authority; S523/S524 CLPs documented the same way (S524 additionally documents its
  in-program MENUPRF/SCICTL gate).
- S525 produced by copy+adapt of the S522 set (instructions 10.1): 4 files copied into
  525_Maint_GL_Interface_Number\SCH504\, S-No metadata updated S522 -> S525,
  version-history provenance lines added ("copied+adapted from S522 set"), FS verified
  to still contain ## 9A.
- Only files inside the five module output folders and this build log were written.

-- End of section 8 report, batch S521-S525 --
