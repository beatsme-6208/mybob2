# S401-S450 Batch -- FINAL COMPLETION REPORT

**Completed:** 2026-12-18 10:05 (local)
**Scope:** 50 modules (S401-S450) from "Menu and Programs - 16122026 SCH_Fritz.csv"
**Deliverables:** 4 Markdown docs per module (Business Rules Wiki, User Stories, ERD,
Complete Functional Specification with BRs in section 8, User Stories in section 9, and the
FULL ERD embedded in section 9A) -- **200/200 files, 50/50 folders verified.**

## 1. File counts and compliance

- 200/200 .md files; 0 non-md artifacts (no images, no .docx) per user decision:
  rendered .jpg figures are NOT required while mermaid sources are present; every document
  contains full mermaid blocks, so no rendering was done for this batch.
- 50/50 FS docs verified to contain the `## 9A. Embedded ERD` section (S420 required a
  manual fix: its copy+adapt source set was old-format; sections 9 and 9A were inserted
  directly on 2026-12-18 ~10:05).
- Write order honoured per instructions: BR wiki -> User Stories -> ERD -> FS last.
- ASCII-only prose; menu names as titles; erDiagram entity names in UPPER_SNAKE business
  terms; no guessed behaviour -- unprovable items marked "Unable to determine from source code."

## 2. AS/400 downloads

**NONE** -- no live connection during this batch. All documentation was produced from the
staged sources in `01_SOURCE_FILE\` (48/50 modules fully staged; see section 5).

## 3. Batch durations (wall clock, from build logs + section-8 reports)

| Batch | Agent | First START | Last DONE | Duration | Method |
|---|---|---|---|---|---|
| S401-S405 | ses_d795db512ffe | 08:58:13 | 09:55:30 | 57m 17s* | all 20 authored fresh |
| S406-S410 | ses_d795db512ffd | 09:02:01 | 09:34:45 | 32m 44s | all 20 authored fresh |
| S411-S415 | ses_d795db50fffe | 08:58:15 | 09:29:46 | 31m 31s | all 20 authored fresh |
| S416-S420 | ses_d795db502ffe | 08:54:16 | 09:28:30 | ~34m | 16 authored, 4 copy+adapt (S420) |
| S421-S425 | ses_d795db4ffffd | 08:53:18 | 08:56:20 | ~3m | all 20 copy+adapt |
| S426-S430 | ses_d795db4f3ffe | 08:56:01 | 08:56:02 | <1m logged (+copy/setup) | all 20 copy+adapt |
| S431-S435 | ses_d79447b34ffe (fresh, after original died) | 09:22:23 | 09:51:42 | 29m 19s | 12 authored, 8 copy+adapt |
| S436-S440 | ses_d795db4f1ffe | 08:53:45 | 09:22:15 | 28m 30s | 16 authored, 4 copy+adapt (S438) |
| S441-S445 | ses_d795db4f0ffe | 08:57:40 | 10:05:20 | 1h 07m 40s | all 20 authored fresh |
| S446-S450 | ses_d795db4efffe (+ fresh S450 agent stood down) | 08:58:02 | 10:03:13 | 1h 05m 11s | all 20 authored fresh |

\* includes a server-restart pause (S401 FS span 18m 52s, S405 User-Stories span 15m 14s);
actual writing time lower. Similar idle-gap caveats apply to S442 BR-Wiki (15m 31s span),
S444 FS (17m 39s), S445 BR-Wiki (9m 20s), S450 BR-Wiki (27m 01s span incl. 09:32-09:59
stall before nudge recovery).

**Aggregate span:** 08:52 launch -> 10:05:20 last DONE = **~1h 13m** wall clock for the
whole 50-module batch (10 parallel agents).

## 4. Per-document durations

Full per-document START/DONE tables are in each build log:
`05_OUTPUT\_BUILDLOG_S401_S405.md` ... `_BUILDLOG_S446_S450.md`.

Typical authored-document write times: BR wiki 0:44-2:34, User Stories 0:19-1:24,
ERD 0:25-3:11, FS 1:02-2:56 (outliers above are idle-gap spans, not write time).
Copy+adapt documents: <1s per file plus adaptation edits (S-No metadata, 9A insertion,
version-history provenance line) within the same minute.

## 5. Missing / not-staged sources (consolidated)

All dependent behaviour on these is marked "Unable to determine from source code." or
"Not found" in the affected docs; nothing was guessed.

- **Rule 10.2 deviation (flagged by S406-S410 agent):** STC888C2.CLP and STC888C3.CLP
  **ARE staged** in `01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\` (contrary to the
  instructions' "NOT STAGED" marking). Both were documented from real evidence: each is the
  base STC888CL with one parameter changed (`&PYT='F'` / `&GRP='LIC'`), sharing the STC888
  RPG, all passing PRGNM='STC888' to SGM580. Recommend correcting the staging inventory.
- **Programs Not found (sample, per batch reports):** STC677, STC889, STC717, STC733,
  SGM532, STC709, SGM551, SGM519, STCMLH, STCMLD, STCETL, STCMLDL1, STC720, STC722,
  STC723, STC724, STC726, STC731, STC732, STC742, STC744, STC745, STC747-STC750,
  STC719, STC874, STC892, STC895, STC891CL, STC902, SXM505, SXM524, SXM536, SXM542,
  SXM543, SXM543CL, SXM557, SXM558, SXM566, SXM572, SXM582, SXM624, SXM698JQ, SST508
  (stub only), SST958, SST895, MBRGET/ADDMBR/ZAPMBR (stubs; library unconfirmed).
- **File definitions Not found (layouts inferred from usage):** STCLPRL3, SFLPRDL7,
  MKTSLP, SFRUAL, SCHUAL, STCTPH, STCTPD, STCTPX, STCTPXL1UF, SFCTPX, SFCTPXL1UF, STCTPT,
  STCFIA, STCFIAL1, STCFID, STCFIDL2, STCPRD, TBLSTR, SFCSTR, STCAPL, STCREL, STCRELL5,
  STCMST, STCETL, STCETLL1, STCETLL3, STCAPLL3, SXMCMM, SGMEXM, SGMEXML1, SGMGRDL1,
  SGMEXF, SGMSET, SGMGRD, SXMSDHL3, SXMSDD, SXMSDH(L2), SXMSDD(L1), SXMEAP(L2), SXMENR,
  SXMTCH, SXMIVG, SXMERF, WRKLBL, WRKLBLL1, WRKFIL.
- **No-CLP-wrapper modules documented as such:** S402 (STC907), S403 (STC906), S404
  (STC873), S405 (STC875), S411 (STC904), S412 (SFC818), S413 (STC893), S416 (SFC814),
  S419 (STC887), S424 (STC858), S425 (STC705), S430 (STC823), S434 (STC770), S435 (STC867),
  S446 (SXM589 -- CLP present but no auth check), S447 (SXM546 -- no auth logic), S450
  (SXM571 -- no CLP at all).

## 6. Notable source quirks captured (verbatim in docs)

- S402: DEV500 lock check passes wrong program name 'STC904'; rate-% validation commented out.
- S403: one-shot subfile load to EOF into 15-row subfile with NO paging (overflow risk).
- S406: STRNUM school# passed to SGM527 never assigned (always 0); Licensee-branch authority
  logic inverted on SFRUAL chain failure.
- S407-S409: PRGNM='STC888' shared by all three CLPs (intentional, flagged).
- S410: ERR,15/ERR,14 guards commented out (fall-through); STPPDT DAT507 DMY/YMD reversed.
- S439: SCHPAL keyed on 'SXM557' not the program's own key 'SXM554'.
- S440: no authority check in CLP (control gap flagged); S445 CLP passes 2 of 4 declared parms.
- S415: printer file name mismatch (RPG declares STC905RPO, staged PRTF is STC905RP).

## 7. Watchdog / agent incidents

- S431-S435 original agent (ses_d795db4f2ffe) died silently with zero writes -> fresh agent
  ses_d79447b34ffe delivered all 20 files + report.
- S446-S450 agent stalled 26 min on S450 after 2 nudges -> fresh S450 agent launched; the
  original then resumed and completed S450 itself (10:03:13); fresh agent stood down with
  zero writes (no duplication damage).
- Watchdog `aut_286a4709d001NDBioWOrfLNYvl` (2-min cadence) deleted 2026-12-18 ~10:06.

## 8. Remaining deferred work

- Figure rendering: NOT required for this batch (mermaid sources present in every doc,
  per user rule). S301-S350 rendering was cancelled earlier for the same reason; its 123
  partial jpgs remain on disk and may be deleted on request.