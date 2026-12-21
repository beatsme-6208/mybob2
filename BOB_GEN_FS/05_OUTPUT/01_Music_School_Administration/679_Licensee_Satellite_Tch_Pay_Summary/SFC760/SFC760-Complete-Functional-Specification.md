# SFC760 -- Licensee/Satellite Tch Pay Summary
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A |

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

**Licensee/Satellite Tch Pay Summary** (menu S679) is the request screen for a
monthly printed summary of the commission amounts paid to teachers from
licensee schools (program header: "Print licensee/Satellite Tchr Pay Summary /
This report showed the commission amount paid to teacher from Licensee"). The
user chooses a licensee/satellite ID range -- **Id From** / **Id To**, pre-filled
with the first and last IDs allocated to the signed-in user -- and the
**Teacher Payroll YYYYMM**, then accepts. On acceptance (F7) the controller
`SFC760CL` submits the batch report job `SFC758JQ` to the job queue named by
OPTIONS option 8228. The submission is always immediate: this module collects
no run-at date or time and submits no SCDDATE/SCDTIME.

Entry is protected by the standard school-user check: `CALL SGM580` with user
group `'SCH'`, minimum level 1 and `PRGNM 'SFC760'` -- the PRGNM value matches
the program itself (no cross-naming quirk). Cancel (F1) returns 'KA' and the
controller ends without submitting anything.

The listing content and the files behind it live inside SFC758JQ, which is
**not staged** -- those aspects are marked "Unable to determine from source
code."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC760CL.CLP | 74 | Controller: SGM580 access gate, call to the screen, OPTIONS 8228 job-queue lookup, unconditional SBMJOB of SFC758JQ, MSGJOBQ confirmation |
| SFC760.RPG | 235 | Selection screen: date/caption start-up, allocation pre-fill of the ID range, validation of both endpoints, range order and payroll year/month, accept/cancel code |
| SFC760FM.DSPF | 55 | Display file: SCRN1 (single record format) |

Ground truth for the fixed-format read of SFC760.RPG: 235 lines, 65 comment
lines (column 7 '*'), 0 change-comment lines (column 7 '-').

### 1.2 Scope

In scope: the SGM580 gate, the allocation-driven pre-fill, the endpoint
validation and range-order rules, the year/month validation, and the
submission contract to SFC758JQ. Out of scope / not traceable: SFC758JQ itself
(unstaged), the SFRUAL and SFCMST record layouts (no staged DDS), and the
teacher pay data the report reads; where those internals matter this document
states: "Unable to determine from source code."

## 2. Program Overview

### 2.1 SFC760CL (CLP, controller, 74 lines)

1. `RTVUSRPRF RTNUSRPRF(&ASUSR)`; `CALL PGM(SGM580)` with
   `PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)`,
   &MINLVL=1, &PRGNM='SFC760'; `&CANCOD *NE 'OK'` -> GOTO END (lines 40-43).
2. `CALL PGM(SFC760) PARM(&INNBR &KEY1 &FIDFR &FIDTO &YYMM)` (lines 49-50).
3. `&KEY1 = 'KA'` (user pressed Cmd 01/Return) -> GOTO END; nothing is
   submitted (line 52).
4. Accept path: `CHGVAR &CTLQS 8228`; `CALL PGM(MENU16)`; job queue
   `&JOBQ = &CTLQAL` (lines 56-61).
5. Character conversions of the four values; `SBMJOB CMD(CALL PGM(SFC758JQ)
   PARM(&INNBRC &FIDFRC &FIDTOC &YYMMC)) JOB(SFC758JQ) JOBQ(&JOBQ)` -- one
   unconditional, unscheduled submission (lines 63-69).
6. `CALL PGM(MSGJOBQ) PARM('SFC758JQ')` confirms the submission; END: ENDPGM
   (lines 71-74).
7. Declared but never used: `&XRUNDT &XRUNTM &XSCHDT &XSCHTM` (lines 28-31) --
   residue of the scheduled-submission pattern used by sibling controllers
   (e.g. SPM798CL); this CLP has no schedule branch at all.
8. Header comment: "160415 TAYLH Add ID From and ID to" (15/04/2016) -- the
   change that introduced &FIDFR/&FIDTO into the call and the SBMJOB
   parameter list.

**Auth pattern: SGM580** (no GETUSR), exact PRGNM value `'SFC760'`, which
matches the program name itself -- **no cross-naming quirk**. **Batch job:
yes** -- the listing runs as submitted job SFC758JQ on the OPTIONS 8228 job
queue, announced via MSGJOBQ; nothing is printed in-job.

### 2.2 SFC760 (OPM RPG, 235 lines)

| Aspect | Value |
|---|---|
| Files | SFC760FM CF E WORKSTN; SFCMST IF E K DISK (change 16045); SFRUAL IF E K DISK (change 16045); MENUCTL IF E DISK (UC) -- all externally described |
| E-lists | ERR 1 x 15 x 60 "ERROR MESSAGE" -- staged table defines items 01-02 only |
| SDS | QPROG, QPARMS, QJOBN (244-253), QUSER (254-263); the job fields are unused later |
| Data structures | YYMM1/INYY1/INMM1 (dead); TEMDAT/TEMMM/TEMDD overlay used to build YYYYMMDD |
| *ENTRY PLIST | INNUMB 5 0 (user no, in); XCMDKY 2 (return code, out); WFIDFR 3 0 (Id From, in/out, change 16045); WFIDTO 3 0 (Id To, in/out, change 16045); YYMM (payroll year/month, out) |
| Key lists | KUAL1 = (INNUMB, WFIDFR); KUAL2 = (INNUMB, WFIDTO) -- SFRUAL keys, change 16045 |
| Start-up | OPEN/CHAIN(rec 1)/CLOSE MENUCTL (captions); DATGET -> QDATE; DATCHG SYS->YMD (XDATE/XCENT, unused later); DATE10 -> SYSDAT (screen date); TIME -> TTIME (unused); DAT507 DMY->YMD -> CURDTE; CURYM (unused) |
| Pre-fill (16045 block) | if INNUMB <> 0: SETLL/READE scan of SFRUAL by user -> first ID = WFIDFR, last ID = WFIDTO; CHAIN SFCMST for each -> descriptions WFRDSC/WTODSC from SFFRDS |
| Panel loop | START TAG; EXFMT SCRN1; MOVEA '000000' *IN,21 (resets 21-26); *INKA cancel; Id From block; Id To block; range order; year/month block (SGM525, DAT506); NKG GOTO START; *INGK accept |
| Accept | XCMDKY = 'KG'; END TAG SETON LR; RETRN |

### 2.3 SFC760FM.DSPF (55 lines)

One record format `SCRN1` (DSPSIZ(24 80 *DS3), CHGINPDFT(CS), PRINT keyword;
CF01, CF07 and CF02 enabled): program id 'SFC760' (1/2), caption CTLCTR 40A
(1/18, RI), 'Date.:' + SYSDAT 8Y0 (1/63/1/70, UL yellow, EDTWRD dd/mm/yyyy),
title 'Licensee/Satellite Teacher Pay Summary' (2/18, RI), 'Time.:' + TIME
(2/63/2/70, UL yellow), ERROR 60A (20/11, HI red), CTLSCR 78A (21/2), legend
'Cmd 01 = Return' (22/2) and 'Cmd 07 = Accept Print' (22/59, red); data
fields 'Id From...............:' + WFIDFR 3Y0 B 7/32 (TRQ, EDTCDE(Z), RI+PC
under ind 22) + WFRDSC 40A O 7/36; 'Id To.................:' + WFIDTO 3Y0 B
9/32 (ind 23) + WTODSC 40A O 9/36; 'Teacher Payroll YYYYMM:' + YYMM 6Y0 B
11/32 (EDTCDE(Z), RI+PC under ind 21).

## 3. Functional Specification

### 3.1 What the module does (business language)

- Requests a printed summary of teacher commission paid from licensee /
  satellite schools for one teacher payroll month.
- Pre-scopes the licensee ID range to the IDs allocated to the signed-in user
  and authorizes both endpoints against those allocations and the licensee
  master.
- Validates the payroll year/month (required, real calendar month, within the
  allowed year range).
- Submits the batch job SFC758JQ immediately and confirms the queueing.
  Cancelling (F1) submits nothing.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Id From | WFIDFR | 3Y 0 EDTCDE(Z), pre-filled | yes | BR-03, BR-05, BR-06, BR-07 (V1-V3, V7) |
| Id From description | WFRDSC | 40A display (SFFRDS) | -- | BR-02, BR-06 |
| Id To | WFIDTO | 3Y 0 EDTCDE(Z), pre-filled | yes | BR-04, BR-05, BR-06, BR-07 (V4-V7) |
| Id To description | WTODSC | 40A display (SFFRDS) | -- | BR-02, BR-06 |
| Teacher Payroll YYYYMM | YYMM | 6Y 0 EDTCDE(Z) | yes | BR-08, BR-09, BR-10 (V8-V10) |

### 3.3 Processing (accept path)

On F7 with a clean pass (all of V1-V10), XCMDKY is set to 'KG' and the program
returns. The controller converts the user number, Id From, Id To and year/month
to character, resolves the job queue (MENU16 option 8228) and submits
SFC758JQ on it immediately, then displays the MSGJOBQ confirmation.

### 3.4 Outputs

- One submitted batch job SFC758JQ carrying: internal user number (char 5),
  Id From (char 3), Id To (char 3), payroll year/month (char 6). Note: the
  CL DEC-to-CHAR conversions right-justify, so values below the field width
  reach the command with leading blanks; how SFC758JQ treats that is
  "Unable to determine from source code."
- One on-screen "job queued" confirmation (MSGJOBQ).
- No printed output and no file writes from these programs; all listings come
  from the batch job.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S679 (menu number not confirmed from source) | entry |
| Controller | SFC760CL | SGM580 gate + OPTIONS 8228 + SBMJOB + MSGJOBQ |
| Presentation | SFC760FM.SCRN1 | single form screen |
| Application logic | SFC760.RPG | allocation pre-fill + validation + return code |
| Data access | SFRUAL/MENUCTL/SFCMST (R only) | nothing written |
| Services | SGM580, SGM525, DAT506, DAT507, DATE10, DATGET, DATCHG, MENU16, MSGJOBQ | family utilities |
| Batch consumer | SFC758JQ (job SFC758JQ) | NOT STAGED |

## 5. Process Flow

```mermaid
flowchart TD
    A["Menu S679: Licensee/Satellite Tch Pay Summary"] --> B["Controller SFC760CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC760"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["SFC760: menu captions and system date header read"]
    F --> G["Id From and Id To pre-filled with first and last allocated licensee IDs"]
    G --> H["Screen SCRN1 displayed"]
    H --> I{"Cmd 01 Return pressed"}
    I -- "yes" --> J["Return code KA; controller ends, no job submitted"]
    I -- "no" --> K["Validate Id From, Id To, range order, payroll year/month"]
    K --> L{"Any validation failed"}
    L -- "yes" --> M["Message on error line, offending field locked"]
    M --> H
    L -- "no" --> N{"Cmd 07 Accept Print pressed"}
    N -- "no, any other key" --> H
    N -- "yes" --> O["Return code KG with user number, ID range, year/month"]
    O --> P["Print job queue read from system option 8228"]
    P --> Q["Submit batch job SFC758JQ on that queue, always immediate"]
    Q --> R["Job-queued confirmation shown by MSGJOBQ"]
    R --> S["End; batch job produces the summary listing"]
```

Figure 1 -- process flow (render separately).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | &CANCOD <> 'OK' (SGM580) | GOTO END before any screen | CLP 40-43 |
| D2 | &KEY1 = 'KA' on return | GOTO END, no submission | CLP 52 |
| D3 | INNUMB <> 0 | scan SFRUAL: first ID -> Id From, last ID -> Id To; SFCMST descriptions loaded | RPG 94-109 |
| D4 | *INKA (F1, Cmd 01) | XCMDKY='KA', GOTO END | RPG 119-122 |
| D5 | Id From = 0 | ERR,05 (no staged text), ind 22 | RPG 125-128 |
| D6 | Id From not in SFRUAL(user, id) | ERR,08 (no staged text), ind 22 | RPG 130-135 |
| D7 | Id From not in SFCMST | blank WFRDSC, ERR,07 (no staged text), ind 22 | RPG 136-143 |
| D8 | Id To = 0 | ERR,06 (no staged text), ind 23 | RPG 147-150 |
| D9 | Id To not in SFRUAL(user, id) | ERR,08 (no staged text), ind 23 | RPG 152-157 |
| D10 | Id To not in SFCMST | blank WTODSC, ERR,07 (no staged text), ind 23 | RPG 159-166 |
| D11 | Id To < Id From | ERR,09 (no staged text), ind 22 and 23 | RPG 170-173 |
| D12 | YYMM = 0 | ERR,1, ind 21 | RPG 182-185 |
| D13 | YYMM + day 01 not a real date (SGM525) | ERR,2, ind 21 | RPG 199-209 |
| D14 | YYMM outside year range (DAT506) | utility text into ERROR, ind 21 | RPG 211-219 |
| D15 | not *INGK | GOTO START (re-display) | RPG 222 |
| D16 | *INGK (F7, Cmd 07) | XCMDKY='KG', SETON LR, return | RPG 222-228 |

Indicator map: 21 = payroll year/month error (RI+PC on YYMM), 22 = Id From
error (RI+PC on WFIDFR), 23 = Id To error (RI+PC on WFIDTO); indicators 21-26
reset by `MOVEA '000000' *IN,21` after each EXFMT; 98 = chain/read result; 99
set by the MENUCTL CHAIN but never tested. Command keys: *INKA = F1 (Cmd 01
Return), *INGK = F7 (Cmd 07 Accept Print); CF02 (F2) is enabled but has no
handler.

## 7. State Transitions

The module keeps no persistent state at all: no work files, no records
written, nothing to clean up. Lifecycle of one invocation: GATE (SGM580 OK or
silent end) -> PANEL (loop: pre-filled / validated / re-prompted) -> CANCELLED
(F1, nothing submitted) or ACCEPTED (job SFC758JQ submitted immediately; job
lifecycle thereafter is "Unable to determine from source code."). Indicators
21-26 are the only intra-session state and are reset every screen pass.

## 8. Business Rules

# Licensee/Satellite Tch Pay Summary

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licensee/Satellite Tch Pay Summary module
(menu S679: controller program SFC760CL, interactive program SFC760, display
file SFC760FM) in plain business language. It is one of four module documents;
the companion documents are the User Stories, the ERD, and the Complete
Functional Specification (which embeds this wiki in full).

The module lets an authorized user ask for a printed summary of the commission
amounts paid to teachers from licensee/satellite schools. The user picks a
licensee/satellite ID range (Id From / Id To) and a teacher payroll year/month
(YYYYMM) and accepts; the controller then submits the batch listing job
SFC758JQ to the configured print job queue for immediate processing. The screen
only collects and validates the selection; the actual summary listing is
produced by the batch job, whose source is not staged.

Source basis: staged members SFC760CL.CLP (74 lines), SFC760.RPG (235 lines),
SFC760FM.DSPF (55 lines) in
01_SOURCE_FILE\SFC760CL_LicenseeSatellite_Tch_Pay_Summary. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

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

The Licensee/Satellite Tch Pay Summary menu supports the monthly reporting of
teacher commission amounts paid from licensee schools (program header: "This
report showed the commission amount paid to teacher from Licensee"). The user
opens the request screen, chooses the licensee/satellite ID range to report on
(the screen pre-fills the first and last IDs allocated to the signed-in user),
enters the teacher payroll year/month, and accepts. The controller reads the
print job queue from system option 8228 and immediately submits the batch
listing job SFC758JQ; a "job queued" confirmation is shown. There is no
schedule option: the job is always released at once.

| Program | Type | Purpose |
|---|---|---|
| SFC760CL | CL controller | Access check (SGM580 with program name 'SFC760'); run the selection screen; resolve the print job queue from system option 8228; submit the batch listing job SFC758JQ immediately; announce the submission (MSGJOBQ) |
| SFC760 | Interactive RPG | One selection screen (SCRN1): pre-fill and validate the licensee ID range against the user's allocations and the licensee master, validate the payroll year/month; return the accept or cancel outcome |
| SFC760FM | Display file | The selection screen (title: 'Licensee/Satellite Teacher Pay Summary'); fields Id From, Id To, descriptions, Teacher Payroll YYYYMM |
| SFC758JQ | Batch listing program (job) | Produces the actual summary listing as spooled output. Source not staged: content, layout and data scope are Unable to determine from source code |

The module performs no updates to any master or working file: it is a pure
request-and-submit module.

## 2. How to Access This Module

This module is offered as menu option "Licensee/Satellite Tch Pay Summary" (S
No 679) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SFC760'); a user who fails the check never sees the screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 679) | (option number not confirmed from source) | SFC760CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SFC760-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-01 | Open the Pay Summary Request Screen | P0 | BR-01 |
| US-02 | Start From the Licensees I Am Allocated | P1 | BR-02 |
| US-03 | Enter a Valid Licensee/Satellite Id Range | P0 | BR-03 to BR-07 |
| US-04 | Specify the Teacher Payroll Month | P0 | BR-08 to BR-10 |
| US-05 | Accept and Have the Print Job Submitted | P0 | BR-11, BR-12, BR-13 |
| US-06 | Leave Without Requesting Anything | P0 | BR-14, BR-15 |

## 4. Business Rules

### BR-01: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SFC760'. If the check does not return OK, the controller ends
immediately: no screen, no job, and no message raised by the controller itself
(the failure presentation is the shared check program's own). On success the
check also returns the user's internal user number, which drives the ID
allocation logic (BR-02, BR-05) and identifies the requester to the batch job.

Source: SFC760CL.CLP lines 40-43 -- RTVUSRPRF followed by CALL SGM580 with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SFC760'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-02: The Id range is pre-filled with the user's allocations

When the screen program starts and the user has a non-zero internal user
number, it scans the user-to-licensee allocation file (SFRUAL) for every
licensee/satellite ID allocated to that user: the first allocated ID becomes
Id From, the last allocated ID becomes Id To. The matching descriptions are
looked up in the licensee master (SFCMST) and shown beside the fields. A user
with no allocations gets both fields blank.

Source: SFC760.RPG lines 90-108 -- Z-ADD 0 to both work fields, SETLL/READE
scan of SFRUAL by the internal user number inside an IFNE 0 guard, first ID
into WFIDFR, every ID (leaving the last) into WFIDTO, CHAIN of SFCMST for each
end to fill the description fields WFRDSC/WTODSC from master field SFFRDS.

### BR-03: A licensee/satellite Id From must be entered

If Id From is left blank (zero) the run is rejected: the field is locked
(reverse image and cursor position) and message item 05 is loaded onto the
error line. The staged message table defines no text for item 05, so the
wording is Unable to determine from source code.

Source: SFC760.RPG lines 125-128 -- WFIDFR IFEQ 0, MOVEL ERR,05 ERROR, SETON
22, GOTO START.

### BR-04: A licensee/satellite Id To must be entered

If Id To is left blank (zero) the run is rejected in the same way (message
item 06, field lock 23); the text of item 06 is Unable to determine from
source code.

Source: SFC760.RPG lines 147-150 -- WFIDTO IFEQ 0, MOVEL ERR,06 ERROR, SETON
23, GOTO START.

### BR-05: Each end of the range must be allocated to the user

An entered Id From or Id To is chained against the user allocation file
(SFRUAL) keyed by (internal user number, licensee ID). If the ID is not one of
the IDs allocated to the signed-in user, message item 08 is shown (text Unable
to determine from source code) and the offending field is locked (22 for Id
From, 23 for Id To).

Source: SFC760.RPG lines 47-53 (KLIST KUAL1/KUAL2 = user number + ID), lines
130-135 and 152-157 -- CHAIN(KUAL1/KUAL2) SFRUAL with indicator 98, error
branch on not-found with ERR,08.

### BR-06: Each end of the range must exist in the licensee master

After the allocation check, the entered ID is chained against the
licensee/franchise master file (SFCMST). If the ID has no master row, its
description is blanked, message item 07 is shown (text Unable to determine
from source code) and the field is locked. When the ID does exist, its
description (master field SFFRDS) is displayed beside the field.

Source: SFC760.RPG lines 136-143 and 159-166 -- CHAIN SFCMST with indicator
98; not-found branch blanks WFRDSC/WTODSC, loads ERR,07, SETON 22/23; found
branch moves SFFRDS into the description field.

### BR-07: Id To cannot be lower than Id From

If the entered Id To is less than the entered Id From, message item 09 is
shown (text Unable to determine from source code) and both fields are locked
(indicators 22 and 23 together). Equal From/To is allowed (a single-licensee
run).

Source: SFC760.RPG lines 170-173 -- WFIDTO IFLT WFIDFR, MOVEL ERR,09 ERROR,
SETON 22 23, GOTO START.

### BR-08: The teacher payroll year/month must be entered

The "Teacher Payroll YYYYMM" field is mandatory. If it is left blank (zero),
the screen shows "Printing Year / Month must not be blank !" and the field is
locked until a value is entered.

Source: SFC760.RPG lines 182-185 -- YYMM IFEQ *ZERO, MOVEL ERR,1 ERROR, SETON
21, GOTO START; ERR table item 01 (file end).

### BR-09: The year/month must form a real calendar month

The entered six-digit value is combined with day 01 to form a full
YYYYMMDD date, converted to day/month/year form, and its calendar validity is
checked by the shared date-check utility SGM525. An impossible month (for
example month 13) is rejected with "Year/Month must be in YYYYMM format." and
the field is locked.

Source: SFC760.RPG lines 186-209 -- YYMM moved into the YYYYMM part of an
8-digit date (TEMDAT/TEMMM/TEMDD overlay), day 01, DAT507 YMD-to-DMY
conversion, CALL SGM525, error flag 'Y' branch with ERR,2 and field lock 21.

### BR-10: The year/month must fall within the allowed year range

The derived first-of-month date is also checked by the shared year-range
utility (DAT506). Outside the allowed range, the utility supplies its own
message text into the error line and the field is locked.

Source: SFC760.RPG lines 210-219 -- CALL DAT506 with the converted date, the
error flag and the ERROR field as parameters (the utility writes its message
text directly into ERROR); flag 'Y' sets lock 21 and re-displays.

### BR-11: Accept hands the selections back to the controller

On accept (Cmd 07, F7) with all validations passing, the screen program sets
the return command key to 'KG' and returns. The controller then holds the
internal user number, the Id From / Id To range (as entered or pre-filled) and
the payroll year/month.

Source: SFC760.RPG lines 222-224 -- NKG GOTO START (any other key loops), then
MOVE 'KG' XCMDKY; SFC760CL.CLP lines 49-50 -- CALL SFC760 PARM(&INNBR &KEY1
&FIDFR &FIDTO &YYMM).

### BR-12: The print job is always submitted immediately

The controller looks up the configured print job queue name from system option
8228 (via the shared option-lookup program MENU16) and submits the batch
listing program SFC758JQ as job SFC758JQ on that queue, passing the internal
user number, Id From, Id To and payroll year/month (each converted to
character). There is no schedule: unlike some sibling request screens this one
collects no Run at Date/Time, and the submission carries no SCDDATE/SCDTIME,
so the job is released as soon as the queue allows. The controller's declared
schedule variables (&XRUNDT, &XRUNTM, &XSCHDT, &XSCHTM) are never used.

Source: SFC760CL.CLP lines 28-31 (unused schedule declarations), lines 56-69
-- CHGVAR &CTLQS = 8228, CALL MENU16, &JOBQ = &CTLQAL, character conversions,
SBMJOB CMD(CALL PGM(SFC758JQ) PARM(&INNBRC &FIDFRC &FIDTOC &YYMMC))
JOB(SFC758JQ) JOBQ(&JOBQ) -- single unconditional submission.

### BR-13: The submission is announced to the user

After submission the controller calls the shared job-queue message program
(MSGJOBQ) with the job reference 'SFC758JQ', so the user sees a confirmation
that the job was queued.

Source: SFC760CL.CLP line 71 -- CALL MSGJOBQ PARM('SFC758JQ') after the SBMJOB,
before ENDPGM.

### BR-14: Cmd 01 (Return) cancels without submitting anything

Cmd 01 (F1, Return) at any time ends the module. The interactive program sets
the command key to 'KA' and returns; the controller sees 'KA' and ends the
program immediately -- no job queue lookup, no submission, no message. The
module holds no temporary data that needs cleaning up (no working files are
used by this module).

Source: SFC760.RPG lines 119-122 -- KA DO, MOVE 'KA' XCMDKY, GOTO END;
SFC760CL.CLP line 52 -- IF &KEY1 *EQ 'KA' THEN(GOTO CMDLBL(END)).

### BR-15: Any other key re-validates and re-displays

Cmd 02 (F2) is enabled in the display file but has no legend on the screen and
no handler in the program. Whatever key the user presses other than F1/F7
(Enter, F2, ...), the full validation chain of BR-03 to BR-10 runs first and
then, since accept (F7) was not pressed, the screen is re-displayed with any
error message shown and the offending field locked.

Source: SFC760FM.DSPF lines 9-11 (CF01, CF07, CF02) and lines 30-33 (legend
shows only Cmd 01 and Cmd 07); SFC760.RPG lines 222 -- NKG GOTO START after
the validation block.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Licensee/Satellite Tch Pay Summary" from the menu; the
   controller SFC760CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SFC760'). If the check does not return OK, the run ends silently.
3. The screen program reads the menu control record (screen captions) and the
   system date (header), then pre-fills Id From/Id To with the first and last
   licensee IDs allocated to the user (blank if none) plus their master
   descriptions, and displays SCRN1.
4. The user adjusts/enters Id From, Id To and the Teacher Payroll YYYYMM.
5. On any key other than Cmd 01/F1, the screen validates: both IDs present,
   both allocated to the user, both present in the licensee master, To not
   below From, year/month present, a real calendar month, and inside the
   allowed year range. On any failure the message is shown (items 05-09 have
   no staged text), the affected field is locked, and the screen re-displays.
6. On Cmd 07 (F7, Accept Print) with a fully passing validation, the screen
   returns 'KG' to the controller. (Cmd 01/F1 returns 'KA' and ends the run.)
7. The controller reads system option 8228 for the print job queue name and
   submits job SFC758JQ immediately with the user number, ID range and payroll
   year/month.
8. MSGJOBQ displays the job-queued confirmation; the module ends. The batch
   job later produces the summary listing (content and layout: Unable to
   determine from source code -- SFC758JQ not staged).

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu S679: Licensee/Satellite Tch Pay Summary"] --> B["Controller SFC760CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC760"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["SFC760: menu captions and system date header read"]
    F --> G["Id From and Id To pre-filled with first and last allocated licensee IDs"]
    G --> H["Screen SCRN1 displayed"]
    H --> I{"Cmd 01 Return pressed"}
    I -- "yes" --> J["Return code KA; controller ends, no job submitted"]
    I -- "no" --> K["Validate Id From, Id To, range order, payroll year/month"]
    K --> L{"Any validation failed"}
    L -- "yes" --> M["Message on error line, offending field locked"]
    M --> H
    L -- "no" --> N{"Cmd 07 Accept Print pressed"}
    N -- "no, any other key" --> H
    N -- "yes" --> O["Return code KG with user number, ID range, year/month"]
    O --> P["Print job queue read from system option 8228"]
    P --> Q["Submit batch job SFC758JQ on that queue, always immediate"]
    Q --> R["Job-queued confirmation shown by MSGJOBQ"]
    R --> S["End; batch job produces the summary listing"]
```

## 6. Validation Rules

All validations run in the interactive program; any failure loads the message
onto the screen error line, locks the affected field(s), and re-displays the
screen. Accept is processed only after a pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Id From must be entered | Id From = 0 | message item 05 (text Unable to determine from source code); Id From locked (ind 22) |
| V2 | Id From must be allocated to the user | chain SFRUAL (user, Id From) not found | message item 08 (text Unable to determine from source code); Id From locked (ind 22) |
| V3 | Id From must exist in the licensee master | chain SFCMST not found | description blanked, message item 07 (text Unable to determine from source code); Id From locked (ind 22) |
| V4 | Id To must be entered | Id To = 0 | message item 06 (text Unable to determine from source code); Id To locked (ind 23) |
| V5 | Id To must be allocated to the user | chain SFRUAL (user, Id To) not found | message item 08 (text Unable to determine from source code); Id To locked (ind 23) |
| V6 | Id To must exist in the licensee master | chain SFCMST not found | description blanked, message item 07 (text Unable to determine from source code); Id To locked (ind 23) |
| V7 | Range order | Id To less than Id From | message item 09 (text Unable to determine from source code); both fields locked (ind 22 and 23) |
| V8 | Payroll year/month must be entered | year/month = 0 | "Printing Year / Month must not be blank !"; year/month locked (ind 21) |
| V9 | Year/month must form a real calendar month | year/month + day 01 via SGM525 | "Year/Month must be in YYYYMM format."; year/month locked (ind 21) |
| V10 | Year/month within allowed year range | DAT506 on the derived first-of-month date | message supplied by the shared year-range program; year/month locked (ind 21) |

Note: the checks run in the order V1-V7 (licensee range, added by the
16/04/15 change) and then V8-V10 (year/month) on every keypress other than F1;
accept (F7) is honored only when nothing failed.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| User (resolved by SGM580; no file in this module) | The signed-in user, resolved at entry into an internal user number, a user level and a school number | gate at entry; the internal user number drives the allocation scan and is passed to the batch job |
| User licensee allocation (SFRUAL) | Rows linking an internal user number to a licensee/satellite ID (field SFULID); read-only here | pre-fill (BR-02) and endpoint authorization (BR-05); full record layout Unable to determine from source code (definition not staged) |
| Licensee satellite master (SFCMST) | One row per licensee/satellite/franchise ID with description (field SFFRDS); read-only here | ID existence check and description display (BR-02, BR-06); full record layout Unable to determine from source code (definition not staged) |
| Menu control (MENUCTL) | Control record 1; the two same-named control lines (CTLCTR, CTLSCR) fill the screen caption lines | read once at start; its broader contribution is Unable to determine from source code |
| System option (OPTIONS, read via MENU16) | Option 8228 names the print job queue for the listing job | read-only lookup |
| Report job request (no physical file -- parameter set) | Internal user number, Id From, Id To, payroll year/month | passed to SFC758JQ on accept; nothing is written to disk by this module |
| Teacher pay/commission records (physical file Unable to determine from source code) | The commission payments the batch job summarizes per teacher and licensee for the requested month | read only, by the batch job SFC758JQ (source not staged) |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC760CL | Access check (user group 'SCH', minimum level 1, program 'SFC760') | Available (staged, _SUBPROGRAMS) |
| SFC760 | SFC760CL | The selection program (this module) | Available -- staged with this module |
| MENU16 | SFC760CL | System option 8228 lookup (print job queue name) | Available (staged copy, SST930 module folder) |
| SFC758JQ | SFC760CL (SBMJOB) | Batch licensee/satellite teacher pay summary job | Not found |
| MSGJOBQ | SFC760CL | Job-queued confirmation message | Available (CTLSRC) |
| DATGET | SFC760 | Retrieve the 6-digit system date | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATCHG | SFC760 | Date format conversion (system form to year-month-day) | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATE10 | SFC760 | System date with century for the screen header | Available (CTLSRC; staged with real content) |
| DAT507 | SFC760 (twice) | Date format conversion (DMY/YMD) | Available (CTLSRC; staged with real content) |
| SGM525 | SFC760 | Calendar date validity check of the payroll month | Available (staged, _SUBPROGRAMS) |
| DAT506 | SFC760 | Date year-range validation (supplies its own message) | Available (staged with real content) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC760FM | SFC760 | The selection screen (SCRN1) | Available -- staged with this module |
| SFRUAL | SFC760 | User-to-licensee allocation rows (scan and CHAIN) | Not found (no DDS definition staged) |
| SFCMST | SFC760 | Licensee/satellite master (ID existence, description SFFRDS) | Not found (no DDS definition staged) |
| MENUCTL | SFC760 | Control record 1; the two same-named control lines fill the screen caption lines | Available (CTLSRC); file definition staged (MENUCTL.pf) |
| OPTIONS | SFC760CL (via MENU16) | Option 8228 -- print job queue name | Available (staged, _SUBPROGRAMS) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SFC760' (SGM580, called by SFC760CL) | Failure ends the run silently; the failure presentation is SGM580's own. The PRGNM value 'SFC760' matches the program itself -- no cross-naming quirk |
| Choose the Id range | Each endpoint must be one of the licensee IDs allocated to the signed-in user (SFRUAL chain on internal user number) | Only the two endpoints are allocation-checked; the IDs between them are not re-checked in this module (see Known Gaps) |
| Accept the run | No additional in-program check in the staged source | The internal user number is passed to SFC758JQ; whether the batch job re-filters by allocation is Unable to determine from source code (SFC758JQ not staged) |

Auth pattern statement (binding): SFC760CL uses the SGM580 pattern --
RTVUSRPRF RTNUSRPRF(&ASUSR) then CALL SGM580 with user group 'SCH', minimum
level 1 and PRGNM 'SFC760' (exact value; no GETUSR is used and no PRGNM
mismatch exists). The work is not done in-job: the listing itself is produced
by a submitted batch job (SBMJOB SFC758JQ to the OPTIONS 8228 job queue),
announced via MSGJOBQ.

Risk note: the listing covers teacher commission (payroll) data. Only the
range endpoints are allocation-checked here, and school-level scoping inside
the batch job is unverifiable because SFC758JQ is not staged. Flagged in
Known Gaps.

## 10. Error Messages

On-screen messages held in the program's ERR message table (declared as 15
entries of 60 characters). Only two entries are defined in the staged member;
active code additionally references items 05, 06, 07, 08 and 09, for which the
staged table carries no text.

| # | Message (verbatim from staged table) | When Shown |
|---|---|---|
| 01 | Printing Year / Month must not be blank ! | Payroll year/month left blank on a validation pass |
| 02 | Year/Month must be in YYYYMM format. | The year/month does not form a real calendar month |
| 05 | (no text staged) Unable to determine from source code. | Id From left blank |
| 06 | (no text staged) Unable to determine from source code. | Id To left blank |
| 07 | (no text staged) Unable to determine from source code. | Entered ID has no row in the licensee master (description also blanked) |
| 08 | (no text staged) Unable to determine from source code. | Entered ID is not allocated to the signed-in user |
| 09 | (no text staged) Unable to determine from source code. | Id To lower than Id From |

In addition, the shared year-range utility (DAT506) supplies its own message
text for year-range failures; that text is written directly into the error
line when it flags the month.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch listing program not staged | SFC758JQ is not in staging: the report content, layout, and whether the listing re-filters the ID range by the user's allocations cannot be documented. | BR-11, BR-12; US-05 |
| Five runtime messages have no text | The staged ERR table defines only items 01 and 02; items 05-09, used by every ID-range failure, are blank -- as staged, those failures show an empty error line with only the field lock to guide the user (download truncation cannot be ruled out). | BR-03 to BR-07; US-03 |
| Only range endpoints are allocation-checked | IDs strictly between Id From and Id To are never validated against SFRUAL in this module; the range is handed to the batch job as-is. | BR-05; US-03, US-05 |
| Master/allocation file definitions not staged | SFRUAL and SFCMST have no staged DDS; only the field names visible from usage (SFULID, SFFRDS) are known. | BR-02, BR-05, BR-06 |
| Date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable from staged source. | BR-09 (header/derived dates) |
| Cmd 02 defined but unhandled | The display file enables CF02 (F2), but the program contains no handler; F2 merely triggers a validation pass and re-display. Its intended purpose is Unable to determine from source code. | BR-15; US-06 |
| Time header never filled | The 'Time.:' label and TIME field are defined on the screen, but the program never assigns the TIME field (the TIME operation stores into a separate unused field), so the clock area displays blank. | US-01 |
| Control record read at start | The menu control record is read once at start (its two same-named control lines fill the screen caption lines); any other contribution is Unable to determine from source code. | US-01 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SFC758JQ** (the batch report generator) so the
   end-to-end report behaviour, including range/allocation filtering, is known
   and documented.
2. **Complete the message table**: define real texts for items 05-09 (ID
   required, not allocated, not in master, range order) before rebuilding the
   screen.
3. **Decide the fate of Cmd 02**: wire it to a real function (its legend and
   handler are both missing) or remove the CF02 definition.
4. **Decide the missing-range policy**: either validate every ID between Id
   From and Id To, or document that the range is trusted to the batch job.
5. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT506,
   DAT507, SGM525) with native IBM i date handling.
6. **Fill or remove the Time header field**, and remove the dead date/century
   computations and the unused schedule variables in the controller (see the
   functional specification, Technical Observations).

## 13. Modification History

Recorded in the staged sources:

- SFC760.RPG header (comment lines): written 05/02/2014 by TeeCH; change
  "181115 TAYLH Correct bugs.Get Id description for id" (15/11/2018).
- SFC760.RPG lines carrying the date-style sequence number 16045 (15/04/2016,
  ACTIVE code, not comments): SFCMST/SFRUAL file statements, the two new entry
  parameters, KUAL1, the Id To key field, the ID zero-init and the Id From
  entry of the validation chain.
- SFC760.RPG lines carrying the '|' change marker in the sequence area
  (15/04/2016 change, ACTIVE code): the allocation pre-fill scan and the whole
  Id From / Id To validation and range-order block.
- SFC760CL.CLP header: "160415 TAYLH Add ID From and ID to" -- the same change
  as seen in the RPG; the CLP parameter list &FIDFR/&FIDTO and the SBMJOB
  parameters were added for it.
- SFC760FM.DSPF: last saved 04/06/2015 by TAYLH (%%TS timestamp line).

## 9. User Stories

# Licensee/Satellite Tch Pay Summary

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Tch Pay Summary module (SFC760CL/SFC760) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners, and
testers can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story is considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Tch Pay Summary (S679) |
| Primary Program | SFC760 (selection screen) |
| Controller | SFC760CL |
| Batch report job | SFC758JQ -- source not staged |
| Menu | Music School Administration option S679 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Licensee/Satellite teacher commission reporting |
| Primary Users | Licensee/franchise administration and finance users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC760CL.CLP, SFC760.RPG, SFC760FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Accessing the module | US-01 | Authorised entry and screen context |
| E2 -- Scoping the report | US-02, US-03, US-04 | Licensee range and payroll month |
| E3 -- Requesting the print | US-05 | Immediate batch submission and confirmation |
| E4 -- Clean exit | US-06 | Return without side effects |

---

## Epic E1 -- Accessing the module

### US-01 -- Open the Pay Summary Request Screen

**As a** licensee/franchise administration user,
**I want to** open the Licensee/Satellite Teacher Pay Summary request screen
and see today's date and the system caption,
**so that** I know I am in the right tool before I scope a print run.

**Acceptance criteria**

1. Only an authorised school user (SGM580: user group 'SCH', minimum level 1,
   program 'SFC760') reaches the screen; a rejected user's run ends before the
   screen is shown, with no message raised by this module's own controller.
2. The screen shows the caption line and footer from the shared menu-control
   record, the current date with century (dd/mm/yyyy) in the header, and the
   title "Licensee/Satellite Teacher Pay Summary".
3. (Known gap, acknowledged) The 'Time.' header area is defined on the screen
   but never filled by the program -- it shows blank.
4. The legend lists Cmd 01 = Return and Cmd 07 = Accept Print only.

---

## Epic E2 -- Scoping the report

### US-02 -- Start From the Licensees I Am Allocated

**As a** licensee/franchise administration user,
**I want to** the Id From and Id To fields to be pre-filled with the first and
last licensee/satellite IDs allocated to me, with their descriptions shown,
**so that** I can print my whole book of licensees with a single accept, or
narrow from a known starting point.

**Acceptance criteria**

1. On entry the user's allocation rows (SFRUAL) are scanned: the first
   allocated ID becomes Id From, the last becomes Id To.
2. The licensee master description (SFFRDS in SFCMST) is shown beside each
   entered ID.
3. A user with no allocations gets both fields blank and must type them.
4. With a zero internal user number no scan happens (both fields start blank).

### US-03 -- Enter a Valid Licensee/Satellite Id Range

**As a** licensee/franchise administration user,
**I want to** every accept to check that both ends of my ID range exist, are
allocated to me and are in the right order,
**so that** the print job never runs on a meaningless or unauthorised range.

**Acceptance criteria**

1. Id From blank is rejected and locks the field (message item 05; its wording
   is not defined in the staged source -- "Unable to determine from source
   code.").
2. Id To blank is rejected and locks the field (message item 06, same text
   gap).
3. An ID not allocated to me is rejected (message item 08, same text gap) via
   the allocation file SFRUAL.
4. An ID absent from the licensee master is rejected (message item 07, same
   text gap) and its description is blanked.
5. Id To lower than Id From is rejected (message item 09, same text gap) and
   both fields are locked; Id From equal to Id To is allowed.
6. (Known gap, acknowledged) IDs strictly between the two endpoints are not
   checked against my allocations by this screen -- the range is passed to the
   batch job as typed.

### US-04 -- Specify the Teacher Payroll Month

**As a** licensee/franchise administration user,
**I want to** enter the teacher payroll year/month (YYYYMM) that the summary
should cover,
**so that** the listing reports exactly one payroll period.

**Acceptance criteria**

1. A blank month is rejected with "Printing Year / Month must not be blank !".
2. A month that does not form a real calendar date (built as YYYYMMDD with day
   01) is rejected with "Year/Month must be in YYYYMM format."
3. A month outside the allowed year range is rejected with the shared
   year-range utility's own message text.
4. On any of these the year/month field is locked for re-entry.

---

## Epic E3 -- Requesting the print

### US-05 -- Accept and Have the Print Job Submitted

**As a** licensee/franchise administration user,
**I want to** press Cmd 07 (Accept Print) and have the batch summary job
submitted at once with a confirmation,
**so that** the licensee teacher-commission summary lands on my print queue
without further steps.

**Acceptance criteria**

1. Accept with a clean validation returns code 'KG' to the controller.
2. The controller reads the print job queue name from system option 8228 and
   submits the job SFC758JQ on that queue, carrying: internal user number, Id
   From, Id To, payroll year/month (character form).
3. The submission is always immediate -- the screen collects no run-at date or
   time and the SBMJOB carries no schedule attributes.
4. A job-queued confirmation (MSGJOBQ) is shown for job SFC758JQ.
5. (Known gap, acknowledged) The report content, layout and any further
   filtering are done by SFC758JQ, whose source is not staged -- "Unable to
   determine from source code."

---

## Epic E4 -- Clean exit

### US-06 -- Leave Without Requesting Anything

**As a** licensee/franchise administration user,
**I want to** press Cmd 01 (Return) at any point,
**so that** I leave the module without a print job being submitted.

**Acceptance criteria**

1. Cmd 01 (F1) returns code 'KA' and the controller ends immediately: no
   option lookup, no job submission, no confirmation message.
2. The module writes nothing to any file, so cancel leaves no residue.
3. (Known gap, acknowledged) Cmd 02 (F2) is enabled in the display file but
   has no legend and no handler; it only triggers a validation pass and a
   re-display. Its intended purpose is "Unable to determine from source code."

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-01 | SFC760CL.CLP lines 40-43; SFC760.RPG lines 55-57, 76-86, 113; SFC760FM.DSPF lines 12-36 |
| US-02 | BR-02 | SFC760.RPG lines 90-109; SFC760FM.DSPF lines 37-48 |
| US-03 | BR-03, BR-04, BR-05, BR-06, BR-07 | SFC760.RPG lines 47-53, 125-173 |
| US-04 | BR-08, BR-09, BR-10 | SFC760.RPG lines 182-220; ERR items 01-02 lines 233-234 |
| US-05 | BR-11, BR-12, BR-13 | SFC760.RPG lines 222-224; SFC760CL.CLP lines 56-71 |
| US-06 | BR-14, BR-15 | SFC760.RPG lines 119-122, 222; SFC760CL.CLP line 52; SFC760FM.DSPF lines 9-11, 30-33 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC760CL_LicenseeSatellite_Tch_Pay_Summary*

## 9A. Embedded ERD (Business View)

# Licensee/Satellite Tch Pay Summary

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Tch Pay Summary (SFC760CL / SFC760)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC760CL_LicenseeSatellite_Tch_Pay_Summary)
> **Physical Files:** SFRUAL, SFCMST, MENUCTL, OPTIONS (via MENU16); SFC760FM is a display file (not an entity); SGM580 resolves the user on this module's behalf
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
| USER | (resolved by SGM580; no file read in this module) | Signed-on profile | Supplies the internal user number (INNBR) that drives the allocation scan and identifies the requester to the batch job |
| USER_LICENSEE_ALLOCATION | SFRUAL | Internal user number + licensee ID (key names not visible; field SFULID is the licensee ID) | Pre-fill of Id From/Id To and endpoint authorization |
| LICENSEE_SATELLITE | SFCMST | Licensee/satellite ID (3-digit numeric) | ID existence check and description (SFFRDS) for each range endpoint |
| MENU_CONTROL | MENUCTL (record 1) | Control record no | Screen header/footer caption text (CTLCTR/CTLSCR) |
| SYSTEM_OPTION | OPTIONS (read via MENU16, option 8228) | Option number | Names the job queue the report job is submitted to |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to SFC758JQ) | n/a | User number, Id From, Id To, payroll year/month |

Note: this module writes nothing. The summary listing itself is produced by
SFC758JQ, whose data access is not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ USER_LICENSEE_ALLOCATION : "allocates licensee IDs to the user"
    LICENSEE_SATELLITE ||--o{ USER_LICENSEE_ALLOCATION : "allocated licensee ID"
    USER ||--o{ REPORT_JOB_REQUEST : "one request per accepted run"
    USER_LICENSEE_ALLOCATION ||--o{ REPORT_JOB_REQUEST : "range endpoints checked here"
    LICENSEE_SATELLITE ||--o{ REPORT_JOB_REQUEST : "range endpoints must exist"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    MENU_CONTROL ||--o| REPORT_JOB_REQUEST : "caption lines shown on the selection screen"

    USER {
        string PROFILE "signed-on profile (SDS)"
        numeric INNBR "internal user number from SGM580"
    }

    USER_LICENSEE_ALLOCATION {
        numeric USER_KEY "internal user number, key field, name not visible in staged usage"
        numeric SFULID "allocated licensee or satellite ID"
    }

    LICENSEE_SATELLITE {
        numeric ID_KEY "licensee ID, 3 digit key, name not visible in staged usage"
        string SFFRDS "licensee description"
    }

    REPORT_JOB_REQUEST {
        numeric USER_NO "internal user number 5 digit"
        numeric ID_FROM "Id From, 3 digit"
        numeric ID_TO "Id To, 3 digit"
        numeric PAYROLL_YM "teacher payroll YYYYMM, 6 digit"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO "8228"
        string JOB_QUEUE "target job queue"
    }

    MENU_CONTROL {
        string CTLCTR "header caption, 40 chars"
        string CTLSCR "footer caption, 78 chars"
    }
```

## 3. Entity Definitions

### 3.1 USER (via SGM580)

The signed-on profile (RTVUSRPRF in the controller) resolved by the shared
access check SGM580 into an internal user number, user level and school
number. Only the internal user number is used by this module after entry: it
drives the allocation pre-fill, the endpoint authorization checks, and is the
first parameter handed to SFC758JQ.

### 3.2 USER_LICENSEE_ALLOCATION (SFRUAL)

Rows linking one internal user number to one licensee/satellite ID (field
SFULID). The program SETLL/READE-scans them by user number to derive the
first/last allocated ID (pre-fill) and CHAINs them by (user number, entered
ID) to authorize each range endpoint. The file's DDS is not staged; the key
field names are not visible from usage -- the rest of the layout is "Unable to
determine from source code."

### 3.3 LICENSEE_SATELLITE (SFCMST)

The licensee/satellite/franchise master: one row per ID with a description
(SFFRDS, shown beside the input field). CHAINed three times per pass (both
endpoints at validation, plus the pre-fill lookups). Its DDS is not staged;
beyond the key (3-digit numeric ID) and SFFRDS the layout is "Unable to
determine from source code."

### 3.4 MENU_CONTROL (MENUCTL)

Record 1 supplies CTLCTR/CTLSCR caption lines for the screen (staged layout:
CTLNAM, CTLCTR 40, CTLSHT 10, CTLSCR 78, CTLUS1-5). Caption maintenance happens
outside this module.

### 3.5 SYSTEM_OPTION (OPTIONS via MENU16)

Option 8228 resolves to the job-queue name used for SBMJOB. The option's
storage semantics belong to MENU16/OPTIONS, not to this module.

### 3.6 REPORT_JOB_REQUEST (logical)

The parameter set SFC760CL submits with SFC758JQ: internal user number, Id
From, Id To and the teacher payroll year/month, each converted to character
for the command. There is no schedule component in this module.

## 4. Relationship Descriptions

- USER owns USER_LICENSEE_ALLOCATION rows; both range endpoints must match one
  of them (endpoint-only authorization -- IDs strictly between the endpoints
  are not checked here).
- Every allocated ID, and every endpoint, must exist in LICENSEE_SATELLITE;
  the master supplies the on-screen descriptions.
- One accepted run produces one REPORT_JOB_REQUEST; SYSTEM_OPTION supplies the
  queue for every submission; MENU_CONTROL supplies the panel captions.

## 5. Key Design Notes

1. The parameter set is the complete join between this module and SFC758JQ --
   no work file, no member name, no persisted state (unlike the WRKDLC-based
   sibling controllers).
2. The module writes nothing: it is read-only up to the moment of submission.
3. Allocation data drives both convenience (pre-fill) and security (endpoint
   checks) from the same file SFRUAL.

## 6. Known Gaps and Migration Notes

- SFC758JQ (unstaged) defines which teacher pay/commission files are read and
  how the ID range and user number are used -- "Unable to determine from
  source code."
- SFRUAL and SFCMST have no staged DDS; rebuilds must recover their full
  layouts from the live system.
- The allocation check covers only the two endpoints; a rebuild should decide
  whether the whole range must be authorized.
- DATGET/DATCHG are staged as 3-line placeholders; their internal behaviour is
  "Unable to determine from source code."

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD for S679, built from the staged SFC760CL.CLP, SFC760.RPG and SFC760FM.DSPF read end-to-end; no live system access. |

## 10. Validation Rules

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V1 | Id From | not zero | ERR,05 (no staged text); Id From locked | 22 |
| V2 | Id From | CHAIN SFRUAL key (INNUMB, WFIDFR) via KUAL1 | ERR,08 (no staged text); Id From locked | 22 |
| V3 | Id From | CHAIN SFCMST | WFRDSC blanked; ERR,07 (no staged text); Id From locked | 22 |
| V4 | Id To | not zero | ERR,06 (no staged text); Id To locked | 23 |
| V5 | Id To | CHAIN SFRUAL key (INNUMB, WFIDTO) via KUAL2 | ERR,08 (no staged text); Id To locked | 23 |
| V6 | Id To | CHAIN SFCMST | WTODSC blanked; ERR,07 (no staged text); Id To locked | 23 |
| V7 | Id range | not (Id To < Id From) | ERR,09 (no staged text); both fields locked | 22+23 |
| V8 | Payroll year/month | not zero | ERR,1 "Printing Year / Month must not be blank !"; locked | 21 |
| V9 | Payroll year/month | build YYYYMMDD (day 01), DAT507 YMD->DMY, SGM525 calendar validity | ERR,2 "Year/Month must be in YYYYMM format."; locked | 21 |
| V10 | Payroll year/month | DAT506 year-range (utility supplies its own text into ERROR) | utility message; locked | 21 |

Note: the validations run on every keypress except F1; V1-V7 are the
16/04/2016 "Add ID From and ID to" change and V8-V10 the original (2014)
year/month check. The ENDIF comment "WFRMTH<>0" at line 220 still names the
pre-2016 field (WFRMTH) -- copy residue of that change.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Licensee Id range | WFIDFR/WFIDTO + SFRUAL pre-fill | pre-scoped, endpoint-authorised |
| Payroll period | YYMM | teacher payroll year/month (YYYYMM) |
| Requester identity | INNUMB (internal user number, from SGM580) | first SBMJOB parameter |
| Print job request | CLP parameter set | user number, Id range, year/month (character form) |
| Commission summary | produced by SFC758JQ | out of staged scope |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SFRUAL | PF (keyed) | IF, SETLL/READE by user + CHAIN (KUAL1/KUAL2) | user-to-licensee allocations; no staged DDS |
| SFCMST | PF (keyed) | IF, CHAIN by 3-digit licensee ID | licensee/satellite master; no staged DDS |
| MENUCTL | PF | IF, CHAIN rec 1 (UC mark) | caption lines CTLCTR/CTLSCR |
| OPTIONS | PF | via MENU16 only | option 8228 job queue |
| SFC760FM | DSPF | EXFMT | screen |

Nothing is written by this module.

### 12.2 Key relationships

See section 9A (embedded ERD): SFRUAL is keyed by (internal user number,
licensee ID) -- the program uses a partial-key SETLL/READE scan (user only)
for the pre-fill and full-key CHAINs (user + ID) for the endpoint checks;
SFCMST is keyed by the licensee ID itself.

### 12.3 MENUCTL record layout (staged DDS)

Record RMENUCTL: CTLNAM(40, "SYSTEM NAME"), CTLCTR(40, "SYSTEM NAME
CENTERED"), CTLSHT(10, "SHORT NAME"), CTLSCR(78, "SCREEN NAME"),
CTLUS1..CTLUS5(10, "FASTPATH USER 01..05"). Record 1's CTLCTR/CTLSCR fill the
screen caption lines (the display file declares same-named fields).

### 12.4 SFRUAL and SFCMST (no staged definitions)

Field names visible from usage only. SFRUAL: first key field holds the
internal user number (proven by the partial-key SETLL/READE scan and by
KLIST KUAL1/KUAL2); the second key element is the licensee ID; the data field
referenced is SFULID (the allocated licensee/satellite ID). SFCMST: keyed on
the 3-digit numeric licensee ID (chained with WFIDFR/WFIDTO directly); the
description field SFFRDS is moved into 40A display fields. Everything else
about both layouts is "Unable to determine from source code."

## 13. Data Flow

1. SGM580 (controller) -> INNUMB internal user number (and cancel gate).
2. MENUCTL rec 1 -> CTLCTR/CTLSCR caption lines; DATE10 -> SYSDAT header date.
3. SFRUAL scan -> WFIDFR (first allocated ID) / WFIDTO (last allocated ID);
   SFCMST -> WFRDSC / WTODSC descriptions.
4. Panel fields -> validation chain (BR-03..BR-10); failures stay on the panel.
5. Accept: (user number, Id From, Id To, YYYYMM) -> SBMJOB SFC758JQ; queue
   from OPTIONS 8228 via MENU16; MSGJOBQ confirmation.
6. No data is persisted by this module -- the parameter set is the whole
   hand-off.

## 14. User Interface Analysis

SCRN1 (24x80 *DS3, CHGINPDFT(CS), PRINT keyword; CF01/CF02/CF07):

- Row 1: "SFC760" white; CTLCTR caption 40A (1/18, RI white); "Date.:" 1/63;
  SYSDAT 8Y0 (1/70, UL yellow, EDTWRD('  /  /    ') -> dd/mm/yyyy).
- Row 2: title "Licensee/Satellite Teacher Pay Summary" (2/18, RI white, two
  split literals in the source); "Time.:" 2/63; TIME field (2/70, UL yellow)
  -- never assigned by the program, so it displays blank (see 23.2).
- Row 7: "Id From...............:" white; WFIDFR 3Y0 (7/32, TRQ, EDTCDE(Z),
  DSPATR(RI)+DSPATR(PC) under indicator 22); WFRDSC 40A display (7/36).
- Row 9: "Id To.................:" white; WFIDTO 3Y0 (9/32, same attributes
  under indicator 23); WTODSC 40A display (9/36).
- Row 11: "Teacher Payroll YYYYMM:" white; YYMM 6Y0 (11/32, EDTCDE(Z),
  DSPATR(RI)+DSPATR(PC) under indicator 21).
- Row 20: ERROR 60A (HI red). Row 21: CTLSCR footer (MENUCTL caption).
- Row 22: "Cmd 01 = Return" white; "Cmd 07 = Accept Print" red. CF02 (F2) is
  enabled but has no legend and no handler (see 23.4).
- Error prompting: failed fields take reverse image + cursor position via
  indicators 21/22/23; the message appears on row 20.

## 15. Reports

This program produces no direct report. The licensee/satellite teacher pay
summary listing is produced by SFC758JQ; its spooled layout and the teacher
commission data it reads are "Unable to determine from source code." (the
batch job is not staged). The display file carries a file-level PRINT keyword
(screen-print facility) that no staged output specification uses.

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 | CALL (CLP) | 'SCH', profile, min level 1, PRGNM 'SFC760' -> internal user number, user level, school number, cancel code |
| SFC758JQ (job SFC758JQ) | SBMJOB | user number char(5), Id From char(3), Id To char(3), year/month char(6); no schedule attributes |
| MENU16 | CALL (CLP) | option 8228 -> values incl. job-queue name |
| MSGJOBQ | CALL (CLP) | submitted-job confirmation for SFC758JQ |
| SGM525 | CALL | date (8, DMY) -> error flag |
| DAT506 | CALL | date -> error flag + message written into ERROR |
| DAT507 | CALL (x2) | date + from/to format -> converted date |
| DATGET / DATCHG / DATE10 | CALL | system-date services (DATGET/DATCHG staged copies are 3-line stubs: internals "Unable to determine from source code.") |

## 17. Error Handling

- All validation failures place a message in the 60-char ERROR line (row 20,
  highlighted red) and lock/cursor-position the offending field (indicators
  21/22/23); the panel re-displays (GOTO START). Indicators 21-26 reset every
  pass (`MOVEA '000000' *IN,21`).
- The DAT506 utility text is written directly into ERROR by the utility
  (third parameter), then the field is locked and the screen re-displayed.
- No message-file usage; texts come from the in-program ERR E-list -- but the
  staged member defines items 01-02 only, so items 05/06/07/08/09 used by
  active code yield a blank error line (see 23.1).
- No monitor in the staged CLP: an SBMJOB failure or any escape after the
  screen returns surfaces on the controller job itself.

## 18. Security

- Entry: SGM580 access check issued by the controller -- user group 'SCH',
  minimum access level 1, `PRGNM 'SFC760'` (exact value; it matches the
  program itself, so there is **no cross-naming quirk**; no GETUSR call
  exists in this CLP). A non-'OK' cancel code ends the controller before the
  screen is shown, with no message from this module itself.
- Data scope: each entered range endpoint must exist in the signed-in user's
  SFRUAL allocations -- an in-program, per-user authorization that several
  sibling report modules lack. Only the endpoints are checked; the IDs
  between them are handed to the batch job as typed (see 23.5).
- Identity: the RPG does not re-derive the user; it trusts the internal user
  number returned by SGM580 into &INNBR and passed by parameter.
- Calling SFC760 directly (without the controller) always supplies INNUMB=0:
  the pre-fill is skipped and every SFRUAL endpoint check chains against user
  number 0, so acceptance requires allocations to exist for user 0 -- in
  practice the module is only usable through SFC760CL.
- Batch job: YES -- the listing runs as submitted job SFC758JQ, not in-job;
  whether SFC758JQ re-validates the range against the caller's allocations is
  "Unable to determine from source code." (SFC758JQ not staged).

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S679] --> CLP[SFC760CL]
  CLP --> S580[SGM580 access check]
  CLP --> PGM[SFC760]
  PGM --> DG[DATGET]
  PGM --> DC[DATCHG]
  PGM --> D10[DATE10]
  PGM --> D507[DAT507]
  PGM --> S525[SGM525]
  PGM --> D506[DAT506]
  CLP --> M16[MENU16 reads OPTIONS 8228]
  CLP --> SB[SBMJOB SFC758JQ]
  SB -.-> JQ[batch report job NOT STAGED]
  CLP --> MSG[MSGJOBQ]
```

Figure 3 -- call hierarchy (render separately). The DAT-suite members
themselves call further date utilities; those transitive internals are
outside the staged scope.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S679c [S679 components]
    CLP[SFC760CL]
    PGM[SFC760]
    DSP[SFC760FM]
  end
  PGM --> DSP
  PGM --> SFR[(SFRUAL)]
  PGM --> SFM[(SFCMST)]
  PGM --> MCT[(MENUCTL)]
  PGM --> DUT[SGM525 DAT506 DAT507 DATE10 DATGET DATCHG]
  CLP --> AUTH[SGM580]
  CLP --> OPT[(OPTIONS via MENU16)]
  CLP --> JOB[SFC758JQ batch job NOT STAGED]
  JOB -.-> PAY[(teacher commission data NOT STAGED)]
```

Figure 2 -- component dependency (render separately).

## 21. Logical Architecture

Three-tier pattern of the "menu report controller" family: (1) CLP
security/submission layer -- SGM580 gate, OPTIONS-driven queue resolution,
immediate SBMJOB, MSGJOBQ announcement; (2) RPG selection layer -- a read-only
validation and pre-fill shell that also carries the in-program data-scope rule
(endpoints inside the user's allocations); (3) batch consumer (SFC758JQ,
unstaged) -- the actual report engine. Coupling to the batch layer is by
convention only: four positional parameters, no contract or checks. Unlike the
WRKDLC-member controllers of the finance family (e.g. SPM122), this module
carries the whole request in the SBMJOB parameter list -- no work file
involved.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (the ERD standalone repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 ERR table incomplete -- five blank messages
The ERR E-list declares 15 entries x 60 characters, but only items 01 and 02
carry text (file end, lines 233-234). Active code displays ERR,05/06/07/08/09
for every ID-range failure; with the staged member these entries are blank,
so the user would see an empty error line plus the field lock (a download
truncation cannot be excluded). The intended wording is "Unable to determine
from source code."

### 23.2 Time header never filled
The TIME operation stores the clock into TTIME (line 79), but the panel field
TIME is never assigned anywhere in the program -- the "Time.:" header area
always displays blank, and TTIME itself is dead (never referenced).

### 23.3 Dead code and residue
QDATE/XDATE/XCENT/OTCENT/OTDATX are computed by DATGET/DATCHG at start-up but
never consumed -- residue of the schedule-check pattern other controllers use;
CURYM (line 88), VYY (line 178), the YYMM1/INYY1/INMM1 data structure, and
SDS fields QJOBN/QUSER are likewise dead. In the CLP, &XRUNDT/&XRUNTM/&XSCHDT/
&XSCHTM are declared (lines 28-31) though no schedule branch exists. The
MENUCTL CHAIN indicator 99 is never tested -- a caption read failure passes
silently (captions would stay blank). The ENDIF comment "WFRMTH<>0" (line 220)
still names the pre-2016 field.

### 23.4 CF02 enabled, unhandled, unlabelled
SCRN1 enables CF02, but there is no "Cmd 02" legend line and no *INKB handler;
F2 merely triggers a validation pass and a re-display. Its intended purpose is
"Unable to determine from source code."

### 23.5 Endpoint-only allocation check
Only WFIDFR and WFIDTO are chained against SFRUAL. A range spanning IDs that
are not allocated to the user is accepted at the panel and submitted verbatim;
whether SFC758JQ re-filters by allocation is "Unable to determine from source
code."

### 23.6 DEC-to-CHAR conversion in the controller
CHGVAR from DEC(3 0)/DEC(6 0) to CHAR right-justifies the value, so single/
double-digit IDs reach SFC758JQ with leading blanks; the batch job's handling
of that is "Unable to determine from source code."

### 23.7 Column-7 / change-marker audit
SFC760.RPG (235 lines): 65 comment lines (column 7 '*'), 0 column-7 '-'
change-comments. The "16045" numeric marks (15/04/2016 change) sit in the
sequence area on lines 13, 14, 43, 44, 47, 53, 90, 125, 174, and the '|'
marks (same change) on the allocation pre-fill and validation block (e.g.
lines 48-52, 91-108, 126-143, 146-167, 169-173); all have column 7 blank and
were treated as ACTIVE code (they are the core of this module's behaviour).
Raw bytes 0x9A (column 5 of 36 comment lines) and 0x98 (column 1 of the
START/END TAG lines 111/226) are download-corrupted sequence-area markers --
normalized to spaces in Appendix B; the TAG lines remain ACTIVE.
SFC760FM.DSPF: one non-ASCII byte (banner, line 6). SFC760CL.CLP: pure ASCII.

### 23.8 Menu number and OPTIONS 8228 semantics
The menu option number S679 comes from the module reference CSV, not from the
staged code; nothing in the module proves the menu position. OPTIONS option
8228 -- the family's print-job-queue option (the same option SPM798CL/S651
uses) -- decides the submission queue at runtime.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SFC760CL | CLP | Available (staged with module) | controller |
| SFC760 | RPG | Available (staged with module) | selection screen |
| SFC760FM | DSPF | Available (staged with module) | screen |
| SFC758JQ | RPG batch | **Not found** (not in staged set) | the report job itself |
| SGM580 | RPG | Available (staged, _SUBPROGRAMS) | school-user authority check |
| SGM525 | RPG | Available (staged, _SUBPROGRAMS) | calendar date validity |
| DAT506 | RPG | Available (staged with real content) | year-range validity + message |
| DAT507 | RPG | Available (CTLSRC, staged copy) | date format conversion |
| DATE10 | RPG | Available (CTLSRC, staged copy) | system date with century |
| DATGET | CLP | Staged 3-line stub -> Not found | system date |
| DATCHG | RPG | Staged 3-line stub -> Not found | date conversion |
| MENU16 | RPG | Available (staged copy) | OPTIONS lookup (8228) |
| MSGJOBQ | CLP | Available (CTLSRC, staged) | submitted-job confirmation |
| MENUCTL | PF | Available (CTLSRC; file definition staged) | menu caption lines |
| OPTIONS | PF | Available (staged, _SUBPROGRAMS) | option values (job queue) |
| SFRUAL | PF | Not found (no staged definition) | user-licensee allocations |
| SFCMST | PF | Not found (no staged definition) | licensee/satellite master |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders 01_SOURCE_FILE and 01_SOURCE_FILE\_SUBPROGRAMS,
with CTLSRC/MMSRC utilities marked Available per the project rule.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed verbatim below.
Non-printable EBCDIC-derived bytes from the download (0x9A/0x98 sequence-area
change markers) are normalized to spaces, trailing blanks are trimmed and the
lines are joined with LF; column-7 comment marks are preserved as staged.

### B.1 SFC760CL.CLP (controller, 74 lines)

```clp
/*===================================================================*/
/* Date    Name    Description                                       */
/* 160415  TAYLH   Add ID From and ID to                             */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC760')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)

             DCL        VAR(&FIDFR) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDFRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FIDTO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDTOC) TYPE(*CHAR) LEN(3)
/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/

             CALL       PGM(SFC760) PARM(&INNBR &KEY1 &FIDFR &FIDTO +
                          &YYMM)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&YYMMC) VALUE(&YYMM)
             CHGVAR     VAR(&FIDFRC) VALUE(&FIDFR)
             CHGVAR     VAR(&FIDTOC) VALUE(&FIDTO)

             SBMJOB     CMD(CALL PGM(SFC758JQ) PARM(&INNBRC &FIDFRC +
                          &FIDTOC &YYMMC)) JOB(SFC758JQ) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SFC758JQ')


 END:        ENDPGM
```

### B.2 SFC760.RPG (selection screen, 235 lines)

```rpg
     H*****************************************************************
     H*  PROGRAM NAME  :  SFC760                                      *
     H*  DESCRIPTION   :  Print licensee/Satellite Tchr Pay Summary   *
     H*                   This report showed the commission amount    *
     H*                   paid to teacher from Licensee.              *
     H*  DATE WRITTEN  :  05/02/2014                                  *
     H*  WRITTEN BY    :  TeeCH                                       *
     H*---------------------------------------------------------------*
     H* Date     Name     Description                                 *
     H* 181115   TAYLH    Correct bugs.Get Id description for id      *
     H*****************************************************************
     FSFC760FMCF  E                    WORKSTN
16045FSFCMST  IF  E           K        DISK
16045FSFRUAL  IF  E           K        DISK
     FMENUCTL IF  E                    DISK                           UC
     C*
     F*****************************************************************
     F******Calculation Specifications*********************************
     F*****************************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
     E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
     I***** Input Specification ***************************************
     I            DS
     I                                        1   60YYMM1
     I                                        1   40INYY1
     I                                        5   60INMM1
     I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     I*=====================================================================
     C*
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C                     PARM           XCMDKY  2
16045C                     PARM           WFIDFR  30
16045C                     PARM           WFIDTO  30
     C                     PARM           YYMM
     C*
16045C           KUAL1     KLIST
  |  C                     KFLD           INNUMB
  |  C                     KFLD           WFIDFR
  |  C*
  |  C           KUAL2     KLIST
  |  C                     KFLD           INNUMB
16045C                     KFLD           WFIDTO
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
     C** to retrieve current system date
     C*
     C                     CALL 'DATGET'
     C                     PARM 0         QDATE   60       system date
     C*
     C                     Z-ADD0         XCENT   10       system cent
     C                     Z-ADD0         XDATE   60       system date
     C*
     C                     CALL 'DATCHG'
     C                     PARM QDATE     XNDATE  60       in date
     C                     PARM 'SYS'     XNFORM  3        in format
     C                     PARM 'YMD'     OTFORX  3        out format
     C           XDATE     PARM 0         OTDATX  60       out date
     C           XCENT     PARM 0         OTCENT  10       out century
     C*
     C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DATE10'
     C                     PARM 0         SYSDAT           With Century
     C*
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SYSDAT    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C                     MOVELCURDTE    CURYM   60
     C*
16045C                     Z-ADD0         WFIDFR
  |  C                     Z-ADD0         WFIDTO
  |  C                     MOVEL*BLANK    WFRDSC
  |  C                     MOVEL*BLANK    WTODSC
  |  C           INNUMB    IFNE 0
  |  C           INNUMB    SETLLSFRUAL
  |  C           INNUMB    READESFRUAL                   98
  |  C           *IN98     DOWEQ'0'
  |  C           WFIDFR    IFEQ 0
  |  C                     Z-ADDSFULID    WFIDFR
  |  C                     ENDIF
  |  C                     Z-ADDSFULID    WFIDTO
  |  C           INNUMB    READESFRUAL                   98
  |  C                     ENDDO
  |  C*
  |  C           WFIDFR    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WFRDSC
  |  C           WFIDTO    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WTODSC
16045C                     ENDIF                           INNUMB<>0
     C*
     C           START     TAG
     C*
     C                     EXFMTSCRN1
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR  60
     C*
     C*--------------------Cmd 01 = Return
     C*
     C   KA                DO
     C                     MOVE 'KA'      XCMDKY
     C                     GOTO END
     C                     ENDDO                           KA
     C*
     C* Validate Frachise/Licensee Id from
16045C           WFIDFR    IFEQ 0
  |  C                     MOVELERR,05    ERROR
  |  C                     SETON                     22
  |  C                     GOTO START
  |  C                     ELSE
  |  C           KUAL1     CHAINSFRUAL               98
  |  C   98                DO
  |  C                     MOVELERR,08    ERROR
  |  C                     SETON                     22
  |  C                     GOTO START
  |  C                     ENDDO
  |  C           WFIDFR    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WFRDSC
  |  C   98                DO
  |  C                     MOVEL*BLANK    WFRDSC
  |  C                     MOVELERR,07    ERROR
  |  C                     SETON                     22
  |  C                     GOTO START
  |  C                     ENDDO
  |  C                     ENDIF
  |  C*
  |  C* Validate Frachise/Licensee Id to
  |  C           WFIDTO    IFEQ 0
  |  C                     MOVELERR,06    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ELSE
  |  C           KUAL2     CHAINSFRUAL               98
  |  C   98                DO
  |  C                     MOVELERR,08    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ENDDO
  |  C*
  |  C           WFIDTO    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WTODSC
  |  C   98                DO
  |  C                     MOVEL*BLANK    WTODSC
  |  C                     MOVELERR,07    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ENDDO
  |  C                     ENDIF
  |  C*
  |  C* Validate Licensee Id From >= Licensee To
  |  C           WFIDTO    IFLT WFIDFR
  |  C                     MOVELERR,09    ERROR
  |  C                     SETON                     2223
  |  C                     GOTO START
16045C                     ENDIF
     C*
     C* Validate Generate Yr/Mth
     C*
     C                     MOVELYYMM      VYY     40
     C*
     C** Validate Year and month FROM
     C*
     C           YYMM      IFEQ *ZERO
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDYYMM      TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
     C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF                           WFRMTH<>0
     C*
     C  NKG                GOTO START
     C*                                                                -----
     C                     MOVE 'KG'      XCMDKY
     C*                                                                -----
     C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*
     O* T A B L E S
     O*=====================================================================
**
      Printing Year / Month must not be blank !                     01
   Year/Month must be in YYYYMM format.                             02
      *****************************************************************
```

### B.3 SFC760FM.DSPF (screen, 55 lines)

```dds
     A*%%TS  SD  20150604  145154  TAYLH       REL-V7R1M0  5770-WDS
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      PRINT
     A*****************************************************************
     A          R SCRN1
     A*%%TS  SD  20150604  145154  TAYLH       REL-V7R1M0  5770-WDS
     A                                      CF01
     A                                      CF07
     A                                      CF02
     A                                  1  2'SFC760'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 18DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 63'Date.:'
     A                                      COLOR(WHT)
     A                                  2 18' Licensee/Satellite Teacher Pay Su-
     A                                      mmmary'
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 63'Time.:'
     A                                      COLOR(WHT)
     A                                  2 70TIME
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A            ERROR         60A  O 20 11DSPATR(HI)
     A                                      COLOR(RED)
     A            CTLSCR        78A  O 21  2COLOR(WHT)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 22 59'Cmd 07 = Accept Print'
     A                                      COLOR(RED)
     A            SYSDAT         8Y 0O  1 70DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  7  7'Id From...............:'
     A                                      COLOR(WHT)
     A            WFIDFR         3Y 0B  7 32COLOR(TRQ)
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A            WFRDSC        40A  O  7 36
     A            WFIDTO         3Y 0B  9 32COLOR(TRQ)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A            WTODSC        40A  O  9 36
     A                                 11  7'Teacher Payroll YYYYMM:'
     A                                      COLOR(WHT)
     A            YYMM           6Y 0B 11 32EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                  9  7'Id To.................:'
     A                                      COLOR(WHT)
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch-8 prompt (col-7 comment rule included) | 2026-12-20 | Generated for S679 from staged sources; ASCII only, no rendered images; mermaid fenced blocks for all figures. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S679 | SFC760CL | CALL | entry |
| SFC760CL | SGM580 | CALL | always (access gate) |
| SFC760CL | SFC760 | CALL | always, after gate passes |
| SFC760 | MENUCTL | file OPEN/CHAIN/CLOSE | start-up |
| SFC760 | SFRUAL | file SETLL/READE + CHAIN | scan when user number <> 0; CHAIN every pass |
| SFC760 | SFCMST | file CHAIN | pre-fill + every validation pass |
| SFC760 | DATGET, DATCHG, DATE10 | CALL | start-up |
| SFC760 | DAT507, SGM525, DAT506 | CALL | year/month validation |
| SFC760CL | MENU16 | CALL | after accept |
| SFC760CL | SFC758JQ | SBMJOB (job SFC758JQ) | after accept; immediate; queue from OPTIONS 8228 |
| SFC760CL | MSGJOBQ | CALL | after submit |
