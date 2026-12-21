# FINAL REPORT -- Batch S601-S765 (480 documents, markdown-only)

**Date completed:** 2026-12-21 19:40 (SGT)
**Scope:** Modules S601-S765 from "Menu and Programs - 16122026 SCH_Fritz.csv"
**Output root:** `05_OUTPUT\01_Music_School_Administration\{NN}_{Module_Name}\{PROG}\`
**Per module:** 4 markdown files -- `{PROG}-Business-Rules-Wiki.md`, `{PROG}-User-Stories.md`, `{PROG}-ERD.md`, `{PROG}-Complete-Functional-Specification.md` (FS embeds full BRs in sec 8, full user stories in sec 9, FULL ERD in sec 9A).

## 1. Verification summary (post-close disk census, 2026-12-21)

| Check | Result |
|---|---|
| Module folders (S601-S765) built | 120 of 165 (45 blocked, section 4) |
| Markdown files | 480/480 (4 per module) |
| Total content | 17,286,614 bytes on disk (verified by byte-level census) |
| FS docs containing `## 9A` | 120/120 (118 with exact pinned heading; S645/S650 carry legacy variants, full ERD embedded in all -- see section 9) |
| FS byte-containment of standalone BR/US/ERD | 111/120 (9 batch-1 FS use the earlier header-pointer embed convention -- see section 9) |
| Section-8 batch reports received | 17/17 build logs closed |
| Images rendered / mermaid.ink calls | 0 (mermaid source blocks only, per user rule) |
| .docx produced | 0 (markdown-only batch) |
| AS/400 live connection | NONE -- all sources from `01_SOURCE_FILE\` staging |
| AS/400 downloads for this command | **0** (every buildable program was pre-staged) |
| Non-ASCII bytes across all 480 files | 0 |
| BOM files | 0 |
| CR bytes | 26,173 -- all in batch 1 (S602-S610, CRLF legacy, 36 files) + 6 in S653 FS; all other 444 files LF-clean (spec requires ASCII-only; CRLF is ASCII but is a convention deviation from batches 2-17, see section 9) |

## 2. Batch overview

| Batch (build log) | Modules built | Files | Bytes | Close |
|---|---|---|---|---|
| 1: S601_S610 | 9 (S601 blocked) | 36 | see census | 02:58 (20-Dec) |
| 2: S611_S620 | 10 | 40 | see census | ~03:37 |
| 3: S621_S630 | 10 | 40 | see census | 04:14 |
| 4: S631_S640 | 10 | 40 | see census | 06:14 |
| 5: S641_S650 | 10 | 40 | see census | 08:36 |
| 6: S651_S660 | 10 | 40 | 1,373,750 | 12:34 (wall 3h42m) |
| 7: S661_S670 | 10 | 40 | 1,936,594 | 13:11 (wall 41m52s, fastest full batch) |
| 8: S671_S680 | 10 | 40 | 1,683,986 | 13:47 (wall 30m47s, fastest of program) |
| 9: S681_S690 | 10 | 40 | 1,887,805 | 02:55 (21-Dec; wall 3h39m03s, slowest -- S688 dead-session ~1h57m) |
| 10: S691_S700 | 10 | 40 | 1,594,889 | 07:09 (wall 44m48s) |
| 11: S701_S710 | 10 | 40 | 1,564,830 | 11:10 (wall 3h38m incl. ~2h05m provider circuit outage + user pause) |
| 12: S711_S720 | 7 (3 SKIPs) | 28 | 1,022,983 | 18:32 (wall 11:19-18:26 incl. ~5.5h machine sleep) |
| 13: S721_S730 | 3 (7 SKIPs) | 12 | 281,215 | 19:12 (wall 17m24s incl. ~8m S724 silent-fail gap) |
| 14: S731_S740 | 0 (10/10 stub-blocked) | 0 | 0 | 18:53 zero-agent close |
| 15: S741_S750 | 0 (10/10 stub-blocked) | 0 | 0 | 19:13 zero-agent close |
| 16: S751_S760 | 1 (9 SKIPs) | 4 | 131,610 | 19:36 |
| 17: S761_S765 | 0 (5/5 blocked) | 0 | 0 | 19:13 zero-agent close (LAST batch) |
| **TOTAL** | **120 modules** | **480** | **17,286,614** | |

Batches 1-5 byte totals are per the disk census appendix (batch-level totals for 6-13/16 were verified by Get-ChildItem sum at each close).

## 3. Per-batch highlights (from section-8 reports)

- **Batch 1 (S601-S610):** 9 modules built; S601 SGM700JQ blocked (no staged source). Copy+adapt provenance S602<-S415, S603<-S418, S604<-S584, S605<-S585. STC905/SFC819 staged folder suffixes mislabelled after S601 menu (contents verified real, spec 10.2). This batch predates the exact-9A-heading and byte-identity close checks (section 9).
- **Batch 2 (S611-S620):** S615/S616 double-write (original + takeover) reconciled by fix agent; both age-routing rules byte-verified ACTIVE. 166 false col-7 claims later corrected across S606-S620 by the audit pass (recurring theme: age-limit option 8220 household routing is ACTIVE code, not commented out).
- **Batch 3 (S621-S630):** S627 stall -> takeover double-write (takeover set on disk, verified); takeover found source defect WRKLC vs WRKDLC. Auth anomalies: S628/S629 pass PRGNM 'SPM865' to SGM580; S624/S626/S627 no in-program auth.
- **Batch 4 (S631-S640):** 3 STUCK takeovers (S633/S634/S640), all double-wrote, last-writer-won verified; S634 race resolved in favour of the FIX agent's set. S636/S637 pass PRGNM 'SPM865' (deliberate name-mismatch, documented); S635 family outlier (no SGM527).
- **Batch 5 (S641-S650):** POST-CLOSE INCIDENT (resolved 09:01): zombie takeover of S649 completed late, overwrote verified FS with 208 non-ASCII bytes from corrupted staged-SPM796.RPG change-marker bytes (0x9A/0x88/0x98); orchestrator sanitized + re-embedded, final 151,103 B verified. Late-write findings carried: SGM527 ACTIVE in SPM796, 11/11/2014 exam-charge inclusion, Cmd 03 (KC) Unable-to-determine.
- **Batch 6 (S651-S660):** only S651 uses SGM580; other 9 menu+object with SGM527 in-RPG. S652 second-gen fix set (V16 minute-check wording). S656 BR-013 time-validation defect (only 00:00:01-00:00:59 pass).
- **Batch 7 (S661-S670):** 1 fix request S664 9A-heading normalization (variant "(Business View, full)" -- lesson: prompt pins EXACT heading string from this batch on). S668/S669 first no-batch-job modules. S669 GOTREC-never-reset bug in S668.
- **Batch 8 (S671-S680):** fastest batch (wall 30m47s). ALL 10 CLPs SGM580 own-name, zero quirks. Race lesson x3: S675/S680/S674 touched standalones AFTER FS -- all self-rebuilt; S674 needed 5 FS passes + self-caught CLP line-count error. Family cut-paste typo 'Id To must >= Id To' in S672/S675/S676/S680.
- **Batch 9 (S681-S690):** largest batch total (1,887,805 B); S688 dead-session stall ~1h57m (2 agents died, write-first takeover #2 succeeded in 24 min). 12 STUCK calls, 10 false positives (mega-read/mega-write) -- established the binding mega-read/mega-write timing lessons (a)-(h). S688: 53 U+FFFD source bytes -> single spaces in Appendix B.
- **Batch 10 (S691-S700):** watchdog self-deleted at tick 25 (orchestrator unreachable -- process lesson: close within ~3 ticks of CLOSE-READY). S692 SFC802 found/not-found branches SWAPPED in every master check (inverted chain polarity). S697/S698 cut-paste twins (both hard-code fee id 999). S700 payer F-spec declared *PMPAY (first char clobbered). USER POLICY 21-Dec 07:09 (binding): autonomous close + next-batch launch without per-batch confirmation.
- **Batch 11 (S701-S710):** provider circuit outage killed 5/10 agents mid-build; 5 takeovers completed, 0 STUCK. SPM073/SPM068 family twins (same 6,481 B, 93 diff bytes); CHAIN/READE polarity inversion in SPM068/SPM077/SPM083. S707 in-RPG SGM527 only at 2 call sites (no load-path check); S710 SGM527 only when school filter entered = authority gap.
- **Batch 12 (S711-S720):** 3 SKIPs (S715/S717 blocked, S718 stub). ~5.5h machine sleep mid-batch (not agent fault). S711/S714 emerged after ~62 min zero-file mega-reads then delivered in ~10 min (nudge + idle-gap protocol vindicated). NEW LESSON: FS landing within ~30 s of a verification read may be MID-FLUSH -- re-read 5-8 s before recording FAIL. Defects: S719 update-name branch inversion (top); S713 no rollback mid-posting; S712 Cmd03 fall-through + 58 corrupted 0x9A staging bytes; S716 header names SGM515; S720 Z-ADD-as-character-move.
- **Batch 13 (S721-S730):** 3 modules (7 SKIPs). S724 SILENT-FAIL incident: first run ended with zero files/zero log lines/no text; resumed in same session, delivered 4/4 in 2m13s (new protocol: zero-file silent end = resume once, then fresh relaunch). WATCHDOG FACT-CORRECTION: batch-13 watchdog NEVER registered (automation.create failed schema validation; launch message wrongly claimed registration; automation list verified empty; zero tick lines) -- binding lesson: after ANY automation.create, confirm via automation.list. Batch unaffected (orchestrator direct disk verification). S725 READE multi-profile contradicts staged UNIQUE key + SCICTL skipped on multi-profile hit. S726 copy+adapt entry variant (S726 menu calls SPM791 directly; SPM791CL documented as S559-era companion only).
- **Batch 14 (S731-S740):** ZERO agents -- all 10 stub-blocked (30 stub files; exhaustive re-check found no real copies).
- **Batch 15 (S741-S750):** ZERO agents -- all 10 stub-blocked (28 stub files).
- **Batch 16 (S751-S760):** 9 SKIPs + S755 SGM691 (the last buildable module of S601-S765): 116L RPG, col-7 ground truth 116L/19*/0- exact (line-28 col-6 shift documented, count 19 not 20); rule 10.4 (menu calls RPG direct, zero auth hits, no batch jobs); Known Gap SGM691FM DSPF; defects: dead start-up reads (MENUCTL ind 99/SCDATE/QDATE/QJOBN/QUSER), untested ind 51, fixed 12-iteration load loop, KA exit guard.
- **Batch 17 (S761-S765):** 5/5 blocked (4 stub + S764 FOLDERS=0). LAST BATCH of S601-S765.

## 4. Blocked modules (45 of 165) -- awaiting user source backfill

**Originally blocked (no staged source at all):** S601 SGM700JQ (user to stage), S715 SGM508, S717 SGM552CL, S730 ECM611CL, S764 SYS501CL (FOLDERS=0).

**Stub-blocked (staged folder holds only "This stub confirms staging" placeholders, 243-280 B):** 40 modules from batches 13-17 -- full per-member detail with stub-claimed LINES + source library in `05_OUTPUT\_STAGING_LIST_FOR_USER.txt` section H and in each batch log's SKIP lines. S718 SPM687 (stub of all 3 staged files, SPM687-class priority) counted with the original group in the batch-12 close.

**Backfill priority (stub-claimed RPG line count, desc):** BNK505 2429L (S729, FASRC) > SST833 1012L (S746) > SOE004 991L (S763, MMSRC) > ECM704 986L (S731, MMSRC) > SPM096 978L (S743) > SPM941 918L (S742) > STC845 740L (S754, no CLP) > SFC658 629L (S757) > SPM815 587L (S745) > SPM002 562L (S735) > SPM258 560L (S734) > STC539 554L (S748) > STC832 498L (S736) > SFC598 496L (S747) > SFC666 476L (S759) > SFC772 466L (S756) > SST802 459L (S744) > SPM970 445L (S723) > SPM927 427L (S722) > STC783 420L (S738) > SFC797 413L (S760) > ARR109 350L (S728) > SST771 342L (S741) > STC849 330L (S737) > STC859 316L (S753) > SPM234 305L (S761) > ARR777 295L (S727, FASRC) > STC847 272L (S751) > SFC795 267L (S749) > SFC619 263L (S740) > SST918 243L (S739) > SPM142 240L (S765) > SPM885 236L (S732) > SPM936 224L (S733) > SPM508 205L (S721) > STC863 129L (S750) > STC843 129L (S752) > SLS575 74L (S762, MMSRC). (40 listed; S601/S715/S717/S730/S764 have no staged line counts.)

## 5. PRGNM / auth quirk list (consolidated, all documented as-is)

- **PRGNM name-mismatch 'SPM865' passed to SGM580:** S628/S629 (batch 3), S636/S637 (batch 4, deliberate per CLP comment).
- **S664 passes PRGNM='SWS556'** (not own name) -- known intentional quirk.
- **S685 cross-named PRGNM='SFC742'** (RPG member is S673's SFC742.RPG; only the CLP differs).
- **No CLP auth (menu + IBM i object authority, rule 10.4):** S697/S698 (no CLP at all; S698 batch path also unauth), S711/S716/S719 (no CLP), S724 (thin CLP, no SGM580/GETUSR), S725 (internal MENUPRF validation only), S726 entry (menu calls RPG directly), S755 (verified zero auth hits).
- **No in-program auth (family deviations):** S682 (SFC773CL), S683 (SFC659CL) batch 9; S692 (SST593CL) batch 10; S624/S626/S627 batch 3; S633/S634/S635 batch 4 (S635 also lacks SGM527).
- **Authority gaps (documented defects):** S710 (SGM527 per-school check only when school filter entered), S711 (SGM527 per-row only when school filter entered -- unfiltered/franchise path ungated), S700 (unreachable ERR,4 + *PMPAY first-char clobber).
- **Standard SGM580 own-name PRGNM (no quirk):** all batch-8 CLPs, S701-S706/S708/S709, S712 (SWS549), S713, S720 (two-tier + SGM527 per school).

## 6. Twin / anomaly catalog (for program-level review)

- SPM073 vs SPM068 family twins (identical 6,481 B, 93 diff bytes) -- batch 11.
- CHAIN/READE polarity inversions: SPM068/SPM077/SPM083 (N86/N88/N92/N93 guards contradict message texts) -- batch 11.
- S692 SFC802.RPG found/not-found branches SWAPPED in every master check (inverted chain polarity; ~22 sibling CLPs per S696 cross-check) -- batch 10.
- S697/S698 cut-paste twins (differ only prog id/DSPF/title/submit CLP; both hard-code fee id 999) -- batch 10.
- S719 update-name branch inversion (top defect of batch 12) -- S719.
- S720 Z-ADD used as character move + numeric(5) receiving 50-char JDA id + All-Schools auth bypass -- S720.
- S725 multi-profile READE read-ahead contradicts staged UNIQUE key AND skips SCICTL registration check on multi-profile hit -- S725.
- S724 dead unconditional GOTO START immediately after N51 branch (test dead) + KA exit on a non-numeric indicator -- S724.
- S712 58 corrupted 0x9A bytes on comment lines (staging artefact) + Cmd03 fall-through + orphan Cmd04 -- S712.
- S649 staged SPM796.RPG corrupted change-marker bytes (0x9A/0x88/0x98 -> sanitized U+0161/U+02C6/U+02DC mapping at zombie-incident resync) -- S649.
- S688 53 U+FFFD source bytes -> single spaces in Appendix B (largest FS of program, 183,993 B) -- S688.
- S669 GOTREC-never-reset bug found in S668 -- batch 7.
- S716 header names SGM515 (not SGM532) + no D-specs -- S716.
- S674 Z-ADD CURYM makes Yr-Mth prompt unreachable + cut-off latch ind 19/20 never reset -- S674.
- S656 BR-013 time-validation defect (only 00:00:01-00:00:59 pass) -- S656.
- S700 payer F-spec declared *PMPAY (first char clobbered = SPMPAY) + unreachable ERR,4 -- S700.
- S695 slot-2 satellite name written to EXNER1 (copy-paste) -- S695.

## 7. Carried corrections (apply to program-level records)

- **(a) JDA-stub premise (correction):** staged MBRGET/ADDMBR/ADDLFMBR/ZAPMBR contain FULL JDA source, NOT 3-line stubs. Doc marks kept per binding rule (unverifiable library status); AGENTS.md / _STAGING_LIST_FOR_USER.txt wording to be corrected (pending housekeeping item).
- **(b) SGM527/SST509 availability:** inter-agent availability discrepancies noted in batches 2-3; canonical status per CTLSRC/MMSRC inventory used in later batches.
- **(c) SPM865-PRGNM quirk list** is S628/S629/S636/S637 (S664-CL passes SWS556 separately; S685 cross-names SFC742).
- **(d) Col-7 comment-misreading correction pass:** batches 1-4 (S602-S640) fully audited + fixed: 166 false claims corrected batches 1-2 (S606=18, S607=9, S608=7, S609=4, S610=40, S612=1, S613=12, S614=49, S615=1, S617=19, S618=6), 6-module pass batches 3-4 (S627/S631/S633/S634/S636/S637/S640) + S627; S602-S605/S611/S620 clean. Recurring corrected theme: age-limit option 8220 household routing (SST509 + AGE IFLT WAGEL -> SETON 61 GOTO HHYHP) is ACTIVE.

## 8. Watchdog / process notes

- 2-minute-tick watchdogs ran for batches 1-12 (IDs + tick counts in each batch log); batch 13 watchdog NEVER registered (schema-validation failure at create; orchestrator direct disk verification covered it -- see section 3 batch 13); batches 14-17 zero-agent (no watchdog needed).
- STUCK takeovers: batch 3 (S627), batch 4 (S633/S634/S640), batch 9 (S688 x2, genuine; 10 mega-read/write false positives), batch 11 (5 circuit-kill takeovers), S615/S616 (batch 2, reconciled by fix agent). All double-writes resolved by byte test; last-writer-won verified each time.
- Silent-fail protocol (new, binding): zero files + zero log lines + no text response = resume same session once with full task re-issued; if that fails, fresh relaunch (used successfully for S724).
- Mid-flush rule (new, binding): FS landing within ~30 s of a verification read may be mid-flush; re-read 5-8 s before recording FAIL.
- Mega-read/mega-write ceilings (binding): 26-66 min zero-file reads on large sources; 4-19 min FS writes (S720 SRM511 ~19 min = learned ceiling).
- Watchdog self-delete fallback fired safely twice (batch 9 tick 121, batch 10 tick 25) when the orchestrator was unreachable; lesson: run close within ~3 ticks of CLOSE-READY.
- USER POLICY 21-Dec 07:09 (binding): autonomous close + next-batch launch; interrupt user only for missing staged source, STUCK takeover decision, or verification failure. User pause+resume 21-Dec 18:54-19:10 (checkpoint honoured; resume executed in order).

## 9. Post-close verification findings (disk census 2026-12-21, NEW -- not covered at batch close)

- **Batch 1 (S602-S610) embed convention + CRLF:** the 9 FS docs embed the FULL body of each standalone (all BR-xxx / US-xxx / ERD content -- satisfies the spec's "EMBED the full ... (all BR-xxx with rule text)"; not a summary pointer), but under a header-pointer convention: the standalone's H1/H2/metadata header is replaced by an `(Embedded from {PROG}-....md)` line, so byte-containment of the complete standalone file is False (True after removing the header block). All 36 batch-1 files are CRLF (26,167 CR bytes); every file in batches 2-17 is LF. Spec requires ASCII-only (met) and "full embed" (met); the stricter byte-identity + LF convention was adopted from batch 2 onward and enforced in later close checks. **Recommendation:** one mechanical normalisation pass (CRLF -> LF + splice complete standalones under sec 8/9/9A) would make batch 1 conformant with the rest of the program; pending user decision (files were pushed in dedc432, so this is a post-push correction commit).
- **S645/S650 legacy 9A heading variants:** `## 9A. Entity Relationship Diagram` (S645) and `## 9A. Entity Relationship Diagram (complete ERD embedded below; identical to SPM800-ERD.md)` (S650). Both embed the FULL ERD (byte-containment True) and predate the exact-heading pin (batch-7 lesson). No rework performed.
- **S653:** 6 stray CR bytes in the FS only (byte-containment True; content otherwise LF-clean).
- **OneDrive census quirk (process note):** `Get-ChildItem <DirectoryInfo> -Recurse -Filter` silently returns 0 files while `<DirectoryInfo>.FullName` works -- census scripts must pass .FullName. A transient OneDrive state also made a long-running background job report 0 files across all 121 dirs; re-run after sync settled.

## 10. Scratch / audit artifacts

- `_DURATIONS_S601_S765.tmp.md` -- per-document START/DONE pairs (519), per-module active totals (119), 83 log anomalies (re-START overwrites, orphan DONEs, 1 malformed timestamp line) -- appended below.
- `_DISKCENSUS_S601_S765.tmp.txt` -- per-module file counts + bytes (includes out-of-scope folder `600_` from the S501-S600 program, 4 files / 177,194 B -- EXCLUDED from all S601-S765 totals above) -- appended below.
- `_STAGING_STUBS_EXTRACT.tmp.txt` -- per-member backfill detail for the 39 stub-blocked modules (RPG/CLP/DSPF with stub-claimed line count + source library per file). Nuance: S728 ARR109CL.clp is REAL staged source (its RPG/DSPF are still stubs, so the module remains blocked).
- Helper scripts in %TEMP%\\opencode (calc_durations_S601_S765.ps1, verify_disk_S601_S765.ps1, containment_check.ps1, normcheck.ps1, diffcheck.ps1, staging_extract3.ps1) -- deletable on request.

---

# APPENDIX 1 -- Per-document durations (from the 17 build logs)


## Per document

| Batch | Module | Document | START | DONE | Duration |
|---|---|---|---|---|---|
S601_S610 | S603 | SFC819-Business-Rules-Wiki.md | 02:26:22 | 02:29:01 | 2m39s
S601_S610 | S602 | STC905-Business-Rules-Wiki.md | 02:27:48 | 02:29:19 | 1m31s
S601_S610 | S604 | SGM734-Business-Rules-Wiki.md | 02:27:41 | 02:29:47 | 2m6s
S601_S610 | S605 | SGM737-Business-Rules-Wiki.md | 02:26:57 | 02:30:00 | 3m3s
S601_S610 | S602 | STC905-User-Stories.md | 02:29:19 | 02:30:13 | 54s
S601_S610 | S603 | SFC819-User-Stories.md | 02:29:01 | 02:30:25 | 1m24s
S601_S610 | S604 | SGM734-User-Stories.md | 02:29:47 | 02:30:34 | 47s
S601_S610 | S602 | STC905-ERD.md | 02:30:13 | 02:30:48 | 35s
S601_S610 | S604 | SGM734-ERD.md | 02:30:34 | 02:30:52 | 18s
S601_S610 | S606 | SST896-Business-Rules-Wiki.md | 02:28:13 | 02:30:58 | 2m45s
S601_S610 | S605 | SGM737-User-Stories.md | 02:30:00 | 02:30:59 | 59s
S601_S610 | S603 | SFC819-ERD.md | 02:30:25 | 02:31:10 | 45s
S601_S610 | S606 | SST896-User-Stories.md | 02:30:58 | 02:31:57 | 59s
S601_S610 | S605 | SGM737-ERD.md | 02:30:59 | 02:32:54 | 1m55s
S601_S610 | S606 | SST896-ERD.md | 02:31:57 | 02:34:01 | 2m4s
S601_S610 | S602 | STC905-Complete-Functional-Specification.md | 02:30:48 | 02:34:03 | 3m15s
S601_S610 | S604 | SGM734-Complete-Functional-Specification.md | 02:30:52 | 02:34:24 | 3m32s
S601_S610 | S610 | SST861-Business-Rules-Wiki.md | 02:31:01 | 02:34:59 | 3m58s
S601_S610 | S603 | SFC819-Complete-Functional-Specification.md | 02:31:10 | 02:35:14 | 4m4s
S601_S610 | S605 | SGM737-Complete-Functional-Specification.md | 02:32:54 | 02:36:41 | 3m47s
S601_S610 | S610 | SST861-User-Stories.md | 02:34:59 | 02:36:50 | 1m51s
S601_S610 | S608 | SST876-Business-Rules-Wiki.md | 02:33:11 | 02:37:56 | 4m45s
S601_S610 | S608 | SST876-User-Stories.md | 02:37:56 | 02:39:12 | 1m16s
S601_S610 | S610 | SST861-ERD.md | 02:36:50 | 02:39:40 | 2m50s
S601_S610 | S606 | SST896-Complete-Functional-Specification.md | 02:34:01 | 02:40:35 | 6m34s
S601_S610 | S608 | SST876-ERD.md | 02:39:12 | 02:41:30 | 2m18s
S601_S610 | S609 | SST991-Business-Rules-Wiki.md | 02:39:30 | 02:42:56 | 3m26s
S601_S610 | S607 | SST863-Business-Rules-Wiki.md | 02:39:29 | 02:43:35 | 4m6s
S601_S610 | S609 | SST991-User-Stories.md | 02:42:56 | 02:44:03 | 1m7s
S601_S610 | S607 | SST863-User-Stories.md | 02:43:36 | 02:44:43 | 1m7s
S601_S610 | S610 | SST861-Complete-Functional-Specification.md | 02:39:40 | 02:45:04 | 5m24s
S601_S610 | S609 | SST991-ERD.md | 02:44:03 | 02:45:39 | 1m36s
S601_S610 | S607 | SST863-ERD.md | 02:44:44 | 02:47:09 | 2m25s
S601_S610 | S608 | SST876-Complete-Functional-Specification.md | 02:41:30 | 02:47:39 | 6m9s
S601_S610 | S609 | SST991-Complete-Functional-Specification.md | 02:45:39 | 02:51:03 | 5m24s
S601_S610 | S607 | SST863-Complete-Functional-Specification.md | 02:47:09 | 02:58:47 | 11m38s
S611_S620 | S619 | SST591-Business-Rules-Wiki.md | 03:07:35 | 03:10:26 | 2m51s
S611_S620 | S619 | SST591-User-Stories.md | 03:10:34 | 03:12:52 | 2m18s
S611_S620 | S617 | SST952-Business-Rules-Wiki.md | 03:09:39 | 03:13:17 | 3m38s
S611_S620 | S617 | SST952-User-Stories.md | 03:13:17 | 03:14:12 | 55s
S611_S620 | S612 | SST110-Business-Rules-Wiki.md | 03:12:08 | 03:14:49 | 2m41s
S611_S620 | S618 | SST956-Business-Rules-Wiki.md | 03:12:11 | 03:15:00 | 2m49s
S611_S620 | S617 | SST952-ERD.md | 03:14:12 | 03:15:30 | 1m18s
S611_S620 | S612 | SST110-User-Stories.md | 03:14:49 | 03:15:39 | 50s
S611_S620 | S619 | SST591-ERD.md | 03:13:33 | 03:15:55 | 2m22s
S611_S620 | S618 | SST956-User-Stories.md | 03:15:00 | 03:15:55 | 55s
S611_S620 | S613 | SST900-Business-Rules-Wiki.md | 03:13:41 | 03:16:09 | 2m28s
S611_S620 | S611 | SST990-Business-Rules-Wiki.md | 03:14:18 | 03:16:31 | 2m13s
S611_S620 | S612 | SST110-ERD.md | 03:15:39 | 03:16:34 | 55s
S611_S620 | S613 | SST900-User-Stories.md | 03:16:09 | 03:17:13 | 1m4s
S611_S620 | S618 | SST956-ERD.md | 03:15:55 | 03:17:14 | 1m19s
S611_S620 | S620 | SGM553-Business-Rules-Wiki.md | 03:15:14 | 03:17:25 | 2m11s
S611_S620 | S614 | SST983-Business-Rules-Wiki.md | 03:14:56 | 03:17:36 | 2m40s
S611_S620 | S611 | SST990-User-Stories.md | 03:16:31 | 03:17:40 | 1m9s
S611_S620 | S620 | SGM553-User-Stories.md | 03:17:25 | 03:18:19 | 54s
S611_S620 | S614 | SST983-User-Stories.md | 03:17:36 | 03:18:38 | 1m2s
S611_S620 | S613 | SST900-ERD.md | 03:17:13 | 03:18:42 | 1m29s
S611_S620 | S620 | SGM553-ERD.md | 03:18:20 | 03:19:18 | 58s
S611_S620 | S611 | SST990-ERD.md | 03:17:40 | 03:19:39 | 1m59s
S611_S620 | S614 | SST983-ERD.md | 03:18:38 | 03:19:41 | 1m3s
S611_S620 | S617 | SST952-Complete-Functional-Specification.md | 03:15:30 | 03:20:49 | 5m19s
S611_S620 | S619 | SST591-Complete-Functional-Specification.md | 03:15:55 | 03:21:16 | 5m21s
S611_S620 | S612 | SST110-Complete-Functional-Specification.md | 03:16:34 | 03:21:33 | 4m59s
S611_S620 | S618 | SST956-Complete-Functional-Specification.md | 03:17:14 | 03:24:24 | 7m10s
S611_S620 | S620 | SGM553-Complete-Functional-Specification.md | 03:19:18 | 03:24:29 | 5m11s
S611_S620 | S611 | SST990-Complete-Functional-Specification.md | 03:19:39 | 03:25:04 | 5m25s
S611_S620 | S613 | SST900-Complete-Functional-Specification.md | 03:18:42 | 03:25:08 | 6m26s
S611_S620 | S615 | SST107-Business-Rules-Wiki.md | 03:22:25 | 03:25:29 | 3m4s
S611_S620 | S615 | SST107-User-Stories.md | 03:25:29 | 03:26:44 | 1m15s
S611_S620 | S614 | SST983-Complete-Functional-Specification.md | 03:19:41 | 03:26:45 | 7m4s
S611_S620 | S615 | SST107-Business-Rules-Wiki.md | 03:25:40 | 03:27:13 | 1m33s
S611_S620 | S615 | SST107-User-Stories.md | 03:27:13 | 03:28:02 | 49s
S611_S620 | S615 | SST107-ERD.md | 03:28:02 | 03:28:57 | 55s
S611_S620 | S616 | SST955-Business-Rules-Wiki.md | 03:16:00 | 03:29:04 | 13m4s
S611_S620 | S616 | SST955-User-Stories.md | 03:29:11 | 03:29:51 | 40s
S611_S620 | S616 | SST955-ERD.md | 03:29:51 | 03:30:48 | 57s
S611_S620 | S616 | SST955-Business-Rules-Wiki.md | 03:29:50 | 03:31:19 | 1m29s
S611_S620 | S615 | SST107-Complete-Functional-Specification.md | 03:29:03 | 03:32:22 | 3m19s
S611_S620 | S616 | SST955-User-Stories.md | 03:31:19 | 03:32:54 | 1m35s
S611_S620 | S616 | SST955-Complete-Functional-Specification.md | 03:32:54 | 03:36:24 | 3m30s
S611_S620 | S615 | SST107-Business-Rules-Wiki.md | 03:41:47 | 03:42:41 | 54s
S611_S620 | S615 | SST107-User-Stories.md | 03:42:41 | 03:45:27 | 2m46s
S621_S630 | S626 | SGM683-Business-Rules-Wiki.md | 03:46:27 | 03:48:18 | 1m51s
S621_S630 | S626 | SGM683-User-Stories.md | 03:48:18 | 03:49:37 | 1m19s
S611_S620 | S615 | SST107-ERD.md | 03:45:27 | 03:50:23 | 4m56s
S621_S630 | S626 | SGM683-ERD.md | 03:49:37 | 03:50:42 | 1m5s
S621_S630 | S621 | SCI504-Business-Rules-Wiki.md | 03:52:29 | 03:54:17 | 1m48s
S621_S630 | S626 | SGM683-Complete-Functional-Specification.md | 03:50:42 | 03:54:18 | 3m36s
S621_S630 | S621 | SCI504-User-Stories.md | 03:54:17 | 03:55:22 | 1m5s
S621_S630 | S625 | SGM557-Business-Rules-Wiki.md | 03:53:43 | 03:55:40 | 1m57s
S611_S620 | S616 | SST955-Business-Rules-Wiki.md | 03:55:23 | 03:56:33 | 1m10s
S621_S630 | S623 | SGM634-Business-Rules-Wiki.md | 03:53:40 | 03:56:45 | 3m5s
S611_S620 | S616 | SST955-User-Stories.md | 03:56:33 | 03:56:57 | 24s
S621_S630 | S625 | SGM557-User-Stories.md | 03:55:40 | 03:57:13 | 1m33s
S611_S620 | S616 | SST955-ERD.md | 03:56:57 | 03:57:29 | 32s
S621_S630 | S625 | SGM557-ERD.md | 03:57:13 | 03:57:58 | 45s
S621_S630 | S623 | SGM634-User-Stories.md | 03:56:45 | 03:58:05 | 1m20s
S621_S630 | S624 | SCH523-Business-Rules-Wiki.md | 03:56:44 | 03:58:32 | 1m48s
S621_S630 | S628 | SPM879-Business-Rules-Wiki.md | 03:54:53 | 03:58:43 | 3m50s
S621_S630 | S621 | SCI504-ERD.md | 03:55:22 | 03:58:47 | 3m25s
S621_S630 | S623 | SGM634-ERD.md | 03:58:05 | 03:58:52 | 47s
S611_S620 | S616 | SST955-Complete-Functional-Specification.md | 03:57:29 | 03:59:09 | 1m40s
S621_S630 | S624 | SCH523-User-Stories.md | 03:58:32 | 03:59:24 | 52s
S621_S630 | S628 | SPM879-User-Stories.md | 03:58:43 | 03:59:32 | 49s
S621_S630 | S624 | SCH523-ERD.md | 03:59:24 | 03:59:57 | 33s
S621_S630 | S628 | SPM879-ERD.md | 03:59:32 | 04:01:22 | 1m50s
S621_S630 | S625 | SGM557-Complete-Functional-Specification.md | 03:57:58 | 04:01:44 | 3m46s
S621_S630 | S621 | SCI504-Complete-Functional-Specification.md | 03:58:47 | 04:01:54 | 3m7s
S621_S630 | S623 | SGM634-Complete-Functional-Specification.md | 03:58:52 | 04:02:55 | 4m3s
S621_S630 | S624 | SCH523-Complete-Functional-Specification.md | 03:59:58 | 04:03:21 | 3m23s
S621_S630 | S629 | SPM863-Business-Rules-Wiki.md | 04:01:05 | 04:03:30 | 2m25s
S621_S630 | S629 | SPM863-User-Stories.md | 04:03:30 | 04:04:35 | 1m5s
S621_S630 | S628 | SPM879-Complete-Functional-Specification.md | 04:01:22 | 04:04:50 | 3m28s
S621_S630 | S629 | SPM863-ERD.md | 04:04:35 | 04:05:42 | 1m7s
S621_S630 | S622 | ARR638-Business-Rules-Wiki.md | 04:04:03 | 04:05:55 | 1m52s
S621_S630 | S627 | SST231-Business-Rules-Wiki.md | 04:04:18 | 04:06:23 | 2m5s
S621_S630 | S622 | ARR638-User-Stories.md | 04:05:55 | 04:06:41 | 46s
S621_S630 | S627 | SST231-User-Stories.md | 04:06:23 | 04:07:05 | 42s
S621_S630 | S622 | ARR638-ERD.md | 04:06:41 | 04:07:08 | 27s
S621_S630 | S630 | SPM930-Business-Rules-Wiki.md | 04:05:46 | 04:07:14 | 1m28s
S621_S630 | S630 | SPM930-User-Stories.md | 04:07:14 | 04:07:59 | 45s
S621_S630 | S627 | SST231-ERD.md | 04:07:06 | 04:08:07 | 1m1s
S621_S630 | S630 | SPM930-ERD.md | 04:07:59 | 04:08:46 | 47s
S621_S630 | S629 | SPM863-Complete-Functional-Specification.md | 04:05:42 | 04:09:49 | 4m7s
S621_S630 | S622 | ARR638-Complete-Functional-Specification.md | 04:07:08 | 04:11:04 | 3m56s
S621_S630 | S630 | SPM930-Complete-Functional-Specification.md | 04:08:46 | 04:12:11 | 3m25s
S621_S630 | S627 | SST231-Complete-Functional-Specification.md | 04:08:07 | 04:12:48 | 4m41s
S621_S630 | S627 | SST231-Business-Rules-Wiki.md | 04:14:44 | 04:17:50 | 3m6s
S621_S630 | S627 | SST231-User-Stories.md | 04:17:50 | 04:18:48 | 58s
S621_S630 | S627 | SST231-ERD.md | 04:18:48 | 04:19:42 | 54s
S621_S630 | S627 | SST231-Complete-Functional-Specification.md | 04:19:42 | 04:31:36 | 11m54s
S631_S640 | S639 | SPM113-Business-Rules-Wiki.md | 04:31:02 | 04:32:55 | 1m53s
S631_S640 | S639 | SPM113-User-Stories.md | 04:32:55 | 04:33:47 | 52s
S631_S640 | S637 | SPM877-Business-Rules-Wiki.md | 04:31:58 | 04:34:28 | 2m30s
S631_S640 | S639 | SPM113-ERD.md | 04:33:47 | 04:34:58 | 1m11s
S631_S640 | S636 | SPM876-Business-Rules-Wiki.md | 04:32:16 | 04:35:29 | 3m13s
S631_S640 | S631 | SPM865-Business-Rules-Wiki.md | 04:32:11 | 04:35:43 | 3m32s
S631_S640 | S637 | SPM877-User-Stories.md | 04:34:32 | 04:36:27 | 1m55s
S631_S640 | S632 | SPM871-Business-Rules-Wiki.md | 04:32:58 | 04:36:28 | 3m30s
S631_S640 | S636 | SPM876-User-Stories.md | 04:35:29 | 04:37:33 | 2m4s
S631_S640 | S632 | SPM871-User-Stories.md | 04:36:28 | 04:37:37 | 1m9s
S631_S640 | S631 | SPM865-User-Stories.md | 04:35:43 | 04:38:01 | 2m18s
S631_S640 | S637 | SPM877-ERD.md | 04:36:30 | 04:38:01 | 1m31s
S631_S640 | S635 | SPM882-Business-Rules-Wiki.md | 04:35:26 | 04:38:46 | 3m20s
S631_S640 | S632 | SPM871-ERD.md | 04:37:37 | 04:39:04 | 1m27s
S631_S640 | S638 | SPM112-Business-Rules-Wiki.md | 04:36:10 | 04:39:52 | 3m42s
S631_S640 | S631 | SPM865-ERD.md | 04:38:01 | 04:40:04 | 2m3s
S631_S640 | S635 | SPM882-User-Stories.md | 04:38:46 | 04:40:13 | 1m27s
S631_S640 | S639 | SPM113-Complete-Functional-Specification.md | 04:34:58 | 04:40:17 | 5m19s
S631_S640 | S635 | SPM882-ERD.md | 04:40:13 | 04:41:12 | 59s
S631_S640 | S638 | SPM112-User-Stories.md | 04:39:52 | 04:41:27 | 1m35s
S631_S640 | S633 | SPM864-Business-Rules-Wiki.md | 04:39:28 | 04:41:45 | 2m17s
S631_S640 | S637 | SPM877-Complete-Functional-Specification.md | 04:38:01 | 04:43:28 | 5m27s
S631_S640 | S633 | SPM864-User-Stories.md | 04:41:45 | 04:43:48 | 2m3s
S631_S640 | S640 | KSC501-Business-Rules-Wiki.md | 04:41:09 | 04:44:23 | 3m14s
S631_S640 | S638 | SPM112-ERD.md | 04:41:27 | 04:44:24 | 2m57s
S631_S640 | S636 | SPM876-ERD.md | 04:37:33 | 04:44:40 | 7m7s
S631_S640 | S632 | SPM871-Complete-Functional-Specification.md | 04:39:04 | 04:45:04 | 6m0s
S631_S640 | S640 | KSC501-User-Stories.md | 04:44:23 | 04:46:28 | 2m5s
S631_S640 | S633 | SPM864-ERD.md | 04:43:48 | 04:46:28 | 2m40s
S631_S640 | S635 | SPM882-Complete-Functional-Specification.md | 04:41:12 | 04:47:08 | 5m56s
S631_S640 | S631 | SPM865-Complete-Functional-Specification.md | 04:40:04 | 04:47:27 | 7m23s
S631_S640 | S634 | SPM872-Business-Rules-Wiki.md | 04:36:34 | 04:47:46 | 11m12s
S631_S640 | S640 | KSC501-ERD.md | 04:46:28 | 04:48:26 | 1m58s
S631_S640 | S634 | SPM872-User-Stories.md | 04:47:46 | 04:48:44 | 58s
S631_S640 | S638 | SPM112-Complete-Functional-Specification.md | 04:44:24 | 04:51:50 | 7m26s
S631_S640 | S634 | SPM872-ERD.md | 04:48:45 | 04:52:08 | 3m23s
S631_S640 | S633 | SPM864-Complete-Functional-Specification.md | 04:46:28 | 04:52:40 | 6m12s
S631_S640 | S636 | SPM876-Complete-Functional-Specification.md | 04:44:40 | 04:54:04 | 9m24s
S631_S640 | S640 | KSC501-Business-Rules-Wiki.md | 04:47:11 | 04:54:12 | 7m1s
S631_S640 | S640 | KSC501-User-Stories.md | 04:54:12 | 04:55:36 | 1m24s
S631_S640 | S640 | KSC501-Complete-Functional-Specification.md | 04:48:26 | 04:56:42 | 8m16s
S631_S640 | S640 | KSC501-ERD.md | 04:55:36 | 04:56:57 | 1m21s
S631_S640 | S634 | SPM872-Complete-Functional-Specification.md | 04:52:08 | 04:57:04 | 4m56s
S631_S640 | S640 | KSC501-Complete-Functional-Specification.md | 04:59:13 | 05:04:45 | 5m32s
S631_S640 | S634 | SPM872-Business-Rules-Wiki.md | 05:01:10 | 05:06:45 | 5m35s
S631_S640 | S634 | SPM872-User-Stories.md | 05:06:45 | 05:07:29 | 44s
S631_S640 | S634 | SPM872-ERD.md | 05:07:29 | 05:08:03 | 34s
S631_S640 | S634 | SPM872-Complete-Functional-Specification.md | 05:08:03 | 05:11:39 | 3m36s
S641_S650 | S643 | KSC520-Business-Rules-Wiki.md | 07:08:05 | 07:09:36 | 1m31s
S641_S650 | S643 | KSC520-User-Stories.md | 07:09:36 | 07:10:18 | 42s
S641_S650 | S646 | SPM787-Business-Rules-Wiki.md | 07:10:00 | 07:11:41 | 1m41s
S641_S650 | S643 | KSC520-ERD.md | 07:10:18 | 07:12:08 | 1m50s
S641_S650 | S646 | SPM787-User-Stories.md | 07:11:41 | 07:13:53 | 2m12s
S641_S650 | S646 | SPM787-ERD.md | 07:13:53 | 07:16:18 | 2m25s
S641_S650 | S650 | SPM800-Business-Rules-Wiki.md | 07:13:50 | 07:16:23 | 2m33s
S641_S650 | S645 | SPM781-Business-Rules-Wiki.md | 07:15:24 | 07:16:56 | 1m32s
S641_S650 | S643 | KSC520-Complete-Functional-Specification.md | 07:12:08 | 07:17:09 | 5m1s
S641_S650 | S650 | SPM800-User-Stories.md | 07:16:24 | 07:17:12 | 48s
S641_S650 | S645 | SPM781-User-Stories.md | 07:16:56 | 07:18:00 | 1m4s
S641_S650 | S650 | SPM800-ERD.md | 07:17:13 | 07:19:04 | 1m51s
S641_S650 | S641 | KSC504-Business-Rules-Wiki.md | 07:15:44 | 07:19:31 | 3m47s
S641_S650 | S645 | SPM781-ERD.md | 07:18:00 | 07:20:56 | 2m56s
S641_S650 | S641 | KSC504-User-Stories.md | 07:19:31 | 07:21:38 | 2m7s
S641_S650 | S646 | SPM787-Complete-Functional-Specification.md | 07:16:18 | 07:23:41 | 7m23s
S641_S650 | S641 | KSC504-ERD.md | 07:21:38 | 07:24:14 | 2m36s
S641_S650 | S644 | SST988-Business-Rules-Wiki.md | 07:20:26 | 07:24:28 | 4m2s
S641_S650 | S644 | SST988-User-Stories.md | 07:24:28 | 07:25:43 | 1m15s
S641_S650 | S645 | SPM781-Complete-Functional-Specification.md | 07:20:56 | 07:26:12 | 5m16s
S641_S650 | S650 | SPM800-Complete-Functional-Specification.md | 07:19:05 | 07:28:08 | 9m3s
S641_S650 | S644 | SST988-ERD.md | 07:25:44 | 07:28:34 | 2m50s
S641_S650 | S647 | SPM108-Business-Rules-Wiki.md | 07:30:55 | 07:31:14 | 19s
S641_S650 | S647 | SPM108-User-Stories.md | 07:31:14 | 07:32:13 | 59s
S641_S650 | S642 | KSC503-Business-Rules-Wiki.md | 07:29:18 | 07:33:00 | 3m42s
S641_S650 | S650 | SPM800-Complete-Functional-Specification.md | 07:33:16 | 07:33:17 | 1s
S641_S650 | S647 | SPM108-User-Stories.md | 07:32:29 | 07:33:40 | 1m11s
S641_S650 | S642 | KSC503-User-Stories.md | 07:33:00 | 07:34:27 | 1m27s
S641_S650 | S647 | SPM108-ERD.md | 07:33:40 | 07:34:31 | 51s
S641_S650 | S641 | KSC504-Complete-Functional-Specification.md | 07:24:14 | 07:36:28 | 12m14s
S641_S650 | S642 | KSC503-ERD.md | 07:34:27 | 07:37:23 | 2m56s
S641_S650 | S642 | KSC503-User-Stories.md | 07:35:54 | 07:38:02 | 2m8s
S641_S650 | S644 | SST988-Complete-Functional-Specification.md | 07:28:34 | 07:39:21 | 10m47s
S641_S650 | S642 | KSC503-ERD.md | 07:38:02 | 07:39:27 | 1m25s
S641_S650 | S648 | SPM812-Business-Rules-Wiki.md | 07:37:13 | 07:39:36 | 2m23s
S641_S650 | S647 | SPM108-Complete-Functional-Specification.md | 07:35:02 | 07:40:31 | 5m29s
S641_S650 | S648 | SPM812-User-Stories.md | 07:39:36 | 07:40:54 | 1m18s
S641_S650 | S648 | SPM812-ERD.md | 07:40:54 | 07:42:44 | 1m50s
S641_S650 | S645 | SPM781-Business-Rules-Wiki.md | 07:43:43 | 07:44:19 | 36s
S641_S650 | S648 | SPM812-User-Stories.md | 07:43:00 | 07:45:00 | 2m0s
S641_S650 | S645 | SPM781-ERD.md | 07:44:19 | 07:45:01 | 42s
S641_S650 | S642 | KSC503-Complete-Functional-Specification.md | 07:39:27 | 07:45:14 | 5m47s
S641_S650 | S645 | SPM781-Complete-Functional-Specification.md | 07:45:01 | 07:48:45 | 3m44s
S641_S650 | S649 | SPM796-Business-Rules-Wiki.md | 07:47:17 | 07:50:05 | 2m48s
S641_S650 | S649 | SPM796-User-Stories.md | 07:50:06 | 07:50:59 | 53s
S641_S650 | S649 | SPM796-ERD.md | 07:50:59 | 07:52:45 | 1m46s
S641_S650 | S649 | SPM796-Business-Rules-Wiki.md | 07:51:33 | 07:53:07 | 1m34s
S641_S650 | S649 | SPM796-User-Stories.md | 07:53:07 | 07:53:14 | 7s
S641_S650 | S649 | SPM796-User-Stories.md | 07:53:34 | 07:54:45 | 1m11s
S641_S650 | S648 | SPM812-ERD.md | 07:45:00 | 07:55:00 | 10m0s
S641_S650 | S644 | SST988-Business-Rules-Wiki.md | 07:49:26 | 07:55:29 | 6m3s
S641_S650 | S649 | SPM796-ERD.md | 07:54:45 | 07:56:21 | 1m36s
S641_S650 | S644 | SST988-User-Stories.md | 07:55:29 | 07:57:03 | 1m34s
S641_S650 | S648 | SPM812-Complete-Functional-Specification.md | 07:55:00 | 07:59:54 | 4m54s
S641_S650 | S644 | SST988-ERD.md | 07:57:03 | 07:59:56 | 2m53s
S641_S650 | S641 | KSC504-Complete-Functional-Specification.md | 08:00:53 | 08:02:15 | 1m22s
S641_S650 | S649 | SPM796-Complete-Functional-Specification.md | 07:57:30 | 08:07:00 | 9m30s
S641_S650 | S649 | SPM796-Business-Rules-Wiki.md | 08:11:16 | 08:11:24 | 8s
S641_S650 | S649 | SPM796-User-Stories.md | 08:11:24 | 08:12:37 | 1m13s
S641_S650 | S649 | SPM796-ERD.md | 08:12:37 | 08:14:29 | 1m52s
S641_S650 | S649 | SPM796-Complete-Functional-Specification.md | 08:14:29 | 08:16:32 | 2m3s
S651_S660 | S653 | SPM012-Business-Rules-Wiki.md | 08:55:22 | 08:58:16 | 2m54s
S651_S660 | S654 | SPM016-Business-Rules-Wiki.md | 08:56:06 | 08:58:39 | 2m33s
S651_S660 | S651 | SPM798-Business-Rules-Wiki.md | 08:56:25 | 08:58:41 | 2m16s
S651_S660 | S653 | SPM012-User-Stories.md | 08:58:16 | 08:59:47 | 1m31s
S651_S660 | S654 | SPM016-User-Stories.md | 08:58:39 | 08:59:48 | 1m9s
S651_S660 | S651 | SPM798-User-Stories.md | 08:58:41 | 09:00:26 | 1m45s
S651_S660 | S651 | SPM798-ERD.md | 09:00:26 | 09:01:30 | 1m4s
S651_S660 | S653 | SPM012-ERD.md | 08:59:47 | 09:01:41 | 1m54s
S651_S660 | S660 | SPM118-Business-Rules-Wiki.md | 09:01:04 | 09:04:19 | 3m15s
S651_S660 | S654 | SPM016-ERD.md | 08:59:48 | 09:05:50 | 6m2s
S651_S660 | S660 | SPM118-User-Stories.md | 09:04:19 | 09:05:51 | 1m32s
S651_S660 | S653 | SPM012-Complete-Functional-Specification.md | 09:01:41 | 09:07:21 | 5m40s
S651_S660 | S651 | SPM798-Complete-Functional-Specification.md | 09:01:30 | 09:07:57 | 6m27s
S651_S660 | S654 | SPM016-Complete-Functional-Specification.md | 09:06:19 | 09:08:10 | 1m51s
S651_S660 | S660 | SPM118-ERD.md | 09:05:51 | 09:08:56 | 3m5s
S651_S660 | S658 | SPM826-Business-Rules-Wiki.md | 09:13:44 | 09:14:59 | 1m15s
S651_S660 | S658 | SPM826-User-Stories.md | 09:14:59 | 09:15:32 | 33s
S651_S660 | S660 | SPM118-Complete-Functional-Specification.md | 09:08:57 | 09:15:35 | 6m38s
S651_S660 | S658 | SPM826-ERD.md | 09:15:32 | 09:16:13 | 41s
S651_S660 | S658 | SPM826-Complete-Functional-Specification.md | 09:16:13 | 09:20:32 | 4m19s
S651_S660 | S659 | SPM830-Business-Rules-Wiki.md | 09:27:19 | 09:28:41 | 1m22s
S651_S660 | S659 | SPM830-User-Stories.md | 09:28:41 | 09:29:14 | 33s
S651_S660 | S659 | SPM830-ERD.md | 09:29:14 | 09:30:10 | 56s
S641_S650 | S644 | SST988-Business-Rules-Wiki.md | 09:23:06 | 09:34:00 | 10m54s
S641_S650 | S644 | SST988-User-Stories.md | 09:34:00 | 09:41:00 | 7m0s
S641_S650 | S644 | SST988-ERD.md | 09:41:00 | 09:43:00 | 2m0s
S651_S660 | S652 | SPM153-Business-Rules-Wiki.md | 09:30:23 | 11:46:26 | 16m3s
S651_S660 | S656 | SPM170-Business-Rules-Wiki.md | 09:05:58 | 11:47:08 | 41m10s
S651_S660 | S659 | SPM830-Complete-Functional-Specification.md | 09:30:10 | 11:49:08 | 18m58s
S651_S660 | S656 | SPM170-User-Stories.md | 11:49:26 | 11:49:26 | 0s
S651_S660 | S652 | SPM153-User-Stories.md | 11:47:08 | 11:49:29 | 2m21s
S651_S660 | S656 | SPM170-Business-Rules-Wiki.md | 11:47:54 | 11:52:30 | 4m36s
S651_S660 | S655 | SPM019-Business-Rules-Wiki.md | 11:49:18 | 11:52:43 | 3m25s
S651_S660 | S652 | SPM153-ERD.md | 11:50:02 | 11:54:06 | 4m4s
S651_S660 | S656 | SPM170-User-Stories.md | 11:52:30 | 11:54:56 | 2m26s
S651_S660 | S655 | SPM019-User-Stories.md | 11:52:43 | 11:54:57 | 2m14s
S651_S660 | S657 | SPM823-Business-Rules-Wiki.md | 11:52:06 | 11:55:24 | 3m18s
S651_S660 | S656 | SPM170-ERD.md | 11:56:17 | 11:56:17 | 0s
S651_S660 | S657 | SPM823-User-Stories.md | 11:55:24 | 11:56:33 | 1m9s
S651_S660 | S655 | SPM019-ERD.md | 11:54:57 | 11:56:34 | 1m37s
S651_S660 | S657 | SPM823-ERD.md | 11:56:33 | 11:57:55 | 1m22s
S651_S660 | S655 | SPM019-Complete-Functional-Specification.md | 11:56:34 | 12:02:41 | 6m7s
S651_S660 | S657 | SPM823-Complete-Functional-Specification.md | 11:57:56 | 12:03:57 | 6m1s
S651_S660 | S652 | SPM153-Complete-Functional-Specification.md | 11:54:06 | 12:10:52 | 16m46s
S651_S660 | S652 | SPM153-Business-Rules-Wiki.md | 12:10:01 | 12:10:59 | 58s
S651_S660 | S656 | SPM170-Complete-Functional-Specification.md | 12:05:06 | 12:11:05 | 5m59s
S651_S660 | S656 | SPM170-Business-Rules-Wiki.md | 12:11:29 | 12:12:29 | 1m0s
S651_S660 | S656 | SPM170-ERD.md | 12:11:29 | 12:12:29 | 1m0s
S651_S660 | S656 | SPM170-Business-Rules-Wiki.md | 12:12:29 | 12:13:44 | 1m15s
S651_S660 | S656 | SPM170-Complete-Functional-Specification.md | 12:13:34 | 12:14:49 | 1m15s
S641_S650 | S644 | SST988-Complete-Functional-Specification.md | 09:43:00 | 12:18:10 | 35m10s
S661_S670 | S661 | SPM122-User-Stories.md | 12:24:28 | 12:25:02 | 34s
S661_S670 | S661 | SPM122-ERD.md | 12:25:21 | 12:26:00 | 39s
S661_S670 | S661 | SPM122-Complete-Functional-Specification.md | 12:31:20 | 12:33:20 | 2m0s
S661_S670 | S670 | SFC739-Business-Rules-Wiki.md | 12:42:18 | 12:43:43 | 1m25s
S661_S670 | S663 | SPM155-Business-Rules-Wiki.md | 12:42:07 | 12:43:44 | 1m37s
S661_S670 | S666 | SST545-Business-Rules-Wiki.md | 12:42:52 | 12:44:14 | 1m22s
S661_S670 | S670 | SFC739-User-Stories.md | 12:43:43 | 12:44:33 | 50s
S661_S670 | S663 | SPM155-User-Stories.md | 12:43:45 | 12:44:38 | 53s
S661_S670 | S667 | SST538-Business-Rules-Wiki.md | 12:43:44 | 12:44:41 | 57s
S661_S670 | S666 | SST545-User-Stories.md | 12:44:14 | 12:44:57 | 43s
S661_S670 | S667 | SST538-User-Stories.md | 12:44:41 | 12:45:16 | 35s
S661_S670 | S664 | SST969-Business-Rules-Wiki.md | 12:44:10 | 12:45:29 | 1m19s
S661_S670 | S665 | STC788-Business-Rules-Wiki.md | 12:44:11 | 12:45:31 | 1m20s
S661_S670 | S668 | SST702-Business-Rules-Wiki.md | 12:43:52 | 12:45:31 | 1m39s
S661_S670 | S663 | SPM155-ERD.md | 12:44:38 | 12:45:32 | 54s
S661_S670 | S666 | SST545-ERD.md | 12:44:57 | 12:45:54 | 57s
S661_S670 | S670 | SFC739-ERD.md | 12:44:33 | 12:46:02 | 1m29s
S661_S670 | S662 | SPM160-Business-Rules-Wiki.md | 12:44:26 | 12:46:09 | 1m43s
S661_S670 | S664 | SST969-User-Stories.md | 12:45:29 | 12:46:23 | 54s
S661_S670 | S665 | STC788-User-Stories.md | 12:45:31 | 12:46:30 | 59s
S661_S670 | S668 | SST702-User-Stories.md | 12:45:43 | 12:46:54 | 1m11s
S661_S670 | S664 | SST969-ERD.md | 12:46:23 | 12:47:11 | 48s
S661_S670 | S662 | SPM160-User-Stories.md | 12:46:22 | 12:47:25 | 1m3s
S661_S670 | S668 | SST702-ERD.md | 12:46:54 | 12:48:01 | 1m7s
S661_S670 | S662 | SPM160-ERD.md | 12:47:25 | 12:49:02 | 1m37s
S661_S670 | S667 | SST538-ERD.md | 12:45:16 | 12:49:04 | 3m48s
S661_S670 | S663 | SPM155-Complete-Functional-Specification.md | 12:45:32 | 12:49:37 | 4m5s
S661_S670 | S666 | SST545-Complete-Functional-Specification.md | 12:45:54 | 12:49:41 | 3m47s
S661_S670 | S664 | SST969-Complete-Functional-Specification.md | 12:47:11 | 12:51:01 | 3m50s
S661_S670 | S670 | SFC739-Complete-Functional-Specification.md | 12:46:02 | 12:51:28 | 5m26s
S661_S670 | S669 | SST741-Business-Rules-Wiki.md | 12:49:51 | 12:53:10 | 3m19s
S661_S670 | S665 | STC788-Complete-Functional-Specification.md | 12:53:35 | 12:53:55 | 20s
S661_S670 | S669 | SST741-User-Stories.md | 12:53:10 | 12:53:58 | 48s
S661_S670 | S662 | SPM160-Complete-Functional-Specification.md | 12:49:02 | 12:55:15 | 6m13s
S661_S670 | S669 | SST741-ERD.md | 12:53:58 | 12:55:43 | 1m45s
S661_S670 | S668 | SST702-Complete-Functional-Specification.md | 12:48:01 | 12:57:25 | 9m24s
S661_S670 | S669 | SST741-Complete-Functional-Specification.md | 12:55:43 | 13:01:43 | 6m0s
S671_S680 | S678 | SFC753-Business-Rules-Wiki.md | 13:17:00 | 13:18:06 | 1m6s
S671_S680 | S678 | SFC753-User-Stories.md | 13:18:07 | 13:18:37 | 30s
S671_S680 | S675 | SFC712-Business-Rules-Wiki.md | 13:17:36 | 13:18:54 | 1m18s
S671_S680 | S680 | SFC809-Business-Rules-Wiki.md | 13:17:55 | 13:19:22 | 1m27s
S671_S680 | S678 | SFC753-ERD.md | 13:18:38 | 13:19:36 | 58s
S671_S680 | S675 | SFC712-User-Stories.md | 13:19:02 | 13:19:36 | 34s
S671_S680 | S672 | SFC752-Business-Rules-Wiki.md | 13:18:54 | 13:20:17 | 1m23s
S671_S680 | S675 | SFC712-ERD.md | 13:19:37 | 13:20:31 | 54s
S671_S680 | S679 | SFC760-Business-Rules-Wiki.md | 13:19:09 | 13:20:32 | 1m23s
S671_S680 | S676 | SFC703-Business-Rules-Wiki.md | 13:19:14 | 13:20:41 | 1m27s
S671_S680 | S677 | SFC713-Business-Rules-Wiki.md | 13:19:49 | 13:20:50 | 1m1s
S671_S680 | S680 | SFC809-ERD.md | 13:20:06 | 13:20:57 | 51s
S671_S680 | S679 | SFC760-User-Stories.md | 13:20:32 | 13:21:11 | 39s
S671_S680 | S672 | SFC752-User-Stories.md | 13:20:17 | 13:21:12 | 55s
S671_S680 | S677 | SFC713-User-Stories.md | 13:20:50 | 13:21:19 | 29s
S671_S680 | S676 | SFC703-User-Stories.md | 13:20:41 | 13:21:45 | 1m4s
S671_S680 | S673 | SFC742-Business-Rules-Wiki.md | 13:20:21 | 13:21:51 | 1m30s
S671_S680 | S678 | SFC753-Complete-Functional-Specification.md | 13:19:37 | 13:22:08 | 2m31s
S671_S680 | S677 | SFC713-ERD.md | 13:21:20 | 13:22:10 | 50s
S671_S680 | S679 | SFC760-ERD.md | 13:21:11 | 13:22:16 | 1m5s
S671_S680 | S673 | SFC742-User-Stories.md | 13:21:51 | 13:23:17 | 1m26s
S671_S680 | S677 | SFC713-Complete-Functional-Specification.md | 13:22:10 | 13:24:55 | 2m45s
S671_S680 | S675 | SFC712-Complete-Functional-Specification.md | 13:20:32 | 13:25:45 | 5m13s
S671_S680 | S674 | SFC707-Business-Rules-Wiki.md | 13:24:21 | 13:25:50 | 1m29s
S671_S680 | S679 | SFC760-Complete-Functional-Specification.md | 13:22:16 | 13:26:11 | 3m55s
S671_S680 | S673 | SFC742-ERD.md | 13:23:17 | 13:26:23 | 3m6s
S671_S680 | S674 | SFC707-User-Stories.md | 13:25:51 | 13:26:53 | 1m2s
S671_S680 | S672 | SFC752-ERD.md | 13:21:12 | 13:28:40 | 7m28s
S671_S680 | S680 | SFC809-Complete-Functional-Specification.md | 13:20:57 | 13:29:10 | 8m13s
S671_S680 | S671 | SFC763-Complete-Functional-Specification.md | 13:29:10 | 13:29:50 | 40s
S671_S680 | S674 | SFC707-ERD.md | 13:26:53 | 13:30:08 | 3m15s
S671_S680 | S676 | SFC703-Complete-Functional-Specification.md | 13:30:04 | 13:30:57 | 53s
S671_S680 | S673 | SFC742-Complete-Functional-Specification.md | 13:26:23 | 13:31:39 | 5m16s
S671_S680 | S674 | SFC707-Complete-Functional-Specification.md | 13:30:09 | 13:35:00 | 4m51s
S681_S690 | S685 | SFC742C2-Business-Rules-Wiki.md | 23:18:35 | 23:22:52 | 4m17s
S681_S690 | S685 | SFC742C2-User-Stories.md | 23:22:52 | 23:24:50 | 1m58s
S681_S690 | S685 | SFC742C2-ERD.md | 23:24:50 | 23:29:23 | 4m33s
S681_S690 | S684 | SFC781-Business-Rules-Wiki.md | 23:30:13 | 23:35:53 | 5m40s
S681_S690 | S687 | SXM626-Business-Rules-Wiki.md | 23:31:52 | 23:36:32 | 4m40s
S681_S690 | S684 | SFC781-User-Stories.md | 23:36:01 | 23:37:47 | 1m46s
S681_S690 | S687 | SXM626-User-Stories.md | 23:36:32 | 23:38:27 | 1m55s
S681_S690 | S684 | SFC781-ERD.md | 23:37:52 | 23:40:54 | 3m2s
S681_S690 | S685 | SFC742C2-Complete-Functional-Specification.md | 23:29:23 | 23:43:47 | 14m24s
S681_S690 | S687 | SXM626-ERD.md | 23:38:27 | 23:47:46 | 9m19s
S681_S690 | S687 | SXM626-Business-Rules-Wiki.md | 23:43:33 | 23:49:23 | 5m50s
S681_S690 | S687 | SXM626-User-Stories.md | 23:49:23 | 23:51:24 | 2m1s
S681_S690 | S689 | SXM631-Business-Rules-Wiki.md | 23:42:10 | 23:53:06 | 10m56s
S681_S690 | S682 | SFC773-Business-Rules-Wiki.md | 23:28:55 | 23:54:52 | 25m57s
S681_S690 | S689 | SXM631-User-Stories.md | 23:52:53 | 23:55:10 | 2m17s
S681_S690 | S687 | SXM626-ERD.md | 23:51:24 | 23:55:32 | 4m8s
S681_S690 | S682 | SFC773-User-Stories.md | 23:54:52 | 23:56:31 | 1m39s
S681_S690 | S690 | SST959-Business-Rules-Wiki.md | 23:54:12 | 23:58:31 | 4m19s
S681_S690 | S686 | SFC776-Business-Rules-Wiki.md | 23:31:31 | 00:02:18 | 30m47s
S681_S690 | S684 | SFC781-Complete-Functional-Specification.md | 23:41:02 | 00:03:20 | 22m18s
S681_S690 | S686 | SFC776-User-Stories.md | 00:02:39 | 00:04:15 | 1m36s
S681_S690 | S682 | SFC773-ERD.md | 23:56:31 | 00:04:26 | 7m55s
S681_S690 | S686 | SFC776-ERD.md | 00:04:58 | 00:06:36 | 1m38s
S681_S690 | S683 | SFC659-Business-Rules-Wiki.md | 00:06:59 | 00:08:09 | 1m10s
S681_S690 | S683 | SFC659-User-Stories.md | 00:09:21 | 00:09:30 | 9s
S681_S690 | S690 | SST959-User-Stories.md | 23:58:31 | 00:09:37 | 11m6s
S681_S690 | S682 | SFC773-Complete-Functional-Specification.md | 00:04:26 | 00:12:31 | 8m5s
S681_S690 | S688 | SXM628-Business-Rules-Wiki.md | 00:08:15 | 00:13:42 | 5m27s
S681_S690 | S683 | SFC659-ERD.md | 00:10:41 | 00:13:50 | 3m9s
S681_S690 | S688 | SXM628-User-Stories.md | 00:13:42 | 00:15:21 | 1m39s
S681_S690 | S687 | SXM626-Complete-Functional-Specification.md | 23:55:32 | 00:58:19 | 2m47s
S681_S690 | S683 | SFC659-Complete-Functional-Specification.md | 00:13:50 | 00:59:23 | 45m33s
S681_S690 | S686 | SFC776-Complete-Functional-Specification.md | 00:54:34 | 01:03:37 | 9m3s
S681_S690 | S690 | SST959-ERD.md | 00:09:37 | 01:07:28 | 57m51s
S681_S690 | S690 | SST959-Complete-Functional-Specification.md | 01:07:28 | 01:08:30 | 1m2s
S681_S690 | S688 | SXM628-Complete-Functional-Specification.md | 02:33:55 | 02:37:54 | 3m59s
S691_S700 | S697 | SXM678-Business-Rules-Wiki.md | 06:21:10 | 06:22:46 | 1m36s
S691_S700 | S697 | SXM678-User-Stories.md | 06:22:46 | 06:23:24 | 38s
S691_S700 | S697 | SXM678-ERD.md | 06:23:24 | 06:24:52 | 1m28s
S691_S700 | S695 | SXM636-Business-Rules-Wiki.md | 06:24:34 | 06:28:19 | 3m45s
S691_S700 | S697 | SXM678-Complete-Functional-Specification.md | 06:24:53 | 06:29:30 | 4m37s
S691_S700 | S695 | SXM636-User-Stories.md | 06:28:19 | 06:30:12 | 1m53s
S691_S700 | S696 | SXM670-Business-Rules-Wiki.md | 06:29:05 | 06:31:50 | 2m45s
S691_S700 | S693 | SFC805-Business-Rules-Wiki.md | 06:28:35 | 06:31:52 | 3m17s
S691_S700 | S691 | SST593-User-Stories.md | 06:28:22 | 06:32:22 | 4m0s
S691_S700 | S695 | SXM636-ERD.md | 06:30:12 | 06:32:51 | 2m39s
S691_S700 | S698 | SXM669-Business-Rules-Wiki.md | 06:29:47 | 06:32:53 | 3m6s
S691_S700 | S693 | SFC805-User-Stories.md | 06:31:52 | 06:33:26 | 1m34s
S691_S700 | S696 | SXM670-User-Stories.md | 06:31:50 | 06:33:38 | 1m48s
S691_S700 | S698 | SXM669-User-Stories.md | 06:33:01 | 06:34:21 | 1m20s
S691_S700 | S692 | SFC802-Business-Rules-Wiki.md | 06:32:44 | 06:35:07 | 2m23s
S691_S700 | S696 | SXM670-ERD.md | 06:33:38 | 06:35:13 | 1m35s
S691_S700 | S700 | SPM990-Business-Rules-Wiki.md | 06:31:40 | 06:35:14 | 3m34s
S691_S700 | S694 | SXM632-Business-Rules-Wiki.md | 06:33:02 | 06:36:12 | 3m10s
S691_S700 | S692 | SFC802-User-Stories.md | 06:35:07 | 06:36:24 | 1m17s
S691_S700 | S693 | SFC805-ERD.md | 06:33:26 | 06:36:42 | 3m16s
S691_S700 | S694 | SXM632-User-Stories.md | 06:36:13 | 06:38:26 | 2m13s
S691_S700 | S692 | SFC802-ERD.md | 06:36:24 | 06:38:41 | 2m17s
S691_S700 | S691 | SST593-Complete-Functional-Specification.md | 06:32:22 | 06:41:17 | 8m55s
S691_S700 | S698 | SXM669-ERD.md | 06:34:36 | 06:42:19 | 7m43s
S691_S700 | S692 | SFC802-Complete-Functional-Specification.md | 06:38:41 | 06:42:34 | 3m53s
S691_S700 | S696 | SXM670-Complete-Functional-Specification.md | 06:35:13 | 06:45:06 | 9m53s
S691_S700 | S695 | SXM636-Complete-Functional-Specification.md | 06:32:51 | 06:49:10 | 16m19s
S691_S700 | S694 | SXM632-ERD.md | 06:38:27 | 06:49:18 | 10m51s
S691_S700 | S700 | SPM990-User-Stories.md | 06:48:10 | 06:49:28 | 1m18s
S691_S700 | S700 | SPM990-ERD.md | 06:49:28 | 06:50:30 | 1m2s
S691_S700 | S693 | SFC805-Complete-Functional-Specification.md | 06:36:42 | 06:52:54 | 16m12s
S691_S700 | S699 | SXM680-Business-Rules-Wiki.md | 06:51:40 | 06:53:00 | 1m20s
S691_S700 | S699 | SXM680-User-Stories.md | 06:53:00 | 06:53:32 | 32s
S691_S700 | S700 | SPM990-Complete-Functional-Specification.md | 06:50:30 | 06:53:57 | 3m27s
S691_S700 | S699 | SXM680-ERD.md | 06:53:32 | 06:54:44 | 1m12s
S691_S700 | S694 | SXM632-Complete-Functional-Specification.md | 06:49:18 | 06:55:07 | 5m49s
S691_S700 | S699 | SXM680-Complete-Functional-Specification.md | 06:54:44 | 06:56:31 | 1m47s
S701_S710 | S703 | SPM077-Business-Rules-Wiki.md | 07:39:18 | 07:42:15 | 2m57s
S701_S710 | S703 | SPM077-User-Stories.md | 07:42:27 | 07:44:11 | 1m44s
S701_S710 | S706 | SWS537-Business-Rules-Wiki.md | 07:42:49 | 07:45:36 | 2m47s
S701_S710 | S702 | SPM068-Business-Rules-Wiki.md | 07:44:10 | 07:46:06 | 1m56s
S701_S710 | S706 | SWS537-User-Stories.md | 07:45:43 | 07:46:47 | 1m4s
S701_S710 | S703 | SPM077-ERD.md | 07:44:17 | 07:47:23 | 3m6s
S701_S710 | S702 | SPM068-User-Stories.md | 07:46:06 | 07:47:57 | 1m51s
S701_S710 | S706 | SWS537-ERD.md | 07:46:48 | 07:48:36 | 1m48s
S701_S710 | S708 | SWS541-Business-Rules-Wiki.md | 07:46:44 | 07:50:16 | 3m32s
S701_S710 | S702 | SPM068-ERD.md | 07:47:57 | 07:50:50 | 2m53s
S701_S710 | S708 | SWS541-User-Stories.md | 07:50:17 | 07:52:02 | 1m45s
S701_S710 | S709 | SWS561-Business-Rules-Wiki.md | 07:50:31 | 07:52:43 | 2m12s
S701_S710 | S708 | SWS541-ERD.md | 07:52:02 | 07:54:52 | 2m50s
S701_S710 | S706 | SWS537-Complete-Functional-Specification.md | 07:48:36 | 07:54:59 | 6m23s
S701_S710 | S709 | SWS561-User-Stories.md | 07:52:50 | 07:55:44 | 2m54s
S701_S710 | S703 | SPM077-Complete-Functional-Specification.md | 07:47:32 | 07:56:06 | 8m34s
S701_S710 | S702 | SPM068-Complete-Functional-Specification.md | 07:50:50 | 07:56:28 | 5m38s
S701_S710 | S704 | SPM083-Business-Rules-Wiki.md | 07:46:58 | 07:56:51 | 9m53s
S701_S710 | S709 | SWS561-ERD.md | 07:55:52 | 07:57:09 | 1m17s
S701_S710 | S704 | SPM083-User-Stories.md | 07:57:08 | 07:58:42 | 1m34s
S701_S710 | S704 | SPM083-ERD.md | 07:58:49 | 07:59:44 | 55s
S701_S710 | S701 | SPM073-Business-Rules-Wiki.md | 07:57:20 | 07:59:49 | 2m29s
S701_S710 | S708 | SWS541-Complete-Functional-Specification.md | 07:54:52 | 08:28:54 | 34m2s
S701_S710 | S709 | SWS561-Complete-Functional-Specification.md | 07:58:39 | 08:35:00 | 36m21s
S701_S710 | S705 | SWS556-Business-Rules-Wiki.md | 10:18:29 | 10:20:42 | 2m13s
S701_S710 | S705 | SWS556-User-Stories.md | 10:20:52 | 10:21:27 | 35s
S701_S710 | S705 | SWS556-ERD.md | 10:22:08 | 10:23:03 | 55s
S701_S710 | S704 | SPM083-Complete-Functional-Specification.md | 10:23:57 | 10:29:21 | 5m24s
S701_S710 | S705 | SWS556-Complete-Functional-Specification.md | 10:32:05 | 10:32:20 | 15s
S701_S710 | S710 | SWS580-Business-Rules-Wiki.md | 10:30:41 | 10:32:39 | 1m58s
S701_S710 | S710 | SWS580-User-Stories.md | 10:32:44 | 10:34:01 | 1m17s
S701_S710 | S710 | SWS580-ERD.md | 10:34:01 | 10:35:11 | 1m10s
S701_S710 | S701 | SPM073-User-Stories.md | 10:38:01 | 10:40:24 | 2m23s
S701_S710 | S701 | SPM073-ERD.md | 10:40:24 | 10:41:55 | 1m31s
S701_S710 | S707 | SWS564-Business-Rules-Wiki.md | 10:41:30 | 10:47:50 | 6m20s
S701_S710 | S701 | SPM073-Complete-Functional-Specification.md | 10:41:55 | 10:48:42 | 6m47s
S701_S710 | S710 | SWS580-Complete-Functional-Specification.md | 10:35:11 | 10:51:32 | 16m21s
S701_S710 | S707 | SWS564-User-Stories.md | 10:47:55 | 10:53:40 | 5m45s
S701_S710 | S707 | SWS564-ERD.md | 10:53:45 | 10:59:20 | 5m35s
S701_S710 | S707 | SWS564-Complete-Functional-Specification.md | 10:59:25 | 11:26:40 | 27m15s
S711_S720 | S713 | SPM698-Business-Rules-Wiki.md | 11:32:56 | 11:35:47 | 2m51s
S711_S720 | S713 | SPM698-User-Stories.md | 11:35:53 | 17:10:47 | 34m54s
S711_S720 | S719 | SXM506-Business-Rules-Wiki.md | 11:26:05 | 17:11:22 | 45m17s
S711_S720 | S719 | SXM506-User-Stories.md | 17:11:22 | 17:14:15 | 2m53s
S711_S720 | S719 | SXM506-ERD.md | 17:14:15 | 17:17:44 | 3m29s
S711_S720 | S713 | SPM698-ERD.md | 17:10:47 | 17:19:24 | 8m37s
S711_S720 | S712 | SWS549-Business-Rules-Wiki.md | 17:13:35 | 17:22:10 | 8m35s
S711_S720 | S719 | SXM506-Complete-Functional-Specification.md | 17:17:44 | 17:27:56 | 10m12s
S711_S720 | S712 | SWS549-User-Stories.md | 17:22:47 | 17:28:04 | 5m17s
S711_S720 | S712 | SWS549-ERD.md | 17:30:02 | 17:37:00 | 6m58s
S711_S720 | S713 | SPM698-Complete-Functional-Specification.md | 17:19:24 | 17:39:24 | 20m0s
S711_S720 | S720 | SRM511-Business-Rules-Wiki.md | 17:43:01 | 17:46:55 | 3m54s
S711_S720 | S720 | SRM511-User-Stories.md | 17:47:12 | 17:49:59 | 2m47s
S711_S720 | S712 | SWS549-Complete-Functional-Specification.md | 17:40:23 | 17:52:08 | 11m45s
S711_S720 | S720 | SRM511-ERD.md | 17:52:31 | 17:56:49 | 4m18s
S711_S720 | S716 | SGM532-Complete-Functional-Specification.md | 18:01:05 | 18:02:41 | 1m36s
S711_S720 | S711 | SWS581-Business-Rules-Wiki.md | 18:07:56 | 18:11:37 | 3m41s
S711_S720 | S711 | SWS581-User-Stories.md | 18:11:37 | 18:12:11 | 34s
S711_S720 | S711 | SWS581-ERD.md | 18:12:11 | 18:13:16 | 1m5s
S711_S720 | S720 | SRM511-Complete-Functional-Specification.md | 17:56:48 | 18:16:04 | 19m16s
S711_S720 | S711 | SWS581-Business-Rules-Wiki.md | 18:19:27 | 18:19:45 | 18s
S711_S720 | S711 | SWS581-User-Stories.md | 18:19:45 | 18:20:02 | 17s
S711_S720 | S711 | SWS581-ERD.md | 18:20:02 | 18:20:24 | 22s
S711_S720 | S714 | SPM729-Business-Rules-Wiki.md | 18:19:24 | 18:21:12 | 1m48s
S711_S720 | S711 | SWS581-Complete-Functional-Specification.md | 18:13:16 | 18:22:22 | 9m6s
S711_S720 | S714 | SPM729-User-Stories.md | 18:21:12 | 18:22:53 | 1m41s
S711_S720 | S714 | SPM729-ERD.md | 18:22:53 | 18:24:13 | 1m20s
S711_S720 | S714 | SPM729-Complete-Functional-Specification.md | 18:24:13 | 18:27:06 | 2m53s
S721_S730 | S726 | SPM791-ERD.md | 18:36:14 | 18:38:59 | 2m45s
S721_S730 | S726 | SPM791-Complete-Functional-Specification.md | 18:37:05 | 18:38:59 | 1m54s
S721_S730 | S726 | SPM791-Business-Rules-Wiki.md | 18:36:14 | 18:38:59 | 2m45s
S721_S730 | S726 | SPM791-User-Stories.md | 18:36:14 | 18:38:59 | 2m45s
S721_S730 | S724 | SXM692-Business-Rules-Wiki.md | 18:43:05 | 18:43:38 | 33s
S721_S730 | S724 | SXM692-User-Stories.md | 18:43:38 | 18:44:00 | 22s
S721_S730 | S724 | SXM692-ERD.md | 18:44:00 | 18:44:19 | 19s
S721_S730 | S724 | SXM692-Complete-Functional-Specification.md | 18:44:19 | 18:45:18 | 59s
S721_S730 | S725 | SCI600-Business-Rules-Wiki.md | 18:47:43 | 18:48:27 | 44s
S721_S730 | S725 | SCI600-User-Stories.md | 18:48:32 | 18:48:59 | 27s
S721_S730 | S725 | SCI600-ERD.md | 18:49:31 | 18:50:20 | 49s
S721_S730 | S725 | SCI600-Complete-Functional-Specification.md | 18:51:22 | 18:52:15 | 53s
S751_S760 | S755 | SGM691-Business-Rules-Wiki.md | 19:13:38 | 19:28:49 | 15m11s
S751_S760 | S755 | SGM691-User-Stories.md | 19:28:49 | 19:29:39 | 50s
S751_S760 | S755 | SGM691-ERD.md | 19:29:39 | 19:31:14 | 1m35s
S751_S760 | S755 | SGM691-Complete-Functional-Specification.md | 19:31:14 | 19:33:16 | 2m2s

## Per-module active totals (sum of doc durations)

| Module | Seconds | Duration |
|---|---|---|
S602 | -590433 | -165h-1m
S603 | -590346 | -164h-60m
S604 | -590359 | -164h-60m
S605 | -590062 | -164h-55m
S606 | -589645 | -164h-48m
S607 | -586242 | -163h-51m
S608 | -587919 | -164h-19m
S609 | -586875 | -164h-2m
S610 | -588503 | -164h-29m
S611 | -578762 | -161h-47m
S612 | -579381 | -161h-57m
S613 | -578864 | -161h-48m
S614 | -578536 | -161h-43m
S615 | -1294428 | -360h-34m
S616 | -1433512 | -399h-12m
S617 | -579668 | -162h-2m
S618 | -579143 | -161h-53m
S619 | -579867 | -162h-5m
S620 | -578725 | -161h-46m
S621 | -569676 | -159h-15m
S622 | -567248 | -158h-35m
S623 | -569299 | -159h-9m
S624 | -569022 | -159h-4m
S625 | -569541 | -159h-13m
S626 | -571321 | -159h-43m
S627 | -1130853 | -315h-8m
S628 | -568829 | -159h-1m
S629 | -567680 | -158h-42m
S630 | -566926 | -158h-29m
S631 | -559421 | -156h-24m
S632 | -559603 | -156h-27m
S633 | -558015 | -156h-1m
S634 | -1109414 | -309h-11m
S635 | -559057 | -156h-18m
S636 | -558790 | -156h-14m
S637 | -559952 | -156h-33m
S638 | -558443 | -156h-8m
S639 | -560579 | -156h-43m
S640 | -1112543 | -310h-3m
S641 | -647524 | -180h-53m
S642 | -775191 | -216h-20m
S643 | -522945 | -146h-16m
S644 | -1381010 | -384h-37m
S645 | -907109 | -252h-59m
S646 | -521963 | -145h-60m
S647 | -647041 | -180h-45m
S648 | -771856 | -215h-25m
S649 | -1533690 | -427h-2m
S650 | -650526 | -181h-43m
S651 | -496582 | -138h-57m
S652 | -567858 | -158h-45m
S653 | -496671 | -138h-58m
S654 | -496349 | -138h-53m
S655 | -454681 | -127h-19m
S656 | -1133247 | -315h-48m
S657 | -454267 | -127h-12m
S658 | -493060 | -137h-58m
S659 | -481663 | -134h-48m
S660 | -495015 | -138h-31m
S661 | -335360 | -94h-10m
S662 | -442025 | -123h-48m
S663 | -442885 | -124h-2m
S664 | -442492 | -123h-55m
S665 | -331666 | -93h-8m
S666 | -442810 | -124h-1m
S667 | -332081 | -93h-15m
S668 | -442025 | -123h-48m
S669 | -440422 | -123h-21m
S670 | -442750 | -123h-60m
S671 | -108084 | -31h-2m
S672 | -325413 | -91h-24m
S673 | -433306 | -121h-22m
S674 | -432425 | -121h-8m
S675 | -434410 | -121h-41m
S676 | -325219 | -91h-21m
S677 | -434142 | -121h-36m
S678 | -434789 | -121h-47m
S679 | -434086 | -121h-35m
S680 | -325453 | -91h-25m
S682 | -280596 | -78h-57m
S683 | -275644 | -77h-35m
S684 | -284822 | -80h-8m
S685 | -288244 | -81h-5m
S686 | -276490 | -77h-49m
S687 | -493275 | -138h-2m
S688 | -199605 | -56h-27m
S689 | -141252 | -40h-15m
S690 | -272450 | -76h-41m
S691 | -92929 | -26h-49m
S692 | -185530 | -52h-33m
S693 | -185402 | -52h-31m
S694 | -183953 | -52h-6m
S695 | -186264 | -52h-45m
S696 | -185949 | -52h-40m
S697 | -188664 | -53h-25m
S698 | -139449 | -39h-45m
S699 | -181629 | -51h-28m
S700 | -183347 | -51h-56m
S701 | -136446 | -38h-55m
S702 | -168215 | -47h-44m
S703 | -168901 | -47h-56m
S704 | -157218 | -44h-41m
S705 | -131244 | -37h-28m
S706 | -168538 | -47h-49m
S707 | -122246 | -34h-58m
S708 | -165532 | -46h-59m
S709 | -164660 | -46h-45m
S710 | -127893 | -36h-32m
S711 | -31141 | -9h-40m
S712 | -27934 | -8h-46m
S713 | -51574 | -15h-20m
S714 | -16172 | -5h-30m
S716 | -5313 | -2h-29m
S719 | -32019 | -9h-54m
S720 | -22509 | -7h-16m
S724 | -11261 | -4h-8m
S725 | -9895 | -3h-45m
S726 | -12540 | -4h-29m
S755 | -118 | -1h-2m

## Log anomalies (kept for audit)

ORPHAN-START S615|SST107-ERD.md @ 2026-12-20 03:26:44 (re-START overwrote)
ORPHAN-DONE S615|SST107-ERD.md @ 2026-12-20 03:29:02
ORPHAN-START S615|SST107-Complete-Functional-Specification.md @ 2026-12-20 03:28:57 (re-START overwrote)
ORPHAN-START S616|SST955-Complete-Functional-Specification.md @ 2026-12-20 03:30:48 (re-START overwrote)
ORPHAN-DONE S615|SST107-Complete-Functional-Specification.md @ 2026-12-20 03:34:11
ORPHAN-DONE S616|SST955-Complete-Functional-Specification.md @ 2026-12-20 03:37:15
ORPHAN-DONE S640|KSC501-ERD.md @ 2026-12-20 04:59:13
ORPHAN-START S647|SPM108-Business-Rules-Wiki.md @ 2026-12-20 07:28:51 (re-START overwrote)
ORPHAN-DONE S647|SPM108-Business-Rules-Wiki.md @ 2026-12-20 07:32:29
ORPHAN-START S647|SPM108-ERD.md @ 2026-12-20 07:32:13 (re-START overwrote)
ORPHAN-START S647|SPM108-Complete-Functional-Specification.md @ 2026-12-20 07:34:31 (re-START overwrote)
ORPHAN-DONE S647|SPM108-ERD.md @ 2026-12-20 07:35:02
ORPHAN-START S648|SPM812-Business-Rules-Wiki.md @ 2026-12-20 07:30:00 (re-START overwrote)
ORPHAN-START S642|KSC503-Complete-Functional-Specification.md @ 2026-12-20 07:37:23 (re-START overwrote)
ORPHAN-DONE S648|SPM812-Business-Rules-Wiki.md @ 2026-12-20 07:43:00
ORPHAN-DONE S647|SPM108-Complete-Functional-Specification.md @ 2026-12-20 07:44:51
ORPHAN-START S649|SPM796-Business-Rules-Wiki.md @ 2026-12-20 07:25:36 (re-START overwrote)
ORPHAN-DONE S642|KSC503-Complete-Functional-Specification.md @ 2026-12-20 07:49:25
ORPHAN-DONE S649|SPM796-Business-Rules-Wiki.md @ 2026-12-20 07:53:34
ORPHAN-START S649|SPM796-ERD.md @ 2026-12-20 07:53:14 (re-START overwrote)
ORPHAN-START S648|SPM812-Complete-Functional-Specification.md @ 2026-12-20 07:42:44 (re-START overwrote)
ORPHAN-START S649|SPM796-Complete-Functional-Specification.md @ 2026-12-20 07:52:45 (re-START overwrote)
ORPHAN-START S649|SPM796-Complete-Functional-Specification.md @ 2026-12-20 07:56:21 (re-START overwrote)
ORPHAN-DONE S649|SPM796-ERD.md @ 2026-12-20 07:57:30
ORPHAN-DONE S648|SPM812-Complete-Functional-Specification.md @ 2026-12-20 08:15:00
ORPHAN-DONE S649|SPM796-Complete-Functional-Specification.md @ 2026-12-20 08:19:00
ORPHAN-DONE S649|SPM796-Complete-Functional-Specification.md @ 2026-12-20 08:21:17
ORPHAN-START S644|SST988-Complete-Functional-Specification.md @ 2026-12-20 07:59:56 (re-START overwrote)
ORPHAN-DONE S649|SPM796-Complete-Functional-Specification.md @ 2026-12-20 08:46:54
ORPHAN-START S644|SST988-Complete-Functional-Specification.md @ 2026-12-20 08:26:29 (re-START overwrote)
ORPHAN-START S656|SPM170-Business-Rules-Wiki.md @ 2026-12-20 11:47:08 (re-START overwrote)
ORPHAN-START S656|SPM170-ERD.md @ 2026-12-20 11:54:56 (re-START overwrote)
ORPHAN-DONE S656|SPM170-ERD.md @ 2026-12-20 12:05:06
ORPHAN-DONE S655|SPM019-Complete-Functional-Specification.md @ 2026-12-20 12:06:43
ORPHAN-DONE S661|SPM122-Business-Rules-Wiki.md @ 2026-12-20 12:24:20
ORPHAN-DONE S661|SPM122-User-Stories.md @ 2026-12-20 12:30:27
ORPHAN-DONE S661|SPM122-Business-Rules-Wiki.md @ 2026-12-20 12:30:27
ORPHAN-DONE S661|SPM122-ERD.md @ 2026-12-20 12:30:47
ORPHAN-START S661|SPM122-Complete-Functional-Specification.md @ 2026-12-20 12:26:42 (re-START overwrote)
ORPHAN-START S665|STC788-ERD.md @ 2026-12-20 12:46:24 (re-START overwrote)
ORPHAN-DONE S667|SST538-Complete-Functional-Specification.md @ 2026-12-20 12:49:04
ORPHAN-DONE S663|SPM155-ERD.md @ 2026-12-20 12:49:36
ORPHAN-DONE S665|MODULE @ 2026-12-20 12:53:55
ORPHAN-DONE S669|close-out: @ 2026-12-20 13:03:01
ORPHAN-DONE S671|SFC763-Business-Rules-Wiki.md @ 2026-12-20 13:21:32
ORPHAN-DONE S671|SFC763-User-Stories.md @ 2026-12-20 13:22:33
ORPHAN-DONE S671|SFC763-ERD.md @ 2026-12-20 13:23:34
ORPHAN-DONE S672|SFC752-Complete-Functional-Specification.md @ 2026-12-20 13:28:41
ORPHAN-DONE S672|VERIFY @ 2026-12-20 13:29:58
ORPHAN-START S687|SXM626-Complete-Functional-Specification.md @ 2026-12-20 23:47:46 (re-START overwrote)
ORPHAN-DONE S689|SXM631-Complete-Functional-Specification.md @ 2026-12-21 00:12:01
ORPHAN-DONE S691|SST593-Business-Rules-Wiki.md @ 2026-12-21 06:28:22
ORPHAN-DONE S691|SST593-ERD.md @ 2026-12-21 06:32:22
ORPHAN-DONE S698|SXM669-Complete-Functional-Specification.md @ 2026-12-21 06:41:24
ORPHAN-DONE S705|SWS556-Business-Rules-Wiki.md @ 2026-12-21 10:28:01
ORPHAN-START S701|SPM073-User-Stories.md @ 2026-12-21 07:59:49 (re-START overwrote)
ORPHAN-START S707|SWS564-Business-Rules-Wiki.md @ 2026-12-21 07:58:38 (re-START overwrote)
ORPHAN-DONE S716|SGM532-Business-Rules-Wiki.md @ 2026-12-21 17:53:36
ORPHAN-DONE S716|SGM532-User-Stories.md @ 2026-12-21 17:54:43
ORPHAN-DONE S716|SGM532-ERD.md @ 2026-12-21 17:55:57
ORPHAN-DONE S714|SPM729-Business-Rules-Wiki.md @ 2026-12-21 18:22:14
UNMATCHED-START S688|SXM628-ERD.md @ 2026-12-21 00:15:21
UNMATCHED-START S661|SPM122-ERD.md @ 2026-12-20 12:30:47
UNMATCHED-START S663|SPM155-Complete-Functional-Specification.md @ 2026-12-20 12:49:37
UNMATCHED-START S671|SFC763-User-Stories.md @ 2026-12-20 13:22:33
UNMATCHED-START S671|SFC763-ERD.md @ 2026-12-20 13:23:34
UNMATCHED-START S688|SXM628-Business-Rules-Wiki.md @ 2026-12-21 00:16:15
UNMATCHED-START S671|SFC763-Business-Rules-Wiki.md[2026-12-20 @ 2026-12-20 13:20:01
UNMATCHED-START S716|SGM532-User-Stories.md @ 2026-12-21 17:54:43
UNMATCHED-START S667|SST538-Complete-Functional-Specification.md @ 2026-12-20 12:49:04
UNMATCHED-START S650|SPM800-ERD.md @ 2026-12-20 07:33:38
UNMATCHED-START S707|READ-PASS @ 2026-12-21 10:09:10
UNMATCHED-START S665|STC788-ERD.md @ 2026-12-20 12:46:30
UNMATCHED-START S661|SPM122-User-Stories.md @ 2026-12-20 12:30:27
UNMATCHED-START S672|SFC752-Complete-Functional-Specification.md @ 2026-12-20 13:28:41
UNMATCHED-START S716|SGM532-Business-Rules-Wiki.md @ 2026-12-21 17:53:36
UNMATCHED-START S691|SST593-ERD.md @ 2026-12-21 06:32:22
UNMATCHED-START S698|SXM669-Complete-Functional-Specification.md @ 2026-12-21 06:41:24
UNMATCHED-START S691|SST593-Business-Rules-Wiki.md @ 2026-12-21 06:28:22
UNMATCHED-START S716|SGM532-ERD.md @ 2026-12-21 17:55:57
UNMATCHED-START S680|SFC809-User-Stories.md @ 2026-12-20 13:19:22
UNMATCHED-START S676|SFC703-ERD.md @ 2026-12-20 13:21:45
UNMATCHED-START S689|SXM631-ERD.md @ 2026-12-20 23:55:11

# APPENDIX 2 -- Per-module disk census (module dir | file count | bytes)

| Module folder | Files | Bytes |
|---|---|---|
| 602_Print_Teacher_Token_Rate_Listing | 4 | 55954 |
| 603_Print_Lic_Sat_Tchr_Token_Rate_List | 4 | 66859 |
| 604_Print_LMS_Course_Unit_List | 4 | 71762 |
| 605_Print_LMS_Course_Unit_Book_List | 4 | 84076 |
| 606_To_Inform_Class_Cancel | 4 | 133085 |
| 607_To_Remind_Replacement_Lesson | 4 | 186867 |
| 608_To_Remind_New_Class_Commence | 4 | 204516 |
| 609_To_Inform_Teacher_on_Leave | 4 | 173585 |
| 610_To_Inform_Teacher_On_MC | 4 | 163119 |
| 611_To_Remind_Trial_Lesson | 4 | 114349 |
| 612_To_Remind_TEACHER_on_Trial_Lesson | 4 | 113233 |
| 613_To_Remind_O_S_Payment | 4 | 130874 |
| 614_To_Remind_Payment_Statement_Due_Dt | 4 | 142503 |
| 615_Free_Studio_Booking_New_Student_3M | 4 | 139493 |
| 616_To_Inform_GIRO_Deduction_Fail | 4 | 125789 |
| 617_To_Inform_School_Holiday_By_Cls | 4 | 132051 |
| 618_To_Remind_Exam_Closing_Date | 4 | 127345 |
| 619_To_Inform_Exam_Schedule_Cancelled | 4 | 117361 |
| 620_Program_Access_Level_Control | 4 | 100664 |
| 621_Course_Analysis_Selection_Control | 4 | 81279 |
| 622_Create_Standard_Messages | 4 | 96515 |
| 623_Enrolment_Count_Cut_Off_Date_Maint | 4 | 93544 |
| 624_Update_Budget_for_Enrolment_Enq | 4 | 77847 |
| 625_School_Default_Printers_Setup | 4 | 74010 |
| 626_Chk_ECMMBR_all_MKTCID_Profile | 4 | 61166 |
| 627_Extract_Data_For_Email_Blast | 4 | 123747 |
| 628_Corporate_Sponsor_Student_Mtd | 4 | 91651 |
| 629_Corporate_Sponsor_Student_Class | 4 | 130181 |
| 630_Crt_New_O_S_For_Corporate_Student | 4 | 101489 |
| 631_School_Debit_Note_Creation | 4 | 135635 |
| 632_School_Credit_Note_Creation | 4 | 109035 |
| 633_Corporate_Student_Batch_Enquiry | 4 | 137780 |
| 634_Credit_Note_Enquiry | 4 | 102551 |
| 635_Credit_Note_Enquiry_By_Customer | 4 | 93248 |
| 636_Re_print_School_Debit_Note | 4 | 116738 |
| 637_Re_print_School_Credit_Note | 4 | 103041 |
| 638_Crt_e_Invoice_for_Sch_Debit_Note | 4 | 129857 |
| 639_School_e_Invoice_Enquiry | 4 | 72288 |
| 640_Add_KIOSK_Class_From_Class_List | 4 | 158717 |
| 641_KIOSK_Class_Maintenace | 4 | 162541 |
| 642_KIOSK_Course_Schedule_Enquiry | 4 | 134135 |
| 643_KIOSK_Course_Enquiry | 4 | 85449 |
| 644_Waiting_List_Enquiry | 4 | 186170 |
| 645_Unearned_Income_Listing | 4 | 78033 |
| 646_Course_Receipt_In_Advance_Listing | 4 | 116080 |
| 647_Studio_Receipt_In_Advance_Listing | 4 | 98665 |
| 648_Account_Payable_Listing | 4 | 174659 |
| 649_Miscellaneous_Receipt_Listing | 4 | 204002 |
| 650_Studio_Booking_Receipt_Listing | 4 | 95414 |
| 651_Month_End_Exam_Receipt_Listing | 4 | 149477 |
| 652_Exam_Receipt_In_Advance_Listing | 4 | 228100 |
| 653_School_Deposit_Listing | 4 | 144808 |
| 654_School_Registration_Listing | 4 | 115202 |
| 655_School_Administration_Listing | 4 | 106728 |
| 656_Reg_Fee_Details_Download_By_Date | 4 | 172869 |
| 657_School_GST_GSP_Summary_By_Wave | 4 | 108383 |
| 658_Course_RA_To_CI_Adjustment_Listing | 4 | 85143 |
| 659_Course_UI_To_CI_Adjustment_Listing | 4 | 88786 |
| 660_Studio_RA_To_SI_Adjustment_Listing | 4 | 174254 |
| 661_Studio_UI_To_SI_Adjustment_Listing | 4 | 122239 |
| 662_Studio_Income_Listing | 4 | 205400 |
| 663_Exam_RIA_Adj_To_EI_Listing | 4 | 208329 |
| 664_Student_Class_Act_Cnt_GIRO_Sts | 4 | 209198 |
| 665_Tchr_Estimate_Class_Commission_Rpt | 4 | 206481 |
| 666_List_of_Classes_for_Certificate | 4 | 176614 |
| 667_Student_Cert_Printing_Request | 4 | 144282 |
| 668_Select_Batches_for_Cert_Printing | 4 | 273530 |
| 669_Individual_Student_Cert_Printing | 4 | 218467 |
| 670_Licensee_Class_Maintenance | 4 | 172054 |
| 671_Maintain_CPC_CVC_Class | 4 | 183354 |
| 672_Generate_Licensee_Monthly_Data | 4 | 165848 |
| 673_Licensee_Monthly_Data_Entry | 4 | 183483 |
| 674_Process_Licensee_Monthly_Data | 4 | 206932 |
| 675_Licensee_Satellite_Mthly_Chk_List | 4 | 173360 |
| 676_Licensee_Satellite_Tch_Payroll_Lst | 4 | 208799 |
| 677_Licensee_Satellite_Royalty_Report | 4 | 122424 |
| 678_Licensee_Satellite_Cls_Cnt_Details | 4 | 111313 |
| 679_Licensee_Satellite_Tch_Pay_Summary | 4 | 134815 |
| 680_Licensee_Satellite_PayLst_Email | 4 | 193658 |
| 681_Licensee_Satellite_Class_Info_Enq | 4 | 171204 |
| 682_Licensee_Satellite_Course_Unit_Enq | 4 | 137280 |
| 683_Licensee_Satellite_Royalty_Enq | 4 | 147594 |
| 684_Generate_Satellite_Monthly_Data | 4 | 172225 |
| 685_Satellite_Monthly_Data_Entry | 4 | 203225 |
| 686_Process_Satellite_Monthly_Data | 4 | 195846 |
| 687_Licencee_Examination_Application | 4 | 205173 |
| 688_Create_Licencee_Exam_Schedule | 4 | 250326 |
| 689_Void_Licencee_Exam_Schedule | 4 | 185655 |
| 690_SMS_To_Remind_Licencee_Exam_Sched | 4 | 219277 |
| 691_SMS_To_Cancel_Exam_Schedule | 4 | 166499 |
| 692_Lic_Sat_Exam_Application_Listing | 4 | 119049 |
| 693_Lic_Sat_Pre_Exam_Preparation_Rpt | 4 | 191544 |
| 694_Print_Licencee_Exam_Notification | 4 | 175731 |
| 695_Print_Licencee_Exam_Schedule | 4 | 226661 |
| 696_Gen_Satellite_Examiner_Royalty_Dtl | 4 | 182385 |
| 697_Satellite_Exam_Fee_Collection_Rpt | 4 | 100810 |
| 698_Satellite_Examiner_Payment_Reports | 4 | 141489 |
| 699_Merge_Satellite_Examiner_PayToBtch | 4 | 91831 |
| 700_Organization_Studio_Booking_Entry | 4 | 198890 |
| 701_View_Organization_Booking_Detail | 4 | 169249 |
| 702_Print_StudioBooking_Debit_Note | 4 | 126238 |
| 703_AdHoc_Organization_Booking_Billing | 4 | 158171 |
| 704_Cancel_Organization_Studio_Booking | 4 | 182465 |
| 705_School_Web_Courses_Entry | 4 | 110032 |
| 706_Web_New_Classes_Schedule_Entry | 4 | 136386 |
| 707_Add_Web_Schedule_From_Class_List | 4 | 178258 |
| 708_Licencee_New_Class_Schedule_Entry | 4 | 196692 |
| 709_School_Web_Course_Enquiry | 4 | 131323 |
| 710_Class_Web_Schedule_TO_UPLOAD_Enq | 4 | 176016 |
| 711_UPLOADED_Web_Class_Schedule_Enq | 4 | 144070 |
| 712_Print_Web_New_Schedule_Listing | 4 | 177277 |
| 713_Write_off_Bad_Debt | 4 | 192920 |
| 714_School_RAS_to_AP_Creation | 4 | 176029 |
| 716_Print_Course_Unit_Listing | 4 | 84499 |
| 719_Examination_Master_Listing | 4 | 97188 |
| 720_Studio_Charge_Listing | 4 | 151000 |
| 724_Exam_Code_Enquiry | 4 | 99205 |
| 725_Enrolment_Analysis_Enquiry | 4 | 118884 |
| 726_GIRO_Deduction_Dates_Enquiry | 4 | 63126 |
| 755_Course_SKU_Discount_Search | 4 | 131610 |
