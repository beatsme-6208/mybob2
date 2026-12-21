# SST702 -- Select Batches for Cert.Printing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 (repeated in section 5 of the embedded wiki) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.5) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

**Select Batches for Cert.Printing** (menu S668) is the interactive selection desk
in front of student certificate production. The user opens a list of certificate
batches held in the certificate batch master `SSTCPH`, narrowing it by a
"Start From" batch number and a batch status filter ('A' Active -- the default --,
'C' Completed, or blank for everything). Each listed row shows the batch number,
certificate type, printing year/month, status, a date from the batch record, the
number of certificate records counted live from the detail file `SSTCPD`, the name
resolved from the school user master `SCHUSR`, and the generation date/time.

The operator types one option letter per row -- **X** = print the
Attendance/Graduation certificates, **F** = print the FSS certificates, **I** =
view the certificates inside the batch -- and presses **Cmd 05 (Accept Print)**.
The program then walks every loaded row and, per marked row, calls `SST709` (X) or
`SST848CL` (F) with the batch number -- synchronously, inside the operator's own
job. The list is then rebuilt and the operator continues; **Cmd 01** is the only
exit.

Key structural facts, all traceable to the staged source:

- The module **writes no data file**: `SSTCPH`, `SSTCPD`, `SCHUSR` and `MENUCTL`
  are all input-only; the only writes are to the display file.
- **No batch job is submitted.** Unlike the report-request modules of the same menu
  family, there is no SBMJOB, no job-queue lookup and no "job queued" message; the
  CLP is 35 lines: authorisation, one print-file override, one CALL.
- The CLP authorises via `SGM580` with user group 'SCH', minimum level 1 and
  `PRGNM = 'SST702'` -- its own program name (**no PRGNM quirk** in this module).
- The controller prepares the certificate form for the job step
  (`OVRPRTF FILE(SST702IP) ... FORMTYPE('Cert')`, AFPDS 66x132, LPI 6), although the
  staged RPG has no printer file -- the override serves the (unstaged) print
  programs.
- The three action programs (`SST549`, `SST709`, `SST848CL`) and the two
  certificate files are **not staged**, so everything downstream of the dispatch is
  "Unable to determine from source code."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST702CL.CLP | 35 | Controller: SGM580 authorisation gate, OVRPRTF of the certificate print file, CALL SST702 with the internal user number |
| SST702.RPG | 348 | Batch-selection screen: start-from/status search of SSTCPH, 12-row paging, live record counts from SSTCPD, name lookup in SCHUSR, option validation, per-row dispatch to SST709 / SST848CL / SST549, list rebuild after the run |
| SST702FM.DSPF | 112 | Display file: SCRN2 (batch list subfile), SCRN1 (subfile control / search page), SCRN3 (error line, caption line, command legend) |
| SST709, SST848CL, SST549 | n/a | Called action programs -- **not staged** (see Appendix A); behaviour not documented |
| SSTCPH, SSTCPD, SST702IP | n/a | Certificate batch master, certificate detail, certificate printer file -- **no definitions staged** |

### 1.2 Scope

In scope: the authorisation contract, the certificate-form override, the batch
search and paging algorithm, the status filter, the per-row enrichment (record
count, name lookup, date conversion), the option rules (X/F/I/blank versus status
and certificate type), the accept/dispatch loop, the post-run rebuild, the key set
and the screen layout.

Out of scope / not traceable: the certificate files' layouts and value sets; the
behaviour of `SST549`, `SST709` and `SST848CL`; who sets the batch status to
Completed; the certificate print output itself. Each of these is stated in this
document as "Unable to determine from source code."

## 2. Program Overview

### 2.1 SST702CL (CLP, controller, 35 lines)

1. `PGM` is declared with **no input parameters** (line 2); everything else is a
   local. Twelve variables are declared (lines 4-15); four are never used (`&FLAG`,
   `&INCNTR`, `&NAME`, `&CMD`). The initialisers that matter are
   `&PRGNM = 'SST702'` (line 13), `&MINLVL = 1` (line 6) and `&INNBR = 0`
   (line 8, packed 5,0).
2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` (line 20), then `CALL PGM(SGM580) PARM('SCH'
   &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)` (lines 21-22) --
   school user group 'SCH', minimum access level 1, program name 'SST702'. `&INNBR`
   is SGM580's fourth parameter, which SGM580 declares as an **output** field (its own
   comment reads 'JDA USER ID'), so the check writes the school user number into it.
3. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- on failure the controller
   ends silently; the diagnostic belongs to SGM580, which displays it on its own
   screen (line 23).
4. `OVRPRTF FILE(SST702IP) DEVTYPE(*AFPDS) PAGESIZE(66 132) LPI(6) FRONTMGN(0 0)
   OVRFLW(66) FORMTYPE('Cert')` -- prepare the certificate form for the job step
   (lines 29-31).
5. `CALL PGM(SST702) PARM(&INNBR)` -- run the screen, passing the internal user
   number returned by the authorisation check (line 33).
6. `END: ENDPGM` (line 35, label and command on one source line) -- no return-code
   handling, no DLTOVR (the override ends with the job step), no monitor, no job
   submission.

Unused declarations (`&FLAG`, `&INCNTR`, `&NAME`, `&CMD`, and `&USRLVL`/`&STRNUM`/
`&SPELVL` are passed but never read afterwards) are recorded in section 23.

Note on the interface: SGM580's `*ENTRY PLIST` declares exactly nine parameters
(SGM580.rpg lines 33-41) and the controller passes nine, with matching lengths --
there is **no interface drift** on this call (position-by-position check in 23.6).

### 2.2 SST702 (OPM RPG, 348 lines)

| Aspect | Value |
|---|---|
| Files | `SST702FM` (CF E WORKSTN, KINFDS(INFDS), RRN, KSFILE(SCRN2)); `SSTCPH` (IF E K DISK -- certificate batch master); `SSTCPD` (IF E K DISK -- certificate detail); `SCHUSR` (IF E K DISK -- school user master); `MENUCTL` (IF E DISK, options "UC") -- all externally described |
| E-lists | `ERR` : up to 15 entries x 60 characters (7 filled, 8 unused, message 4 never raised) |
| INFDS | `SFLLOC` = INFDS bytes 378-379 (binary) -- subfile position of the last keyed/affected detail record |
| Overlay DS | `SCPYMD` viewed as `XYY`(1-4) / `XMM`(5-6) / `XDD`(7-8) -- defined, never used |
| *ENTRY PLIST | one parameter: `INNUMB` 5 0 (line 51) -- the school user number that SGM580 wrote into the controller's `&INNBR`; received and never referenced again |
| Start-up | SCRNSZ = 12 (page size, line 53), start-from = 0 (54), `FIRST`/`GOTREC` cleared (55-56), status = 'A' (57), `REC#` = 0 (58); OPEN / CHAIN record '1' / CLOSE MENUCTL (60-62, indicator 99 not tested); CALL DATE10 (65-66); CALL DAT507 (68-73, result `CURDTE` never used) |
| Main loop | RLOAD: EXSR NEWOPT. START: WRITE SCRN3, clear indicators 21-26 and the error line, EXFMT SCRN1; KA = exit; remember subfile position; status validation; F2 = re-search; F3 = next page; empty-list guard; EXSR VALID; KE = refuse empty run then dispatch loop; rebuild |
| Subroutines | NEWOPT (position SSTCPH at the start-from number, clear the subfile, load a page); LDSFLE (fill up to 12 rows: read SSTCPD to count, chain SCHUSR for the name, two DAT507 date conversions, write SCRN2); VALID (read-changed loop applying the option/status/type rules) |
| Exit | SETON LR at the END tag; the only route to it is Cmd 01 |

Comment density: of the 348 populated lines (the member has 349 lines including the trailing empty one), **142** are comment lines (column 7 = '*') and
**0** carry a column-7 '-' change marker; 206 lines are active code. Column-5
change marks (the non-ASCII mark that renders as '?') appear on 27 lines, every one
of which is already a comment line by the column-7 rule, so they change nothing.
The '09099' and '\|' marks sit in the sequence-number area (columns 1-5) of active
lines and were treated as active code (see 23.7).

### 2.3 SST702FM.DSPF (112 lines)

File keywords: `DSPSIZ(24 80 *DS3)`, `CHGINPDFT(CS)`, `MSGLOC(24)`, `PRINT`.

- **SCRN2** (`SFL`, KEEP) -- the batch row: option `SEL` 1A with attribute 'B'
  (input/output) at row 9 column 3, `DSPATR(RI)` and `DSPATR(PC)` under indicator 21
  (reverse image + cursor placed on the field on error), `SCPNUM` 8Y 0 EDTCDE(Z) at
  column 5, `SCPTYP` 1A red at column 14, `SCPBYM` 6Y 0 EDTCDE(Z) white at column
  17, `SCPSTS` 1A yellow at column 24, `CLSDTE` 8Y 0 with a dd/mm/yyyy edit word at
  column 26, `REC#` 5Y 0 EDTCDE(Z) pink at column 37, `CNAME` 18A blue at column
  43, `CRTDTE` 8Y 0 yellow dd/mm/yyyy at column 62, `SCPTIM` 6Y 0 red hh:mm:ss at
  column 73, plus hidden `SGUNUM`, `STRNUM`, `SCLAED`, `SCPBID`, `B#`.
- **SCRN1** (`SFLCTL(SCRN2)`) -- `SFLSIZ(0013)`, `SFLPAG(0012)`, `SFLDSP` under N50
  and 51, `SFLDSPCTL` under N50, `SFLCLR` under 50, `SFSTRT` as `SFLRCDNBR`; keys
  `CF01`, `CHANGE(02)`, `CF05` and `ROLLUP(03)` (roll-up suppressed by N55);
  `KEEP`, `BLINK`, `OVERLAY`. Content: 'SST702' at row 1 column 2, `CTLCTR`
  (REFFLD CTLCTR MENUCTL) at row 1 column 20, "Date:"/"Time:" with `SCDATE` and the
  clock, the title "Select Batches For Certificates Printing" at row 2 column 20,
  "Start From:" / "Batch Number.:" / `BATCH#` 8Y 0 attribute 'B' EDTCDE(Z) at row 4 column 19 /
  "Batch Status.:" / `STS` 1A attribute 'B' at row 5 column 19 (reverse image + cursor
  position under 22) with the A/C/blank hint, the two caption rows, and the
  column header row.
- **SCRN3** (KEEP) -- `CTLSCR` (REFFLD CTLSCR MENUCTL) at row 22 column 2, the 60A
  red `ERROR` line at row 21 column 11, and the command legend: 'Cmd 01 = Return',
  'Cmd 05 = Accept Print' (red), 'Opt : X - Attendance/Graduation Cert',
  'F - FSS Cert, I - View Details' (blue), 'Roll Keys to Page' (green).

## 3. Functional Specification

### 3.1 What the module does (business language)

- Lists the certificate batches waiting to be printed, newest decisions first for
  the operator: start where I say, show me Active/Completed/everything.
- Enriches each listed batch so the decision is safe: how many certificates it
  holds, whose batch it is, what kind of certificate, for which month, what status.
- Accepts exactly one instruction per batch: print Attendance/Graduation (X), print
  FSS (F), view the contents (I), or leave it (blank).
- Enforces the safety rules before anything prints: no reprint of a processed batch,
  no X on an FSS-type batch, no F on an Attendance/Graduation-type batch, and no
  accept with nothing selected.
- Prints the selected batches one after another in the operator's session and then
  refreshes the list so the queue can be worked through.
- Records nothing and changes nothing itself.

### 3.2 Inputs (screen fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Start From batch number | BATCH# | 8Y 0, EDTCDE(Z) | no (0 = first batch) | BR-003 |
| Batch status filter | STS | 1A, default 'A' | yes in effect: A, C or blank | BR-004 (V1) |
| Option (one per list row) | SEL | 1A, X / F / I / blank | no | BR-009 (V2), BR-013 (V3), BR-014 (V4, V5) |
| Roll-up key | -- | ROLLUP(03) | no | BR-005 |
| Cmd 01 / Cmd 02 / Cmd 05 | -- | CF01 / CHANGE(02) / CF05 | -- | BR-015 |

There are no other input fields: printer, form, month and school are not
selectable on this screen.

### 3.3 Processing (accept path)

Cmd 05 with a clean validation pass: the flag that records "something was marked"
is checked (if it is still blank the run is refused with message 5 and the option
column is highlighted), then a loop runs from row 1 to the number of rows loaded,
`CHAIN`ing each subfile row by position. Every row whose option is X calls
`SST709(SCPNUM)`; every row whose option is F calls `SST848CL(SCPNUM)`. The loop
ends, and control jumps to RLOAD, which re-runs the search from the same start-from
number and status filter and redisplays the list.

### 3.4 Outputs

- Screen output only: the batch list (SCRN2 rows), the search page (SCRN1) and the
  message/footer page (SCRN3).
- One call per marked batch (batch number), plus one call per viewed batch (batch
  number, print year/month, certificate type). No spooled file is produced by this
  program; the certificate print file `SST702IP` is only overridden, never written.
- No database write, no work member, no submitted job, no audit record.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S668 (menu number not confirmed from source) | entry |
| Controller | SST702CL | authorisation + print-form override + CALL |
| Presentation | SST702FM (SCRN1 / SCRN2 / SCRN3) | subfile + search page + footer |
| Application logic | SST702.RPG | search, paging, enrichment, option rules, dispatch |
| Data access | SSTCPH (R), SSTCPD (R, count only), SCHUSR (R), MENUCTL (R) | all read-only |
| Services | SGM580, DATE10, DAT507 | family utilities |
| Action layer | SST549 (view), SST709 (Attendance/Graduation print), SST848CL (FSS print) | **NOT STAGED**; called synchronously |
| Output layer | SST702IP (certificate form, form type 'Cert') | overridden by the controller; written by the unstaged action programs (inference -- see 23.3) |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **Authorisation.** The controller reads the signed-in user, calls SGM580 with
   'SCH'/level 1/'SST702' and stops unless the cancel code is 'OK'.
2. **Form override.** SST702IP is overridden for the job step: AFPDS, 66 rows x 132
   columns, 6 LPI, zero front margin, overflow 66, form type 'Cert'.
3. **Screen start-up.** Page size 12; start-from 0; status 'A'; flags cleared; the
   menu control record is fetched for the caption lines; DATE10 supplies the
   screen date; a DAT507 conversion of the system date is performed and discarded.
4. **First search (NEWOPT).** `BATCH# SETLL SSTCPH`, counters zeroed, indicator 50
   on, WRITE SCRN1 (clears the subfile), indicators 50/51/55 off, then LDSFLE.
5. **Page fill (LDSFLE).** Up to 12 iterations: READ SSTCPH; skip rows whose status
   does not match the filter (a skipped row does not consume a page slot); count
   that batch's records with SETLL/READE on SSTCPD; chain SCHUSR for the name (blank
   when not found); convert the two dates with DAT507; mark "list not empty"; clear
   the row's option; WRITE SCRN2. End of file leaves indicator 55 on, which
   suppresses the roll-up key. Finally the subfile start position is set to the
   number of rows loaded.
6. **Display.** WRITE SCRN3 (carrying the previous pass's error text), indicators
   21-26 and the error field cleared, EXFMT SCRN1.
7. **Keys.** Cmd 01 exits. Cmd 02 re-runs NEWOPT. The roll-up key runs LDSFLE for
   the next page. Any other key with a non-empty list runs VALID; Cmd 05 then adds
   the dispatch block.
8. **Validation (VALID).** READC loop over changed rows: illegal option letter ->
   message 1 + row highlighted; X with status C -> message 3 + mark cleared; X with type F
   -> message 6 + mark cleared; F with type A/G -> message 7 + mark cleared; I -> call
   SST549, clear the mark, update the row, redisplay; X or F -> set the "something is
   marked" flag. The first failure ends the pass (GOTO START).
9. **Accept (Cmd 05).** Refuse when nothing is marked; otherwise sweep every loaded
   row by position and call SST709 / SST848CL per marked row.
10. **Rebuild.** GOTO RLOAD re-runs the search so the operator sees the refreshed
    batches. Only Cmd 01 leaves the screen.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu S668 option] --> B[SST702CL RTVUSRPRF and SGM580 check]
  B --> C{CANCOD is OK}
  C -->|no| D[SGM580 shows the reason, controller ends]
  C -->|yes| E[OVRPRTF SST702IP form type Cert for the job step]
  E --> F[SST702 start-up: page size 12, status A, start from 0, MENUCTL captions, DATE10]
  F --> G[NEWOPT: SETLL SSTCPH at start-from, clear subfile]
  G --> H[LDSFLE: read batches, filter by status, count SSTCPD rows, chain SCHUSR name, convert dates, write up to 12 rows]
  H --> I[WRITE SCRN3 then EXFMT SCRN1]
  I --> J{Key pressed}
  J -->|Cmd 01| K[SETON LR, leave screen, nothing written]
  J -->|Cmd 02| G
  J -->|Roll-up key| H
  J -->|Enter or Cmd 05| L{Status filter is A, C or blank}
  L -->|no| M[Message 02, status field highlighted]
  M --> I
  L -->|yes| N{List empty}
  N -->|yes| I
  N -->|no| O[VALID: scan changed rows]
  O --> P{Option legal and permitted}
  P -->|illegal| Q[Message 01, row highlighted]
  P -->|X on completed batch| R[Message 03, mark cleared]
  P -->|X on FSS type| S[Message 06, mark cleared]
  P -->|F on A or G type| T[Message 07, mark cleared]
  P -->|I| U[CALL SST549 with number, year month, type; mark cleared]
  Q --> I
  R --> I
  S --> I
  T --> I
  U --> I
  P -->|valid X or F| V{Cmd 05 pressed}
  V -->|no| I
  V -->|yes| W{Anything marked}
  W -->|no| X2[Message 05, option column highlighted]
  X2 --> I
  W -->|yes| Y[Sweep every loaded row: X calls SST709, F calls SST848CL]
  Y --> G
```

Figure 1 -- process flow (render separately).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | Cmd 01 (KA) | SETON LR, program ends | RPG 84, 162-164 |
| D2 | Status filter not 'A', 'C' or blank | message 2, ind 22, redisplay | RPG 90-96 |
| D3 | Cmd 02 (change key) | EXSR NEWOPT, redisplay | RPG 101-104 |
| D4 | Roll-up key (03) | EXSR LDSFLE (next page), redisplay | RPG 109-112 |
| D5 | Subfile empty (N51) | skip validation and dispatch, redisplay | RPG 117, 236 |
| D6 | Cmd 05 and nothing ever marked (GOTREC blank) | message 5, ind 21, redisplay | RPG 131-135 |
| D7 | Swept row option = 'X' | CALL SST709 (batch number) | RPG 141-143 |
| D8 | Swept row option = 'F' | CALL SST848CL (batch number) | RPG 147-150 |
| D9 | Dispatch loop finished | GOTO RLOAD (rebuild list) -- was GOTO END before 2009 | RPG 155-156 |
| D10 | No key of interest | GOTO START (redisplay) | RPG 160 |
| D11 | Status blank | batch accepted regardless of its status | RPG 199-204 |
| D12 | Status filled and different from the batch status | row skipped, page slot not consumed | RPG 201-203, 190/197 |
| D13 | School user number not found | name column blank, row still listed | RPG 222-224 |
| D14 | Detail records exist for the batch | count incremented per record | RPG 226-235 |
| D15 | Changed row option not in I / X / F / blank | message 1, ind 21, UPDAT, redisplay | RPG 265-273 |
| D16 | Option 'X' and batch status 'C' | message 3, mark cleared, UPDAT, redisplay | RPG 275-282 |
| D17 | Option 'X' and certificate type 'F' | message 6, mark cleared, UPDAT, redisplay | RPG 284-291 |
| D18 | Option 'F' and certificate type 'A' or 'G' | message 7, mark cleared, UPDAT, redisplay | RPG 292-301 |
| D19 | Option 'I' | CALL SST549 (number, year/month, type), mark cleared, UPDAT, redisplay | RPG 303-311 |
| D20 | Option 'X' or 'F' passes all rules | GOTREC = 'Y' | RPG 313-317 |

Indicator map (OPM indicators, technical reference only): **KA** = Cmd 01;
**KE** = Cmd 05; **02** = change key; **03** = roll-up; **21** = option-column error
(reverse image + cursor position on the row's option field); **22** = status-filter
error (same treatment on the status field), reset each pass together with 23-26 by
`MOVEA '000000' *IN,21`; **50** = clear the subfile (SFLCLR); **51** = subfile has
rows (SFLDSP); **55** = end of the batch master (also switches the roll-up key off);
**94** = no more detail records for this batch; **97** = school user not found;
**98** = subfile row not found during the dispatch sweep; **99** = menu control not
found at start-up, re-used as the read-changed end flag in VALID.

## 7. State Transitions

The module keeps no persistent state; the only lifecycle is the operator's session:

`AUTHORISED` -> `FORM_OVERRIDDEN` -> `LISTING` (search / page / re-search) ->
`MARKING` (rows hold X, F or I; I is consumed immediately and reverted to blank) ->
`VALIDATING` (first failure returns to MARKING with a message) -> `DISPATCHING`
(one call per marked row, synchronous) -> `LISTING` (list rebuilt) ... -> `RETURNED`
(Cmd 01).

State of the business data does not change inside this module: a batch's status
remains whatever the print programs leave it as. The intra-session flags are the
page counters (`RRN`, `SAVRRN`, `SFSTRT`), the "list has rows" flag (51), the
end-of-file flag (55) and the one-way "something was marked" flag (GOTREC, see 23.1).


---


## 8. Business Rules

The complete Business Rules Wiki for this module is embedded below verbatim. The
standalone file SST702-Business-Rules-Wiki.md holds exactly this content.


---


# Select Batches for Cert.Printing

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Select Batches for Cert.Printing module
(menu S668: controller program SST702CL, interactive program SST702, screen
file SST702FM) in plain business language. It is one of four module documents;
the companion documents are the User Stories, the ERD, and the Complete
Functional Specification (which embeds this wiki in full).

The module is the selection desk for student certificate printing. The user
opens a list of certificate batches (already built elsewhere in the system),
narrows it by starting batch number and by batch status, marks an action
against individual batches -- print the Attendance/Graduation certificate,
print the FSS certificate, or view the batch details -- and accepts. The
program then drives the certificate printing for every marked batch, one batch
after another, inside the user's own interactive session, and returns to the
list so the operator can continue.

Source basis: staged members SST702.RPG (348 lines), SST702CL.CLP (35 lines)
and SST702FM.DSPF (112 lines) in
01_SOURCE_FILE\SST702CL_Select_Batches_for_CertPrinting. No live system access
was used; wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation
13. Modification History

## 1. System Overview

The Select Batches for Cert.Printing menu lets an authorised school user work
through the queue of certificate batches that are ready to be printed. A batch
is a group of student certificates prepared under one batch number for one
school user, for one certificate type and one printing year and month. The
screen lists the batches, shows how many certificate records each batch
contains and who the batch belongs to, and lets the operator say what should
happen to each batch.

| Program | Type | Purpose |
|---|---|---|
| SST702CL | CL controller | School-user access check (SGM580, user group 'SCH', minimum level 1, program name 'SST702'); prepares the certificate print form for the job step (override of print file SST702IP: AFPDS, 66 lines x 132 columns, 6 lines per inch, zero front margin, overflow 66, form type 'Cert'); runs the screen program; ends |
| SST702 | Interactive RPG | The batch-selection screen: search the certificate batch header file by starting batch number and status, page the list, count the certificate records in each batch, look up the batch user's name, validate and act on the per-row action (print Attendance/Graduation, print FSS, view details) |
| SST702FM | Display file | Three screen portions: the batch list (subfile), the search page (title, start-from batch number, batch status, column captions) and the message/command footer |
| SST709 | Certificate print program (Attendance/Graduation) | Called once per batch marked X, with the batch number. Source not staged: content, spooled output and any status update are Unable to determine from source code |
| SST848CL | Certificate print controller (FSS) | Called once per batch marked F, with the batch number. Source not staged: Unable to determine from source code |
| SST549 | Batch detail viewer | Called when a batch is marked I, with the batch number, the print year/month and the certificate type. Source not staged: Unable to determine from source code |

The module itself **does not update, add or delete any business record**: the
batch master is read only. All state change (for example marking a batch as
processed) would have to be done by the called print programs, which are not
staged. No batch job is submitted by this module either: the certificates are
printed synchronously inside the interactive job, one batch at a time.

## 2. How to Access This Module

This module is offered as the menu option "Select Batches for Cert.Printing"
(S No 668) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SST702'); a user who fails the check is shown the shared
authorisation screen by the check program itself and the module never opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 668) | (option number not confirmed from source) | SST702CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SST702-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Certificate Batch Selection Screen | P0 | BR-001, BR-002, BR-020 |
| US-002 | Start the Batch List Where I Want and Filter by Status | P0 | BR-003, BR-004 |
| US-003 | Read Enough About Each Batch to Decide What to Print | P0 | BR-005, BR-006, BR-007, BR-008, BR-021 |
| US-004 | Page Through a Long Batch List | P1 | BR-005 |
| US-005 | Print the Attendance/Graduation Certificates of a Batch | P0 | BR-009, BR-010, BR-014, BR-015 |
| US-006 | Print the FSS Certificates of a Batch | P0 | BR-009, BR-011, BR-014 |
| US-007 | Look at the Certificates Inside a Batch Before Printing | P1 | BR-009, BR-012 |
| US-008 | Be Stopped from Reprinting a Batch That Is Already Done | P0 | BR-013 |
| US-009 | Accept the Marked Batches and Get a Fresh List | P0 | BR-015, BR-016, BR-017, BR-018 |
| US-010 | Leave the Screen Without Printing Anything | P0 | BR-019, BR-023 |

## 4. Business Rules

### BR-001: Entry is allowed only to an authorised school user

The controller takes the signed-in AS/400 user ID and runs the standard school
user authority check with user group 'SCH', minimum access level 1 and program
name 'SST702'. That check confirms the user exists in the user master and in
the school user master, that a user access level has been set, and -- when the
program 'SST702' has a program access level registered -- that the user's level
is at least that level. Only when the check returns 'OK' does the batch screen
run; on any other result the controller ends.

Source: SST702CL.CLP lines 13, 20-23 -- &PRGNM = 'SST702', RTVUSRPRF
RTNUSRPRF(&ASUSR), CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL
&PRGNM &CANCOD &STRNUM &SPELVL) with &MINLVL = 1, and IF &CANCOD *NE 'OK' THEN
GOTO CMDLBL(END); gate detail from SGM580.rpg lines 62-130 (user master, school
user master, user level, program level) and lines 136-138 (failure text shown
on the shared check screen, cancel code 'NO').

### BR-002: The certificate print form is prepared before the screen opens

Once the user is authorised, the controller overrides the print file SST702IP
for the job step: device type AFPDS, page size 66 lines by 132 columns, 6 lines
per inch, front margin 0, overflow at 66 lines, form type 'Cert'. The form type
'Cert' is the certificate stationery queue attribute, so any certificate output
produced during this run is laid out on the certificate form. The staged
selection program contains no output specification for SST702IP, so the override
can only be there for the certificate print programs that the screen calls
(which are not staged).

Source: SST702CL.CLP lines 29-31 -- OVRPRTF FILE(SST702IP) DEVTYPE(*AFPDS)
PAGESIZE(66 132) LPI(6) FRONTMGN(0 0) OVRFLW(66) FORMTYPE('Cert'), placed after
the authorisation gate and before CALL PGM(SST702). SST702.RPG lines 28-33
list no printer file. Which program prints through SST702IP: Unable to
determine from source code.

### BR-003: The list starts at the batch number the user supplies

The batch list is a search of the certificate batch master in batch-number
sequence, beginning at the batch number the user keys in the "Start From" field
on the search page. Leaving that field blank (which reads as zero) starts the
list at the very first batch. After a run has been printed, the same start
point is used again to rebuild the list.

Source: SST702.RPG line 54 (start-from initialised to zero), lines 171-179
(start-from SETLL against the batch header file, counters reset, subfile cleared
and reloaded), screen field at SST702FM.DSPF lines 82-86 ("Batch Number.:"
label at row 4, input field at row 4 column 19, zero-suppressed); lines 160-161
and 156 (list rebuilt from the same start point after accept).

### BR-004: The status filter decides which batches are listed

The "Batch Status" field selects the batches that appear: 'A' lists Active
batches, 'C' lists Completed batches, and a blank lists every batch regardless
of status. The field is pre-set to 'A' when the screen opens, so the operator
sees the outstanding work first. Any other entry is rejected with "Please key
in A=Active, C=Completed, Blanks=All Record !" and the field is shown in reverse
image with the cursor placed on it, so it is the first thing the operator sees.

Source: SST702.RPG line 57 (status default 'A'), lines 90-96 (reject unless the
status is 'A', 'C' or blank: message 02 to the error line, error indicator 22 on the status field,
screen re-displayed), lines 199-204 (a blank status accepts every batch;
otherwise the batch status must match the filter or the batch is skipped);
SST702FM.DSPF lines 76, 86-92 ("Batch Status.:" caption, 1-character input at
row 5 column 19, hint "( A=Active, C=Completed, Blank=All )", reverse-image and
cursor-position attributes under indicator 22).

### BR-005: The list is paged twelve batches at a time

The batch list holds twelve batches on the screen at once. The roll-up key (F3)
brings the next twelve batches from the point in the batch master where the
previous page stopped; each page of twelve is fetched, counted and named before
the screen is shown again. Once the end of the batch master has been reached the
roll-up key is switched off, so the operator cannot page past the last batch.

Source: SST702.RPG line 53 (page size 12), lines 184-247 (page-fill routine:
twelve iterations, one per displayed batch; batches excluded by the status
filter are skipped without using up a page position, lines 197-204; end-of-file
indicator 55 set by the read at line 195), lines 109-112 (roll-up key handler
loads the next page), line 242 (page-fill block closed when the end of the file
is reached); SST702FM.DSPF lines 39-40 (13 subfile slots, 12 displayed), line
42 (roll-up on key 03, suppressed while the end-of-file indicator is on), line
105 ("Roll Keys to Page").

### BR-006: Each listed batch shows the facts the operator needs to decide

For every batch on the list the screen shows the batch number, the certificate
type, the printing year and month, the batch status, the batch date taken from
the batch master, the number of certificate records the batch contains, the name
held against the batch's user number, the generation date and the generation
time. The certificate type is shown in red, the status in yellow, the record
count in pink and the user name in blue, so the decision fields stand out.

Source: SST702.RPG lines 195-240 (each batch header record read is written to
the list with the header values, the counted record number, the looked-up name
and the two converted dates); SST702FM.DSPF lines 11-34 (list columns and their
colours: batch number line 22, certificate type line 23, year and month line 24,
status line 26, record count line 27, name line 29, generation date line 17,
time line 30), lines 68-81 (the two caption rows "Batch / CertPrint / Bth
Classes / No of / Generation" and "Opt # Typ Yr/Mth Sts Date Recs Name Date
Time").

### BR-007: The record count shown for a batch is counted live from the certificate detail file

The "No of Recs" figure is not read from the batch header: when a batch is
placed on the list the program counts, at that moment, how many certificate
detail records exist for that batch number. A batch with no detail records is
still listed, with a blank count.

Source: SST702.RPG lines 206 (batch number keyed from the header record),
226-235 (locate and sequential read of the certificate detail file for that
batch number, adding one per record), 226 (count zeroed first), 239-240 (the
row, including the count, is written to the list).

### BR-008: The name column comes from the school user master, and an unknown user shows as blank

Each batch header carries a user number; the program looks that number up in the
school user master and shows the user name against the batch. If the number is
not found the name is left blank and the batch is still listed -- the operator
gets no error and no indication that the user number is unknown. A name longer
than the 18-character name column is cut to fit the column.

Source: SST702.RPG lines 222-224 (chained lookup of the school user master by
the header's user number, with indicator 97; name copied when found, blanked
when not found); 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf (file text 'School User
Master', key SCHNUM "User Number", SCHNAM "User Name" 30 characters);
SST702FM.DSPF line 29 (name column 18 characters at row 9 column 43). Whether
the stored user is the batch creator or the assigned operator is Unable to
determine from source code.

### BR-009: Only four things can be said about a listed batch

The per-row option accepts 'X' (print the Attendance/Graduation certificates of
this batch), 'F' (print the FSS certificates of this batch), 'I' (view the
certificates inside this batch) or blank (leave this batch alone). Anything
else is rejected with "Please key in X=Print A/G, F=FSS or I=VIEW Details." and
that row's option field is shown in reverse image with the cursor placed on it. Only rows the operator
actually changed are examined -- untouched rows are never tested.

Source: SST702.RPG lines 257-258 and 319 (read-changed scan of the list),
lines 265-273 (option must be 'I', 'X', 'F' or blank; otherwise message 01 to
the error line, error indicator 21 on the row's option field, row re-updated, screen re-displayed);
SST702FM.DSPF lines 14-16 (option column, reverse image plus cursor
position under indicator 21), lines 102-104 and 110-111 (footer legend "Opt : X -
Attendance/Graduation Cert", "F - FSS Cert, I - View Details").

### BR-010: Marking a batch X sends it to the Attendance/Graduation certificate print program

A row marked X is printed by calling program SST709 with the batch number, once
per marked batch, in list order. The staged source of SST709 is not available,
so what it produces (spooled certificate output, pages, and whether it marks the
batch as processed) is Unable to determine from source code. An earlier call to
SST708CL for the same purpose is present in the source but commented out -- the
2009 change replaced it with SST709.

Source: SST702.RPG lines 137-143 (loop over every row already loaded onto the
list; row fetched by number; when the option is X the program calls SST709 with
the batch number), lines 144-145 (commented-out call to SST708CL with the same
parameter, column 7 '*').

### BR-011: Marking a batch F sends it to the FSS certificate print controller

A row marked F is printed by calling program SST848CL with the batch number,
once per marked batch, in list order, alongside any X batches in the same
accept run. SST848CL is not staged: Unable to determine from source code.

Source: SST702.RPG lines 147-150 (when the option is F the program calls
SST848CL with the batch number), line 137 (same loop covers both option types).

### BR-012: Marking a batch I shows the batch details and clears the mark

A row marked I is passed to program SST549 with the batch number, the printing
year and month, and the certificate type, so the operator can see the
certificates inside the batch before deciding to print. The option mark is then
cleared from the row and written back to the list, so a row used for viewing
cannot be printed by accident on a later accept. The detail viewer is not
staged: Unable to determine from source code. Note that viewing happens as soon
as the key is pressed -- it does not have to wait for the accept key.

Source: SST702.RPG lines 303-311 (when the option is I: call SST549 with the
batch number, the year/month and the certificate type; option cleared; row
updated; screen re-displayed), line 122 (this validation routine runs on every
key press, before the accept key is tested at line 126).

### BR-013: A completed batch cannot be selected for Attendance/Graduation printing

Selecting X against a batch whose status is Completed is refused with
"Certification Batch already processed, SELECT is not allowed!"; the mark is
removed from that row and the screen is re-displayed, so the operator sees the
message against a cleared row. The same status test is **not** applied to the F
(FSS) option -- an FSS certificate can still be requested against a completed
batch (as-coded behaviour, reported as-is).

Source: SST702.RPG lines 275-282 (option X and status C: message 03, error
indicator 21, option blanked, row updated, screen re-displayed); no equivalent
status test exists for option F (lines 292-301 test the certificate type only).

### BR-014: The action must match the kind of certificate in the batch

X (Attendance/Graduation print) is refused against a batch whose certificate
type is 'F': "Not allow to print for certificate type ='F'." F (FSS print) is
refused against a batch whose certificate type is 'A' or 'G': "Not allow to
print for certificate type ='A'/'G'." In both cases the mark is removed from the
row, the row is updated and the screen is re-displayed. These two rules are the
2009 change (marked in the source) and they are what makes the X/F split on the
screen enforceable.

Source: SST702.RPG lines 284-291 (X with type F: message 06, error indicator 21,
option blanked, row updated, screen re-displayed) and lines 292-301 (F with type
A or G: message 07, same handling); the type letters A/G/F are given by the
screen legend (SST702FM.DSPF lines 102-104, 110-111: X is the
Attendance/Graduation certificate, F is the FSS certificate).

### BR-015: The keys are Cmd 01 to return, Cmd 02 to re-search, the roll-up key to page, and Cmd 05 to accept the print run

The screen footer states "Cmd 01 = Return" and "Cmd 05 = Accept Print". Cmd 01
closes the module. Cmd 02 (the change key) throws the list away and re-searches
the batch master using the start-from batch number and status filter currently
on the screen. The roll-up key pages forward. Cmd 05 is the only key that
releases the certificate printing for the marked batches. Cmd 05 also first runs
the same option validation that any key press runs, so an accept can never
dispatch a row that the validation would reject.

Source: SST702.RPG line 84 (Cmd 01 ends the program), lines 101-104 (change key
re-runs the search), lines 109-112 (roll-up loads the next page), line 122 (the
option check runs on every key), lines 126-158 (Cmd 05 block: refuse when
nothing is marked, otherwise dispatch and rebuild the list); SST702FM.DSPF lines
41, 43, 44 (Cmd 01, change key 02, Cmd 05 enabled) and lines 100, 107 (footer
texts "Cmd 01 = Return", "Cmd 05 = Accept Print").

### BR-016: Accepting with nothing marked for printing is refused

When Cmd 05 is pressed and no batch on the list has been marked X or F, the run
is refused with "You've not select any batch for printing !" and the option
column is shown in reverse image with the cursor placed on it. A limitation in the way the flag is maintained
means this message is only guaranteed while nothing at all has been accepted in
the session yet (see Known Gaps).

Source: SST702.RPG line 56 (flag initialised blank), lines 313-317 (flag set to
Y as soon as a row is validated with option X or F), lines 131-135 (accept with
the flag still blank: message 05, error indicator 21, screen re-displayed), lines
253-255 (the only reset of the flag is a test that assigns blank to the flag
only when it is already blank, i.e. no reset), line 156 (list rebuilt after
printing without resetting the flag).

### BR-017: After a print run the list is rebuilt, not closed

Once the marked batches have been dispatched, the program re-searches the batch
master with the same start-from batch number and status filter and re-displays
the list, so the operator can keep working through the queue without leaving the
screen. This replaced the original behaviour, which ended the program after one
print run (the old exit is still present in the source as a commented line). The
rebuild is what refreshes the status, the count and the dates of the batches
that were just printed.

Source: SST702.RPG lines 153-156 (end of the dispatch loop; the commented
"GOTO END" with column 7 '*' and the active "GOTO RLOAD" carrying the same 2009
change mark), lines 75-76 and 169-179 (rebuild the list from the start-from
batch number).

### BR-018: Validation looks only at changed rows; printing looks at every loaded row

When a key is pressed, only the rows the operator has altered are examined
against the option rules. Once Cmd 05 releases the run, the dispatch scan walks
every row currently held in the list -- including rows on earlier pages that were
paged past -- and prints each row whose option is X or F. The two mechanisms are
therefore deliberately different: the first is a change check, the second a full
sweep.

Source: SST702.RPG lines 257-258 and 319 (read-changed loop over the list),
lines 137-139 (full sweep: every loaded row fetched by its position in the list,
counter runs to the number of rows loaded) and lines 141, 147 (dispatch on X or
F).

### BR-019: The module changes no business record itself

The selection program reads the certificate batch master, the certificate
detail file, the school user master and the menu control record; it writes only
to its own screen. It never adds, updates or deletes a business record, and the
obsolete routine that once cleared a certificate work file (a file named WRKCER
in the commented code) is switched off. Whatever marks a batch as processed is
therefore done inside the print programs, which are not staged.

Source: SST702.RPG lines 28-33 (all four data files are input-only; the only
output operations are writes/updates to the display file at lines 79, 176, 240,
271, 280, 288, 297, 309 and the subfile control writes at 82, 178), lines
326-336 (the entire "clear work file" routine, which read and deleted records
from WRKCER, is commented out with column 7 '*'), lines 142, 148, 304 (the only
state-changing actions are calls to the three unstaged programs).

### BR-020: The identity and captions of the screen are supplied by shared system data

The screen shows the program reference 'SST702', the centred system name and the
screen name taken from the shared menu control record, and the current date and
time. The batch list itself is not filtered by who is running the program: the
internal user number supplied by the access check is received by the screen
program and then never used, so every user who passes the entry check sees every
batch in the file that matches the start-from number and the status filter.

Source: SST702.RPG lines 50-51 (the user number arrives as the single incoming
parameter and is never referenced again -- its only occurrence in the program is
the parameter definition), lines 60-62 (menu control record fetched at start),
lines 65-73 (system date), SST702FM.DSPF lines 52-56 (program reference and the
menu control system-name field at row 1), lines 98 and 57-66 (screen name from
menu control at row 22; date and time), lines 73-75 (the date field on the
screen).

### BR-021: Dates on the screen are day/month/year even though the batch master keeps them year/month/day

The batch date and the generation date stored in the batch master in
year/month/day order are converted to day/month/year for display, with the
familiar day/month/year edit words. The same shared date converter is used for
both columns, and the shared converter's own failure value (all nines) would be
displayed as-is if a stored date were unusable.

Source: SST702.RPG lines 208-221 (two date conversions from year/month/day to
day/month/year for the two date columns), lines 68-73 (a further conversion of
the system date whose result the program never uses), 01_SOURCE_FILE\
_SUBPROGRAMS\DAT507.rpg lines 13-38 (documented interface of the shared
converter and its failure value).

### BR-022: The certificate form is a print-time attribute, not a screen choice

Nothing on the screen lets the user choose a form, a page size or a printer: the
certificate form (form type 'Cert') and the 66 x 132 AFP layout are fixed by the
controller before the screen opens and stay in force for the whole job step. Any
printer actually used is whatever the overridden print file resolves to at run
time.

Source: SST702CL.CLP lines 29-31 (the single OVRPRTF, before CALL PGM(SST702),
with no DLTOVR and no printer/device selection); SST702.RPG contains no printer,
device or form handling; the effective device and queue for SST702IP: Unable to
determine from source code.

### BR-023: The printing happens in the user's session -- no batch job is submitted

This module does not queue anything for later: on Cmd 05 the certificate programs
are called directly, one batch after another, while the operator waits. There is
no job-queue lookup, no submit and no "job queued" confirmation message, unlike
the report-request modules elsewhere in the same menu family.

Source: SST702CL.CLP in full (no SBMJOB, no MENU16, no MSGJOBQ -- the controller
is 35 lines: authorisation, one OVRPRTF, one CALL); SST702.RPG lines 137-153
(per-batch CALL statements inside the accept loop).

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Select Batches for Cert.Printing" from the Music School
   Administration menu; the controller SST702CL starts.
2. The controller checks the user (SGM580, group 'SCH', minimum level 1, program
   'SST702'). On any result other than OK the shared authorisation screen shows
   the reason and the controller ends -- the batch screen never opens.
3. The controller prepares the certificate print form for the job step (print
   file SST702IP, form type 'Cert', 66 x 132, 6 lines per inch) and runs the
   screen program, passing the internal user number.
4. The screen program fetches the shared system captions, the current date, then
   searches the certificate batch master from the start-from batch number (blank
   = the first batch), keeping only batches that match the status filter
   ('A' active by default, 'C' completed, blank = all). For each of the first
   twelve batches it counts the certificate records in the detail file and looks
   up the batch user's name, then displays the list.
5. The operator may change the start-from batch number or the status filter and
   press Cmd 02 to re-search, or use the roll-up key for the next twelve
   batches. A status that is not A, C or blank is rejected with a message and the
   cursor is placed back on that field.
6. The operator types an option against individual batches: X to print the
   Attendance/Graduation certificates, F to print the FSS certificates, I to view
   the certificates inside the batch.
7. Any key press re-displays the screen and validates the changed rows: bad
   option letters, X on a completed batch, X on an FSS-type batch and F on an
   Attendance/Graduation-type batch are each refused with their own message and
   the offending row is cleared or highlighted. Marking I opens the batch details
   immediately and then clears the mark.
8. Cmd 05 (Accept Print) releases the run. If nothing has been marked X or F the
   run is refused with "You've not select any batch for printing !".
9. Otherwise every row currently held in the list is examined in turn: each X row
   calls the Attendance/Graduation certificate program (SST709) with the batch
   number and each F row calls the FSS certificate controller (SST848CL) with the
   batch number -- all inside the operator's own session.
10. The list is then rebuilt from the same start point and filter and the screen
    is redisplayed, so the operator can continue with the next batches.
11. Cmd 01 (Return) leaves the screen. Nothing is written back by this module, so
    returning changes nothing; the print form override ends with the job step.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Select Batches for Cert.Printing"] --> B["Controller SST702CL starts"]
    B --> C["Access check SGM580: group SCH, minimum level 1, program SST702"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["Shared authorisation screen shows the reason; module ends"]
    D -- "yes" --> F["Certificate print form prepared for the job step: print file SST702IP, form type Cert"]
    F --> G["Screen program starts: captions, date, status default Active, start from batch 0"]
    G --> H["Search batch master from the start-from number, keep batches matching the status filter"]
    H --> I["For each batch: count certificate records, look up the batch user name"]
    I --> J["Display up to 12 batches"]
    J --> K{"Key pressed"}
    K -- "Cmd 01 Return" --> Z["Leave the screen; nothing written by this module"]
    K -- "Cmd 02 Change" --> H
    K -- "Roll-up key" --> I
    K -- "Enter or Cmd 05" --> L{"Status filter is A, C or blank"}
    L -- "no" --> M["Message 02; status field highlighted"]
    M --> J
    L -- "yes" --> N{"Changed rows have a valid option and a legal combination"}
    N -- "no" --> O["Message 01, 03, 06 or 07; row cleared or highlighted"]
    O --> J
    N -- "view details marked" --> P["Details program SST549 called; mark cleared from the row"]
    P --> J
    N -- "yes" --> Q{"Cmd 05 Accept Print pressed"}
    Q -- "no" --> J
    Q -- "yes" --> R{"Any batch marked X or F"}
    R -- "no" --> S["Message 05: nothing selected for printing"]
    S --> J
    R -- "yes" --> T["Walk every loaded row"]
    T --> U["Row marked X: call SST709 with the batch number"]
    T --> V["Row marked F: call SST848CL with the batch number"]
    U --> W["Rebuild the batch list from the same start point"]
    V --> W
    W --> J
```

## 6. Validation Rules

All screen validations run inside the selection program. A failure writes the
message to the red error line at row 21, shows the offending field in reverse
image with the cursor on it (or clears the option mark), and re-displays the screen. Nothing is
dispatched until Cmd 05 passes every check.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Batch status must be Active, Completed or blank | Status filter on the search page | "Please key in A=Active, C=Completed, Blanks=All Record !"; the status field is shown in reverse image with the cursor on it; the search is not re-run |
| V2 | Row option must be X, F, I or blank | Option column of any changed row | "Please key in X=Print A/G, F=FSS or I=VIEW Details."; the row's option field is shown in reverse image with the cursor on it; the mark is left for the operator to correct |
| V3 | A completed batch cannot be marked X | Option X with batch status Completed | "Certification Batch already processed, SELECT is not allowed!"; the mark is removed from the row |
| V4 | X is not allowed for certificate type F | Option X with certificate type F | "Not allow to print for certificate type ='F'."; the mark is removed from the row |
| V5 | F is not allowed for certificate type A or G | Option F with certificate type A or G | "Not allow to print for certificate type ='A'/'G'."; the mark is removed from the row |
| V6 | Something must be marked before accepting a print run | Cmd 05 with no X or F on the list | "You've not select any batch for printing !"; the option column is shown in reverse image with the cursor on it (see BR-016 limitation) |
| V7 | Start-from batch number | numeric field, zero-suppressed | No in-program test exists: a number beyond the last batch simply yields an empty list (as-coded) |
| V8 | Batch must exist in the certificate batch master | start-from position and status filter | No message: an empty list is shown and the option rules are skipped |

Notes:
- Only rows the operator changed are tested by V2 to V5 (BR-018).
- V1 is re-tested on every key press, including Cmd 05, so a stale status value
  blocks an accept.
- The validation stops at the first failing row; the operator corrects it and
  presses the key again.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Certificate batch (SSTCPH) | One record per certificate batch: batch number, certificate type, printing year and month, status, dates, user number | read only, in batch-number sequence from the start-from number; filtered by status |
| Certificate batch detail (SSTCPD) | The individual student certificate records inside each batch | read only, counted per batch to fill the "No of Recs" column |
| School user (SCHUSR, "School User Master") | The school user master: user number and user name | read only, one lookup per listed batch, to fill the Name column |
| Menu control (MENUCTL) | Shared system caption record: centred system name and screen name | read once at start; fills the two caption lines on the screen |
| Selection list page (record format SCRN2 of display file SST702FM) | The on-screen working list of batches with the operator's option marks | transient: built, re-read by position on accept, and rebuilt after the run; nothing survives the session |
| Print request (no physical file -- a call parameter) | The batch number handed to SST709 or SST848CL for each marked batch | created per marked row at accept time; nothing is written to disk by this module |
| Certificate print form (print file SST702IP) | The certificate output form prepared by the controller before the screen opens | overridden for the job step; no output specification exists in the staged program |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST702CL | School-user authority check (group 'SCH', minimum level 1, program 'SST702') | Available (staged, _SUBPROGRAMS) |
| SST702 | SST702CL | The batch-selection screen program (this module) | Available (SCSRC) -- staged with this module |
| DATE10 | SST702 | System date with century for the screen header | Available (CTLSRC; staged with real content) |
| DAT507 | SST702 (three calls) | Date format conversion (batch dates to day/month/year; system date conversion that the program never uses) | Available (CTLSRC; staged with real content) |
| SST549 | SST702 (per row marked I) | View the certificates inside a batch; parameters are the batch number, the printing year/month and the certificate type | Not found |
| SST709 | SST702 (per row marked X) | Print the Attendance/Graduation certificates of one batch (batch number parameter) | Not found |
| SST848CL | SST702 (per row marked F) | Print the FSS certificates of one batch (batch number parameter) | Not found |
| SST708CL | (call present in the source but commented out) | Earlier Attendance/Graduation print call, replaced by SST709 in the 2009 change | Not found (inactive in any case) |

### Database and Printer Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SSTCPH | SST702 | Certificate batch master, read in batch-number order | Not found (no file definition staged; layout inferred from use only) |
| SSTCPD | SST702 | Certificate batch detail, counted per batch | Not found (no file definition staged) |
| SCHUSR | SST702 | School user master, name lookup | Available (_SUBPROGRAMS -- SCHUSR.pf staged: "School User Master", key SCHNUM) |
| MENUCTL | SST702 | Caption record read once at start | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SST702FM | SST702 | The display file: batch list, search page, message footer | Available (SCSRC) -- staged with this module |
| SST702IP | SST702CL (OVRPRTF only) | Certificate print form, 66 x 132 AFPDS, form type 'Cert' | Not found (no printer-file definition staged; no output specification in the staged RPG) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program name 'SST702' (SGM580) | The check also requires the user to exist in the user master and school user master and to have a user access level; where a program access level is registered for 'SST702' the user's level must reach it |
| See the batches | No further check | The internal user number reaches the screen program and is never used; there is no per-user, per-school or per-type filtering of the batch list in the staged source |
| Print a batch | No in-program authorisation beyond the entry check | Any user who can open the screen can dispatch printing for any listed batch; the print programs themselves are not staged, so any check inside them is Unable to determine from source code |
| Output control | Fixed by the controller | Form type 'Cert', 66 x 132, 6 lines per inch, zero front margin; no user choice of printer or form on the screen |

Risk note: this module triggers certificate production, i.e. documents that are
handed to students, but carries no approval step, no second-user control and no
record of who printed what -- the only trail would be inside the unstaged print
programs and the job log. Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). The table has room for 15 messages; 7 are defined.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Please key in X=Print A/G, F=FSS or I=VIEW Details. | A changed row carries an option letter other than X, F, I or blank |
| 02 | Please key in A=Active, C=Completed, Blanks=All Record ! | The status filter holds something other than A, C or blank |
| 03 | Certification Batch already processed, SELECT is not allowed! | X marked against a batch whose status is Completed |
| 04 | These are not JMC courses, please check Certificate Type ! | Defined in the message table but never raised by the program (dead message) |
| 05 | You've not select any batch for printing ! | Cmd 05 accepted while no batch had been marked X or F (see BR-016) |
| 06 | Not allow to print for certificate type ='F'. | X marked against a batch of certificate type F |
| 07 | Not allow to print for certificate type ='A'/'G'. | F marked against a batch of certificate type A or G |

Note on the three messages that end with an exclamation mark (02, 03 and 04): in
the source table the final '!' sits in column 61, one column beyond the declared
60-character entry length (E-spec line 36: ERR, 15 entries of 60 characters), with
the entry number in column 62. The exclamation mark is shown here because it is
clearly the author's intended text; whether the compiler keeps or truncates
column 61 is Unable to determine from source code.

Other on-screen texts that carry information but are not messages: the red error
line is at row 21 (60 characters); the shared authorisation failure text is shown
by SGM580 on its own screen before this module opens.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| The three action programs are not staged | SST549 (view), SST709 (Attendance/Graduation print) and SST848CL (FSS print) are absent from staging. The certificate layout, the spooled output, the printer/form actually used, whether the batch is marked as processed afterwards, and any check they perform are all Unable to determine from source code. This is the single biggest documentation gap in the module. | BR-010, BR-011, BR-012, BR-019; US-005, US-006, US-007 |
| Batch master and detail file definitions not staged | SSTCPH and SSTCPD have no staged DDS. Field names used here come only from this program's usage; the full layout, the meaning of the batch date fields (which of the two stored dates is the closing date and which is the generation date), the full status set and the full certificate-type set are Unable to determine from source code. | BR-006, BR-007, BR-021 |
| No user-level scoping of the batch list | The user number from the access check is received and never used, so every authorised user can see and print every batch in the file. There is no per-school or per-user restriction in this module. | BR-020; US-001, US-005 |
| No print audit trail in this module | Nothing records which user dispatched which batch at what time; the module writes no record. Any trail depends on the unstaged print programs. | BR-019, BR-023; US-005, US-009 |
| The "nothing selected" guard is one-way | The flag that refuses an empty accept is never reset (the only reset in the source assigns blank to a flag that is already blank). Once anything has been accepted in a session, pressing Cmd 05 with nothing marked no longer shows the refusal message; the run just finds no marked row and rebuilds the list. As-coded behaviour, reported as-is. | BR-016; US-009 |
| Completed batches are only half protected | X is refused against a Completed batch but F is not, so FSS printing can be re-run against a batch already marked as processed. | BR-013; US-008 |
| Dead message 04 ("These are not JMC courses...") | The message is in the table but no code raises it, so an earlier business rule about JMC courses has been removed (or never wired in). What that rule was is Unable to determine from source code. | BR-009; US-005, US-006 |
| Print form override has no matching output in this program | The controller overrides print file SST702IP but the staged program has no printer file. The override exists for the benefit of the called print programs; if they print through another file the override is dead weight. Unable to determine from source code. | BR-002, BR-022 |
| Unknown user number on a batch shows as a blank name | The name lookup failure is silent, so a batch can be listed with no name and the operator has no signal that the batch carries an invalid user number. | BR-008; US-003 |
| Long printing runs block the session | All certificate programs run inside the interactive job, one batch at a time; a long selection keeps the operator waiting and any failure in a print program surfaces in the middle of the loop (no error handling exists in the staged source for that case). | BR-023; US-009 |
| Name column truncation | The user name is 30 characters in the master but 18 on the screen, so names are cut for display. | BR-008; US-003 |

## 12. Considerations for Modernisation

1. **Recover or replace SST549, SST709 and SST848CL first.** Without them the
   module's business value -- the certificates themselves -- cannot be specified
   or tested. Document the expected interface explicitly: batch number for the
   two print programs; batch number, printing year/month and certificate type for
   the detail viewer.
2. **Publish the batch master and detail layouts.** Reconstruct SSTCPH/SSTCPD
   DDS (or their modern equivalents) and settle the meaning of the two stored
   dates, the status values and the certificate-type values ('A', 'G', 'F' are
   provable; anything else is not).
3. **Decide the ownership model.** If certificate batches should be visible only
   to the school/user who owns them, implement the filter using the user number
   that the module already receives and discards.
4. **Add a print audit record.** Log user, batch, action and timestamp at accept
   time; today there is no record at all in this module.
5. **Make the "nothing selected" guard stateless.** Derive it by scanning the
   current list for X/F marks instead of using a session flag that is never
   reset.
6. **Extend the Completed-batch protection to the FSS option** (or document why
   FSS reprinting of a processed batch is legitimate), and remove or reinstate
   message 04.
7. **Move printing out of the interactive session** (a submitted job per run or
   per batch) so a long queue does not tie up a user, mirroring the pattern used
   by the listing modules of the same menu family.
8. **Retire the dead code**: the commented-out SST708CL call, the commented
   "clear work file" routine that names WRKCER, the commented exit after the
   print run, the unused date conversion of the system date, the unused
   year/month/day sub-fields, the unused "first time through" flag, the three
   hidden list columns the program never fills, and the eight unused message
   slots.
9. **Preserve the deliberate behaviours** when rebuilding: the 12-row paging with
   roll-up suppressed at the end of the file, the "view details clears the mark"
   safety, the X/F-versus-certificate-type enforcement, and the list rebuild after
   a print run so the operator can continue down the queue.

## 13. Modification History

From the program header comments and the in-code change marks (verbatim
dates/authors as recorded in the source):

| Date | Author | Note in the source | Where it shows in the code today |
|---|---|---|---|
| 24/07/2002 | Tee Chong Hong | Created; "Select Batches To Certificate Work File" | Program header; the work-file idea survives only as the commented-out clear routine and is no longer performed |
| 08/03/2004 | Tee Chong Hong | "Change printing to DDS format" | No printer file remains in this program; certificate output now belongs to the called programs |
| 16/02/2005 | Tee Chong Hong | "Change printing due to new certificate" | Same area; certificate layout is not in staged source |
| 04/02/2007 | Tee Chong Hong | "To eliminate printing of blank pages" | Not traceable in the staged program (no output specification remains) |
| 090919 (19 Sep 2009) | TAYLH | "Add field to SSTCPD" (H-spec note) | The 09099 change marks in the sequence area of 12 calculation lines: the F/FSS option and its rules (message 06/07), the call to SST709 replacing SST708CL, and the rebuild-instead-of-exit after a print run |

Commented-out code found in the program (column 7 '*', per the project rule all
noted, none of it active): the second call of the option-validation routine
inside the accept block; the call to SST708CL with its parameter; the exit after
the print run; the whole "clear work file" routine against WRKCER; and the nested
"flag already blank" test inside the option-check routine (line 315). The display file
carries only comment-marker lines (no commented-out field definitions). The
controller has one commented block header only -- no inactive logic.


---


## 9. User Stories

The complete User Stories document is embedded below verbatim. The standalone file
SST702-User-Stories.md holds exactly this content.


---


# Select Batches for Cert.Printing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Select
Batches for Cert.Printing module (SST702CL / SST702) from the point of view of
the people who use it: the staff who work through the queue of student
certificate batches and release them for printing. Stories are written in plain
business language and grouped by theme so that business stakeholders, product
owners and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that [I get a business outcome]. Acceptance criteria state what must be true for
the story to be considered complete, and every criterion is traceable to the
staged source of this module.

A caution that applies to several stories below: the programs that actually
produce the certificates (SST549 for viewing, SST709 for Attendance/Graduation
printing, SST848CL for FSS printing) are not in the staged source set, so the
appearance of the printed certificate, the spooled output and any follow-up
update are recorded as "Unable to determine from source code."

---

## Metadata

| Field | Value |
|---|---|
| Module | Select Batches for Cert.Printing (S668) |
| Primary Program | SST702 |
| Controller | SST702CL |
| Screen File | SST702FM (batch list, search page, message footer) |
| Action programs (called, not staged) | SST549 (view details), SST709 (Attendance/Graduation print), SST848CL (FSS print) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Student certificates |
| Primary Users | School administration users who process student certificates (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST702.RPG, SST702CL.CLP, SST702FM.DSPF (staged) |

---

## Story Map Overview

The 10 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic E1 -- Access | US-001 | Opening the batch selection screen, with the standard entry check and the certificate print form being prepared |
| Epic E2 -- Finding the batches | US-002, US-003, US-004 | Where the list starts, which statuses are listed, what the list tells the operator, paging through the queue |
| Epic E3 -- Choosing what to do with a batch | US-005, US-006, US-007 | Print Attendance/Graduation certificates, print FSS certificates, view the certificates inside a batch |
| Epic E4 -- Guard rails | US-008 | Being stopped from reprinting a batch that is already processed, and from mismatched actions |
| Epic E5 -- Accepting and leaving | US-009, US-010 | Accepting the marked batches and getting a refreshed list; leaving without printing |

---

## How to Access This Module

This module is reached from the Music School Administration menu as the option
"Select Batches for Cert.Printing" (S No 668; option number not confirmed from
source). Entry is protected by the standard school-user access check (user group
'SCH', minimum access level 1, program name 'SST702'); the shared check program
shows its own explanation if the user is not entitled, and the batch screen
never opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SST702CL |

---

## Epic E1 -- Access

---

### US-001 | Open the Certificate Batch Selection Screen

**As a** school administration user who processes student certificates,
**I want to** open the certificate batch selection screen from the menu,
**so that** I can work through the batches of student certificates that are
waiting to be printed.

**Priority:** P0 -- Must Have | **Confidence:** High (screen and entry logic are
in staged source; the certificate output itself is not)

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against the
  school user group with minimum access level 1 for program 'SST702'; the check
  also confirms that I exist in the user master and the school user master, that
  a user access level is set for me, and that my level reaches the program access
  level registered for 'SST702' if one exists.
- Given the check does not return OK, then the shared authorisation screen shows
  the reason and the module ends; the batch list is never opened.
- Given the check passes, then the certificate print form is prepared for my job
  before the screen opens: print file SST702IP on the certificate form, 66 lines
  by 132 columns, 6 lines per inch, zero front margin. I am not asked to choose a
  printer or a form at any point on the screen.
- Given the screen opens, then it shows my system name and screen name from the
  shared caption record, the reference 'SST702', the title "Select Batches For
  Certificates Printing", the current date and time, the "Start From" batch
  number field blank, and the "Batch Status" field pre-set to A (Active) with the
  hint "( A=Active, C=Completed, Blank=All )".
- Given the screen opens, then the batch list is filled immediately: up to 12
  batches, starting at the first batch when the start-from number is blank,
  showing only Active batches while the status filter is A.
- Given I am on the screen, then nothing is printed until I press Cmd 05 (Accept
  Print) with at least one batch marked.

**Business Rules Covered:** BR-001 (entry check), BR-002 (certificate print form
prepared), BR-020 (captions; no user-level filtering of the list) -- Business
Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Select Batches for Cert.Printing -- batch selection screen (record
formats SCRN1 search page + SCRN2 batch list + SCRN3 footer, 24 rows by 80
columns). Green-screen title: 'Select Batches For Certificates Printing'.

Row 1 shows the reference 'SST702' at column 2, the centred system name at
column 20 (reverse video) and "Date:" with the current date at columns 65/71.
Row 2 carries the title at column 20 and "Time:" with the current time. Row 3
labels "Start From:" in pink, row 4 the "Batch Number.:" field, row 5 the
"Batch Status.:" field with the A/C/blank hint. Rows 7-8 carry the column
captions. Row 21 is the red error line, row 22 the shared screen-name caption,
and rows 23-24 the footer: 'Cmd 01 = Return', 'Cmd 05 = Accept Print' (red), 'Opt
: X - Attendance/Graduation Cert', 'F - FSS Cert, I - View Details' (blue) and
'Roll Keys to Page' (green).

---

## Epic E2 -- Finding the batches

---

### US-002 | Start the Batch List Where I Want and Filter by Status

**As a** school administration user,
**I want to** tell the screen which batch number to start from and whether I want
Active batches, Completed batches or everything,
**so that** the list shows the part of the certificate queue I am working on
today.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a batch number in the "Start From" field and press Cmd 02 (the
  change key), then the list is rebuilt starting at that batch number and keeps
  only the batches that match the status currently in the "Batch Status" field.
- Given I leave the start-from field blank, then the list starts at the first
  batch in the file.
- Given I give a start-from number beyond the last batch, then the list is simply
  empty (there is no "batch not found" message).
- Given the status field holds A, then only Active batches are listed; given it
  holds C, then only Completed batches are listed; given I clear it, then every
  batch is listed whatever its status.
- Given the status field holds anything else, then "Please key in A=Active,
  C=Completed, Blanks=All Record !" is shown, the status field is shown in reverse
  image with the cursor placed on it, and the list is not rebuilt until I correct it.
- Given I have changed the start-from number or the status and accept a print
  run, then the same start point and filter are used to rebuild the list
  afterwards, so I can carry straight on.

**Business Rules Covered:** BR-003 (start-from search), BR-004 (status filter and
its validation), BR-017 (rebuild after a run) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch selection screen. "Start From:" at row 3 column 4 (pink);
"Batch Number.:" at row 4 column 4 with the numeric, zero-suppressed field at row
4 column 19; "Batch Status.:" at row 5 column 4 with the 1-character field at row
5 column 19 and the caption "( A=Active, C=Completed, Blank=All )" at column 21.
The status field is shown in reverse image, with the cursor placed on it, under
its error indicator.

---

### US-003 | Read Enough About Each Batch to Decide What to Print

**As a** school administration user,
**I want to** see, for each batch, its number, kind of certificate, printing
month, status, how many certificate records it holds and whose batch it is,
**so that** I only release the batches that should be printed now.

**Priority:** P0 -- Must Have | **Confidence:** High for the list itself; Low for
the exact business meaning of the stored dates (batch file layout not staged)

#### Acceptance Criteria

- Given a batch is listed, then it shows an option column I can type in, the
  batch number, the certificate type (red), the printing year and month, the
  batch status (yellow), a date taken from the batch record, the number of
  records, a name (blue), a generation date (yellow) and a generation time (red).
- Given the record count is shown, then it has been counted at that moment from
  the certificate detail records belonging to the batch -- not copied from a
  stored total -- so it reflects the batch as it stands.
- Given a batch contains no certificate records, then it is still listed, with a
  blank count.
- Given the name column, then it comes from the school user master for the user
  number held on the batch; given that user number is unknown, then the name is
  blank and the batch is still listed without any warning.
- Given a name is longer than the name column, then it is cut to the column width
  (18 characters).
- Given the two date columns, then the stored year/month/day dates are shown in
  day/month/year order.
- Given the exact business meaning of the two stored dates on the batch record
  (which one is the batch closing date and which one the generation date), then
  that is Unable to determine from source code, because the batch master layout
  is not staged.

**Business Rules Covered:** BR-006 (columns shown), BR-007 (live record count),
BR-008 (name lookup and blank on an unknown user), BR-021 (date presentation) --
Business Rules Wiki section 4

#### User Interface

**Screen:** batch list (subfile, row 9 layout, 12 rows displayed). Columns and
their on-screen positions: option (row 9 column 3, 1 character, the only
typeable column on a list row); batch number (column 5, zero-suppressed);
certificate type (column 14, red); year and month (column 17, zero-suppressed,
white); status (column 24, yellow); a date from the batch record (column 26,
dd/mm/yyyy); number of records (column 37, zero-suppressed, pink); name (column
43, 18 characters, blue); generation date (column 62, dd/mm/yyyy, yellow);
generation time (column 73, hh:mm:ss, red). The caption rows above read "Batch /
CertPrint / Bth Classes / No of / Generation" (row 7) and "Opt # Typ Yr/Mth Sts
Date Recs Name Date Time" (row 8, underlined). Three hidden list columns exist in
the screen definition that the program never fills; their purpose is Unable to
determine from source code.

---

### US-004 | Page Through a Long Batch List

**As a** school administration user,
**I want to** page forward through the batch list twelve batches at a time,
**so that** I can reach batches beyond the first screen without changing my
search.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given more batches match my search than fit on the screen, then the first twelve
  are shown and the roll-up key brings the next twelve.
- Given batches are skipped because of the status filter, then they do not use up
  a position on the page -- a page still holds twelve listed batches.
- Given I have reached the end of the batch file, then the roll-up key stops
  working, so I cannot page into an empty list.
- Given I have paged forward and then mark a batch on an earlier page, then that
  batch is still dispatched when I accept: the accept run covers every batch
  currently held in the list, not just the visible page.
- Given I press Cmd 02 instead, then the list is thrown away and rebuilt from the
  start-from number, so paging always restarts from the beginning of my search.

**Business Rules Covered:** BR-005 (12-row paging and roll-up rules), BR-018
(full-list sweep at accept) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch selection screen; the list occupies rows 9-20 (twelve rows)
inside a thirteen-slot subfile, with the subfile start position controlled by the
program. 'Roll Keys to Page' is shown in green at row 24 column 63. The roll-up
key is only available while the end of the batch file has not been reached.

---

## Epic E3 -- Choosing what to do with a batch

---

### US-005 | Print the Attendance/Graduation Certificates of a Batch

**As a** school administration user,
**I want to** mark a batch with X and accept,
**so that** the Attendance/Graduation certificates in that batch are produced on
the certificate form.

**Priority:** P0 -- Must Have | **Confidence:** Low for the certificate output
itself (SST709 is not staged), High for the selection and dispatch behaviour

#### Acceptance Criteria

- Given I type X against a batch whose certificate type is A or G and press Cmd 05
  (Accept Print), then the Attendance/Graduation certificate program (SST709) is
  called with that batch number, and is called again for every other batch marked
  X, in list order, inside my own session.
- Given I type X against a batch whose certificate type is F, then
  "Not allow to print for certificate type ='F'." is shown, the mark is removed
  from that row and the run does not start until I correct it.
- Given I type X against a batch that is already Completed, then the
  already-processed rule applies instead (see US-008).
- Given I type anything other than X, F, I or blank in the option column, then
  "Please key in X=Print A/G, F=FSS or I=VIEW Details." is shown and that row's
  option field is shown in reverse image with the cursor placed on it.
- Given the certificate program runs, then what is produced -- the certificate
  layout, the number of pages, the spooled file and whether the batch is marked
  processed afterwards -- is Unable to determine from source code, because SST709
  is not staged.
- Given my selection finishes, then the list is rebuilt from my start point and
  filter, so the printed batch either disappears from an Active-only list or shows
  its new status.

**Business Rules Covered:** BR-009 (valid options), BR-010 (X dispatches SST709),
BR-014 (type enforcement), BR-015 (accept key), BR-017 (rebuild) -- Business
Rules Wiki section 4

#### User Interface

**Screen:** batch list; the option column is the single-character field at row 9
column 3 (repeated on each of the twelve list rows) and the footer legend reads
"Opt : X - Attendance/Graduation Cert". 'Cmd 05 = Accept Print' is shown in red at
row 23 column 59.

---

### US-006 | Print the FSS Certificates of a Batch

**As a** school administration user,
**I want to** mark a batch with F and accept,
**so that** the FSS certificates of that batch are produced.

**Priority:** P0 -- Must Have | **Confidence:** Low for the certificate output
(SST848CL is not staged), High for the selection and dispatch behaviour

#### Acceptance Criteria

- Given I type F against a batch whose certificate type is F and press Cmd 05,
  then the FSS certificate program (SST848CL) is called with that batch number,
  once per marked batch, in list order, and may be mixed with X batches in the
  same accept run.
- Given I type F against a batch whose certificate type is A or G, then "Not allow
  to print for certificate type ='A'/'G'." is shown, the mark is removed from the
  row and the run does not start until I correct it.
- Given the batch is already Completed, then the source does not block the F
  option, so FSS printing can be released again for a processed batch
  (as-coded behaviour; whether that is intended is Unable to determine from source
  code).
- Given the FSS program runs, then its output and any update it performs are
  Unable to determine from source code (SST848CL is not staged).

**Business Rules Covered:** BR-009, BR-011 (F dispatches SST848CL), BR-014 (type
enforcement) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch list; same option column, footer legend "F - FSS Cert" (row 24
column 21). The screen gives no separate key, printer or form choice for FSS
printing.

---

### US-007 | Look at the Certificates Inside a Batch Before Printing

**As a** school administration user,
**I want to** mark a batch with I to see the certificates it contains,
**so that** I can confirm the batch is the right one before releasing it for
printing.

**Priority:** P1 -- Should Have | **Confidence:** Low (SST549 is not staged)

#### Acceptance Criteria

- Given I type I against a batch and press a key, then the batch detail program
  (SST549) is called with the batch number, the printing year and month and the
  certificate type, and I am shown whatever that program presents (Unable to
  determine from source code -- not staged).
- Given the detail program returns, then the I mark has been cleared from that row
  and written back to the list, so a batch I merely looked at cannot be printed by
  a later accept unless I mark it again.
- Given viewing happens as soon as I press the key -- it does not have to wait for
  Cmd 05 -- and I return to the same batch list, in the same position.
- Given I have typed I on a row and then accept with Cmd 05, then nothing is
  printed for that row (it is no longer marked X or F).

**Business Rules Covered:** BR-009, BR-012 (I dispatches SST549 and clears the
mark) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch list option column, footer legend "I - View Details" (row 24
column 21). The batch list stays on screen behind whatever the detail program
shows; the detail program's own screens are not staged.

---

## Epic E4 -- Guard rails

---

### US-008 | Be Stopped from Reprinting a Batch That Is Already Done

**As a** school administration user,
**I want to** be refused when I try to print Attendance/Graduation certificates
for a batch that has already been processed,
**so that** certificates are not produced twice for the same students.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a Completed batch with X, then "Certification Batch already
  processed, SELECT is not allowed!" is shown on the red error line, the mark is
  removed from that row and the run does not start.
- Given the mark has been removed, then I must deliberately mark a different,
  Active batch (or switch the status filter) to make progress -- the message
  cannot be accepted through.
- Given I browse Completed batches on purpose (status filter C), then they are
  listed normally and I can still view their details with I.
- Given a Completed batch may still be printed with F, then that is as-coded and
  is a business risk to confirm (see Known Gaps).
- Given the rule depends on the batch status stored in the batch master, then how
  a batch reaches the Completed status is Unable to determine from source code
  (the print programs are not staged).

**Business Rules Covered:** BR-013 (Completed batches refuse X) -- Business Rules
Wiki section 4

#### User Interface

**Screen:** batch list; the offending row's option field is shown in
reverse image with the cursor placed on it, under the row-error indicator; the batch status column
(row 9 column 24, yellow) is the field the operator reads to see why.

---

## Epic E5 -- Accepting and leaving

---

### US-009 | Accept the Marked Batches and Get a Fresh List

**As a** school administration user,
**I want to** press one key to release all the batches I have marked and then see
an up-to-date list,
**so that** I can work steadily down the certificate queue without leaving the
screen.

**Priority:** P0 -- Must Have | **Confidence:** High for the run and the refresh;
Low for what the run actually prints

#### Acceptance Criteria

- Given at least one batch is marked X or F and every validation passes, then
  pressing Cmd 05 (Accept Print) dispatches the marked batches one after another,
  in list order, within my own session: X rows go to the Attendance/Graduation
  certificate program, F rows to the FSS certificate program.
- Given nothing on the list has been marked X or F, then the run is refused with
  "You've not select any batch for printing !" and the option column is
  shown in reverse image with the cursor on it. (Known limitation: this refusal is guaranteed only until
  the first successful selection in the session -- see Known Gaps.)
- Given the run completes, then the batch list is rebuilt from the same
  start-from batch number and status filter and redisplayed, so the operator sees
  the batches as they now stand and can continue marking; the module does not end
  after one run.
- Given the list is rebuilt, then the counts and names shown are taken again from
  the batch master, the detail file and the school user master.
- Given a print program fails part way through the run, then the staged source
  contains no handling for that case -- what the operator sees is Unable to
  determine from source code.
- Given the module accepted my run, then no batch job was submitted and no
  confirmation message about a queue appeared: everything happened interactively.

**Business Rules Covered:** BR-015 (Cmd 05 is the accept key), BR-016 (refuse an
empty accept), BR-017 (rebuild instead of exit), BR-018 (full-list dispatch
sweep), BR-023 (no batch submission) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch selection screen; 'Cmd 05 = Accept Print' (red) at row 23
column 59 is the only accept key; the error line (60 characters, red) is at row 21
column 11. There is no progress indication in the staged source while the
batches are being processed.

---

### US-010 | Leave the Screen Without Printing Anything

**As a** school administration user,
**I want to** press Cmd 01 to leave the screen,
**so that** I can back out of a selection I have changed my mind about without
affecting any batch.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) at any time, then the screen closes and control
  returns to the menu; no certificate program is called and nothing is printed.
- Given marks were already typed on rows before I pressed Cmd 01, then those marks
  are simply discarded: the module never writes to the batch master, the detail
  file or any other business file.
- Given nothing was cleaned up on exit, then that is correct for this module -- it
  creates no working records (the obsolete routine that once cleared a certificate
  work file is commented out and never runs).
- Given the certificate print form override was applied when I opened the module,
  then it belongs to my job step and ends with it; it is not carried into any other
  module.
- Given I pressed a function key that the screen does not define (for example the
  cancel key), then nothing happens (only Cmd 01, the change key, the roll-up key
  and Cmd 05 are defined or handled).

**Business Rules Covered:** BR-019 (no record is written by this module), BR-023
(no batch job), BR-015 (key set) -- Business Rules Wiki section 4

#### User Interface

**Screen:** batch selection screen; 'Cmd 01 = Return' at row 23 column 2. The
screen is defined with only three command keys plus the roll-up key; there is no
cancel key, which is why Cmd 01 is the only way out.

---

## Traceability

| Story | Business Rules | Main source evidence |
|---|---|---|
| US-001 | BR-001, BR-002, BR-020 | SST702CL.CLP lines 13, 20-23, 29-33; SST702.RPG lines 50-58, 60-73; SST702FM.DSPF lines 37-92 |
| US-002 | BR-003, BR-004, BR-017 | SST702.RPG lines 54, 57, 90-96, 101-104, 156, 171-179; SST702FM.DSPF lines 82-92 |
| US-003 | BR-006, BR-007, BR-008, BR-021 | SST702.RPG lines 195-240 (206, 208-224, 226-235); SCHUSR.pf; SST702FM.DSPF lines 11-34, 68-81 |
| US-004 | BR-005, BR-018 | SST702.RPG lines 53, 109-112, 137-139, 184-247; SST702FM.DSPF lines 39-42, 105 |
| US-005 | BR-009, BR-010, BR-014, BR-015 | SST702.RPG lines 126-143, 265-273, 284-291; SST702FM.DSPF lines 102-104, 107 |
| US-006 | BR-009, BR-011, BR-014 | SST702.RPG lines 137-150, 292-301; SST702FM.DSPF lines 110-111 |
| US-007 | BR-009, BR-012 | SST702.RPG lines 303-311 |
| US-008 | BR-013 | SST702.RPG lines 275-282 (and the absence of a status test at 292-301) |
| US-009 | BR-015, BR-016, BR-017, BR-018, BR-023 | SST702.RPG lines 126-160, 313-317; SST702CL.CLP (no SBMJOB) |
| US-010 | BR-015, BR-019, BR-023 | SST702.RPG lines 84, 162-164, 326-336; SST702FM.DSPF lines 41, 100 |

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Action programs not staged | SST549, SST709 and SST848CL are absent from the staged source set, so the certificate layout, the output destination, the record count printed and any status update or authorisation inside them cannot be documented. Stories US-005, US-006 and US-007 can be tested only up to the point of dispatch. | US-005, US-006, US-007, US-009 |
| Batch master / detail layouts not staged | SSTCPH and SSTCPD have no staged DDS; the meaning of the two stored dates, the full status set and the full certificate-type set are Unable to determine from source code. Acceptance criteria for the list columns are therefore stated as "as displayed", not as business definitions. | US-003, US-008 |
| No per-user or per-school restriction | The user number supplied by the entry check is discarded, so any authorised user can list and print every batch. | US-001, US-005, US-006 |
| No print audit trail | This module writes nothing: who printed which batch, and when, is not recorded by the screen program. | US-009, US-010 |
| Empty-accept guard is not reset | The flag behind "You've not select any batch for printing !" is never cleared (the only reset in the source is a no-op), so after the first successful selection an accept with nothing marked no longer warns; it simply prints nothing. As-coded behaviour, reported as-is. | US-009 |
| FSS printing is not protected against processed batches | Only the X option refuses a Completed batch; F does not. | US-006, US-008 |
| Dead message about JMC courses | Message 04 ("These are not JMC courses, please check Certificate Type !") exists but is never raised; the rule it belonged to is Unable to determine from source code. | US-005, US-006 |
| Print form override without a matching output | The controller prepares print file SST702IP with form type 'Cert', but the screen program has no output for it; the override can only serve the unstaged print programs. | US-001, US-009 |
| Silent name lookup failure | An unknown user number on a batch shows as a blank name with no warning. | US-003 |
| Printing blocks the session; no failure handling | Certificates are produced inside the interactive job, batch after batch, with no error handling in the staged source for a print program that fails mid-run. | US-009 |
| Undocumented hidden list columns | Three hidden columns exist in the list definition that the program never fills; purpose Unable to determine from source code. | US-003 |

---

## Considerations for Modernisation

1. **Settle the print interface first.** Agree what a "print batch" service must
   receive (batch number, action type) and return (pages produced, success or
   failure), so the missing SST709/SST848CL/SST549 behaviour is a documented
   contract rather than a guess.
2. **Keep the operator in control but make the queue asynchronous.** The
   dispatch-everything-in-my-session design should become a submitted run (one job
   per accepted batch or per accept) with a status the operator can watch, matching
   the pattern used by the report modules of the same menu.
3. **Use the user number the module already receives.** Add an ownership or
   school filter to the batch search, or record explicitly that all authorised
   users may print all batches.
4. **Record every accept.** Add an audit entry (user, batch, action, timestamp,
   result) -- today there is none.
5. **Fix the two one-way guard rails**: recompute "nothing selected" from the
   current list instead of a session flag, and decide whether the FSS option needs
   the same already-processed protection as the Attendance/Graduation option.
6. **Make the detail view a first-class feature.** It currently reuses the option
   column and silently clears itself; a modern screen would offer view and print
   as separate, non-destructive actions.
7. **Clean up before re-platforming**: dead message 04, the commented SST708CL
   call, the commented work-file clear routine (and the WRKCER file it names), the
   unused system-date conversion, the unused date sub-fields and flags, the three
   hidden list columns, and the eight empty message slots.

---

*Document standard: Business View v2 | Source session: December 2026*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST702CL_Select_Batches_for_CertPrinting\SST702FM.DSPF*


---


## 9A. Embedded ERD (Business View)

The complete Entity Relationship Diagram document is embedded below verbatim. The
standalone file SST702-ERD.md holds exactly this content.


---


# Select Batches for Cert.Printing

## Entity Relationship Diagram (Business View)

> **Module:** Select Batches for Cert.Printing (SST702CL / SST702)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SSTCPH (certificate batch master), SSTCPD (certificate batch detail), SCHUSR (school user master), MENUCTL (menu control), SST702FM (display file, not an entity), SST702IP (printer file, output only)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| CERTIFICATE_BATCH | SSTCPH | Batch number (SCPNUM) | The queue itself: searched from the start-from batch number, filtered by status, one list row per batch |
| CERTIFICATE_RECORD | SSTCPD | Batch number (B# key from the header) | The student certificate records inside a batch; read only to count them for the "No of Recs" column |
| SCHOOL_USER | SCHUSR ("School User Master") | User number (SCHNUM) | Supplies the Name column: one lookup per listed batch, on the user number held on the batch |
| MENU_CONTROL | MENUCTL | Unable to determine from source code (chained with the literal '1'; no key in the staged file definition) | Read once at start; its centred system name and screen name fill the two caption lines |
| BATCH_SELECTION_PAGE | SST702FM record format SCRN2 (display file -- transient, not a data file) | Subfile relative record number | The working list of up to twelve batches with the operator's option marks; rebuilt on every search and after every print run |
| PRINT_DISPATCH_REQUEST | (no physical file -- call parameters) | Batch number | One request per marked row at accept time, to SST709 (X) or SST848CL (F); one view request to SST549 (I) |
| CERTIFICATE_PRINT_FORM | SST702IP (printer file) | n/a | The certificate form prepared by the controller (form type 'Cert', 66 x 132 AFPDS) for the job step; the staged program produces no output through it |

Note: this module **writes no data file at all**. The only things it creates are
the transient on-screen selection list and, at accept time, one call per marked
batch. There is no work file, no log and no spooled control record produced by
this program.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_USER ||--o{ CERTIFICATE_BATCH : "user number held on the batch, looked up for the name column"
    CERTIFICATE_BATCH ||--o{ CERTIFICATE_RECORD : "holds the student certificate records that are counted for the list"
    CERTIFICATE_BATCH ||--o{ BATCH_SELECTION_PAGE : "listed at one position on the current page"
    BATCH_SELECTION_PAGE ||--o{ PRINT_DISPATCH_REQUEST : "a marked row releases one request at accept time"
    MENU_CONTROL ||--o| BATCH_SELECTION_PAGE : "supplies the system and screen captions"
    CERTIFICATE_PRINT_FORM ||--o{ PRINT_DISPATCH_REQUEST : "certificate form prepared for the job step"

    CERTIFICATE_BATCH {
        decimal BatchNumber PK
        string CertificateType
        decimal PrintYearMonth
        string BatchStatus
        decimal BatchRecordDate
        decimal GenerationDate
        decimal BatchUserNo FK
        decimal GenerationTime
    }

    CERTIFICATE_RECORD {
        decimal BatchNumber FK
        string RecordLayoutNotStaged
    }

    SCHOOL_USER {
        decimal UserNumber PK
        string UserName
        string UserPassword
        decimal CreatedDate
        decimal CreatedTime
        decimal UpdatedDate
        decimal UpdatedTime
    }

    MENU_CONTROL {
        string SystemName
        string SystemNameCentred
        string ShortName
        string ScreenName
    }

    BATCH_SELECTION_PAGE {
        decimal PagePosition
        string OptionMark
        decimal BatchNumber
        string CertificateType
        decimal PrintYearMonth
        string BatchStatus
        decimal BatchRecordDateShown
        decimal RecordCount
        string UserNameShown
        decimal GenerationDateShown
        decimal GenerationTimeShown
    }

    PRINT_DISPATCH_REQUEST {
        string Action
        decimal BatchNumber
        decimal PrintYearMonth
        string CertificateType
        string TargetProgram
    }

    CERTIFICATE_PRINT_FORM {
        string FormType
        string DeviceType
        string PageSize
    }
```

The single attribute 'RecordLayoutNotStaged' of CERTIFICATE_RECORD is a
placeholder: the certificate detail file is read only to count rows, its
definition is not staged, so no field names are claimed for it (see section 6).

## 3. Entity Definitions

### 3.1 CERTIFICATE_BATCH (SSTCPH)

The certificate batch master: one record per batch of student certificates. Read
in batch-number sequence from the batch number the operator supplies ("Start
From"), and kept only when the stored status matches the status filter on the
screen ('A' Active, 'C' Completed, blank filter = all). The record is never
written, updated or deleted by this module.

The physical file definition is **not staged**; the fields below are the ones this
program reads, in the order the list displays them. Their business definitions are
therefore stated as observed usage.

| Field | Type | Business meaning |
|---|---|---|
| Batch number (SCPNUM) | numeric, 8 digits, displayed zero-suppressed | Identifies the batch; the search position, the value passed to the print/view programs, and the key used to count the batch detail records |
| Certificate type (SCPTYP) | char 1, displayed in red | The kind of certificate in the batch. Values provable from this module: 'A' and 'G' (Attendance/Graduation, printed with option X) and 'F' (FSS, printed with option F). Any other value is Unable to determine from source code |
| Print year and month (SCPBYM) | numeric, 6 digits, displayed zero-suppressed | The year and month the certificates relate to; also passed to the batch detail viewer |
| Batch status (SCPSTS) | char 1, displayed in yellow | 'A' Active, 'C' Completed (the "already processed" state the X option refuses). Any other value is Unable to determine from source code |
| Batch record date (SCPYMD, shown as CLSDTE) | numeric 8-digit date stored year/month/day, displayed day/month/year | A date held on the batch, shown under the "Date" caption next to the status; its business definition is Unable to determine from source code |
| Generation date (SCPDTE, shown as CRTDTE) | numeric 8-digit date stored year/month/day, displayed day/month/year | The date shown in the "Generation" group of the list header |
| Batch user number (SCPBID) | numeric, 5 digits | The school user the batch belongs to (see 3.3); used only for the name lookup |
| Generation time (SCPTIM) | numeric 6-digit time, displayed hh:mm:ss | Shown in the "Generation" group. The program never assigns this field: with externally described files the display column takes the value of the last batch record read if the field exists in SSTCPH; whether it does is Unable to determine from source code |

Hidden list columns SGUNUM (6S0), STRNUM (3S0) and SCLAED (8S0) exist in the
screen definition but are never assigned by the program; their purpose is Unable
to determine from source code.

### 3.2 CERTIFICATE_RECORD (SSTCPD)

The individual student certificate records that make up a batch. This module uses
the file for exactly one purpose: to count how many records belong to the batch
being placed on the list (locate on the batch number, sequential read until the
batch's records are exhausted, one added to the count per record). Nothing else
about the detail records is read or changed here.

| Field | Type | Business meaning |
|---|---|---|
| Batch number (key used as B#) | numeric, 8 digits | The batch the certificate record belongs to; supplied from the batch header |
| (remaining layout) | Unable to determine from source code | The file definition is not staged. The only other fact available is the 2009 program note "Add field to SSTCPD", which does not identify the field's purpose |

### 3.3 SCHOOL_USER (SCHUSR -- "School User Master")

The school user master, keyed by user number. This module performs one keyed
lookup per listed batch, using the user number held on the batch header, and
displays the user name. A miss is silent: the name column is left blank and the
batch stays on the list.

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | numeric 5 0 | User number (the key; the batch's user number) |
| SCHNAM | char 30 | User name; copied into an 18-character display column, so longer names are cut |
| SCHPAS | char 12 | User password -- present in the file, never read by this module |
| SCHCDT / SCHCTI / SCHCID | numeric 8 0 / 6 0 / 5 0 | Created date, time and user -- present in the file, never read by this module |
| SCHUDT / SCHUTI / SCHUID | numeric 8 0 / 6 0 / 5 0 | Updated date, time and user -- present in the file, never read by this module |

Whether the user on a batch is the person who created it or the person it is
assigned to is Unable to determine from source code.

### 3.4 MENU_CONTROL (MENUCTL)

Shared caption record for the menu system. The file is opened, chained with the
literal '1' as the search argument (no indicator test on the result) and closed
again before the screen opens; the two caption fields then flow to the screen via
the display file's referenced-field definitions.

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | char 40 | System name -- not displayed by this module |
| CTLCTR | char 40 | System name, centred -- shown reverse-video at row 1 column 20 |
| CTLSHT | char 10 | Short name -- not displayed by this module |
| CTLSCR | char 78 | Screen name -- shown at row 22 column 2 |
| CTLUS1-CTLUS5 | char 10 each | Fastpath values -- not used by this module |

### 3.5 BATCH_SELECTION_PAGE (SST702FM.SCRN2 -- display file subfile, transient)

The on-screen working list: up to twelve batches, with the operator's option mark
against each. It behaves like a working file inside the run -- rows are written as
the search proceeds, re-read one by one by their position during the accept
sweep, updated when a mark is refused or used, and thrown away when the search is
re-run -- but nothing survives the session.

| Field | Type | Business meaning |
|---|---|---|
| Option mark (SEL) | char 1, input | X = print Attendance/Graduation certificates, F = print FSS certificates, I = view details, blank = leave alone |
| Batch number (SCPNUM) | numeric 8 0, output | As listed from the batch master |
| Certificate type (SCPTYP) | char 1, output (red) | As listed; drives the type-versus-action rules |
| Print year and month (SCPBYM) | numeric 6 0, output | As listed |
| Batch status (SCPSTS) | char 1, output (yellow) | As listed; drives the already-processed rule |
| Batch date shown (CLSDTE) | numeric 8 0, output, day/month/year | Converted from the batch record date |
| Record count (REC#) | numeric 5 0, output (pink) | Counted from the certificate detail file at display time |
| Name shown (CNAME) | char 18, output (blue) | From the school user master lookup |
| Generation date shown (CRTDTE) | numeric 8 0, output (yellow), day/month/year | Converted from the generation date |
| Generation time shown (SCPTIM) | numeric 6 0, output (red), hh:mm:ss | See 3.1 -- never assigned by the program |
| Batch user number (SCPBID), count key (B#) | numeric, hidden | Carry the batch user number and the detail-file key inside the row |
| Page position (SFSTRT) | numeric 4 0, hidden | The subfile start position: remembers where the operator was and shows the newly loaded page |

### 3.6 PRINT_DISPATCH_REQUEST (logical -- call parameters)

One request per marked row, created only at accept time. It is a call, not a
record: nothing is queued, nothing is written.

| Field | Type | Business meaning |
|---|---|---|
| Action | char 1 | X (Attendance/Graduation print), F (FSS print) or I (view details, issued immediately rather than at accept) |
| Batch number | numeric 8 0 | The batch to print or view |
| Print year and month | numeric 6 0 | Additional parameter for the view request only |
| Certificate type | char 1 | Additional parameter for the view request only |
| Target program | char 8 | SST709 for X, SST848CL for F, SST549 for I (all three: Not found in staging) |

### 3.7 CERTIFICATE_PRINT_FORM (SST702IP -- printer file)

The certificate output form. It is not referenced by the staged program's file
specifications; the controller overrides it for the job step before the program is
called, which is what makes the certificate stationery available to the print
programs that do use it.

| Attribute | Value | Business meaning |
|---|---|---|
| Form type | 'Cert' | The certificate form (certificate stationery) |
| Device type | *AFPDS | Advanced-function print data stream |
| Page size | 66 lines x 132 columns, 6 lines per inch, front margin 0, overflow 66 | The certificate page geometry used for the run |
| Definition / effective device | Not found | The printer-file member is not staged; the device and queue actually used are Unable to determine from source code |

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| SCHOOL_USER -- CERTIFICATE_BATCH | One-to-many (unenforced) | Each batch carries a user number; the name is fetched for display. An unknown user number is not an error -- the name is simply blank |
| CERTIFICATE_BATCH -- CERTIFICATE_RECORD | One-to-many (unenforced) | The batch's certificate records are counted at display time; a batch with no detail records is listed with a blank count, so the "relationship" is not enforced anywhere in the staged source |
| CERTIFICATE_BATCH -- BATCH_SELECTION_PAGE | One-to-many (transient) | Each batch matching the start-from number and the status filter can appear at one position of the working list, twelve per page |
| BATCH_SELECTION_PAGE -- PRINT_DISPATCH_REQUEST | One-to-many (transient) | At accept time each marked row releases one call; unmarked rows release nothing. Only marked rows were validated, but every loaded row is swept |
| MENU_CONTROL -- BATCH_SELECTION_PAGE | One-to-one (presentation only) | The shared captions are read once and appear as the two caption lines of the screen |
| CERTIFICATE_PRINT_FORM -- PRINT_DISPATCH_REQUEST | One-to-many (indirect) | The certificate form is prepared once for the job step and applies to whatever the dispatched print programs output |

## 5. Key Design Notes

1. **Read-only master, action by call.** The module never adds, updates or deletes
   a business record: the batch master is searched and displayed, and the actual
   work is done by calling another program per batch. The batch status that the
   already-processed rule depends on is therefore changed somewhere else -- in
   SST709/SST848CL, which are not staged.
2. **The list is the working file.** The subfile carries state that in a modern
   design would live in a table: which batch each row represents, the operator's
   mark, the counted record number, the looked-up name, and where the operator was
   in the list. That is why it appears as an entity here.
3. **Two different access paths over the same list.** Validation reads only rows
   the operator changed; the accept dispatch walks every loaded row by its position
   and prints whatever it finds marked. Both operate on the same entity, and the
   difference is deliberate in the code.
4. **No key constraints, no referential integrity.** Batch-to-detail and
   batch-to-user are both unenforced lookups; a missing detail set or an unknown
   user number silently yields a blank count or a blank name.
5. **Externally described field sharing.** The list columns that share a name with
   a batch-master field take their value straight from the last batch record read;
   this is how the batch number, type, year/month and status reach the screen
   without an explicit assignment, and it is why the untouched time column is
   ambiguous (see 3.1).
6. **The print form is environmental, not data.** The certificate form lives in a
   controller override, not in the program or on the screen, so it cannot be varied
   per batch or per user.
7. **No audit entity exists.** Nothing records who dispatched what. In a modernised
   design a print-request entity would be persisted, giving the queue, the operator
   and the result.

## 6. Known Gaps and Migration Notes

- **SSTCPH and SSTCPD are not staged.** No DDS exists for the certificate batch
  master or its detail file, so the full layouts, field definitions, key structure
  and value sets are Unable to determine from source code. The field list in 3.1 is
  limited to what this program reads, and the batch record date / generation date
  distinction is based on the display captions only.
- **The three action programs are not staged** (SST549, SST709, SST848CL; the
  commented-out SST708CL likewise). Consequences for the model: CERTIFICATE_RECORD
  has no provable attributes beyond its batch key; CERTIFICATE_BATCH has no provable
  status-transition owner; and CERTIFICATE_PRINT_FORM has no provable consumer.
- **SST702IP is not staged** and has no output specification in the staged program;
  only the controller's override describes it.
- **Staged file definitions used:** SCHUSR.pf and MENUCTL.pf (both in
  01_SOURCE_FILE\_SUBPROGRAMS); SST702FM.DSPF is staged with this module.
- **Menu control key:** the staged MENUCTL definition has no key field, yet the
  program chains it with the literal '1'; the run-time object must therefore be a
  keyed view. Unable to determine from source code.
- **Obsolete work-file entity:** a commented-out routine reads and deletes records
  from a file named WRKCER ("certificate work file") that no longer appears in the
  file specifications. It is not part of the model; its original role is Unable to
  determine from source code.
- **Migration notes:** on a modern platform this module becomes a batch-queue
  screen over the certificate batch table with an ownership filter, a persisted
  print-request row (operator, action, timestamp, result), and an asynchronous print
  job per request -- the read/display logic maps directly, while the "everything
  happens in my session" dispatch and the transient subfile state need replacing.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SST702CL_Select_Batches_for_CertPrinting); Business View v2 standard |


---


## 10. Validation Rules

Technical view of the same checks documented in section 6 of the embedded wiki.

| # | Test | Code position | Failure handling |
|---|---|---|---|
| V1 | `STS` = 'A' or 'C' or blank -- one IFNE plus three ANDNE tests; reached on every key because it sits before the key handlers | RPG 90-96 | `MOVEL ERR,2 ERROR`; `SETON 22` (status field shown in reverse image with the cursor on it); GOTO START |
| V2 | changed-row `SEL` in {I, X, F, blank} | RPG 265-273 (IFNE + three ANDNE tests) | message 1, `SETON 21`, `UPDATE SCRN2`, GOTO START (the keyed value is left in place for correction) |
| V3 | `SEL='X'` and `SCPSTS='C'` | RPG 275-282 | message 3, `SETON 21`, `MOVE *BLANK SEL`, `UPDATE SCRN2`, GOTO START |
| V4 | `SEL='X'` and `SCPTYP='F'` | RPG 284-291 | message 6, `SETON 21`, `MOVE *BLANK SEL`, `UPDATE SCRN2`, GOTO START |
| V5 | `SEL='F'` and `SCPTYP` in {A, G} | RPG 292-301 | message 7, `SETON 21`, `MOVE *BLANK SEL`, `UPDATE SCRN2`, GOTO START |
| V6 | `SEL='I'` | RPG 303-311 | CALL SST549, `MOVE *BLANK SEL`, `UPDATE SCRN2`, GOTO START (not an error path, but it is inside the same validation chain) |
| V7 | Cmd 05 while `GOTREC` is blank | RPG 131-135 | message 5, `SETON 21`, GOTO START |
| V8 | subfile empty (`N51` on) | RPG 117 | VALID and the accept block are skipped entirely |

Ordering facts that matter to a test script:

1. V1 is re-tested on **every** key press, including Cmd 05, because it precedes the
   key handlers (RPG 90-96 before 101-126).
2. V2..V6 run inside the `READC` loop over changed rows only; the first failing row
   aborts the whole pass (`GOTO START`), so only one row's error is reported per
   press.
3. The empty-list test (V8) is evaluated before VALID is called, so an empty list can
   never reach the option rules.
4. `BATCH#` (the start-from number) has **no** validation: no existence test, no range
   test -- a value past the last batch yields an empty list.
5. Nothing is validated on exit; Cmd 01 bypasses V1..V7 (the KA test at RPG 84 sits
   before them).
6. The on-screen treatment is `DSPATR(RI)` (reverse image) plus `DSPATR(PC)` (cursor
   positioned on the field). It draws the operator's attention but is **not** a hard
   field lock or a cursor stopple: any key can still be pressed. The effect is a
   re-display loop, not an edit lock.

## 11. Business Objects

| Business object | Physical realisation | Managed by |
|---|---|---|
| Certificate batch | `SSTCPH` | owned elsewhere; this module reads it (definition not staged) |
| Certificate record (student certificate inside a batch) | `SSTCPD` | owned by the batch-build module and the print programs; used here only to count |
| School user | `SCHUSR` | owned by the user-maintenance modules; read-only lookup |
| System captions | `MENUCTL` record 1 | shared menu-system record, read once |
| Selection list (in-memory page of batches) | display-file subfile `SCRN2` | this module, transient |
| Print dispatch instruction | call parameter list | this module -> SST709 / SST848CL / SST549 |
| Certificate print form | `SST702IP` printer file + `OVRPRTF` | SST702CL prepares it; the unstaged print programs consume it (inference) |
| Certificate work file (obsolete) | `WRKCER` (commented-out code only) | no longer touched: the clear routine is entirely commented |

## 12. Database Analysis

### 12.1 Files in the file specifications

| File | Type | Access | Keys used | Operations |
|---|---|---|---|---|
| `SST702FM` | Display file (CF E WORKSTN) | input/output | `KINFDS(INFDS)`, `RRN`, `KSFILE(SCRN2)` | WRITE SCRN1/SCRN2/SCRN3, EXFMT SCRN1, READC, CHAIN (by RRN), UPDATE |
| `SST702IP` | Printer file | **not in the F-specs** | n/a | none from this program (overridden by the controller only) |
| `SSTCPH` | Data file (IF E K DISK) | input | start-from `BATCH#` (SETLL), sequential READ | SETLL, READ, no updates |
| `SSTCPD` | Data file (IF E K DISK) | input | batch number (`B#` from the header) | SETLL + READE loop (count only) |
| `SCHUSR` | Data file (IF E K DISK) | input | `SCPBID` -> SCHNUM | CHAIN (indicator 97) |
| `MENUCTL` | Data file (IF E DISK, options UC) | input | literal '1' as the chained search argument | OPEN, CHAIN (OM, ind 99 not tested), CLOSE |

### 12.2 Field usage by file

Fields are listed in the order the program touches them. Types are taken from the
display file where the field is also a screen field; the data files themselves have no
staged definition, so any type shown for `SSTCPH` comes from `SST702FM.DSPF`, not from
the file's own description.

`SSTCPH` (certificate batch master):

| Field | Type (from DSPF) | Use |
|---|---|---|
| `SCPNUM` | 8Y 0 | batch number: displayed, passed to the three called programs, and carried on the subfile row |
| `SCPTYP` | 1A | certificate type: displayed (red) and tested against the option (V4, V5), passed to SST549 |
| `SCPBYM` | 6Y 0 | printing year/month: displayed, passed to SST549 |
| `SCPSTS` | 1A | batch status: compared with the status filter, tested for 'C' (V3) |
| `SCPDTE` | 8Y 0 | date converted to `CRTDTE` (the "Generation Date" column) via DAT507 |
| `SCPYMD` | 8Y 0 | date converted to `CLSDTE` via DAT507; also overlaid by the unused `XYY`/`XMM`/`XDD` sub-fields |
| `SCPBID` | (hidden screen field) | school user number: key of the `SCHUSR` chain |
| `SCPTIM` | 6Y 0 | displayed in the "Time" column; never assigned by the program (see 3.1 note in the embedded ERD) |

`SSTCPD` (certificate batch detail):

| Field | Use |
|---|---|
| `B#` (count key, hidden screen field) | receives `SCPNUM` and is used as the SETLL/READE search argument against `SSTCPD` |
| (no other field read) | the file is used purely as a record source for the counter `REC#` |

`SCHUSR` (school user master, definition staged as `SCHUSR.pf`):

| Field | Type | Use |
|---|---|---|
| `SCHNUM` | 5S 0 | key; chained with `SCPBID` (RPG 222) |
| `SCHNAM` | char 30 | copied to `CNAME` (18A display field) when found (RPG 223); `CNAME` blanked when not found (RPG 224) |
| `SCHPAS`, `SCHCDT`, `SCHCTI`, `SCHCID`, `SCHUDT`, `SCHUTI`, `SCHUID` | -- | present in the file definition, never referenced by this program |

`MENUCTL` (menu control, definition staged as `MENUCTL.pf`):

| Field | Type | Use |
|---|---|---|
| `CTLCTR` | 40A | referenced by `SST702FM` (REFFLD) as the centred system name at row 1 column 20 |
| `CTLSCR` | 78A | referenced as the screen name at row 22 column 2 |
| `CTLNAM`, `CTLSHT`, `CTLUS1`-`CTLUS5` | -- | not displayed by this module |

### 12.3 Read/write summary

| File | Reads | Writes |
|---|---|---|
| `SSTCPH` | yes (SETLL + READ loop) | none |
| `SSTCPD` | yes (SETLL + READE, per listed batch) | none |
| `SCHUSR` | yes (CHAIN per listed batch) | none |
| `MENUCTL` | yes (one CHAIN at start-up) | none |
| `SST702FM` | yes (READC, CHAIN) | yes (WRITE x3 formats, UPDATE) |
| `SST702IP` | n/a | none from this program |

**The module performs no add, update or delete against any data file.**

### 12.4 Performance observations

- The page-fill routine performs, per listed batch, one SETLL + *n* READE against
  `SSTCPD` (a full count of the batch) plus one `SCHUSR` CHAIN plus two `CALL DAT507`.
  A 12-row page therefore costs at least 24 date-conversion calls, 12 user lookups and
  a count sweep of every batch shown -- including batches the operator will not print.
- The count is repeated every time the page is (re)built, i.e. after every print run.
- `ERR` is a 15 x 60 entry list; only 7 entries are used.
- No blocking or commit-control keywords appear in the file specifications (as-typical
  for the family).

### 12.5 ERD

The full ERD (Business View) is embedded as section 9A of this document; the mermaid
`erDiagram` block there is the authoritative model for this module.

## 13. Data Flow

| Step | From | To | Data moved |
|---|---|---|---|
| 1 | CLP variable `&ASUSR` | SGM580 parameter 2 | AS/400 user ID |
| 2 | SGM580 | CLP `&INNBR` | school user number returned in the fourth parameter (packed 5,0) |
| 3 | CLP `&INNBR` | SST702 `INNUMB` | the same user number (never used by the RPG) |
| 4 | MENUCTL record | display file via REFFLD | centred system name, screen name |
| 5 | DATE10 | `SCDATE` | system date with century for the header |
| 6 | SSTCPH (SETLL/READ) | subfile row `SCRN2` | batch number, type, year/month, status, two dates, user number |
| 7 | SSTCPD (SETLL/READE) | `REC#` | record count for the row |
| 8 | SCHUSR (CHAIN) | `CNAME` | user name, or blank |
| 9 | SSTCPH `SCPDTE` / `SCPYMD` (both stored year/month/day) + DAT507 | `CRTDTE` / `CLSDTE` | converted 'YMD' in / 'DMY' out (RPG 208-213, 215-220), displayed with the dd/mm/yyyy edit word |
| 10 | INFDS bytes 378-379 | `SFLLOC` | subfile position of the keyed row |
| 11 | subfile rows (CHAINED by position) | `SST709` / `SST848CL` | `SCPNUM` per marked row |
| 12 | subfile rows | `SST549` | `SCPNUM`, `SCPBYM`, `SCPTYP` for a viewed row |
| 13 | `ERR` entry list | `ERROR` (row 21) | message text for the next screen write |
| 14 | CLP `OVRPRTF` | job step environment | print form attributes for `SST702IP` |

## 14. User Interface Analysis

### 14.1 Screen map (SCRN1 + SCRN2 + SCRN3, 24 x 80)

```
Row  1  'SST702'          CTLCTR (system name, centred, RV)        Date:  SCDATE
Row  2       'Select Batches For Certificates Printing'            Time:  clock
Row  3  'Start From:'  (pink)
Row  4  'Batch Number.:'                            BATCH#          (8Y0, EDTCDE(Z))
Row  5  'Batch Status.:'                            STS (1A)  '( A=Active, C=Completed, Blank=All )'
Row  7  'Batch  CertPrint  Bth Classes  No of  Generation'        (caption row 1)
Row  8  'Opt # Typ Yr/Mth Sts Date Recs Name Date Time'           (caption row 2, UL)
Row  9  ---- subfile SCRN2, 12 visible rows (slots 1-13) ----
         Opt(3) #(5) Typ(14) Yr/Mth(17) Sts(24) Date(26) Recs(37) Name(43) GenDate(62) Time(73)
Row 21  ERROR (60A, red, UL)   column 11
Row 22  CTLSCR (screen name from MENUCTL)
Row 23  'Cmd 01 = Return' (white, col 2)  'Opt : X - Attendance/Graduation Cert'
                                          (blue, col 21)   'Cmd 05 = Accept Print' (red, col 59)
Row 24  '      F - FSS Cert, I - View Details' (blue, col 21)
        'Roll Keys to Page' (green, col 63)
```

### 14.2 Fields

| Field | Format | Direction | Attributes | Notes |
|---|---|---|---|---|
| `BATCH#` | 8Y 0, attribute B, EDTCDE(Z) | input | white | start-from batch number, blank = 0 |
| `STS` | 1A, attribute B | input | reverse image + cursor position under 22 | default 'A' |
| `SEL` | 1A, attribute B (input/output) | input/output | reverse image + cursor position under 21 | the only input field on a list row |
| `SCPNUM`, `SCPBYM`, `REC#` | numeric | output | EDTCDE(Z) | zero-suppressed |
| `SCPTYP` | 1A | output | red | type-vs-action rules |
| `SCPSTS` | 1A | output | yellow | already-processed rule |
| `CLSDTE`, `CRTDTE` | 8Y 0 | output | dd/mm/yyyy edit word; `CRTDTE` yellow | converted dates |
| `CNAME` | 18A | output | blue | from SCHUSR |
| `SCPTIM` | 6Y 0 | output | red, hh:mm:ss edit word | never assigned by the program |
| `SGUNUM`, `STRNUM`, `SCLAED` | numeric | -- | hidden (HR) | never assigned: purpose Unable to determine from source code |
| `SCPBID`, `B#` | numeric | internal | hidden | carry the user number and the detail-count key inside the row |
| `SFSTRT` | 4S 0 | input/output | hidden | `SFLRCDNBR` -- remembers the operator's position |
| `ERROR` | 60A | output | red, UL | message line |
| `SCDATE` | display | output | -- | from DATE10 |

### 14.3 Keys

| Key | DSPF definition | Program test | Effect |
|---|---|---|---|
| Cmd 01 (F1) | `CF01` | `*INKA` | exit (SETON LR) |
| Cmd 02 (F2) | `CHANGE(02)` | `*INKB` | EXSR NEWOPT -- re-search with the current start-from/status |
| Roll-up (F3) | `ROLLUP(03)`, suppressed by N55 | indicator 03 | EXSR LDSFLE -- next page of 12 |
| Cmd 05 (F5) | `CF05` | `*INGK` | validate, then dispatch and rebuild |
| Enter | (default) | -- | validation only (VALID runs on any other key) |
| F4, F6-F12, F17-F24 | not defined | -- | not available to the user; note that **CF12 is not defined**, so F12 does nothing -- Cmd 01 is the only exit |

The footer states 'Cmd 01 = Return' and 'Cmd 05 = Accept Print'; the change key and
the roll-up key are documented on the screen only as "Roll Keys to Page".

## 15. Reports

This module produces **no report of its own**: the program contains no output
specification (the 2004 header note "Change printing to DDS format" and the 2007 note
"to eliminate printing of blank pages" belong to a printer file that is no longer in
the program). The only print-related artefact in the staged source is the controller's
`OVRPRTF FILE(SST702IP) ... FORMTYPE('Cert')`.

The certificate documents themselves are produced by the unstaged programs:

| Output | Producer | Format | Layout |
|---|---|---|---|
| Attendance/Graduation certificates for one batch | SST709 (not staged) | Unable to determine from source code | Unable to determine from source code |
| FSS certificates for one batch | SST848CL (not staged) | Unable to determine from source code | Unable to determine from source code |
| Batch detail display | SST549 (not staged) | Unable to determine from source code | Unable to determine from source code |

The print file `SST702IP` is overridden as AFPDS 66 x 132 at 6 LPI with form type
'Cert' -- the only hard evidence in this module about what the certificate page looks
like.

## 16. External Interfaces

| Interface | Direction | Detail |
|---|---|---|
| `SGM580` | outbound CALL (from SST702CL) | 9 parameters against a 9-parameter entry list, lengths matching (see 23.6); the cancel code drives the gate |
| `DATE10` | outbound CALL | 1 parameter, `SCDATE` 8S 0 (date with century) |
| `DAT507` | outbound CALL x3 per pass (2 per row + 1 at start-up) | date format conversion; failure value from the utility is the all-nines date |
| `SST549` | outbound CALL (per row marked I) | 3 parameters: batch number, print year/month, certificate type |
| `SST709` | outbound CALL (per row marked X) | 1 parameter: batch number |
| `SST848CL` | outbound CALL (per row marked F) | 1 parameter: batch number |
| `SST708CL` | outbound CALL **commented out** | 1 parameter: batch number (superseded by SST709) |
| `SST702IP` | environment only (`OVRPRTF` in the controller) | print form for the job step |
| Menu | inbound | invoked as menu option S668; no `SGMSB01`/menu-control write-back and no job submission |

No FTP, no OUTGOING mail, no data queue, no external system interface exists in this
module.

## 17. Error Handling

| Class | Handling in the staged source |
|---|---|
| Authorisation failure | the controller jumps to `END` with no message of its own; SGM580 has already displayed the reason on its own screen |
| Screen validation failure | 7-entry `ERR` list -> the red 60-character line at row 21, plus an error indicator (21 for the option column, 22 for the status field) or a cleared option mark; the screen is redisplayed |
| Empty list | no message at all -- an empty subfile is simply displayed (indicator 51 suppresses validation) |
| Unknown school user on a batch | silent (name blanked) |
| Called program fails (status/error in SST709, SST848CL, SST549) | **no handling**: no `*IN` error indicator, no monitor in the CLP, no return-code parameter on any of the three calls. A compile-time or run-time failure inside a print program would surface in the interactive job, in the middle of the dispatch loop |
| Data-file I/O errors | no handling in the RPG (no `ERRC`/`ER` keywords on any file specification) and no CLP monitor |
| Override failure on `SST702IP` | no handling and no `DLTOVR`; the override is released when the job step ends |
| Dead message | `ERR,4` ("These are not JMC courses, please check Certificate Type !") is defined in the O-spec table but no line of the program moves `ERR,4` into the error field |

## 18. Security

| Control | Implementation | Strength in this module |
|---|---|---|
| Menu-level entry | option S668 in the Music School Administration menu | outside the program's control |
| Program-level authorisation | `SGM580` with user group 'SCH', minimum access level 1, program name 'SST702' (the program's own name -- **no PRGNM substitution**, unlike e.g. SGM664CL which passes 'SWS556') | enforced; failure blocks the screen completely |
| Object-level authority | *OBJAUT on SST702, SST702CL, SST702FM, SSTCPH, SSTCPD, SCHUSR, MENUCTL, SST702IP | library list / object authority dependent: Unable to determine from source code |
| Data scoping | none -- `INNUMB` (the internal user number from the authorisation check) is received and never referenced | the batch list is not filtered by user, school or branch |
| Function-level control | none -- printing (X, F) and viewing (I) are available to every user who can open the screen | no separation between "view" and "print" roles |
| Audit trail | none in this module | no record of who dispatched which batch |
| Print environment | fixed by the controller override (form type 'Cert') | not user-modifiable |

## 19. Program Call Hierarchy

```
Music School Administration menu (option S668)
  SST702CL                                    (controller, staged)
    SGM580                                    (authorisation; staged in _SUBPROGRAMS)
      [display file SGM580FM, files SGUUSR/SCHUSR/...]   (utility internals)
    OVRPRTF SST702IP FORMTYPE('Cert')          (environment, not a call)
    SST702                                    (this module, staged)
      DATE10                                  (system date with century; CTLSRC)
        [DATGET, DATCHG]                      (DATE10's own callees)
      DAT507                                  (date conversion; CTLSRC) x3 call sites
      SST549                                  (view details)      NOT STAGED
      SST709                                  (Attendance/Graduation print) NOT STAGED
      SST848CL                                (FSS print controller)          NOT STAGED
      SST708CL                                (superseded print call)         NOT STAGED, commented out
```

The three action programs are called from inside loops (one call per batch), so a
selection of *n* batches produces *n* sequential calls in the operator's own job.

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
  subgraph entry
    MNU[Music School Administration menu option S668]
    CLP[SST702CL controller]
  end
  subgraph services
    SGM580[SGM580 authorisation]
    DATE10[DATE10 system date]
    DAT507[DAT507 date conversion]
    MENUCTL[MENUCTL captions]
  end
  subgraph core
    SST702[SST702 selection program]
    DSPF[SST702FM display file]
  end
  subgraph data
    SSTCPH[SSTCPH certificate batch master]
    SSTCPD[SSTCPD certificate detail]
    SCHUSR[SCHUSR school user master]
  end
  subgraph action
    SST549[SST549 view details NOT STAGED]
    SST709[SST709 Attendance Graduation print NOT STAGED]
    SST848[SST848CL FSS print NOT STAGED]
  end
  subgraph output
    PRTF[SST702IP certificate form]
  end
  MNU --> CLP
  CLP --> SGM580
  CLP --> SST702
  CLP -->|OVRPRTF| PRTF
  SST702 --> DSPF
  SST702 --> DATE10
  SST702 --> DAT507
  SST702 --> MENUCTL
  SST702 --> SSTCPH
  SST702 --> SSTCPD
  SST702 --> SCHUSR
  SST702 --> SST549
  SST702 --> SST709
  SST702 --> SST848
  SST709 -.->|inferred| PRTF
  SST848 -.->|inferred| PRTF
```

## 21. Logical Architecture

| Layer | Technology | This module |
|---|---|---|
| Presentation | 5250 display file (subfile + overlay) | `SST702FM` (SCRN1 control format, SCRN2 detail rows, SCRN3 constant page) |
| Application | single OPM RPG program | `SST702` -- search, paging, enrichment, validation and dispatch in one program |
| Controller | OPM CLP | `SST702CL` -- authorisation + print-form override |
| Data | IBM i single-file physical files (externally described) | `SSTCPH`, `SSTCPD`, `SCHUSR`, `MENUCTL` (all read-only here) |
| Output | AFPDS print file with a form-type queue | `SST702IP`, form type 'Cert' |
| Shared services | utility programs | `SGM580`, `DATE10`, `DAT507` |
| Concurrency | none | no lock, no commit cycle, no enqueuing: two users can select the same batch and both print it (as-coded; no batch-level guard exists in the staged source) |

## 22. Diagram Index

| Figure | Type | Where | Rendered file |
|---|---|---|---|
| Figure 1 | Process flow | section 5.2 (also in section 5 of the embedded wiki) | diagrams/fig1_process_flow.jpg (not rendered in this markdown-only build) |
| Figure 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg (not rendered) |
| Figure 3 | Call hierarchy | section 19 (ASCII tree) | diagrams/fig3_call_hierarchy.jpg (not rendered) |
| Figure 4 | ERD | section 9A (embedded ERD), and 12.5 reference | diagrams/fig4_erd.jpg (not rendered) |

No images are embedded or rendered in this build (markdown-only deliverable set).

## 23. Technical Observations

### 23.1 The "something is marked" flag is one-way

`GOTREC` is initialised blank (RPG 56) and set to 'Y' whenever a row passes the option
rules with X or F (RPG 313-317: `SEL IFEQ 'X'` / `SEL OREQ 'F'` / `MOVE 'Y' GOTREC`).
The only code that could clear it sits at the head of `VALID` (RPG 253-255):
`GOTREC IFEQ *BLANK` / `MOVE *BLANK GOTREC` / `ENDIF` -- which assigns blank to a field
that has just been tested as blank, i.e. a no-op. A second, nested copy of the same
test appears inside the X/F block at RPG 315 but is commented out (column 7 '*').
There is therefore no reset of the flag anywhere. `GOTO RLOAD` after a print run
(RPG 156) rebuilds the list without clearing the flag. Consequence: the "You've not
select any batch for printing !" guard (V7) can only fire before the first successful
selection in the session; afterwards Cmd 05 with nothing marked passes V7, the sweep
finds no marked row, and the list is simply rebuilt -- the warning disappears but the
business outcome of the accept is unaffected. Reported as-coded.

### 23.2 Validation scope and dispatch scope differ

`VALID` uses `READC` (changed records only, RPG 257-258 / 319), while the accept
dispatch uses `CHAIN` by relative record number from `XRRN = 1` to `SAVRRN`
(RPG 137-139), i.e. **every row currently loaded**, including rows on earlier pages the
operator has paged past. A mark left on an earlier page is therefore printed even
though it was never re-validated in the current pass (it was validated when it was
keyed). The two counters differ by design: `SAVRRN` (rows loaded) is zeroed only when a
new search starts (`NEWOPT`, RPG 173-174) and is refreshed from `RRN` at the end of each
page load (RPG 245), while `RRN` is seeded from `SAVRRN` at the start of `LDSFLE`
(RPG 186) so that freshly loaded rows are written below the rows already on the
subfile. The sweep therefore covers the whole loaded range.

### 23.3 The `OVRPRTF` has no matching output specification

`SST702CL` overrides `SST702IP` (AFPDS, 66 x 132, 6 LPI, front margin 0, overflow 66,
form type 'Cert') but `SST702.RPG` has no printer file in its file specifications and
contains no `O/F` or `H` (header) output operations. The override can therefore only be
consumed by the called programs. That the called programs do consume it is an
**inference**: their sources are not staged, so `Which program writes to SST702IP:
Unable to determine from source code.` There is also no `DLTOVR`, so the override lives
until the job step ends.

### 23.4 `SCPTIM` is never assigned

The "Time" column is written on every list row (SST702FM row 9, column 73, red) but
`SCPTIM` appears nowhere in the program's calculation specs as a receiver (its only
occurrences are in the display file). With externally described files a data-file field
and a display-file field of the same name are **not** automatically shared, so either
the column is blank or `SCPTIM` is also a field of `SSTCPH` reached through the shared
field name mechanism of the display file. `SSTCPH`'s definition is not staged, so:
Unable to determine from source code. The same mechanism is how `SCPNUM`, `SCPTYP`,
`SCPBYM` and `SCPSTS` reach the screen without explicit assignments -- those four are
provably header values because they are also used in the program's own tests.

### 23.5 Dead and unused code

| Item | Location | Status |
|---|---|---|
| "Clear work file" subroutine `DFILE` (SETLL/READE/DELETE on `WRKCER`) | RPG 326-336 | entirely commented out (column 7 '*'), never called -- reveals an earlier design where the module maintained a certificate work file |
| `CALL 'SST708CL'` + `PARM SCPNUM` | RPG 144-145 | commented out; replaced by `CALL 'SST709'` (2009 change) |
| `EXSR VALID` (a second call inside the dispatch block) | RPG 127 | commented out; carries the '09099' mark in columns 1-5 |
| `GOTO END` after the dispatch loop | RPG 155 | commented out; replaced by `GOTO RLOAD` (156) |
| `GOTREC IFEQ *BLANK` (nested copy) | RPG 315 | commented out (column 7 '*'); the active copy of the same test at RPG 253-255 is itself a no-op (see 23.1) |
| `XYY` / `XMM` / `XDD` sub-fields of the `SCPYMD` overlay DS | RPG (DS definition) | defined, never referenced |
| `CURDTE` (result of the start-up `DAT507` call) | RPG 68-73 | computed and never used -- one wasted call per program start |
| `FIRST` | RPG 55 (`MOVEL *BLANK FIRST`) | initialised once and never tested anywhere in the program -- a dead "first time through" flag |
| `SGUNUM`, `STRNUM`, `SCLAED` | SST702FM row 9 (hidden) | screen columns the program never fills |
| `ERR,4` | RPG 345 | defined, never raised |
| `ERR,8` .. `ERR,15` | RPG E-spec line 36 (`ERR 15 60`) | unused message slots |
| `&FLAG`, `&INCNTR`, `&NAME`, `&CMD` | SST702CL lines 4, 5, 7 and 9 | declared, never used |

Commented code is reported here per the project rule; none of it is active. The
display file contains no commented-out field definitions (only comment-marker lines),
and the controller contains one commented block header only.

### 23.6 The authorisation interface, checked parameter by parameter

`SGM580`'s `*ENTRY PLIST` (SGM580.rpg lines 33-41) has **nine** parameters and
`SST702CL` passes **nine**; the declared lengths agree with the CLP declarations in
every position, so -- unlike some modules in this family -- there is no interface drift
here:

| # | SGM580 declaration | Direction | SST702CL argument | Note |
|---|---|---|---|---|
| 1 | `USRGRP` 3 | IN | `'SCH'` | school user group |
| 2 | `USR400` 10 | IN | `&ASUSR` (char 10, from `RTVUSRPRF`) | AS/400 user ID |
| 3 | `MINLVL` 1 | IN | `&MINLVL` (packed 1,0 = 1) | minimum access level |
| 4 | `USRSCH` 5 | **OUT** | `&INNBR` (packed 5,0 VALUE(0)) | SGM580's own comment reads 'JDA USER ID'; assigned by `Z-ADDMENUSR USRSCH` (SGM580 line 64) and then used by SGM580 to chain `SCHUSR` and the user-access file |
| 5 | `USRLVL` 1 | OUT | `&USRLVL` (packed 1,0) | the user's access level (SGM580 line 89); used by SGM580 itself at 114/125, never read by the CLP |
| 6 | `PRGNM` 8 | IN | `&PRGNM` (char 8, 'SST702') | the program's own name -- no substitution, so no PRGNM quirk in this module |
| 7 | `CANCOD` 2 | INOUT | `&CANCOD` (char 2) | blanked by SGM580 (line 60), set to 'OK' (115 / 126) or 'NO' (137); the CLP tests it against 'OK' |
| 8 | `STRNUM` 30 | INOUT | `&STRNUM` (packed 3,0) | **never assigned by SGM580** -- dormant parameter |
| 9 | `SPELVL` 1 | INOUT | `&SPELVL` (packed 1,0) | zeroed by SGM580 (line 49), set from the program access level (line 109); never read by the CLP |

Two consequences worth recording: (a) the value the screen program receives as `INNUMB`
is the school user number returned in position 4, not the zero the CLP initialised --
but `INNUMB` is never referenced, so the point is academic; (b) the decision made inside
SGM580 is "user access level >= the minimum level, and where a program access level is
registered for 'SST702', user level >= that level" (SGM580 lines 106-126), so a
program-specific level for this menu option can be introduced without touching this
module's code.

### 23.7 Column-marker audit (source-layout caveat)

`SST702.RPG` as staged does **not** follow standard OPM fixed-format columns: opcodes
appear around column 28 rather than column 40, so column-slicing parsers mis-read this
member. The only reliable structural test is the **column 7** comment test, which was
applied literally:

| Test | Result |
|---|---|
| Total lines | 348 |
| Column 7 = '*' (comment) | 142 |
| Column 7 = '-' (change marker in the comment column) | 0 |
| Active lines (column 7 blank or not a comment character) | 206 |
| Non-ASCII bytes | 27, all `0x9B`, all at column 5 |
| Lines carrying the `0x9B` mark at column 5 | 8-27, 35, 37, 39, 42, 64, 246, 337 -- **every one of them is also a column-7 comment line**, so the mark adds nothing |
| Lines with '09099' in columns 1-5 | 12 lines: active where column 7 is blank (75, 142, 150, 156, 267, 284, 291, 292, 301, 314); comments (127, 155) |
| Lines with '\|' in columns 1-5 | 13 lines: active (143, 146, 147, 148, 149, 285, 290, 293, 294, 299, 300); comments (144, 145) |

The '09099' / '|' / `0x9B` marks sit in the sequence-number area (columns 1-5) and were
therefore **not** treated as comment markers; the 2009 change (TAYLH, "Add field to
SSTCPD", H-spec note 090919) is visible exactly in those lines -- the F/FSS option,
messages 6 and 7, the SST709 call replacing SST708CL, and the post-run rebuild instead
of the exit. Lines 142-143 (the SST709 call and its parameter) and 148 and 150 (the
SST848CL call and the ENDIF that closes the F block), together with line 156 (GOTO
RLOAD), carry these marks and are active code.

**Appendix B normalisation note:** the staged `SST702.RPG` contains 27 bytes of value
`0x9B` (an EBCDIC-derived non-ASCII byte that renders as a '?' glyph in most editors).
The listing in Appendix B is otherwise byte-for-byte identical to the staged member
**except** that each `0x9B` byte has been replaced by the single ASCII character '.' so
that this document contains no non-ASCII bytes; any tab or other control character would
be replaced by a space under the same rule. The substitution is purely cosmetic: all 27
occurrences are on comment lines (column 7 = '*').

### 23.8 As-coded risks worth restating

1. No concurrency control -- two operators can print the same batch.
2. F (FSS) is not protected against a Completed batch, while X is.
3. An I (view) mark is consumed immediately, before Cmd 05, which is a deliberate
   safety behaviour but is undocumented on the screen.
4. Print failure inside a called program is not handled (see section 17).
5. The record count is recomputed for every listed batch on every rebuild -- a cost
   driver on large batches rather than a correctness issue.

## Appendix A: Dependency Inventory

Legend: **Available** = staged with this module or confirmed in the project inventory;
**Available (CTLSRC)** / **Available (MMSRC)** = confirmed in that BIBASSRC source file;
**Not found** = searched the staged set, `01_SOURCE_FILE`, `01_SOURCE_FILE\_SUBPROGRAMS`
and the module CSVs -- absent.

| Object | Kind | Referenced at | Availability |
|---|---|---|---|
| SST702 | OPM RPG program | SST702CL line 33 | Available -- staged (`01_SOURCE_FILE\SST702CL_Select_Batches_for_CertPrinting\SST702.RPG`, 348 lines) |
| SST702CL | CLP program (controller) | menu option S668 | Available -- staged (same folder, 35 lines) |
| SST702FM | display file (SCRN1/SCRN2/SCRN3) | SST702 F-spec line 28 | Available -- staged (same folder, 112 lines) |
| SGM580 | OPM RPG, authorisation | SST702CL line 21 | Available (`01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg`, real content) |
| DATE10 | OPM RPG, system date with century | SST702 start-up | Available (CTLSRC; staged with real content in `_SUBPROGRAMS`) |
| DAT507 | OPM RPG, date conversion | SST702 (3 call sites) | Available (CTLSRC; staged with real content in `_SUBPROGRAMS`) |
| MENUCTL | physical file, system captions | SST702 F-spec line 33 | Available (CTLSRC; definition staged as `_SUBPROGRAMS\MENUCTL.pf`) |
| SCHUSR | physical file, "School User Master" | SST702 F-spec line 32 | Available (definition staged as `_SUBPROGRAMS\SCHUSR.pf`) |
| SST549 | program, view certificate batch details | SST702 line 304 | **Not found** -- searched all staged locations and the module CSVs |
| SST709 | program, Attendance/Graduation certificate print | SST702 lines 142-143 | **Not found** |
| SST848CL | CLP, FSS certificate print controller | SST702 line 148 | **Not found** |
| SST708CL | CLP, superseded print call (commented) | SST702 lines 144-145 (inactive) | **Not found** (inactive in any case) |
| SST702IP | printer file, certificate form | SST702CL lines 29-31 (`OVRPRTF` only) | **Not found** -- no printer-file definition staged, no `O/F` in the RPG |
| SSTCPH | physical file, certificate batch master | SST702 F-spec line 30 | **Not found** -- no DDS staged; layout inferred from usage only |
| SSTCPD | physical file, certificate batch detail | SST702 F-spec line 31 | **Not found** -- no DDS staged |
| WRKCER | physical file, certificate work file | SST702 lines 326-336 (commented code only) | **Not found** -- and not referenced by any active code |
| DATGET, DATCHG | programs called by DATE10 | inside DATE10 | Available (with DATE10 in CTLSRC) -- not called directly by this module |

## Appendix B: Source Code Listing

Listings are reproduced verbatim from the staged members, with the original column
positions preserved and no line numbers added. The only normalisation applied anywhere
in this appendix is the replacement of the 27 non-ASCII `0x9B` bytes in `SST702.RPG` by
`.` (see 23.7).

### B.1 SST702CL.CLP -- controller (35 lines)

```cl
/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SST702')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/

             OVRPRTF    FILE(SST702IP) DEVTYPE(*AFPDS) PAGESIZE(66 +
                          132) LPI(6) FRONTMGN(0 0) OVRFLW(66) +
                          FORMTYPE('Cert')

             CALL       PGM(SST702) PARM(&INNBR)

 END:        ENDPGM
```

### B.2 SST702.RPG -- batch selection program (348 lines)

The 27 change-mark bytes of value 0x9B in column 5 of the staged member appear below
as "." (see 23.7); every one of them sits on a comment line.

```rpg
     F*****************************************************************
     F*****************************************************************
     F*                                                               *
     F*  PROGRAM DOES THE FOLLOWING:                                  *
     F*                                                               *
     F*  Select Batches To Certificate Work File
     F*                                                               *
    .F* Created By   : Tee Chong Hong                                 *
    .F* Date Modified: 24/07/2002                                     *
    .F* Notes        : Select Batches To Certificate Work File        *
    .F*****************************************************************
    .F* Modified By  : Tee Chong Hong                                 *
    .F* Date Modified: 08/03/2004                                     *
    .F* Notes        : Change printing to DDS format                  *
    .F*---------------------------------------------------------------*
    .F* Modified By  : Tee Chong Hong                                 *
    .F* Date Modified: 16/02/2005                                     *
    .F* Notes        : Change printing due to new certificate         *
    .F*---------------------------------------------------------------*
    .F* Modified By  : Tee Chong Hong                                 *
    .F* Date Modified: 04/02/2007                                     *
    .F* Notes        : To eliminate printing of blank pages.          *
    .F*****************************************************************
    .H*---------------------------------------------------------------*
    .H*  Date    Name    Description                                  *
    .H*  090919  TAYLH   Add field to SSTCPD                          *
    .H*---------------------------------------------------------------*
     FSST702FMCF  E                    WORKSTN      KINFDS INFDS
     F                                        RRN   KSFILE SCRN2
     FSSTCPH  IF  E           K        DISK
     FSSTCPD  IF  E           K        DISK
     FSCHUSR  IF  E           K        DISK
     FMENUCTL IF  E                    DISK                           UC
     F*
    .F*******************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
    .E*****************************************************************
     E*                   MTH     1  12 10               Month Array
    .E*******************************************************
     IINFDS       DS
     I                                    B 378 3790SFLLOC
    .I** Year/Month
     I            DS
     I                                        1   80SCPYMD
     I                                        1   40XYY
     I                                        5   60XMM
     I                                        7   80XDD
     C*
     C*****************************************************************
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C*
     C                     Z-ADD12        SCRNSZ  30
     C                     Z-ADD0         BATCH#
     C                     MOVEL*BLANK    FIRST   1
     C                     MOVEL*BLANK    GOTREC  1
     C                     MOVEL'A'       STS
     C                     Z-ADD0         REC#
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C***
    .C* Get the screen system date with the century inclusive
     C                     CALL 'DATE10'
     C                     PARM           SCDATE           With Century
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
09099C           RLOAD     TAG
     C                     EXSR NEWOPT
     C*
     C           START     TAG
     C                     WRITESCRN3
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR
     C                     EXFMTSCRN1                      SCRN1
     C*
     C   KA                GOTO END
     C*
     C                     Z-ADDSFLLOC    SFSTRT
     C*                                                     RECORDS
     C*--------------------Validate Input
     C*                                                     RECORDS
     C           STS       IFNE 'A'
     C           STS       ANDNE'C'
     C           STS       ANDNE*BLANK
     C                     MOVELERR,2     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C*
     C*-------------------------------------------------------
     C* NEW SEARCH FIELD ENTERED?
     C*
     C   02                DO                              02 = CHG ON SCR
     C                     EXSR NEWOPT
     C                     GOTO START
     C                     END
     C*
     C*-------------------------------------------------------
     C* ROLLUP KEY ACTIVATED, LOAD NEXT PAGE
     C*
     C   03                DO
     C                     EXSR LDSFLE
     C                     GOTO START
     C                     END
     C*
     C*-------------------------------------------------------
     C* SEE IF THERE WAS A SELECTION (IF SUBFILE NOT EMPTY)
     C*
     C  N51                GOTO START                       NO DETAIL
     C*                                                     RECORDS
     C*----------------------------------------------------------------
     C* PROCESS DETAIL RECORDS - FIND OUT IF ANY WERE SELECTED
     C*
     C                     EXSR VALID
     C*
     C*Printing Of Certificate
     C*
     C   KE                DO
09099C***                  EXSR VALID
     C*
     C*Issue message when no recs being selected
     C*
     C           GOTREC    IFEQ *BLANK
     C                     MOVELERR,5     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C           1         DO   SAVRRN    XRRN    50
     C*
     C           XRRN      CHAINSCRN2                98
     C           *IN98     IFEQ '0'
     C           SEL       IFEQ 'X'
09099C                     CALL 'SST709'
  |  C                     PARM           SCPNUM
  |  C***                  CALL 'SST708CL'
  |  C***                  PARM           SCPNUM
  |  C                     ENDIF
  |  C           SEL       IFEQ 'F'
  |  C                     CALL 'SST848CL'
  |  C                     PARM           SCPNUM
09099C                     ENDIF
     C                     ENDIF
     C*
     C                     ENDDO                           END OF SUBFILE
     C*
09099C***                  GOTO END
09099C                     GOTO RLOAD
     C*
     C                     ENDDO
     C*
     C                     GOTO START
     C*
     C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*****************************************************************
     C* A NEW SELECTION OPTION WAS SPECIFIED SO GO AND REDISPLAY THE
     C* SUBFILE
     C*
     C           NEWOPT    BEGSR
     C*
     C           BATCH#    SETLLSSTCPH
     C*
     C                     Z-ADD0         RRN     50
     C                     Z-ADD0         SAVRRN  50
     C                     SETON                     50
     C                     WRITESCRN1
     C                     SETOF                     505155
     C                     EXSR LDSFLE
     C*
     C                     ENDSR
     C********************************************************************
     C* LDSFLE - LOAD ONE PAGE OF SUBFILE.                               *
     C********************************************************************
     C           LDSFLE    BEGSR
     C*
     C                     Z-ADDSAVRRN    RRN
     C*
     C           1         DO   SCRNSZ
     C*
     C           READER    TAG
     C                     SETOF                     55
     C*
     C*--------------------Beginning Of retrieve records
     C*
     C                     READ SSTCPH                   55
     C*
     C  N55                DO
     C*
     C           STS       IFEQ *BLANK
     C                     ELSE
     C           STS       IFNE SCPSTS
     C                     GOTO READER
     C                     ENDIF
     C                     ENDIF
     C*
     C                     Z-ADDSCPNUM    B#      80
     C*
     C                     CALL 'DAT507'
     C                     PARM SCPDTE    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CRTDTE
     C*
     C                     CALL 'DAT507'
     C                     PARM SCPYMD    INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CLSDTE
     C*
     C           SCPBID    CHAINSCHUSR               97
     C  N97                MOVELSCHNAM    CNAME
     C   97                MOVEL*BLANK    CNAME
     C*
     C                     Z-ADD0         REC#
     C*
     C           B#        SETLLSSTCPD
     C           XX        TAG
     C           B#        READESSTCPD                   94
     C  N94                DO
     C                     ADD  1         REC#
     C                     GOTO XX
     C                     ENDDO
     C*
     C  N51                SETON                     51
     C                     ADD  1         RRN
     C*
     C                     MOVE *BLANK    SEL
     C                     WRITESCRN2
     C                     ENDDO
     C  N55                END
     C*
     C                     Z-ADDRRN       SFSTRT
     C                     Z-ADDRRN       SAVRRN
    .C*
     C                     ENDSR
     C********************************************************************
     C* VALIDATE RECORDS SELECTED                                        *
     C********************************************************************
     C           VALID     BEGSR
     C*
     C           GOTREC    IFEQ *BLANK
     C                     MOVEL*BLANK    GOTREC
     C                     ENDIF
     C*
     C                     SETOF                     99
     C                     READCSCRN2                    99
     C*
     C           *IN,99    DOWEQ'0'
     C                     SETOF                     21
     C*
     C*--------------------Validate key in value
     C*
     C           SEL       IFNE 'I'
     C           SEL       ANDNE'X'
09099C           SEL       ANDNE'F'
     C           SEL       ANDNE*BLANK
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     UPDATSCRN2
     C                     GOTO START
     C                     ENDIF
     C*
     C           SEL       IFEQ 'X'
     C           SCPSTS    ANDEQ'C'
     C                     MOVELERR,3     ERROR
     C                     SETON                     21
     C                     MOVEL*BLANK    SEL
     C                     UPDATSCRN2
     C                     GOTO START
     C                     ENDIF
     C*
09099C           SEL       IFEQ 'X'
  |  C           SCPTYP    ANDEQ'F'
     C                     MOVELERR,6     ERROR
     C                     SETON                     21
     C                     MOVEL*BLANK    SEL
     C                     UPDATSCRN2
  |  C                     GOTO START
09099C                     ENDIF
09099C           SEL       IFEQ 'F'
  |  C           SCPTYP    IFEQ 'A'
  |  C           SCPTYP    OREQ 'G'
     C                     MOVELERR,7     ERROR
     C                     SETON                     21
     C                     MOVEL*BLANK    SEL
     C                     UPDATSCRN2
  |  C                     GOTO START
  |  C                     ENDIF
09099C                     ENDIF
     C*
     C           SEL       IFEQ 'I'
     C                     CALL 'SST549'
     C                     PARM           SCPNUM
     C                     PARM           SCPBYM
     C                     PARM           SCPTYP
     C                     MOVEL*BLANK    SEL
     C                     UPDATSCRN2
     C                     GOTO START
     C                     ENDIF
     C*
     C           SEL       IFEQ 'X'
09099C           SEL       OREQ 'F'
     C*          GOTREC    IFEQ *BLANK
     C                     MOVEL'Y'       GOTREC
     C                     ENDIF
     C*
     C                     READCSCRN2                    99
     C                     ENDDO
     C                     ENDSR
     C*
     C********************************************************************
     C* CLEAR WORK FILE                                                  *
     C********************************************************************
     C*          DFILE     BEGSR
     C*
     C*          NXT       TAG
     C*                    READ WRKCER                   94
     C*          *IN94     DOWEQ'0'
     C*                    DELETWRKCER
     C*                    GOTO NXT
     C*                    READ WRKCER                   94
     C*                    ENDDO
     C*
     C*                    ENDSR
    .C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C*
     O* T A B L E S
     O*=====================================================================
**
Please key in X=Print A/G, F=FSS or I=VIEW Details.          1
     Please key in A=Active, C=Completed, Blanks=All Record !2
Certification Batch already processed, SELECT is not allowed!3
   These are not JMC courses, please check Certificate Type !4
       You've not select any batch for printing !            5
Not allow to print for certificate type ='F'.                6
Not allow to print for certificate type ='A'/'G'.            7
```

### B.3 SST702FM.DSPF -- display file (112 lines)

```dspf
     A*%%TS  SD  20190910  112229  TAYLH       REL-V7R3M0  5770-WDS
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      MSGLOC(24)
     A                                      PRINT
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN2                     SFL
     A*%%TS  SD  20110826  165847  TEECH       REL-V6R1M0  5761-WDS
     A                                      KEEP
     A            SEL            1A  B  9  3
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A            CRTDTE         8Y 0O  9 62EDTWRD('  /  /    ')
     A                                      COLOR(YLW)
     A            SGUNUM         6S 0H
     A            STRNUM         3S 0H
     A            SCLAED         8S 0H
     A            SCPNUM         8Y 0O  9  5EDTCDE(Z)
     A            SCPTYP         1A  O  9 14COLOR(RED)
     A            SCPBYM         6Y 0O  9 17EDTCDE(Z)
     A                                      COLOR(WHT)
     A            SCPSTS         1A  O  9 24COLOR(YLW)
     A            REC#           5Y 0O  9 37EDTCDE(Z)
     A                                      COLOR(PNK)
     A            CNAME         18A  O  9 43COLOR(BLU)
     A            SCPTIM         6Y 0O  9 73EDTWRD('  :  :  ')
     A                                      COLOR(RED)
     A            CLSDTE         8Y 0O  9 26EDTWRD('  /  /    ')
     A            SCPBID         5S 0H
     A            B#             8  0H
     A*  91/05/17  12:51:06    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1                     SFLCTL(SCRN2)
     A*%%TS  SD  20190910  112229  TAYLH       REL-V7R3M0  5770-WDS
     A                                      SFLSIZ(0013)
     A                                      SFLPAG(0012)
     A                                      CF01
     A N55                                  ROLLUP(03)
     A                                      CHANGE(02)
     A                                      CF05
     A                                      KEEP
     A                                      BLINK
     A                                      OVERLAY
     A N50 51                               SFLDSP
     A N50                                  SFLDSPCTL
     A  50                                  SFLCLR
     A            SFSTRT         4S 0H      SFLRCDNBR
     A                                  1  2'SST702'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 20REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 20'Select Batches For Certificates Pr-
     A                                      inting'
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A                                      DSPATR(HI)
     A                                  8  3'Opt     # Typ Yr/MthSts Date      -
     A                                      Recs   Name               Date     -
     A                                        Time   '
     A                                      DSPATR(UL)
     A                                      COLOR(WHT)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  5  4'Batch Status.:'
     A                                      COLOR(WHT)
     A                                  7  4'   Batch CertPrint Bth Classes   N-
     A                                      o of <----------- Generation -------
     A                                      ------>'
     A                                      COLOR(WHT)
     A                                  4  4'Batch Number.:'
     A                                      COLOR(WHT)
     A                                  3  4'Start From:'
     A                                      COLOR(PNK)
     A            BATCH#         8Y 0B  4 19EDTCDE(Z)
     A            STS            1A  B  5 19
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                  5 21'( A=Active, C=Completed, Blank=All-
     A                                       )'
     A                                      COLOR(WHT)
     A*  91/05/17  12:36:34    VINCENT     REL-R03M00  5728-PW1
     A*            11:35:17    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN3
     A*%%TS  SD  20190910  112229  TAYLH       REL-V7R3M0  5770-WDS
     A                                      KEEP
     A            CTLSCR    R        O 22  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                 23  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 23 21'Opt : X - Attendance/Graduation Ce-
     A                                      rt'
     A                                      COLOR(BLU)
     A                                 24 63'Roll Keys to Page'
     A                                      COLOR(GRN)
     A                                 23 59'Cmd 05 = Accept Print'
     A                                      COLOR(RED)
     A            ERROR         60A  O 21 11COLOR(RED)
     A                                 24 21'      F - FSS Cert, I - View Detai-
     A                                      ls'
     A                                      COLOR(BLU)
```
## Appendix C: Prompt Version History

| Version | Date | Standard applied | Notes |
|---|---|---|---|
| 2.0 | December 2026 | Business View v2 (`00_PROMPTS\BUSINESS_VIEW_PROMPT.md`) + the S601-S765 batch build instructions | Built offline from the staged source only (no live IBM i connection); document set = Business Rules Wiki + User Stories + ERD + Complete Functional Specification, markdown only, no diagrams rendered, no docx |
| 2.0 | December 2026 | column-7 comment rule (batch calibration) | The staged RPG does not follow standard fixed-format columns; only the column-7 test was used to separate comments from active code (see 23.7). The 27 `0x9B` column-5 marks were normalised to `?` for ASCII compliance |

## Appendix D: Program Call Matrix

| Caller | Callee | Type | Trigger | Parameters | Staged |
|---|---|---|---|---|---|
| Menu (S668) | SST702CL | menu entry | operator selects "Select Batches for Cert.Printing" | none -- the CLP `PGM` group declares no parameter | yes |
| SST702CL | SGM580 | CALL | once, before the screen opens | 'SCH', AS/400 user, minimum level 1, school user number (out), user level (out), 'SST702', cancel code (in/out), dormant 30-digit field (in/out), program level (in/out) | yes (_SUBPROGRAMS) |
| SST702CL | SST702 | CALL | once, after authorisation and the print override | the school user number returned by SGM580 (packed 5,0) | yes |
| SST702 | DATE10 | CALL | once at start-up | screen date with century | yes (CTLSRC) |
| SST702 | DAT507 | CALL | once at start-up (result unused) + twice per listed batch | date in / format in / format out / converted date | yes (CTLSRC) |
| SST702 | SST549 | CALL | per row marked I, on any key press (not deferred to Cmd 05) | batch number, print year/month, certificate type | **no** |
| SST702 | SST709 | CALL | per row marked X, inside the Cmd 05 sweep | batch number | **no** |
| SST702 | SST848CL | CALL | per row marked F, inside the Cmd 05 sweep | batch number | **no** |
| SST702 | SST708CL | CALL (commented out) | never (inactive since the 2009 change) | batch number | **no** |

---

*Document standard: Business View v2 | Generated December 2026 | Sources: staged
members in 01_SOURCE_FILE\SST702CL_Select_Batches_for_CertPrinting plus
01_SOURCE_FILE\_SUBPROGRAMS (SGM580, DATE10, DAT507, SCHUSR.pf, MENUCTL.pf); no live
system access was used for this module.*
