# SXM545 -- Examiner Invigilate Grade Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

> **Module:** S465 -- Examiner Invigilate Grade Maintenance
> **Program:** SXM545 (main), SXM545CL / SXM545C2 (controllers), SXM545FM (display file)
> **Source Library:** BIBASSRC/SCSRC
> **Staged Sources:** 01_SOURCE_FILE\SXM545_Examiner_Invigilate_Grade_Maint\

---

## Diagram Files

| Figure | File | Status | Mermaid source in this document |
|---|---|---|---|
| Fig 1 -- Process Flow | diagrams/fig1_process_flow.jpg | To be rendered separately | Section 5.2 |
| Fig 2 -- Component Graph | diagrams/fig2_component_graph.jpg | To be rendered separately | Section 20 |
| Fig 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | To be rendered separately | Section 19 |
| Fig 4 -- ERD | diagrams/fig4_erd.jpg | To be rendered separately | Sections 9A.2 and 12.7 |

---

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

---

## 1. Executive Summary

The Examiner Invigilate Grade Maintenance module maintains the Invigilate Grade file
(SXMIVG): one record per examiner id + grade number + effective date, with an optional end
date (0 = open-ended). Records qualify an examiner to invigilate a grade for a period.

The module is reached three ways: from the menu (blank start via SXM545CL, which passes
examiner 0 / grade 0), from Examiner Master Maintenance Cmd04 (via SXM545C2 with grade
number 999999), and directly after an examiner add (SXM540 calls SXM545 with the new id
and grade 0; add mode is set). Search supports the invigilate rec search (SXM546), the
exam grade search (SXM508), the examiner search (SXM543CL/SXM543), and roll keys. Add
supports a single grade or a multi-grade basket: Cmd06 (SXM548) stages grade codes in the
per-user WRKDPT work member and one Cmd07 writes one record per row.

Guards: exact-duplicate rejection (message 11), date-window overlap rejection per existing
record (message 12, open end dates counting as 99999999), end date >= effective date
(message 10), and delete blocked while an invigilate schedule references the examiner /
grade / period (message 13 -- the 09 Nov 2015 change). Change mode updates the end date
and audit only. The module has no change log, and its CLP controllers perform no authority
check -- they exist to isolate the multi-grade work member.

**Source anomaly (flagged, not corrected):** chain/READE result indicators are
systematically used with Nxx (not-found) conditioning where the source comments and
business sense require the found branch (e.g. line 449 "N99 DO" under "If rec was found,
then"; the duplicate check at lines 735-736). Section 8 cites the literal conditioning and
the comment-intent for each rule; verification against the live source is required before
any code change (Section 23.4).

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM545CL.CLP | CL controller (menu path) -- work-member setup, CALL SXM545 (0,0), cleanup | 01_SOURCE_FILE\SXM545_Examiner_Invigilate_Grade_Maint\SXM545CL.CLP |
| SXM545C2.CLP | CL controller (parameterized) -- work-member setup, CALL SXM545 PARM(&EXMR &GRD), cleanup | 01_SOURCE_FILE\SXM545_Examiner_Invigilate_Grade_Maint\SXM545C2.CLP |
| SXM545.RPG | OPM RPG main program -- screens, validation, file I/O, multi-grade write, delete guard | 01_SOURCE_FILE\SXM545_Examiner_Invigilate_Grade_Maint\SXM545.RPG |
| SXM545FM.DSPF | Display file -- SCRN1 (search), SCRN2 (maintenance) | 01_SOURCE_FILE\SXM545_Examiner_Invigilate_Grade_Maint\SXM545FM.DSPF |
| WRKDPT.pf | Generic work file layout (multi-grade basket) | 01_SOURCE_FILE\_SUBPROGRAMS\WRKDPT.pf |

### 1.2 Scope

In scope: the invigilate-grade lifecycle (search, view, add single, add multi, change end
date, delete with schedule guard), teacher name resolution, grade-master resolution, work
member mechanics. Out of scope: internals of SXM546, SXM508, SXM543/SXM543CL, SXM551CL,
SXM548, SXM540 (module S464), ARR004, TBLF04, DAT506/DAT507/DAT508, SGM525, DEV500,
MBRGET/ADDMBR/ZAPMBR, and the schedule maintenance module.

---

## 2. Program Overview

### 2.1 SXM545CL / SXM545C2 -- CL Controllers

Both: MBRGET -> &MBR1 (unique member name); ADDMBR creates &MBR1 on WRKDPT; OVRDBF
FILE(WRKDPT) MBR(&MBR1); CALL SXM545; DLTOVR; ZAPMBR wipes the member. No SGM580 auth in
either. SXM545CL: PGM with no PARM clause; &EXMR/&GRD default 0 -> blank start.
SXM545C2: PGM PARM(&EXMR &GRD) -- pass-through used by SXM540 Cmd04 (id + 999999).

### 2.2 SXM545 -- Main RPG

OPM RPG, created 11/08/2003 (Janice Tay); modifications: 18 Feb 2011 TeeCH (SXMTCH address
fields 30 -> 40 chars), 09 Nov 2015 TAYLH (delete blocked while schedule exists), 22 Sep
2016 TAYLH (get teacher#/type if examiner# <> 0). PARM YXRNUM (8,0) / YXIGNU (6,0). Files:
MENUCTL, MENUPRF, SCHUSR, STCMST, SGMGRD (+SGMGRDL1 rename), SXMTCH, SXMSDHL1, SXMSDD,
SXMENR (all IF); WRKDPT (UF K); SXMIVG (UF K A -- maintained). Calls: DAT508, DAT507,
DAT506, SGM525, SXM546, SXM543CL, SXM543, SXM508, SXM551CL, SXM548, DEV500, ARR004,
TBLF04. Subroutines: GTTNAM, INTDTL, GTNNAM, CLRFLE, GETTYP. Keys: KEYS1 (examiner +
grade + start date), KEYS2 (grade master number + start date), KEYS3 (examiner + ASNUM +
start date), KEYS4 (examiner + grade), KEYS5 (examiner + ASNUM). Tags: START, SCR01,
GETREC, RETRY, SCR02, END. Indicators: 51 add mode, 52 open-end-date display/edit, 28
multi mode, 70 schedule-found.

### 2.3 SXM545FM -- Display File

SCRN1 ('SXM545-1'): examiner id (input), name (output), grade code (8A input), grade
description (output), effective date (DMY input); keys Cmd01/02/03/04/05/07/09 + roll
88/89. SCRN2 ('SXM545-2'): examiner id (protected N51), teacher number/type/description
(output), grade code (input, protected N51/28), grade number (output), effective date
(input, protected N51), end date (input, protected N52N51), audit rows (N51); keys Cmd07
(51/52), Cmd24 (N51), Cmd03/Cmd06 (51), Cmd04 (N28 51). REF(*LIBL/TBLBYR) on the device.

---

## 3. Functional Specification

### 3.1 Controllers -- Launch, Work Member, Cleanup

As Section 2.1. The member isolation guarantees the multi-grade basket holds only the
current run's selections.

### 3.2 SXM545 -- Initialisation and Entry Branches

DAT508 -> SCDATE; DAT507 -> WSYSD; MENUPRF chain -> INUSR#; MENUCTL text. Entry branches:
(id, 0, id<>99999999) -> load examiner, resolve name (22096), SETON 51, GOTO GETREC
(post-examiner-add path); (id, 999999) -> load examiner, blank grade fields, fall through
to search screen (Cmd04 path); (0 or 99999999) -> blank start.

### 3.3 SXM545 -- Search Screen (SCRN1)

Cmd01 ends. Cmd02: SXM546 search -> key triple; grade master lookup; missing SXMIVG
record -> GETREC (DEV500 warning). Cmd03: SXM543CL examiner search -> name resolution.
Cmd04: SXM508 grade-code search -> SGMGRDL1 lookup. Cmd05: SXM551CL print. Cmd09: add
mode + INTDTL + GETREC. Rolls 88/89: READ/READPS over SXMIVG with wrapping; load name /
grade description / date. Enter: validate id (01/02), grade (03/04), effective date
(06/07), record must exist (09); Cmd07 -> GETREC.

### 3.4 SXM545 -- GETREC and SCRN2

GETREC: clear end-date/audit fields; chain KEYS1; missing -> DEV500 warning (message 05,
PGNAM 'SXM545', FILNAM 'SXMIVG'; key '1' exit, other keys retry). Found: end date 0 or
>= system date -> QXIEDT = 99999999 + indicator 52 (end date editable, Cmd07 offered);
load teacher name/type (GTTNAM/GTNNAM + GETTYP), end date DMY, audit display (SCHUSR).
SCRN2: Cmd01 clears + returns; Cmd03 SXM543; Cmd04 SXM508; Cmd06 SXM548 multi-select
(indicator 28); Cmd24 delete guard (schedule scan -> message 13, else DELE); Cmd07
validates and writes (add) or updates (change).

### 3.5 SXM545 -- Validation and Write (Cmd07)

Add: id (01/02), grade N28 (03/04), effective date (06/07), end date (08, 10), duplicate
(11), overlap (12, single + per work row). Single write: one WRIT with audit. Multi write:
one WRIT per WRKDPT row (SXIGNU = ASNUM). Then INTDTL + CLRFLE + clear screen; stays on
SCRN2. Change: re-chain; move end date; restamp audit; UPDAT; GOTO START.

---

## 4. Logical Application Structure

Single RPG program, two screens, five subroutines (GTTNAM, INTDTL, GTNNAM, CLRFLE,
GETTYP), one ERR table (13 messages), five key lists. Control flow: START/SCR01 loop with
GETREC/RETRY/SCR02; indicators 51 (add), 28 (multi), 52 (open end date), 70 (schedule hit)
drive screen conditioning and processing branches.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Controller sets up the per-user WRKDPT member and calls SXM545 (menu: 0,0; SXM540
   Cmd04: id,999999; post-add: id,0).
2. Startup: screen/system date, audit user number, screen text; entry branch selects mode.
3. Search screen: search (Cmd02/03/04), roll, or add (Cmd09); Enter validates and requires
   the record to exist before Cmd07.
4. GETREC loads the record (missing -> DEV500 warning loop); SCRN2 shows the record.
5. Add: Cmd06 (optional multi-select) -> Cmd07 validates (duplicate, overlap, dates) ->
   writes one record (or one per basket row) -> stays on cleared add screen.
6. Change: Cmd07 updates the end date + audit -> search screen.
7. Delete (Cmd24): schedule scan; blocked (message 13) or DELE -> search screen.
8. Cmd01 returns; controller cleanup wipes the work member on exit.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu or SXM540 call] --> B[CLP sets up per user WRKDPT member]
    B --> C{Entry parameters}
    C -- id and grade 0 --> D[Add mode from examiner add]
    C -- id and grade 999999 --> E[Load examiner, search screen]
    C -- zero or 99999999 --> F[Blank search screen]
    D --> G[GETREC]
    E --> H[Search screen SCRN1]
    F --> H
    H --> I{Key chosen}
    I -- Cmd02 --> J[SXM546 invigilate rec search] --> G
    I -- Cmd03 --> K[Examiner search SXM543CL] --> H
    I -- Cmd04 --> L[SXM508 grade search] --> H
    I -- Cmd05 --> M[SXM551CL print] --> H
    I -- Cmd09 --> N[Add mode, clear fields] --> G
    I -- Enter --> O{Validate id, grade, date, record exists}
    O -- errors --> H
    O -- Cmd07 --> G
    G --> P{SXMIVG record found}
    P -- no --> Q[DEV500 warning message 05 loop] --> H
    P -- yes --> R[Display block, indicator 52 when end date open or future] --> S[Maintenance screen SCRN2]
    S --> T{Cmd}
    T -- Cmd01 --> U[Clear fields and work member] --> H
    T -- Cmd06 add --> V[SXM548 multi select into WRKDPT, indicator 28] --> S
    T -- Cmd07 add --> W{Validate duplicate and overlap and dates}
    W -- fail --> S
    W -- pass --> X[Write one record or one per basket row, clear, stay on SCRN2] --> S
    T -- Cmd07 change --> Y[Validate end date, update record with audit] --> H
    T -- Cmd24 change --> Z{Schedule header and detail match}
    Z -- yes --> AA[Message 13 block delete] --> S
    Z -- no --> AB[Delete record] --> H
```

---

## 6. Decision Logic

### 6.1 Entry Mode

(id<>0 and <>99999999, grade=0) -> add mode + GETREC; (id<>0 and <>99999999, grade=999999)
-> examiner loaded, search screen; (id=0 or 99999999) -> blank.

### 6.2 Search Enter Validation

Id zero -> 01/21; chain branch -> 02/21. Grade blank -> 03/22; SGMGRDL1 fail -> 04/22.
Date zero -> 06/23; SGM525 fail -> 07/23; DAT506 fail -> 23. Record-exists chain fail ->
09/212223. (Literal Nxx conditioning per the flagged anomaly; intent quoted from comments.)

### 6.3 Add Validation and Guards

Id (01/02) -> grade N28 (03/04) -> effective date (06/07) -> end date all-records (08/24,
10/2324) -> duplicate exact key (11/212223) -> overlap scan: existing SXISDT (0 -> 99999999)
or SXIEDT (0 -> 99999999) within [WXISDT, end] -> 12/212223; multi mode repeats per WRKDPT
row via KEYS3/KEYS5 with LEAVE.

### 6.4 Delete Guard

Scan SXMSDHL1 on KEYS2 (WXMNUM + WXISDT): SXSDTE within [WXISDT, QXIEDT] AND
(SXEEM1/SXEEM2/SXEEM3 = WXRNUM) -> read SXMSDD on SXSBCH: SXDGRD = WXIGNU -> indicator 70
-> message 13 block. Else DELE SXMIVG -> START. QXIEDT = 99999999 when the record end date
is 0 or >= system date, else 0 (091115 change).

### 6.5 Change Update

Re-chain KEYS1; move WXIEDT -> SXIEDT; restamp SXIUDT/SXIUTI/SXIUID; UPDAT; GOTO START.

---

## 7. State Transitions

| State | Entry | Exit | Notes |
|---|---|---|---|
| Search screen (SCRN1) | Startup, post-update returns | Cmd02/03/04/05/09/rolls/Enter | Validation on Enter |
| Warning loop | GETREC record missing | Key '1' -> SCR01; other keys -> RETRY | DEV500 popup, message 05 |
| View/change mode (SCRN2) | GETREC found record | Cmd01 -> START; Cmd07 -> update; Cmd24 -> delete | Indicator 51 off; id protected |
| Add mode (SCRN2) | Cmd09, or entry branch (id,0), or post-add stay | Cmd07 -> write -> stay cleared; Cmd01 -> START | Indicator 51 on |
| Multi mode (SCRN2 add) | Cmd06 'Y' return | Cmd07 -> per-row write; Cmd01 -> START | Indicator 28 on; grade code protected |

---

## 8. Business Rules

### BR-001: The Controllers Do No Authority Check -- They Set Up a Per-User Work Member

Neither SXM545CL nor SXM545C2 calls SGM580 (no auth in the CLPs). Both perform the same
work-file mechanism: MBRGET returns a unique member name (&MBR1); ADDMBR creates that
member on physical file WRKDPT; OVRDBF redirects WRKDPT to the new member; SXM545 is
called; then DLTOVR and ZAPMBR wipe the work member. SXM545CL is a PGM with NO PARM
clause -- it declares &EXMR=0 and &GRD=0 and calls SXM545 with those zeros (blank start,
BR-002). SXM545C2 is PGM PARM(&EXMR &GRD) and passes both through -- this is the
controller SXM540 Cmd04 uses (examiner id + grade number 999999). MBRGET, ADDMBR,
and ZAPMBR are library-UNKNOWN utilities: Not found per the dependency rule.

Source: SXM545CL.CLP lines 8-23 (no PARM clause line 8; DCL lines 10-12; mechanism lines
14-19; cleanup lines 21-22); SXM545C2.CLP lines 7-22 (PARM clause line 7; same mechanism).

### BR-002: Entry Branches Decide the Starting Mode From the Two Parameters

SXM545 receives PARM YXRNUM (examiner id, 8,0) and YXIGNU (grade number, 6,0) and branches:

1. **Called from another maintenance program** -- YXRNUM <> 0 AND <> 99999999 AND YXIGNU =
   0: the examiner id becomes the work id, both parameter fields are zeroed, the examiner
   record is chained and the teacher name resolved (the 22 Sep 2016 change "Get
   teacher#/Type if examiner#<>0"), indicator 51 is turned ON (add mode), and control goes
   to GETREC. This is the path SXM540 uses right after writing a new examiner record
   (SXM540 calls SXM545 directly with the new id and grade code 0 -- see S464 BR-020).
2. **Cmd04 path** -- YXRNUM <> 0 AND <> 99999999 AND YXIGNU = 999999: the examiner id
   becomes the work id (name resolved below), then the grade work fields are blanked and
   control falls through to the search screen. This is the SXM540 Cmd04 / SXM545C2 path
   (grade number 999999 constant; its deeper meaning: Unable to determine from source
   code).
3. **Blank start** -- YXRNUM = 99999999 OR 0: all work ids zeroed; the search screen opens
   empty. This is the menu path (SXM545CL passes 0,0).

Source: SXM545.RPG lines 90-111 (branch 1, 22096 marker on the chain), lines 113-119
(branch 2), lines 121-128 (branch 3), lines 130-147 (shared name resolution and blanking).

### BR-003: Startup -- Screen Date, System Date, Audit User, Screen Text

DAT508 returns the screen date with century (SCDATE); DAT507 converts DMY -> YMD into
WSYSD (system date used for audit stamps and the end-date rule of BR-013). The job's user
ID (SDS 254-263) chains MENUPRF; MENUSR becomes INUSR# (0 when the chain fails). MENUCTL
is opened, chained once (key 1), and closed for the screen header/footer text.

Source: SXM545.RPG lines 68-77 (DAT508/DAT507), lines 80-88 (MENUPRF/MENUCTL), lines
35-40 (SDS fields).

### BR-004: The Record Key Is Examiner Id + Grade Number + Effective Date

KEYS1 (WXRNUM + WXIGNU + WXISDT) is the SXMIVG key used for every exact chain (search
validation, GETREC, delete, change update). The search screen shows: examiner id (input),
examiner name (output), invigilate grade code (WXMGNM, 8A input), grade description
(output), and effective date (VXISDT, entered DDMMYYYY, displayed DMY).

Source: SXM545.RPG lines 46-49 (KEYS1); DSPF SCRN1 lines 42-81 (fields).

### BR-005: Cmd02 -- Invigilate Rec Search (SXM546)

Cmd02 calls SXM546 (Examiner Invigilate Grade Enquiry -- staged folder) passing the current
examiner id, grade number, and start date as three return fields. A zero grade number
returns to SCRN1. Otherwise the returned examiner id / grade number / start date become
the work key; the grade master (SGMGRD) is chained on the grade number to load the grade
description and grade master number; the start date is converted YMD -> DMY (DAT507) for
display; then the exact SXMIVG record is chained on KEYS1 -- when absent, control goes to
GETREC, which raises the DEV500 warning (BR-012).

Source: SXM545.RPG lines 167-193 (Cmd02 handler).

### BR-006: Cmd03 -- Examiner Search (SXM543CL)

Cmd03 calls SXM543CL with the current examiner id as a return field; a zero return cancels;
otherwise the returned id is chained against SXMENR and the teacher name resolved
(STCMST type '1' via GTTNAM, SXMTCH otherwise via GTNNAM). SXM543CL is not staged: its
search behaviour: Unable to determine from source code. (SCRN2 Cmd03 calls the sibling
SXM543 instead -- also not staged.)

Source: SXM545.RPG lines 195-214 (SCRN1 Cmd03); lines 505-524 (SCRN2 Cmd03, CALL 'SXM543').

### BR-007: Cmd04 -- Exam Grade Search (SXM508)

Cmd04 calls SXM508 (Exam Grade Enquiry -- staged folder) with a blank grade-code field; a
blank return cancels. Otherwise the returned grade code becomes WXMGNM; the grade-master
logical SGMGRDL1 is chained on it to load the grade description (WXMGDS), the grade number
(WXIGNU), and the grade master number (WXMNUM).

Source: SXM545.RPG lines 216-227 (SCRN1 Cmd04); lines 526-537 (SCRN2 Cmd04, DO conditioned
on marker "KDN28" -- reads as Cmd04 with N28; DSPF shows CF04 conditioned on N28 51).

### BR-008: Cmd05 -- Print (SXM551CL)

Cmd05 calls SXM551CL (no parameters) and returns to SCRN1. SXM551CL is not staged; the
print layout: Unable to determine from source code.

Source: SXM545.RPG lines 229-233 (Cmd05 handler).

### BR-009: Cmd09 -- Add New Rec

Cmd09 turns ON indicator 51 (add mode), runs INTDTL (clears grade number, grade code,
description, effective and end dates), and jumps to GETREC. Unlike SXM540's Cmd09, this
path is coherent: GETREC chains the zeroed KEYS1, finds no record, and the DEV500 warning
loop of BR-012 is the intended "nothing to show yet" entry; any key other than '1' retries
the chain, key '1' returns to SCRN1. (The same DEV500 loop also guards the normal
found-record path -- see BR-012.) The Cmd09 handler comment reads "CMD 05" -- a
copy/paste artifact.

Source: SXM545.RPG lines 235-240 (Cmd09 handler; DO conditioned on marker "KI", comment
"CMD 05"), lines 873-881 (INTDTL).

### BR-010: Roll Keys Page Through the Invigilate Grade File

ROLLUP (indicator 88) reads the next SXMIVG record (READ; on end-of-file the three key
fields are zeroed, SETLL on KEYS1, and read again -- wraps to the beginning); ROLLDOWN
(indicator 89) uses READPS/SETGT with a high-values reset (wraps to the end). Each landed
record loads: examiner name (chain SXMENR, teacher name via GTTNAM/GTNNAM by type), grade
description + grade master number (chain SGMGRD on the grade number), and effective date
YMD -> DMY (DAT507). The screen redisplays SCRN1 with the loaded values.

Source: SXM545.RPG lines 242-279 (indicator 88), lines 281-317 (indicator 89).

### BR-011: Enter on SCRN1 Validates Id, Grade, and Effective Date, Then Requires the Record

On Enter the program validates, in order: (1) examiner id -- zero -> message 01 "Examiner
Id must be entered." (indicator 21); the SXMENR chain branch resolves the teacher name,
the other branch raises message 02 "Examiner Id is not valid." (indicator 21). (2) Exam
grade -- blank code -> message 03 (indicator 22); the SGMGRDL1 chain on the grade code
loads description/number/master-number, failure -> message 04 (indicator 22). (3) Effective
date -- zero -> message 06 (indicator 23); SGM525 DDMMYYYY format -> message 07 (indicator
23); DAT506 year-range -> indicator 23 (DAT506 writes the ERROR text itself); then
DMY -> YMD conversion into WXISDT. (4) The exact SXMIVG record must EXIST: when the chain
fails, message 09 "Examiner invigilate grade rec does not exist." (indicators 21 22 23)
blocks entry. A plain Enter that is not Cmd07 redisplays SCRN1; Cmd07 falls through to
GETREC. (Indicator conditioning of blocks 1, 2, and 4 follows the program-wide Nxx pattern
flagged in the preamble; message texts and indicators are quoted verbatim.)

Source: SXM545.RPG lines 320-346 (examiner id), lines 348-367 (grade), lines 369-404
(start date), lines 406-412 (record-exists check, message 09), lines 414-415 (NKG);
error table lines 928-941.

### BR-012: GETREC -- Missing Record Raises the DEV500 Warning (Message 05 Artifact)

GETREC clears the end-date and audit work fields, then chains SXMIVG on KEYS1 (indicators
9998). When the record is NOT found (indicator 98), the DEV500 warning popup runs with
PGNAM 'SXM545', FILNAM 'SXMIVG', and message 05 "Determine who is using event code before
pressing Cmd 05." -- note the message names "event code", a copy/paste artifact from
another module. Key '1' returns to SCRN1; any other key retries the chain (RETRY loop).
When found, execution falls through to the display block.

Source: SXM545.RPG lines 417-445 (GETREC/RETRY, DEV500 call lines 428-439); error table
line 933 (message 05).

### BR-013: Display Block -- Open End Date Means "Editable and Unbounded for the Delete Guard"

The display block (commented "If rec was found, then" -- see preamble on indicator
conditioning): when the record's end date (SXIEDT) is 0 OR >= the system date (WSYSD),
the work value QXIEDT is set to 99999999 and indicator 52 is turned ON. Indicator 52 makes
the end date field editable on SCRN2 (DSPATR PR conditioned N52N51) and enables Cmd07
(CF07 conditioned on 52 or 51). The block then chains SXMENR to resolve the teacher name
and type (GTTNAM/GTNNAM + GETTYP), converts the record end date YMD -> DMY (VXIEDT), and
loads the audit display: VXIUDT = DAT507(SXIUDT), WXIUID = SXIUID, WXIUIT = SCHNAM via a
SCHUSR chain (best effort). SCRN2 then formats. Business meaning of indicator 52 beyond
screen conditioning: Unable to determine from source code.

Source: SXM545.RPG lines 447-491 (display block; 09115C markers on lines 448, 452); DSPF
SCRN2 lines 88-89 (CF07 at 52/51), 177-185 (end date protection at N52N51).

### BR-014: SCRN2 Keys and Field Protection

Cmd01 returns to the search screen (also runs INTDTL + CLRFLE -- clearing the work
member, BR-023). Cmd07 (Accept) is offered only in add mode (51) or when indicator 52 is
on (BR-013). Cmd24 (Delete) is offered only in change mode (N51). Cmd03 (examiner search,
SXM543) is offered in add mode; Cmd04 (exam grade search) in add mode with N28; Cmd06
(Multi Invigilate grade) in add mode. Protection: examiner id protected in change mode
(N51 DSPATR(PR)); grade code protected in change mode or multi mode (N51 / AO 28);
effective date protected in change mode (N51); end date protected when neither 52 nor 51
(N52N51). Teacher number / type / type description / grade number are output-only.

Source: SXM545.RPG lines 492-503 (Cmd01), 505-524 (Cmd03), 526-537 (Cmd04), 539-556
(Cmd06), 558-596 (Cmd24); DSPF SCRN2 lines 87-93 (keys), 116-185 (protection).

### BR-015: Cmd06 -- Multi-Select Grade Codes Into the Work Member (Indicator 28)

Cmd06 calls SXM548 (multi-select grade code program -- NOT staged; behaviour: Unable to
determine from source code) passing a blank flag MEXGRD. When SXM548 returns 'Y': the
grade number is zeroed, the grade code/description cleared, indicator 28 turned ON
(write protect on the grade code), and WXMGDS takes the description DSC,1 (the multi-mode
header text). Otherwise: indicator 28 off, MEXGRD forced 'N', grade fields cleared. In
multi mode (28) the grade code, grade number, and effective/end dates are handled per
BR-017/BR-019: grade codes come from the WRKDPT work member instead of the screen.

Source: SXM545.RPG lines 539-556 (Cmd06 handler); DSPF SCRN2 line 143 (CF04 at N28 51),
line 186 (Cmd 06 label), lines 163-167 (grade code protect at 28).

### BR-016: Cmd24 -- Delete Is Blocked While an Invigilate Schedule Exists (091115 Change)

Delete (change mode): the program scans the schedule-detail header logical SXMSDHL1
(set-equal + read loop on KEYS2 = grade master number + effective date) for rows whose
schedule end date (SXSDTE) falls between the record's effective date (WXISDT) and
QXIEDT -- the 09 Nov 2015 change "if schedule exist not allow to delete" replaced the
original "less than the record end date" condition (old line 09115C*** marker, commented
out) -- AND whose examiner fields SXEEM1/SXEEM2/SXEEM3 include the record's examiner id.
For each such header row it reads the schedule-detail data file SXMSDD (on branch SXSBCH);
when a detail row's grade (SXDGRD) equals the record's grade number, indicator 70 is set
and the scan stops (the ENDSDH tag is commented out; the loop exits via the indicator).
Indicator 70 set: message 13 "Invigilate grade rec not allow to del.Schedule exist."
(indicators 21 22 23), back to SCRN2 -- delete blocked. Indicator 70 clear: the SXMIVG
record is chained on KEYS1 and deleted (DELE), indicator 70 reset, and control returns to
the search screen. No delete audit is written.

Source: SXM545.RPG lines 558-596 (Cmd24 handler; DO conditioned on marker "KYN51" -- reads
as change mode N51; 09115C markers lines 565-566, 584; commented ENDSDH tag line 583).

### BR-017: Add-Mode Validation -- Duplicate and Overlap Guards (Single and Multi)

In add mode (51) on Cmd07, validation runs in order: (1) examiner id -- zero -> message 01;
chain branch resolves name (note: the GETTYP call appears ONLY in the non-YMS branch --
source asymmetry, flagged); other branch -> message 02 (indicators 21). (2) Grade (single
mode only, N28) -- blank -> message 03; SGMGRDL1 chain failure -> message 04 (indicator
22). (3) Effective date -- zero -> message 06; SGM525 -> message 07; DAT506 range ->
indicator 23; convert to YMD (WXISDT). For ALL records: (4) end date -- when non-zero it
must pass SGM525 (message 08, indicator 24) and DAT506 (indicator 24) and convert (WXIEDT);
a non-zero end date earlier than the effective date -> message 10 "End date must be >=
effective date." (indicators 23 24). For NEW records only (51): (5) duplicate guard --
single mode: exact KEYS1 chain on SXMIVG raises message 11 "Examiner invigilate grade rec
already exist.Pls check." (indicators 21 22 23) per the found-branch reading of the Nxx
pattern; then a KEYS4 (examiner + grade) SETLL/READE scan flags message 12 "Examiner
invigilate grade rec clashes with other rec." (indicators 21 22 23) when an existing row's
start date (SXISDT, 0 treated as 99999999) OR end date (SXIEDT, 0 treated as 99999999)
falls within [WXISDT, WXIEDT/new end]. Multi mode (28): the same two guards run per WRKDPT
work row via KEYS3 (examiner + ASNUM + effective date) and KEYS5 (examiner + ASNUM) scans,
messages 11/12 with LEAVE on first clash. After any error, indicators 21/22/23 send
control back to SCRN2.

Source: SXM545.RPG lines 597-626 (id), 628-649 (grade, N28), 651-687 (start date),
690-727 (end date + end>=effective), 729-800 (duplicate + overlap guards; single block
734-762, multi block 765-799).

### BR-018: Change Mode Cmd07 Updates End Date and Audit Only

In change mode (51 off) on Cmd07: the record is re-chained on KEYS1; on the (found) chain,
the end date work value is moved into SXIEDT, the audit is restamped (SXIUDT = WSYSD,
SXIUTI = TIME, SXIUID = INUSR#), and the record is updated (UPDAT RSXMIVG); control then
returns to the search screen (START) regardless of the chain result. The key fields
(examiner id, grade number, effective date) are never changed.

Source: SXM545.RPG lines 806-818 (N51 change block).

### BR-019: Add Cmd07 Writes One Record -- Single Grade, or One Per Work-Member Row

In add mode (51) on Cmd07 after validation: the record buffer is filled (SXIRNM = examiner
id, SXISDT = effective date YMD, SXIEDT = end date YMD, created audit SXICDT/SXICTI/SXICID
= WSYSD/TIME/INUSR#, updated audit SXIUDT/SXIUTI/SXIUID likewise). Single mode (N28):
SXIGNU = WXIGNU and the record is written (WRIT RSXMIVG). Multi mode (28): every WRKDPT
row is read from the beginning and one record is written per row with SXIGNU = ASNUM (the
work row's grade number). After the write(s): INTDTL + CLRFLE clear the screen and the
work member, indicator 28 is turned off, the examiner id/number/name/type are zeroed, and
the program STAYS on SCRN2 (cleared) for the next add -- it does not return to the search
screen.

Source: SXM545.RPG lines 820-852 (add block; multi loop lines 834-842; clear/stay lines
843-851).

### BR-020: No Change Log Is Written

SXM545 calls no change-log utility (no CHG001) -- no log subroutine exists in the source,
and deletes are not logged. The only audit is the record's own created/updated fields.
The reason: Unable to determine from source code.

Source: SXM545.RPG (absence of CHG001/log calls); delete path lines 590-595 (no log).

### BR-021: Teacher Resolution Mirrors Examiner Master Maintenance

Type '1' = YMS student-teacher: chain STCMST on the teacher number, GTTNAM assembles the
name via ARR004 (STFNAM/STLNAM/STONAM -> NAME1, 44 chars -> WXRNAM). Type '0' = non-YMS
teacher: chain SXMTCH, GTNNAM (SXFNAM/SXLNAM/SXONAM). GETTYP translates the type through
TBLF04 table 'SXETTY' into WXETYT. Name resolution repeats at startup, search validation,
GETREC, roll keys, and add validation (the same DO pattern five times).

Source: SXM545.RPG subroutines GTTNAM lines 860-869, GTNNAM lines 885-894, GETTYP lines
909-924; resolution blocks lines 97-108, 131-144, 203-213, 258-267, 296-305, 328-339,
455-467, 607-619.

### BR-022: The Exam Grade Master (SGMGRD via Logical SGMGRDL1) Drives Grade Codes

The grade code (WXMGNM, 8 chars) is chained against the grade-master logical SGMGRDL1
(record rename GRDL1 of SGMGRD) to load: grade description (SXMGDS -> WXMGDS), grade
number (SXMGNU -> WXIGNU), and grade master number (SXMNUM -> WXMNUM). The grade master
number WXMNUM is itself part of KEYS2 (schedule scan) and of the grade display. Grade
code validity (message 04) is therefore "code not in the exam grade master".

Source: SXM545.RPG F-specs lines 22-24 (SGMGRD + SGMGRDL1 rename), lines 223-226,
356-361, 533-536, 637-642; KEYS2 lines 51-53.

### BR-023: WRKDPT -- A Generic Work File Repurposed as the Multi-Grade Basket

WRKDPT (staged as _SUBPROGRAMS\WRKDPT.pf) is physically a vendor/department work file
("Vendor/Dept/Sub Dept as Key", fields ASNUM/IDEPT/ISDEPT/ICLAS/ISCLAS/INUMBR, REF
INVMST). SXM545 uses ONLY its ASNUM field as the list of grade numbers chosen in Cmd06
(SXM548); the CLP isolates each run in a freshly created, per-user member (MBRGET/ADDMBR/
OVRDBF ... ZAPMBR). CLRFLE deletes every WRKDPT row from *LOVAL (used after an add and on
SCRN2 Cmd01). Note: the staged layout shows no explicit grade-code field; the program
reads only ASNUM -- the mapping SXM548 performs: Unable to determine from source code
(SXM548 not staged).

Source: SXM545.RPG lines 29 (F-spec WRKDPT UF K), 55-58 (KEYS3), 64-66 (KEYS5), 766-797
(multi validation), 834-842 (multi write), 898-905 (CLRFLE); _SUBPROGRAMS\WRKDPT.pf
(full 8-line layout); SXM545CL.CLP lines 14-22.

---

## 9. User Stories

### US-001 | Reach the Module From the Menu or From Examiner Maintenance

**As a** School administration user,
**I want to** open the module from the menu (blank start), from Examiner Master
Maintenance Cmd04 (for a chosen examiner), or land here automatically after adding an
examiner,
**so that** I can maintain grades in whichever context I am working.

**Acceptance Criteria**

- Given I launch from the menu, then SXM545CL creates a per-user work member on WRKDPT
  (MBRGET/ADDMBR/OVRDBF), calls SXM545 with examiner 0 / grade 0 (blank start), and wipes
  the member on exit; no SGM580 check exists in the CLP (BR-001).
- Given I arrive from Examiner Master Cmd04, then SXM545C2 passes the examiner id and
  grade number 999999, the examiner is loaded and the search screen opens with that id
  (BR-002).
- Given I arrive right after an examiner add, then SXM540 calls SXM545 directly with the
  new id and grade 0; add mode is set and the module opens ready to add grades (BR-002).
- Given the module opens, then the audit user number is resolved from MENUPRF and the
  screen date from DAT508 (BR-003).

**Business Rules Covered:** BR-001, BR-002, BR-003

### US-002 | Search and Page Through Invigilate Grade Records

**As a** Exam administration user,
**I want to** search for a record by examiner / grade / effective date, via the invigilate
rec search or the exam grade search, or page through the file with the roll keys,
**so that** I can find any examiner-grade-period record.

**Acceptance Criteria**

- Given I press Cmd02, then SXM546 returns examiner id / grade number / start date; the
  grade master supplies the description, and a missing SXMIVG record routes to the DEV500
  warning (message 05 artifact) (BR-005, BR-012).
- Given I press Cmd04, then SXM508 returns a grade code; chaining the grade-master logical
  loads description, grade number, and master number (BR-007, BR-022).
- Given I press Cmd03, then the examiner search (SXM543CL / SXM543 -- not staged) returns
  an id and the teacher name resolves (BR-006, BR-021).
- Given I use Roll Up / Roll Down, then the program pages through SXMIVG (wrapping at the
  ends), resolving examiner name, grade description, and effective date for the landed
  record (BR-010).
- Given I press Enter, then the id (01/02), grade (03/04), and effective date (06/07) are
  validated and the exact record must exist (message 09) before Cmd07 proceeds (BR-011).

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-007, BR-010, BR-011, BR-021, BR-022

### US-003 | Add a Single Invigilate Grade Record

**As a** Exam administration user,
**I want to** add one grade record for an examiner with an effective date and optional end
date,
**so that** the examiner becomes eligible to invigilate that grade from that date.

**Acceptance Criteria**

- Given I press Cmd09, then add mode is set and the detail fields cleared (BR-009).
- Given my entry, then the examiner id must exist (01/02), the grade code must exist in
  the grade master (03/04), the effective date must be non-zero, valid DDMMYYYY (07), and
  in range (06/DAT506); a non-zero end date must be valid (08) and not earlier than the
  effective date (10) (BR-017).
- Given a matching record already exists, then message 11 blocks the add; given any
  existing record for the same examiner+grade overlaps my date window (an open end date
  counting as 99999999), then message 12 blocks the add (BR-017).
- Given all checks pass, then the record is written with full created/updated audit, the
  screen and work member are cleared, and the program STAYS on the cleared add screen for
  the next entry (BR-019). No change log is written (BR-020).

**Business Rules Covered:** BR-009, BR-017, BR-019, BR-020

### US-004 | Add Multiple Grade Records at Once (Multi-Invigilate Grade)

**As a** Exam administration user,
**I want to** select several grade codes at once (Cmd06) and write one record per selected
grade in a single Accept,
**so that** I can qualify an examiner for a whole grade band efficiently.

**Acceptance Criteria**

- Given I press Cmd06 in add mode, then SXM548 stages the selected grade codes in my
  per-user WRKDPT member; on 'Y' return the grade-code field is write-protected (indicator
  28) and shows the multi-mode header text (BR-015, BR-023).
- Given multi mode, then the duplicate (11) and overlap (12) guards run per work row
  before anything is written (BR-017).
- Given the guards pass, then one SXMIVG record is written per WRKDPT row (grade number =
  the row's ASNUM), the work member is cleared, and the add screen resets (BR-019).
- How SXM548 populates the work member: Unable to determine from source code (program not
  staged; only the ASNUM field is read).

**Business Rules Covered:** BR-015, BR-017, BR-019, BR-023

### US-005 | Change an Existing Record's End Date

**As a** Exam administration user,
**I want to** extend or close an examiner's grade eligibility by changing the end date,
**so that** eligibility periods stay accurate.

**Acceptance Criteria**

- Given a record opened in change mode, then the key fields are protected; the end date is
  editable only when indicator 52 is on (record end date 0 or >= system date) (BR-013,
  BR-014).
- Given I press Cmd07, then the end date is validated (08, 10) and the record is updated
  with the updated audit stamp only; the key (examiner id, grade number, effective date)
  is immutable; the search screen redisplays (BR-018).

**Business Rules Covered:** BR-013, BR-014, BR-017, BR-018, BR-020

### US-006 | Delete a Record Only When No Schedule Uses It

**As a** Exam administration user,
**I want to** delete a grade record (Cmd24),
**so that** obsolete eligibility is removed -- but never while an invigilate schedule still
references it.

**Acceptance Criteria**

- Given I press Cmd24 (change mode), then the program scans the schedule header logical
  (SXMSDHL1) and detail file (SXMSDD) for schedule rows whose end date falls in the
  record's window and whose examiner fields 1/2/3 include the examiner; a detail grade
  matching the record's grade blocks the delete (message 13) (BR-016).
- Given no schedule match, then the record is deleted and the search screen redisplays; no
  delete audit is written (BR-016, BR-020).
- The 09 Nov 2015 change replaced the original end-date comparison with the QXIEDT
  (open-ended = 99999999) bound -- the old condition remains commented out in source.

**Business Rules Covered:** BR-013, BR-016, BR-020

### US-007 | Print and Exit

**As a** Exam administration user,
**I want to** print the listing (Cmd05) and exit at any time (Cmd01),
**so that** I can keep paper records and leave cleanly.

**Acceptance Criteria**

- Given I press Cmd05, then SXM551CL is called; layout: Unable to determine from source
  code (BR-008).
- Given I press Cmd01 on SCRN2, then the screen is cleared, the work member wiped (CLRFLE),
  and the search screen redisplays; on SCRN1 the program ends (BR-014).
- Given I exit via the menu-launched controller, then the CLP deletes the overlay and
  zeroes the work member (ZAPMBR) (BR-001).

**Business Rules Covered:** BR-001, BR-008, BR-014

---

## 9A. Embedded ERD (Business View)

> **Module:** Examiner Invigilate Grade Maintenance (SXM545CL / SXM545C2 / SXM545)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SXMIVG, SGMGRD, STCMST, SXMTCH, SXMENR, WRKDPT, SXMSDHL1, SXMSDD, MENUPRF, MENUCTL, SCHUSR
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

Eleven database entities are touched. There is NO change-log file. The central entity is
the **Invigilate Grade Record** (SXMIVG -- the maintained file), keyed by Examiner Id +
Grade Number + Effective Date (KEYS1), with an optional End Date (0 = open-ended). Each
record's grade code resolves against the **Exam Grade Master** (SGMGRD via logical
SGMGRDL1), which supplies the grade number and description. The record's examiner resolves
against the **Examiner** (SXMENR), which in turn links to a **Teacher Person** (STCMST
type '1' or SXMTCH type '0'). The **Multi-Grade Basket** (WRKDPT -- a generic per-user
work member) stages grade numbers selected in Cmd06; the multi-add writes one record per
basket row. The **Invigilate Schedule** entities (header logical SXMSDHL1 + detail file
SXMSDD) guard deletion: a schedule row referencing the examiner/grade/period blocks
Cmd24. MENUPRF supplies the audit user number; SCHUSR resolves the updated-by name;
MENUCTL provides screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Invigilate Grade Record | SXMIVG | SCSRC | Examiner Id + Grade Number + Effective Date | Central -- add / update / delete |
| Exam Grade Master | SGMGRD (logical SGMGRDL1) | SCSRC (definitions not staged) | Grade Number / Grade Code | Grade code -> description, grade number, master number |
| Examiner | SXMENR | SCSRC (definition not staged) | Examiner Id | Teacher number + type for name resolution |
| YMS Student-Teacher Master | STCMST | SCSRC | Teacher Number | Type '1' teacher name source (ARR004) |
| Non-YMS Teacher Master | SXMTCH | SCSRC | Teacher Number | Type '0' teacher name source (ARR004) |
| Multi-Grade Basket | WRKDPT | SCSRC (staged in _SUBPROGRAMS) | ASNUM (per-user member) | Cmd06 grade-code staging; one SXMIVG write per row |
| Invigilate Schedule Header | SXMSDHL1 | SCSRC (definition not staged) | Grade master number + effective date (KEYS2) | Delete guard: schedule end date window + examiner fields 1/2/3 |
| Invigilate Schedule Detail | SXMSDD | SCSRC (definition not staged) | Branch SXSBCH | Delete guard: detail grade (SXDGRD) match |
| Menu User Profile Master | MENUPRF | SCSRC | System user ID | MENUSR -> INUSR# audit user number |
| School User Master | SCHUSR | SCSRC | User number | Updated-by name (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header/footer text |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names).

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INVIGILATE_GRADE_RECORD {
        numeric ExaminerIdKey
        numeric GradeNumberKey
        numeric EffectiveDateKey
        numeric EndDate
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumberKey
        string GradeCode
        string GradeDescription
    }
    EXAMINER {
        numeric ExaminerIdKey
        numeric TeacherNumber
        string TeacherType
    }
    YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
    }
    NON_YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
    }
    MULTI_GRADE_BASKET {
        numeric GradeNumber
        string DeptKeyParts
    }
    SCHEDULE_HEADER {
        numeric GradeMasterNumber
        numeric ScheduleEffectiveDate
        numeric ScheduleEndDate
        string ExaminerField1
        string ExaminerField2
        string ExaminerField3
    }
    SCHEDULE_DETAIL {
        string ScheduleBranch
        numeric DetailGrade
    }
    MENU_USER_PROFILE {
        string SystemUserID PK
        numeric MenuUserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    INVIGILATE_GRADE_RECORD }o--|| EXAM_GRADE_MASTER : "grade code resolves via"
    INVIGILATE_GRADE_RECORD }o--|| EXAMINER : "examiner"
    EXAMINER }o--o| YMS_TEACHER : "type 1 teacher"
    EXAMINER }o--o| NON_YMS_TEACHER : "type 0 teacher"
    MULTI_GRADE_BASKET ||--o{ INVIGILATE_GRADE_RECORD : "multi add writes one per row"
    SCHEDULE_HEADER ||--o{ SCHEDULE_DETAIL : "branch"
    SCHEDULE_HEADER ||--o{ INVIGILATE_GRADE_RECORD : "window blocks delete"
    SCHEDULE_DETAIL }o--o| INVIGILATE_GRADE_RECORD : "grade match blocks delete"
    INVIGILATE_GRADE_RECORD }o--o| MENU_USER_PROFILE : "audit user from"
    INVIGILATE_GRADE_RECORD }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ INVIGILATE_GRADE_RECORD : "screen header for"
```

> **Rendering note:** INVIGILATE_GRADE_RECORD is keyed by the three-part business key
> (Examiner Id + Grade Number + Effective Date); End Date 0 means open-ended (treated as
> 99999999 in the overlap and delete-guard windows). EXAM_GRADE_MASTER is reached via its
> logical on grade code. The schedule entities' remaining fields are not provable from this
> module (definitions not staged). No change-log entity exists for this module.

### 9A.3 Entity Definitions

#### 9A.3.1 Invigilate Grade Record (SXMIVG)

**Purpose:** The central maintained store: one record per examiner id + grade number +
effective date. Add / update (end date + audit) / delete; the only file written or deleted
directly by this module. Opened UF (updatable), keyed.

> **Gap:** the SXMIVG file source is not staged. Fields below are provable from SXM545.RPG
> usage only; full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id | SXIRNM | Numeric 8,0 | Key part 1 (KEYS1) | Must exist in SXMENR |
| Grade Number | SXIGNU | Numeric 6,0 | Key part 2 (KEYS1) | From the grade master (SXMGNU) |
| Effective Date | SXISDT | Numeric 8,0 (YMD) | Key part 3 (KEYS1) | Entered DDMMYYYY; immutable after add |
| End Date | SXIEDT | Numeric 8,0 (YMD) | -- | 0 = open-ended; changeable in change mode when indicator 52 on |
| Created Date | SXICDT | Numeric 8,0 (YMD) | -- | WSYSD at add |
| Created Time | SXICTI | Numeric 6,0 | -- | TIME at add |
| Created By | SXICID | Numeric 5,0 | -- | INUSR# at add |
| Updated Date | SXIUDT | Numeric 8,0 (YMD) | -- | WSYSD at add and every change |
| Updated Time | SXIUTI | Numeric 6,0 | -- | TIME at add and every change |
| Updated By | SXIUID | Numeric 5,0 | -- | INUSR# at add and every change; resolved to a name via SCHUSR for display |

#### 9A.3.2 Exam Grade Master (SGMGRD via logical SGMGRDL1)

**Purpose:** Register of exam grades. Read-only. Chained on the grade CODE (logical
SGMGRDL1, record rename GRDL1) or the grade NUMBER (SGMGRD) to resolve description, grade
number, and master number.

> **Gap:** neither definition is staged. Fields below provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | (chain key on SGMGRDL1) | Character 8 | PK (inferred) | WXMGNM from the screen / SXM508 |
| Grade Description | SXMGDS | Character 40 | -- | Displayed on both screens |
| Grade Number | SXMGNU | Numeric 6,0 | -- | Becomes WXIGNU (SXMIVG key part 2) |
| Grade Master Number | SXMNUM | Numeric 5,0 | -- | Displayed; part of KEYS2 (schedule scan) |

#### 9A.3.3 Examiner (SXMENR)

**Purpose:** Examiner master (maintained by S464/SXM540). Read-only here: chained on the
examiner id to resolve the teacher number and type for name display.

> **Gap:** definition not staged (see S464 ERD for the SXM540-side view).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id | (chain key) | Numeric 8,0 | PK (inferred) | SXRNUM |
| Teacher Number | SXRTNU | Numeric 5,0 | -- | Joins STCMST (type '1') or SXMTCH (type '0') |
| Teacher Type | SXETTY | Character 1 | -- | '1' = YMS, '0' = non-YMS |

#### 9A.3.4 YMS Student-Teacher Master (STCMST) / Non-YMS Teacher Master (SXMTCH)

**Purpose:** Teacher registers. Read-only. Name parts feed ARR004 (44-char assembled name
-> WXRNAM).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Teacher Number | (chain key) | Numeric 5,0 | PK (inferred) |
| Name Parts 1-3 | STFNAM/STLNAM/STONAM or SXFNAM/SXLNAM/SXONAM | Character -- | ARR004 assembly parts |

#### 9A.3.5 Multi-Grade Basket (WRKDPT)

**Purpose:** Generic per-user work file ("Vendor/Dept/Sub Dept as Key", REF INVMST),
isolated per run by the CLP (MBRGET/ADDMBR/OVRDBF ... ZAPMBR). SXM545 uses ONLY the ASNUM
field as the list of grade numbers chosen in Cmd06 (SXM548). CLRFLE deletes all rows from
*LOVAL after an add and on SCRN2 Cmd01.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number (as staged: vendor no.) | ASNUM | Numeric 5,0 | Key part 1 | Read by KEYS3/KEYS5 and the multi-add write loop |
| Dept / Sub Dept / Class parts | IDEPT, ISDEPT, ICLAS, ISCLAS, INUMBR | -- | Key parts 2-6 | Not used by SXM545 |

#### 9A.3.6 Invigilate Schedule Header (SXMSDHL1) and Detail (SXMSDD)

**Purpose:** The invigilate schedule. Read-only here -- the delete guard. The header
logical SXMSDHL1 is scanned (SETLL/READE on KEYS2 = grade master number + effective date)
for rows whose schedule end date (SXSDTE) falls within the record's window
[WXISDT, QXIEDT] and whose examiner fields (SXEEM1/SXEEM2/SXEEM3) include the examiner id;
the detail file SXMSDD is then read (branch SXSBCH) for a grade (SXDGRD) match.

> **Gap:** neither definition is staged; fields below provable from the delete-guard usage
> only. The schedule's own maintenance module is out of this batch.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Grade Master Number | (KEYS2 part 1, from WXMNUM) | Numeric 5,0 | Scan key |
| Schedule Effective Date | (KEYS2 part 2, from WXISDT) | Numeric 8,0 | Scan key |
| Schedule End Date | SXSDTE | Numeric 8,0 | Must fall in [WXISDT, QXIEDT] to block delete |
| Examiner Fields 1/2/3 | SXEEM1, SXEEM2, SXEEM3 | -- | Any may equal the record's examiner id |
| Schedule Branch | SXSBCH | -- | SETLL/READE branch into SXMSDD |
| Detail Grade | SXDGRD | Numeric -- | Match against WXIGNU blocks delete |

#### 9A.3.7 Menu User Profile Master (MENUPRF), School User Master (SCHUSR), System Control (MENUCTL)

| Entity | Physical File | Purpose |
|---|---|---|
| Menu User Profile | MENUPRF (staged in _SUBPROGRAMS) | USERID -> MENUSR = INUSR# audit stamp |
| School User | SCHUSR (staged in _SUBPROGRAMS) | SXIUID -> SCHNAM display (best effort) |
| System Control | MENUCTL (CTLSRC) | CTLCTR / CTLSCR screen text (chain key 1) |

### 9A.4 Relationship Descriptions

All relationships are **application-enforced only** -- no database-level foreign keys.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Invigilate Grade Record | Exam Grade Master | SXMIVG -> SGMGRD/SGMGRDL1 | Many-to-one, read-only | Confirmed | Grade code/number resolves description + master number; unknown code -> message 04. |
| R-002 | Invigilate Grade Record | Examiner | SXMIVG -> SXMENR | Many-to-one, read-only | Confirmed | Examiner must exist (messages 01/02); supplies teacher number/type. |
| R-003 | Examiner | YMS / Non-YMS Teacher | SXMENR -> STCMST / SXMTCH | Many-to-one, read-only, by type | Confirmed | Name resolution only (ARR004); no writes. |
| R-004 | Invigilate Grade Record | Invigilate Grade Record (self) | SXMIVG KEYS4/KEYS5 scans | Overlap guard | Confirmed | Add blocked (message 12) when an existing row for the same examiner+grade overlaps [effective, end]; open end dates count as 99999999. |
| R-005 | Multi-Grade Basket | Invigilate Grade Record | WRKDPT -> SXMIVG | One write per basket row | Confirmed | Multi-add (Cmd06/Cmd07) writes one record per ASNUM row. |
| R-006 | Invigilate Grade Record | Invigilate Schedule | SXMIVG -> SXMSDHL1/SXMSDD | Many-to-many guard, read-only | Confirmed | Delete blocked (message 13) when a schedule header window contains the record's window and an examiner field matches and a detail grade matches. |
| R-007 | Invigilate Grade Record | Menu User Profile Master | SXMIVG -> MENUPRF | Many-to-one, read-only | Confirmed | Audit user number. |
| R-008 | Invigilate Grade Record | School User Master | SXMIVG -> SCHUSR | Many-to-one, read-only, best effort | Confirmed | Updated-by name display. |
| R-009 | Invigilate Grade Record | System Control | SXMIVG -> MENUCTL | n/a (screen header) | Confirmed | Screen text; no writes. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Three-part business key | Examiner Id + Grade Number + Effective Date (KEYS1). The effective date is immutable after add; only the end date and audit change. |
| Open-ended end date | SXIEDT = 0 means open; treated as 99999999 in the overlap guard (R-004) and the delete-guard window (QXIEDT, indicator 52). |
| Overlap guard | New window [effective, end] must not intersect any existing window for the same examiner+grade -- checked on both start date and end date of existing rows (message 12). |
| Delete guard window | QXIEDT = 99999999 when the record end date is 0 or >= system date, else 0 (window collapses, delete allowed) -- the 09 Nov 2015 change; the old "less than record end date" condition is commented out. |
| Per-user work member | WRKDPT is a generic vendor/department file repurposed via a per-run member; only ASNUM is read. CLRFLE/ZAPMBR guarantee isolation. |
| Entry parameter protocol | (id, 0) = add entry from SXM540 post-add; (id, 999999) = SXM540 Cmd04 view entry via SXM545C2; (0 or 99999999, *) = blank menu start. |
| No change log | No CHG001 calls; audit limited to the record's created/updated fields; deletes unlogged. |
| Indicator polarity anomaly | Chain/READE result indicators are systematically used with Nxx conditioning where comments require the found branch -- flagged for live verification (see BR wiki preamble). |

---

## 10. Validation Rules

| # | Rule | Message | Indicator |
|---|---|---|---|
| 1 | Examiner id must be entered / valid | 01 / 02 | 21 |
| 2 | Exam grade must be entered / valid (grade master) | 03 / 04 | 22 |
| 3 | Effective date non-zero / DDMMYYYY / year range | 06 / 07 / (DAT506 text) | 23 |
| 4 | Exact record must exist (search Enter) | 09 | 21 22 23 |
| 5 | End date DDMMYYYY / year range | 08 / (DAT506 text) | 24 |
| 6 | End date >= effective date | 10 | 23 24 |
| 7 | Exact duplicate record rejected (add) | 11 | 21 22 23 |
| 8 | Date-window overlap rejected (add; single + per basket row) | 12 | 21 22 23 |
| 9 | Delete blocked while invigilate schedule matches | 13 | 21 22 23 |
| 10 | Missing record at GETREC fallback | 05 (DEV500 warning; names "event code") | -- |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| KEYS1-KEYS5 | KLISTs | SXMIVG exact key; schedule scan key; basket keys |
| ERR | Table | 13 error message texts (01-13) |
| QXIEDT | Value | Delete-guard upper bound: 99999999 when end date 0 or >= system date, else 0 |
| Indicator 51 / 28 / 52 / 70 | Indicators | Add mode / multi mode / open-end-date display+edit / schedule-found |
| WSYSD / TTIME / INUSR# | Values | System date / time / audit user number |
| VX* / WX* | Values | Screen-formatted / stored-form work fields |
| MEXGRD | Value | SXM548 multi-select return flag ('Y' = selections staged) |

---

## 12. Database Analysis

### 12.1 SXMIVG -- Examiner Invigilate Grade (maintained)

Opened UF (updatable), keyed. Operations: CHAIN (exact key -- search validation, GETREC,
delete, change update), SETLL/READ/READPS (rolls), SETLL/READE (overlap scans KEYS4/KEYS5),
WRIT (single + per-basket-row add), UPDAT (change -- end date + audit), DELE (Cmd24 after
guard). Key: examiner id + grade number + effective date. Full layout: Unable to determine
from source code (file source not staged); provable fields in 9A.3.1.

### 12.2 SGMGRD / SGMGRDL1 -- Exam Grade Master (read-only)

Chained on grade code (logical, rename GRDL1) or grade number: description, grade number,
master number. Full layout: Unable to determine from source code.

### 12.3 SXMENR / STCMST / SXMTCH (read-only)

Examiner + teacher registers for name/type display (same resolution as S464). Definitions
not staged (SXMENR/SXMTCH); STCMST reference copy in the SST930 folder.

### 12.4 WRKDPT -- Multi-Grade Basket (read + delete)

UF, keyed; per-user member via OVRDBF. READ loop (multi validation + multi write),
SETLL *LOVAL + DELE (CLRFLE). Staged layout: ASNUM key + dept/class parts (unused).

### 12.5 SXMSDHL1 / SXMSDD -- Invigilate Schedule (read-only guard)

SETLL/READE scan of the header logical on KEYS2; branch read of the detail file.
Definitions not staged.

### 12.6 MENUPRF / SCHUSR / MENUCTL (read-only)

MENUPRF: USERID -> INUSR#. SCHUSR: SXIUID -> SCHNAM (best effort). MENUCTL: screen text.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INVIGILATE_GRADE_RECORD {
        numeric ExaminerIdKey
        numeric GradeNumberKey
        numeric EffectiveDateKey
        numeric EndDate
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumberKey
        string GradeCode
        string GradeDescription
    }
    EXAMINER {
        numeric ExaminerIdKey
        numeric TeacherNumber
        string TeacherType
    }
    YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
    }
    NON_YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
    }
    MULTI_GRADE_BASKET {
        numeric GradeNumber
        string DeptKeyParts
    }
    SCHEDULE_HEADER {
        numeric GradeMasterNumber
        numeric ScheduleEffectiveDate
        numeric ScheduleEndDate
        string ExaminerField1
        string ExaminerField2
        string ExaminerField3
    }
    SCHEDULE_DETAIL {
        string ScheduleBranch
        numeric DetailGrade
    }
    MENU_USER_PROFILE {
        string SystemUserID PK
        numeric MenuUserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    INVIGILATE_GRADE_RECORD }o--|| EXAM_GRADE_MASTER : "grade code resolves via"
    INVIGILATE_GRADE_RECORD }o--|| EXAMINER : "examiner"
    EXAMINER }o--o| YMS_TEACHER : "type 1 teacher"
    EXAMINER }o--o| NON_YMS_TEACHER : "type 0 teacher"
    MULTI_GRADE_BASKET ||--o{ INVIGILATE_GRADE_RECORD : "multi add writes one per row"
    SCHEDULE_HEADER ||--o{ SCHEDULE_DETAIL : "branch"
    SCHEDULE_HEADER ||--o{ INVIGILATE_GRADE_RECORD : "window blocks delete"
    SCHEDULE_DETAIL }o--o| INVIGILATE_GRADE_RECORD : "grade match blocks delete"
    INVIGILATE_GRADE_RECORD }o--o| MENU_USER_PROFILE : "audit user from"
    INVIGILATE_GRADE_RECORD }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ INVIGILATE_GRADE_RECORD : "screen header for"
```

---

## 13. Data Flow

1. Menu -> SXM545CL (0,0) or SXM540 Cmd04 -> SXM545C2 (id,999999) or SXM540 post-add ->
   SXM545 (id,0); both CLPs wrap the call in a per-user WRKDPT member.
2. Job user ID -> MENUPRF -> INUSR# (audit stamp).
3. Grade code -> SGMGRDL1 -> description + grade number + master number.
4. Examiner id -> SXMENR -> teacher # + type -> STCMST/SXMTCH -> ARR004 name.
5. Cmd06: SXM548 -> WRKDPT (ASNUM rows). Cmd07 add: WRKDPT rows -> SXMIVG WRIT loop.
6. Validated screen entry -> SXMIVG WRIT/UPDAT/DELE with audit stamp.
7. Cmd24: SXMIVG -> SXMSDHL1/SXMSDD scan -> block (13) or DELE.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search Screen ('SXM545-1')

Title "Examiner Invigilate Grade Maintenance". Fields: examiner id (input, 8Y0, EDTCDE(4)),
examiner name (output, 40A), invigilate grade code (input, 8A), grade description (output,
40A), effective date (input, 8Y0 DMY). Error field row 19. Keys: Cmd01 Return, Cmd02
Invigilate Rec, Cmd03 Examiner, Cmd04 Exam Grade, Cmd05 Print, Cmd07 Accept, Cmd09 Add
Rec, "Roll keys to Page".

### 14.2 SCRN2 -- Maintenance Screen ('SXM545-2')

Fields: examiner id (input; protected N51), examiner name (output), teacher number/type/
type description (output), invigilate grade code (input; protected N51 or 28), grade
number (output), effective date (input; protected N51), end date (input; protected N52N51),
Last Updated By / Date rows (output, N51 only). Error field row 20. Keys: Cmd01 Return,
Cmd07 Accept (51 or 52), Cmd24 Delete (N51), Cmd03 Examiner (51), Cmd04 Exam Grade (N28 51),
Cmd06 Multi Invigilate grade (51).

---

## 15. Reports

No report is produced by SXM545 itself. Cmd05 calls SXM551CL (not staged). Layout:
Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Purpose | Availability |
|---|---|---|
| MBRGET | Unique work-member name (CLPs) | Not found (library UNKNOWN) |
| ADDMBR | Create WRKDPT member (CLPs) | Not found (library UNKNOWN) |
| ZAPMBR | Wipe WRKDPT member (CLPs) | Not found (library UNKNOWN) |
| DAT508 | Screen date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DAT506 | Date year-range validation | Available (staged in _SUBPROGRAMS) |
| SGM525 | DDMMYYYY format validation | Available (staged in _SUBPROGRAMS) |
| SXM546 | Invigilate rec search (SCRN1 Cmd02) | Available (staged, SXM546 folder) |
| SXM543CL | Examiner search (SCRN1 Cmd03) | Not found |
| SXM543 | Examiner search (SCRN2 Cmd03) | Not found |
| SXM508 | Exam grade search (Cmd04) | Available (staged, SXM508 folder) |
| SXM551CL | Print (Cmd05) | Not found |
| SXM548 | Multi-select grade codes (Cmd06) | Not found |
| ARR004 | Name assembly | Available (staged in _SUBPROGRAMS) |
| TBLF04 | Value translation ('SXETTY') | Available (MMSRC; staged in _SUBPROGRAMS) |
| DEV500 | Warning popup (GETREC fallback) | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

| File | Records | Notes |
|---|---|---|
| SXM545FM | SCRN1, SCRN2 | REF(*LIBL/TBLBYR); ROLLUP/ROLLLDOWN on SCRN1 |

---

## 17. Error Handling

Validation failures write ERR-table messages into the screen ERROR field and set field-
highlight indicators (21-24); the screen redisplays. The DAT506 year-range failure writes
its own text into the ERROR field. The GETREC fallback path uses DEV500 for a warning
popup with a key-driven exit/retry loop. No MONMSG handlers are coded in the RPG; file
errors would surface as job errors -- Unable to determine from source code beyond the
absence of handlers.

---

## 18. Security

No authority check in either CLP and none inside SXM545. Access control relies on the
calling menu and IBM i object authority. The audit user number is resolved inside the
program from MENUPRF by job user ID. Note: the SXM540 Cmd04 entry inherits SXM540's SGM580
check; the menu entry does not perform one at this level.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu] --> CLP1[SXM545CL]
    S540[SXM540 Cmd04 module S464] --> CLP2[SXM545C2]
    CLP1 --> MB[MBRGET ADDMBR OVRDBF]
    CLP2 --> MB
    CLP1 --> RPG[SXM545]
    CLP2 --> RPG
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
    RPG --> D506[DAT506]
    RPG --> G525[SGM525]
    RPG --> S546[SXM546 invigilate rec search]
    RPG --> S543CL[SXM543CL examiner search - Not found]
    RPG --> S543[SXM543 examiner search SCRN2 - Not found]
    RPG --> S508[SXM508 exam grade search]
    RPG --> S551[SXM551CL print - Not found]
    RPG --> S548[SXM548 multi select - Not found]
    RPG --> ARR[ARR004 name assembly]
    RPG --> T04[TBLF04]
    RPG --> D500[DEV500 warning popup]
    RPG --> ZA[ZAPMBR on exit via CLP]
```

### Hierarchy Table

| Level | Program | Role |
|---|---|---|
| 1 | SXM545CL / SXM545C2 | Controllers -- work member + call + cleanup |
| 2 | SXM545 | Main RPG |
| 3 | DAT508, DAT507, DAT506, SGM525, SXM546, SXM543CL, SXM543, SXM508, SXM551CL, SXM548, ARR004, TBLF04, DEV500 | Callees |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM545CL and SXM545C2] --> RPG[SXM545]
    DSPF[SXM545FM] --> RPG
    RPG --> F1[(SXMIVG invigilate grades)]
    RPG --> F2[(SGMGRD and SGMGRDL1 grade master)]
    RPG --> F3[(SXMENR examiners)]
    RPG --> F4[(STCMST YMS teachers)]
    RPG --> F5[(SXMTCH non-YMS teachers)]
    RPG --> F6[(WRKDPT work basket)]
    RPG --> F7[(SXMSDHL1 and SXMSDD schedules)]
    RPG --> F8[(MENUPRF and SCHUSR and MENUCTL)]
```

---

## 21. Logical Architecture

Presentation layer: SXM545FM (two screens, indicator-conditioned keys). Application layer:
SXM545 (START/SCR01/GETREC/RETRY/SCR02 tags, subroutines GTTNAM/INTDTL/GTNNAM/CLRFLE/
GETTYP, ERR table, five key lists). Data layer: SXMIVG (read/write/delete), SGMGRD/
SGMGRDL1, SXMENR, STCMST/SXMTCH, WRKDPT (read/delete), SXMSDHL1/SXMSDD, MENUPRF/SCHUSR/
MENUCTL (read-only). Utility layer: DAT508, DAT507, DAT506, SGM525, ARR004, TBLF04,
DEV500. Search/print/multi delegation: SXM546, SXM543CL, SXM543, SXM508, SXM551CL,
SXM548. Work-member isolation: MBRGET/ADDMBR/ZAPMBR in the controllers. No authority layer
in this module.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1_process_flow.jpg | Process Flow | Section 5.2 |
| fig2_component_graph.jpg | Component Dependency | Section 20 |
| fig3_call_hierarchy.jpg | Call Hierarchy | Section 19 |
| fig4_erd.jpg | ERD | Sections 9A.2, 12.7 |

---

## 23. Technical Observations

### 23.1 Code Complexity

The teacher-name resolution DO block is duplicated eight times (startup, Cmd03, rolls x2,
search validation, GETREC, add validation, SCRN2 Cmd03). The single/multi overlap-guard
blocks (lines 734-762 vs 765-799) are near-duplicates differing only in the key list
(KEYS4 vs KEYS5/KEYS3) and the LEAVE. The delete guard nests two read loops with three
examiner-field comparisons.

### 23.2 Notable Patterns

- Indicators: 51 add mode, 28 multi mode, 52 open-end-date (display/edit/Cmd07), 70
  schedule-found.
- Entry parameter protocol encodes the caller's intent: (id,0) post-add, (id,999999)
  Cmd04, (0/99999999) menu.
- WRKDPT is repurposed from a vendor/department work file; only ASNUM is read.
- Open-ended dates use the 99999999 sentinel in guards, 0 in storage.
- Add stays on the cleared SCRN2 (batch-entry pattern); change returns to the search
  screen.

### 23.3 Missing Documentation

No header notes on the entry parameter protocol beyond the two inline comments; SXMIVG /
SGMGRD / SXMSDHL1 / SXMSDD / SXMENR / SXMTCH definitions and SXM543CL / SXM543 / SXM551CL /
SXM548 are not staged. The TBLBYR reference on the DSPF is unexplained (same as siblings).

### 23.4 Commented-out / Removed Code and Latent Defects

- **Indicator polarity anomaly (systematic):** chain/READE result indicators are used with
  Nxx (not-found) conditioning where the comments and business sense require the found
  branch -- e.g. line 449 "N99 DO" under "If rec was found, then"; lines 181-183 (grade
  master copy on N97), 223-226 (SGMGRDL1 copy on N99), 407-411 (record-exists message 09
  on 99), 485-486 (SCHUSR name on N96), 591-592 (DELE on N99), 735-736 and 769-772
  (duplicate message 11 on N99). Under standard RPG semantics these branches read
  inverted; under the comment-intent they read correct. Flagged for verification against
  the live source; NOT corrected in this documentation.
- Commented-out code: line 566 (old delete-guard condition "SXSDTE ANDLESXIEDT",
  09115C*** marker, replaced 09 Nov 2015); line 583 (ENDSDH tag); lines 448/452 (QXIEDT
  init/set carry 09115C markers). Noted per Fixed-Format rules, not ignored.
- Latent defect: message 05 names "event code" -- copy/paste artifact from another module.
- Latent defect: Cmd09 handler comment reads "CMD 05".
- Source asymmetry: GETTYP runs only in the non-YMS branch of the add-validation name
  resolution (line 617); the YMS branch lacks it.
- DO conditioning markers "KI" (Cmd09), "KDN28" (Cmd04), "KYN51" (Cmd24) read as
  sequence/conditioning artifacts; interpreted with the DSPF key conditioning.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SXMIVG | UF (read/write/delete) | Not found (definition not staged; usage from SXM545.RPG) |
| SGMGRD / SGMGRDL1 | IF (chain) | Not found (definitions not staged) |
| SXMENR | IF (chain) | Not found (definition not staged) |
| STCMST | IF (chain) | Available (reference copy staged in SST930 folder) |
| SXMTCH | IF (chain) | Not found (definition not staged) |
| WRKDPT | UF (read/delete, per-user member) | Available (staged as WRKDPT.pf in _SUBPROGRAMS) |
| SXMSDHL1 | IF (SETLL/READE) | Not found (definition not staged) |
| SXMSDD | IF (SETLL/READE) | Not found (definition not staged) |
| MENUPRF | IF (chain) | Available (staged as MENUPRF.pf in _SUBPROGRAMS) |
| SCHUSR | IF (chain) | Available (staged as SCHUSR.pf in _SUBPROGRAMS) |
| MENUCTL | IF (chain key 1) | Available (CTLSRC) |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM545CL | Available (staged, this folder) |
| SXM545C2 | Available (staged, this folder) |
| SXM545 | Available (staged, this folder) |
| SXM545FM | Available (staged, this folder) |
| SXM546 | Available (staged, SXM546 folder) |
| SXM508 | Available (staged, SXM508 folder) |
| SXM543CL | Not found |
| SXM543 | Not found |
| SXM551CL | Not found |
| SXM548 | Not found |
| DAT508 | Available (staged in _SUBPROGRAMS) |
| DAT507 | Available (CTLSRC) |
| DAT506 | Available (staged in _SUBPROGRAMS) |
| SGM525 | Available (staged in _SUBPROGRAMS) |
| ARR004 | Available (staged in _SUBPROGRAMS) |
| TBLF04 | Available (MMSRC; staged in _SUBPROGRAMS) |
| DEV500 | Available (staged in _SUBPROGRAMS) |
| MBRGET / ADDMBR / ZAPMBR | Not found (library UNKNOWN per dependency rule) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM545FM | Available (staged, this folder) |

### A.4 Printer Files

None used directly by SXM545 (printing delegated to SXM551CL).

### A.5 Summary

11 database entities touched (1 written/deleted directly: SXMIVG; 1 work file: WRKDPT),
17 callee programs (7 Not found: SXM543CL, SXM543, SXM551CL, SXM548, MBRGET, ADDMBR,
ZAPMBR), 1 display file, 0 printer files, no change-log dependency.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM545CL.CLP | 23 | 01_SOURCE_FILE\SXM545_Examiner_Invigilate_Grade_Maint\SXM545CL.CLP |
| SXM545C2.CLP | 22 | 01_SOURCE_FILE\SXM545_Examiner_Invigilate_Grade_Maint\SXM545C2.CLP |
| SXM545.RPG | 941 | 01_SOURCE_FILE\SXM545_Examiner_Invigilate_Grade_Maint\SXM545.RPG |
| SXM545FM.DSPF | 187 | 01_SOURCE_FILE\SXM545_Examiner_Invigilate_Grade_Maint\SXM545FM.DSPF |
| WRKDPT.pf | 8 | 01_SOURCE_FILE\_SUBPROGRAMS\WRKDPT.pf |

Full text in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source |
| 2.0 | December 2026 | Business View v2; section 9A embedded ERD added |

---

## Appendix D: Program Call Matrix

### D.1 SXM545CL (4 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| MBRGET | Work-member name | Not found |
| ADDMBR | Create WRKDPT member | Not found |
| SXM545 | Main program, PARM(&EXMR=0 &GRD=0) | This folder |
| ZAPMBR | Wipe work member | Not found |

### D.2 SXM545C2 (4 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| MBRGET | Work-member name | Not found |
| ADDMBR | Create WRKDPT member | Not found |
| SXM545 | Main program, PARM(&EXMR &GRD) pass-through | This folder |
| ZAPMBR | Wipe work member | Not found |

### D.3 SXM545 (13 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen date with century | _SUBPROGRAMS\DAT508.rpg |
| DAT507 | Date conversion | BIBASSRC/CTLSRC |
| DAT506 | Date year-range validation | _SUBPROGRAMS\DAT506.rpg |
| SGM525 | DDMMYYYY format validation | _SUBPROGRAMS\SGM525.rpg |
| SXM546 | Invigilate rec search (Cmd02) | SXM546 folder |
| SXM543CL | Examiner search (SCRN1 Cmd03) | Not found |
| SXM543 | Examiner search (SCRN2 Cmd03) | Not found |
| SXM508 | Exam grade search (Cmd04) | SXM508 folder |
| SXM551CL | Print (Cmd05) | Not found |
| SXM548 | Multi-select grades (Cmd06) | Not found |
| ARR004 | Name assembly (GTTNAM/GTNNAM) | _SUBPROGRAMS\ARR004.rpg |
| TBLF04 | Value translation (GETTYP) | _SUBPROGRAMS\TBLF04.rpg |
| DEV500 | Warning popup (GETREC fallback) | _SUBPROGRAMS\DEV500.rpg |

### D.4 Summary Statistics

| Metric | Value |
|---|---|
| Called programs (CLPs) | 4 + 4 (MBRGET/ADDMBR/SXM545/ZAPMBR each) |
| Called programs (RPG) | 13 |
| Database entities accessed | 11 (1 written/deleted directly: SXMIVG; 1 work file: WRKDPT) |
| Error messages | 13 |
| Commented-out code areas | 3 (old delete-guard condition, ENDSDH tag, 09115C markers) |

---

*End of SXM545 Complete Functional Specification -- Business View v2.0*
*All statements traced to staged source: SXM545CL.CLP, SXM545C2.CLP, SXM545.RPG, SXM545FM.DSPF, _SUBPROGRAMS\WRKDPT.pf*
*Document standard: Business View v2 | December 2026*