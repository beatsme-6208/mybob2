# Exam Schedule Batch Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Schedule Batch Enquiry module (SXM558CL/SXM558, S No S491) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a search/browse popup over the Examination Schedule Batch Header file
("Search Examination Schedule Batch" on screen). It lists schedule batches starting from
an optional starting batch number, filtered by an optional schedule status
(S = Schedule, C = Completed, V = Void, blank = ALL), 14 rows per page, and supports
three row actions: marking a row 'X' and pressing Enter returns the batch number to the
caller; 'R' views the result; 'S' views the schedule details. When launched from the
menu (via the CL controller), the controller passes the sentinel value '99999999', which
starts the listing from the beginning of the batch file.

**DDS screen references:** SCRN1 (control record: batch# and status input fields,
column headers), SCRN2 (subfile detail rows), SCRN3 (overlay: footer, command-key and
selection labels, error line) -- confirmed from local read of
01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\SXM558FM.DSPF.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Exam Schedule Batch Enquiry module lists examination schedule batches. Each row
shows: the batch number, exam code (resolved from the Exam Master), centre number and
centre/school name (resolved through the centre tables with a Sat/Lic branch), studio
number, schedule date, schedule start and end times, the candidate record count for the
batch (counted from the schedule detail file), and the batch status character.

The user can:

- start from a known batch number (or leave it blank to view all),
- filter by schedule status (S / C / V / blank),
- page forward through the list (Roll-Up),
- mark a row 'X' and press Enter to return that batch number to the caller,
- key 'R' on a row to view the result (calls SXM671),
- key 'S' on a row to view the schedule details (calls SXM542 in display mode, option
  '2').

The listing is positioned with a "greater-than" set on the batch file (at the entered
batch number, or at end of file when the number is blank/sentinel) and pages are loaded
with BACKWARD reads -- the list runs from the starting point toward lower batch numbers
and stops at the beginning of the file (no wrap-around).

The former per-school authorisation check (SGM527) was removed on 24/6/16 per the source
comment; any user who can reach the module sees all batches passing the status filter.

| Property | Value |
|---|---|
| Module Name | Exam Schedule Batch Enquiry |
| S No | S491 (this program is also issued as S452 under the same program -- duplicate pair) |
| Primary Program | SXM558 |
| Controller | SXM558CL |
| Screen File | SXM558FM (record formats SCRN1, SCRN2, SCRN3) |
| Primary Database File | SXMSDH -- Examination Schedule Batch Header (keyed logical) |
| Related Files | SXMSDD (schedule detail, candidate count), SGMEXM (exam master), TBLSTX / TBLSTR / SFCSTR (centre/school names), MENUPRF (staff user profile), MENUCTL (system control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu, and
also directly by calling programs (most notably the Exam Schedule Details Enquiry
SXM541 via Cmd02). The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Schedule Batch Enquiry, or a calling program invokes SXM558 directly |
| 3 | SXM558CL passes the sentinel '99999999' (menu path) and calls SXM558 -- no security check runs in the controller |
| 4 | The batch search listing opens |

The module's own controller performs NO authentication check of its own. Access control
relies on the calling menu and IBM i object authority. The 15-Dec-2004 modification note
("Allow to call directly for Search Batch# View schedule details/Result") records that
direct calls were made possible deliberately.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM558-User-Stories.md.

- **US-001:** Reach the batch search through the menu or a calling program
- **US-002:** Browse schedule batches with a status filter
- **US-003:** Start the listing from a specific batch number
- **US-004:** Select a batch number for the calling program ('X')
- **US-005:** View the result of a batch ('R')
- **US-006:** View the schedule details of a batch ('S')
- **US-007:** Page through the listing (Roll-Up) and exit (Cmd01)

---

## 4. Business Rules

### BR-001: The Module Performs No Authentication Check

**Rule:** SXM558CL contains no security call. It declares the 8-digit batch parameter
with the sentinel value '99999999' and calls SXM558 directly. No user check, no access
level check, and no menu-authority check runs inside this module or its controller.

**Business Impact:** Protection of the batch listing depends entirely on the calling
menu's own controls and on IBM i object authority. The per-school authorisation check
that once ran inside the listing loader (SGM527) was explicitly removed on 24/6/16.

Source: SXM558CL.CLP lines 3-9 (only DCL &BATCH VALUE(99999999) + CALL PGM(SXM558)); SXM558.RPG lines 202-210 (commented-out SGM527 block, comment "Check authorise school -Remove check on 24/6/16").

---

### BR-002: The Sentinel Starts the Listing from the Beginning; a Real Number Positions It

**Rule:** The single 8-digit parameter works in both directions. Sentinel '99999999'
(passed by the menu controller): the starting batch number is cleared to zero and the
listing is positioned at the end of the batch file, so the first page shows the highest
batch numbers (backward-read listing). Any other value: that number becomes the starting
point -- the file is positioned just after it and the listing runs backward from there.
On selection, the chosen row's batch number is returned through the same parameter.

Source: SXM558.RPG lines 65-69 (SETOF 71; ES# IFEQ 99999999 -> ES# = 0, SETON 71), lines 164-172 (NEWOPT: ES# = 0 -> SETGT SXMSDH *HIVAL; else SETGT ES#), lines 123-128 (SEL 'X' -> ES# = SXSBCH, END).

---

### BR-003: The Schedule Status Filter Accepts Only S, C, V, or Blank

**Rule:** The "Schedule Status" field accepts only 'S' (Schedule), 'C' (Completed), 'V'
(Void), or blank (= ALL). Any other character raises the error "Status not valid, use
only 'S','C','V' or blank !" on the red error line and redisplays the screen without
loading. When the filter is non-blank, only batch records whose status character equals
the filter are listed; when blank, every batch record is a candidate. The field
initialises to 'S'.

Source: SXM558.RPG lines 51 (MOVEL 'S' STS), 81-91 (validation against 'S'/'C'/'V'/*BLANK, else ERR,1 + SETON 22), 195-200 (LDSFLE filter: STS blank -> pass; else STS <> SXSSTS -> skip record); O-spec line 264 (ERR entry 01); DSPF row 4 hint "( S=Schedule,C=Completed,V=Void,Blank=ALL )".

---

### BR-004: Each Listed Row Shows Batch Detail with Resolved Names and a Candidate Count

**Rule:** Each row shows: the batch number, the exam code (looked up from the Exam
Master by the batch's exam number -- blank when the exam record is missing, no error),
the centre number, the centre/school name (see BR-005), the studio number, the schedule
date (converted from year-month-day to day/month/year by DAT507), the schedule start and
end times, the candidate record count (the number of schedule-detail records for that
batch, counted by reading the detail file from the batch's position until the next batch
begins or end of file), and the batch status character.

Source: SXM558.RPG lines 212-253 (E# = SXSBCH; name resolution; DAT507 on SXSDTE; TOTAL# count loop SETLL SXMSDD by E# + READE until indicator 97; WRITESCRN2) and DSPF SCRN2 field positions.

---

### BR-005: Centre/School Name Resolution Has a Sat/Lic Branch and a 'Licencee' Fallback

**Rule:** For each listed batch the centre name is resolved as follows (2018
modification "Display Lic/Sat sch name"): the centre number is chained against the
centre extension table TBLSTX. When found and its indicator field (STBSCI) equals 'N',
the Sat/Lic school table SFCSTR is chained and the school name (SFLOSN) is displayed.
When found and STBSCI is not 'N', the centre table TBLSTR is chained: when TBLSTR has no
record the literal text 'Licencee' is displayed; when TBLSTR does have the record the
staged source moves no name into the display field (it stays blank) -- see Technical
Observations. When TBLSTX has no record, the name field stays blank.

Source: SXM558.RPG lines 214-224 (STSHRT cleared; CHAIN TBLSTX 95; N95: STBSCI IFEQ 'N' -> CHAIN SFCSTR 94 -> N94 STSHRT = SFLOSN; ELSE -> CHAIN TBLSTR 99 -> 99 STSHRT = 'Licencee').

---

### BR-006: The Listing Loads Backward, 14 Rows per Page, Stopping at Beginning of File

**Rule:** Pages are loaded with backward reads (READP) of the batch header file from the
current position: the first read returns the record just below the positioning point.
Up to 14 rows (SCRNSZ) are written per page load; records skipped by the status filter
do not count toward the page. When the beginning of file is reached, loading stops --
there is no wrap-around. Roll-Up loads the next page (further backward through the file).

Source: SXM558.RPG lines 50 (SCRNSZ = 14), 184-260 (LDSFLE: DO SCRNSZ; READER tag; READP SXMSDH 55; N55 gate; SETON 51 / ADD 1 RRN on first row; SFSTRT = RRN at end), DSPF line 36 (ROLLUP(03) gated on N55).

---

### BR-007: Changing a Field Reloads the Listing from the New Starting Point

**Rule:** The screen detects field changes (change indicator 02). After a change and
Enter, the listing is re-positioned (SETGT at the current batch number, or end of file
when blank) and reloaded. The batch number and status fields are both editable.

Source: SXM558.RPG lines 96-101 (indicator 02 -> NEWOPT, back to START) and DSPF line 37 (CHANGE(02)).

---

### BR-008: 'X' Selection Returns the First Marked Batch Number and Ends

**Rule:** Pressing Enter with a non-empty subfile scans the loaded rows: the FIRST row
marked 'X' has its batch number moved to the return parameter and the program ends. If
no row is marked, the screen redisplays.

Source: SXM558.RPG lines 111-129 (N51 gate; READC loop; SEL IFEQ 'X' -> ES# = SXSBCH, GOTO END).

---

### BR-009: 'R' Views the Result and 'S' Views the Schedule Details Without Leaving the List

**Rule:** Keying 'R' in the Sel column of a row and pressing Enter calls SXM671 with the
row's batch number (the on-screen help reads "Sel: R - View Result"); the mark is then
cleared and the row rewritten, and the list redisplays. Keying 'S' calls the schedule
view program SXM542 with option '2' (display only) plus the batch number and the runtime,
from/to date, base number, and exam-type parameters (the on-screen help reads "S -
Schedule Details"); the mark is cleared and the list redisplays. Neither action ends the
module. What SXM671 and SXM542 do internally: Unable to determine from source code (neither
program is staged).

Source: SXM558.RPG lines 130-148 (SEL 'R' -> CALL 'SXM671' PARM SXSBCH QXSBCH; SEL 'S' -> MOVEL '2' OPT; CALL 'SXM542' with the seven parameters; both clear SEL + UPDATSCRN2); DSPF SCRN3 row 24 selection labels.

---

### BR-010: The Staff User Number Is Resolved but No Longer Used for Authorisation

**Rule:** At startup the running user id is chained against the staff profile file
(MENUPRF): when a profile exists, the module's user-number field takes the profile's
staff number; when no profile exists the field is zero. This value fed the per-school
authorisation check (SGM527) that was removed on 24/6/16; in the staged source it is
computed but no longer gates anything.

Source: SXM558.RPG lines 53-55 (QUSER CHAIN MENUPRF 97; N97 -> INUSR# = MENUSR; 97 -> INUSR# = 0) and lines 202-210 (removed SGM527 check).

---

### BR-011: The Module Is Read-Only

**Rule:** Every database file is opened input-only. The module writes, updates, and
deletes nothing -- its only side effects are launching SXM671 / SXM542.

Source: SXM558.RPG F-specs lines 23-32 (all file specifications end with IF = input
only).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Caller: menu via SXM558CL or direct program call] --> B{Parameter value}
    B -- sentinel 99999999 --> C[Start cleared: position at end of batch file]
    B -- real batch number --> D[Position just after that number]
    C --> E[Load first page: backward reads of SXMSDH, status filter, 14 rows]
    D --> E
    E --> F[SCRN1/SCRN2: batch listing opens]
    F --> G{User action}
    G -- Cmd01 --> H[Program ends]
    G -- Edit start number or status, Enter --> I[Validate status, reload from new start] --> F
    G -- Roll-Up --> J[Load next page backward] --> F
    G -- Enter, no changes --> K{Subfile empty?}
    K -- yes --> F
    K -- no --> L{Scan rows for marks}
    L -- first X --> M[Return that batch number via parameter, end]
    L -- R on a row --> N[Call SXM671 view result, clear mark, redisplay] --> F
    L -- S on a row --> O[Call SXM542 display option 2, clear mark, redisplay] --> F
```

Narrative:

1. A caller invokes SXM558 with an 8-digit parameter: the menu controller always passes
   the sentinel '99999999' (start from the beginning of the file, backward listing);
   SXM541 (Cmd02) passes the (zeroed) batch field; a caller may pass a real starting
   batch number.
2. The program resolves the staff user number (no longer used for authorisation), reads
   the system header text, gets the screen date, and loads the first page.
3. The user filters by status, edits the starting number, pages with Roll-Up, or marks
   rows: 'X' returns the batch number; 'R' and 'S' launch the result viewer and the
   schedule viewer without leaving the list.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| ERR-01 | SCRN1 | Schedule Status field | Must be 'S', 'C', 'V', or blank | Error line shows "Status not valid, use only 'S','C','V' or blank !"; screen redisplays without reloading |

No other validation. The starting batch number is not checked for existence (a number
with no record at or above it simply yields an empty or lower-positioned listing); all
reference lookups are best-effort blanks (with the 'Licencee' fallback in the TBLSTR
branch only).

---

## 7. Data Entities

### Examination Schedule Batch Header (SXMSDH)

**Purpose:** The central data store: one record per examination schedule batch. Read-only
in this module. Fields provable from this module's source: batch number (SXSBCH),
centre/store number (SXSSTR), studio number (SXSSTD), schedule date (SXSDTE), schedule
start/end times (SXSSTI/SXSETI as displayed; SXSSTS/SXSETI as stored per SXM541 usage),
exam number (SXEXMN), status character (SXSSTS per the filter comparison), and the
schedule status used by the filter. Full physical layout: Unable to determine from source
code (SXMSDH file source is not staged).

### Schedule Detail File (SXMSDD)

**Purpose:** Detail records belonging to a batch (one per candidate/registration, per
the "Recs" column). Read-only; read from the batch's position to count records until the
next batch number or end of file. Full layout: Unable to determine from source code.

### Exam Master (SGMEXM)

**Purpose:** Register of exams. Read-only; chained by exam number to resolve the exam
short code shown on each row. Full layout: Unable to determine from source code.

### Centre Tables (TBLSTX, TBLSTR, SFCSTR)

**Purpose:** Centre/school name resolution. TBLSTX (centre extension table, chained by
centre number; carries the STBSCI indicator field) decides the branch: STBSCI = 'N'
routes to SFCSTR (Sat/Lic school table; school name field SFLOSN); otherwise TBLSTR is
chained with a 'Licencee' literal fallback when TBLSTR has no record. TBLSTR is staged at
01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf; TBLSTX and SFCSTR are not staged.

### Staff Profile File (MENUPRF)

**Purpose:** Maps the running user id to a staff/user number. Read-only. Staged at
01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR).
Read-only. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM558CL | Controller (sentinel '99999999' + launch; no auth) | This module |
| SXM558 | Main search/browse program | This module |
| SXM671 | Result viewer (launched by 'R' rows) | Not found |
| SXM542 | Schedule view program (launched by 'S' rows, option '2') | Not found |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY) | Available (CTLSRC) |
| SGM527 | Per-school authorisation check | REMOVED 24/6/16 (commented-out block); program itself not staged |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMSDH | Read (SETGT positioning + backward READ) | Primary entity; definition not staged |
| SXMSDD | Read (positioned sequential count per row) | Candidate record count; definition not staged |
| SGMEXM | Read (chain by exam number) | Exam code resolution; definition not staged |
| TBLSTX | Read (chain by centre number) | Centre extension + STBSCI branch flag; definition not staged |
| SFCSTR | Read (chain by centre number) | Sat/Lic school name; definition not staged |
| TBLSTR | Read (chain by centre number) | 'Licencee' fallback branch; staged in _SUBPROGRAMS |
| MENUPRF | Read (chain by user id) | Staff number resolution (no longer gates anything); staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header/footer; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE in this module. SXM558CL performs no security check; it passes the sentinel and calls SXM558 directly. The in-listing school check (SGM527) was removed on 24/6/16. |
| Access level | Not applicable inside the module; relies on the calling menu and IBM i object authority |
| Write authority | None -- the module only reads |
| Delete | No delete function |
| Launched functions | 'R' launches SXM671 and 'S' launches SXM542; their authority behaviour is out of scope and undocumented (not staged) |

---

## 10. Error Messages

| Code | Text | Trigger |
|---|---|---|
| 01 | Status not valid, use only 'S','C','V' or blank ! | Schedule Status field holds a character other than S, C, V, or blank |

The message displays on the 60-character red error line at row 22 of the screen (SCRN3
overlay). No other messages are defined. File-level or message-queue errors would fall
through to operating system default handling: Unable to determine from source code (no
monitoring is coded).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No authentication anywhere | Neither the controller nor the program checks authority; the per-school check was removed in 2016. Every batch passing the status filter is visible to any user who can reach the module. | BR-001, BR-010 |
| SXM671 and SXM542 not staged | The 'R' (result) and 'S' (schedule details) actions launch programs whose behaviour cannot be documented. | BR-009 |
| Primary file definitions missing | SXMSDH, SXMSDD, SGMEXM, TBLSTX, SFCSTR are not staged; complete layouts and keys cannot be confirmed. | BR-004 to BR-006 |
| TBLSTR-found path moves no name | When the centre is found in TBLSTX with STBSCI not 'N' AND exists in TBLSTR, the staged source leaves the centre-name field blank. Whether production behaves this way: Unable to determine from source code. | BR-005 |
| Backward-only listing | The list runs from the starting point toward LOWER batch numbers; there is no forward paging. Users expecting chronological/ascending order will see the opposite. | BR-006 |
| Sentinel coupling | The browse start relies on the magic value '99999999'. | BR-002 |
| Redundant selection assignment | The 'X' selection moves the batch number twice (one unconditional, one under indicator 71) -- harmless residue of the 2022 "Amend logic error" fix, noted for migration. | BR-008 |

---

## 12. Considerations for Modernisation

1. **Add an explicit mode/marker** instead of the '99999999' sentinel, or split the
   browse popup from the selection popup.
2. **Clarify the listing direction**: a backward-read listing with SETGT positioning is
   efficient for "batch number and below" lookups but confuses users; consider explicit
   ordering.
3. **Reinstate or replace the removed school-authorisation check** (SGM527 pattern) if
   per-school visibility is a business requirement.
4. **Verify the TBLSTR-found branch** against the live system; the staged source moves no
   name on that path.
5. **Recover the file definitions** (SXMSDH, SXMSDD, SGMEXM, TBLSTX, SFCSTR) and the
   launched programs (SXM671, SXM542) from the live system before migration.
6. **Replace shared date utilities** (DATE10, DAT507) with native IBM i RPG IV date
   handling.

---

*End of SXM558 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry\SXM558FM.DSPF*
*Business rules traced to local staged source: SXM558.RPG, SXM558CL.CLP, SXM558FM.DSPF, plus staged reference files in 01_SOURCE_FILE\_SUBPROGRAMS (TBLSTR.pf, MENUPRF.pf, MENUCTL.pf)*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S452 document set (S-No 452 -> 491) per rule 10.1, December 2026*
