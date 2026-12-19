# Build Log -- Batch S586-S590 (fresh) + duplicate pairs S596-S600 handled here

Log file for the S586-S590 fresh module set. Copy+adapt sets S596-S600 are logged in _BUILDLOG_S596_S600.md.

Format: [YYYY-MM-DD HH:MM:SS] START|DONE Sxxx filename
[2026-12-19 08:50:28] START  S586 SST938-Business-Rules-Wiki.md
[2026-12-19 08:55:47] DONE   S586 SST938-Business-Rules-Wiki.md
[2026-12-19 08:55:47] START  S586 SST938-User-Stories.md
[2026-12-19 08:57:02] DONE   S586 SST938-User-Stories.md
[2026-12-19 08:57:02] START  S586 SST938-ERD.md
[2026-12-19 08:58:48] DONE   S586 SST938-ERD.md
[2026-12-19 08:58:48] START  S586 SST938-Complete-Functional-Specification.md
[2026-12-19 09:04:15] DONE   S586 SST938-Complete-Functional-Specification.md
[2026-12-19 09:05:20] START  S587 SST575-Business-Rules-Wiki.md
[2026-12-19 11:05:15] DONE   S587 SST575-Business-Rules-Wiki.md
[2026-12-19 11:05:15] START  S587 SST575-User-Stories.md
[2026-12-19 16:17:21] DONE   S587 SST575-User-Stories.md
[2026-12-19 16:17:22] START  S587 SST575-ERD.md
[2026-12-19 16:29:03] DONE   S587 SST575-ERD.md
[2026-12-19 16:29:03] START  S587 SST575-Complete-Functional-Specification.md
[2026-12-19 21:10:50] DONE   S587 SST575-Complete-Functional-Specification.md
[2026-12-19 21:10:50] START  S588 SST576-Business-Rules-Wiki.md
[2026-12-19 23:40:36] DONE   S588 SST576-Business-Rules-Wiki.md
[2026-12-19 23:40:36] START  S588 SST576-User-Stories.md
[2026-12-19 23:42:17] DONE   S588 SST576-User-Stories.md
[2026-12-19 23:42:17] START  S588 SST576-ERD.md
[2026-12-19 23:44:38] DONE   S588 SST576-ERD.md
[2026-12-19 23:44:38] START  S588 SST576-Complete-Functional-Specification.md
[2026-12-19 23:52:12] DONE   S588 SST576-Complete-Functional-Specification.md
[2026-12-19 23:52:12] START  S589 SST590-Business-Rules-Wiki.md
[2026-12-20 00:00:37] DONE   S589 SST590-Business-Rules-Wiki.md
[2026-12-20 00:00:37] START  S589 SST590-User-Stories.md
[2026-12-20 00:03:10] DONE   S589 SST590-User-Stories.md
[2026-12-20 00:03:10] START  S589 SST590-ERD.md
[2026-12-20 00:07:58] DONE   S589 SST590-ERD.md
[2026-12-20 00:07:58] START  S589 SST590-Complete-Functional-Specification.md
[2026-12-20 00:19:23] DONE   S589 SST590-Complete-Functional-Specification.md
[2026-12-20 00:19:23] START  S590 SST571-Business-Rules-Wiki.md
[2026-12-20 00:32:14] DONE   S590 SST571-Business-Rules-Wiki.md
[2026-12-20 00:32:14] START  S590 SST571-User-Stories.md
[2026-12-20 00:35:47] DONE   S590 SST571-User-Stories.md
[2026-12-20 00:35:47] START  S590 SST571-ERD.md
[2026-12-20 00:39:01] DONE   S590 SST571-ERD.md
[2026-12-20 00:39:01] START  S590 SST571-Complete-Functional-Specification.md
[2026-12-20 01:21:27] DONE   S590 SST571-Complete-Functional-Specification.md

---

## Section 8 -- Final Report: Batch S586-S590 (fresh)

### Per-Module Summary

| S No | Module | Files (bytes) | Auth Pattern | Top Findings | Not-Found Dependencies |
|---|---|---|---|---|---|
| S586 | SMS To Non YMS Student (SST938) | Wiki 20026 / US 8323 / ERD 10985 / FS 38492 (77826) | No in-program gate (menu/IBMi object authority only) | No SGM580/GETUSR in controller; sender MKT660 not staged; school resolution can yield 0 (send goes out with school 0); balance read-only (never decremented in-module) | MKT660, CHKMBL |
| S587 | To Tchr On Urgent Matters -SchBase (SST575) | Wiki 27932 / US 11565 / ERD 14810 / FS 57156 (111463) | SGM580 'SCH', MINLVL=1, 'SST575' | Teacher-oriented variant (teacher phone/name resolution); template #33 hardcoded; overlay help text stale (suggests Sel 'I' which is rejected as invalid); missing balance record silently becomes 0 | SST951, SST862, CHKMBL |
| S588 | GIRO Student On Urgent Matters Sch (SST576) | Wiki 35640 / US 13804 / ERD 19396 / FS 71725 (140565) | SGM580 'SCH', MINLVL=1, 'SST576' | GIRO/payment filter (SSTPYM: students with a payment record are skipped; exact meaning is an interpretation); pre-filled header path bypasses template-existence and blank-text checks; template #33 hardcoded | SST951, SST862, CHKMBL |
| S589 | Urgent SMS By Sch - Incl Inactive (SST590) | Wiki 40347 / US 15802 / ERD 24238 / FS 86293 (166680) | SGM580 'SCH', MINLVL=1, 'SST590' | Backdating allowed by design (no system-date guard; declared ERR,16 unused); template #50 hardcoded (stale inline comment says #22); two text portions -- only the 1st enforced (2nd check redundant); on-demand session window check disabled (20072) | SST951, SST862, CHKMBL |
| S590 | To Inform Urgent Matters By Sch (SST571) | Wiki 42810 / US 16985 / ERD 26398 / FS 87183 (173376) | SGM580 'SCH', MINLVL=1, 'SST571' | System-date guard ACTIVE (Date From must be >= system date, ERR,16 used -- no backdating); template #57 hardcoded (changed from #33 in 150724); single 255-char message field (was 227); age-gated phone resolution (household age limit from OPTIONS 8220 + age via SST509); on-demand session window check active (20072); ERR array 21 elements, 18 used; all 18 literal texts at RPG lines 1003-1021 | SST951, SST862, CHKMBL (+ SST509, SGM601 not staged) |

### Per-Document Durations (from this log)

| Module | Wiki | User-Stories | ERD | FS |
|---|---|---|---|---|
| S586 | 5m19s | 1m15s | 1m46s | 5m27s |
| S587 | 1h59m55s | 5h12m06s | 11m41s | 4h41m47s |
| S588 | 2h29m46s | 1m41s | 2m21s | 7m34s |
| S589 | 8m25s | 2m33s | 4m48s | 11m25s |
| S590 | 12m51s | 3m33s | 3m14s | 42m26s |

Note: S587 durations span a server restart / session gap (long wall-clock intervals include idle time, not active work).

### Batch Total (S586-S590)

- Earliest START: 2026-12-19 08:50:28 (S586 Wiki)
- Latest DONE: 2026-12-20 01:21:27 (S590 FS)
- Wall-clock span: 16h30m59s (includes idle time across a server restart)

### Missing-Source Summary

- SMS dispatchers not staged: SST951 (S587-S590), MKT660 (S586) -- delivery mechanics and balance decrement documented as "Unable to determine from source code."
- Contact search SST862, mobile format check CHKMBL, age program SST509 (S590), class info SGM601 (S590): not staged.
- All data file definitions (SGMCLSL2, SGMCLJ, SGMCLML1, SSTMTFL1, SSTMTML2, INVCAL, SSTMSX, SSTMST, SSTHHYL1, MKTSMT, MKTSTE, TBLSTR, OPTIONS, OPTIONE, WRK*) absent from staging; only fields touched by each module are documented.
- Menu option numbers for all five modules: Unable to determine from source code.
