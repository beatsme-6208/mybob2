# STC676 -- View/Print Individual Tchr Payroll
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency Graph | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- Entity Relationship Diagram | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A and Section 12.1 |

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

The View/Print Individual Tchr Payroll module (STC676CL/STC676, menu S No 501, also listed
as S No 406) lets an
authorised school user query and open the payroll detail view for ONE teacher over a
payroll period (From/To YYYYMM). It is a read-only enquiry gate: it validates the teacher
and the period, decides whether the user may see the teacher's payroll (YMS class
commission records first, Licensee/Satellite records as a fallback, with franchise-view
authority), and then hands the request to the detail view/print program STC677. The module
performs no writes of its own.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path | Role |
|---|---|---|---|---|
| STC676CL.CLP | CLP | 31 | 01_SOURCE_FILE\STC676_View_Print_Individual_Teacher_Payroll\ | Controller: SGM580 auth, CALL STC676 |
| STC676.RPG | RPG OPM | 348 | 01_SOURCE_FILE\STC676_View_Print_Individual_Teacher_Payroll\ | Main program: validation + authority scan + dispatch |
| STC676FM.DSPF | DDS DSPF | 56 | 01_SOURCE_FILE\STC676_View_Print_Individual_Teacher_Payroll\ | SCRN1 entry screen |

Reference sources consulted (staged elsewhere): STCMST.pf (SST930 copy), SCHPAL.pf,
SCHUALL1.lf, MENUCTL.pf, SGM527.rpg, SGM525.rpg, DAT506.rpg, DAT507.rpg, SST508.rpg,
STC501.rpg (all _SUBPROGRAMS).

### 1.2 Scope

In scope: the SCRN1 entry screen, teacher validation, period validation, the YMS /
Licensee-Satellite payroll authority scan, franchise-view authority setup, and the hand-off
to STC677 / STC501. Out of scope (sources not staged): STC677 (detail view/print), the
STCLPRL3 / SFLPRDL7 / MKTSLP / SFRUAL file layouts.

---

## 2. Program Overview

### 2.1 STC676CL (CL controller)

Declares the standard control variables (&MINLVL=1, &PRGNM='STC676'), retrieves the IBM i
user profile (RTVUSRPRF), calls SGM580 with type 'SCH', the user profile, minimum level 1,
and program name 'STC676'. If the returned cancel code is not 'OK', the program ends
silently. Otherwise it calls STC676 passing the internal user number (&INNBR).

### 2.2 STC676 (RPG OPM main program)

Header: written 14/04/2008 by TeeCH ("Print Teacher Payroll Listing"); modified 30/10/2014
(TAYLH: authority check to access records, validate report YM from/to), 17/05/2016 (TAYLH:
read Licensee/Satellite payroll, remove franchise...), 09/06/2016 (TAYLH: add fields in
SFLPRD). Accepts one parameter: INNUMB (5,0 internal user number). Structure:

- **Startup:** open/chain/close MENUCTL (key 1) for header text; DATE10 + DAT507 for the
  system date; franchise-view authority setup (SCHUALL1, SCHPAL for 'STC677', MKTSLP).
- **Main loop (START tag):** EXFMT SCRN1; clear error indicators 21-26 and ERROR field;
  route on function keys: KA (Cmd01) ends; KC (Cmd03) calls STC501 teacher search;
  otherwise run subroutine VALIDT and, if Cmd07 (KG) is active and validation passed, call
  STC677 with teacher number + From/To months.
- **VALIDT subroutine:** teacher checks (ERR,3/ERR,4, name via SST508), From month checks
  (ERR,1/ERR,8 + DAT506), To month checks (ERR,2/ERR,9 + DAT506), range check (ERR,5),
  then the YMS/Licensee authority scan (indicators 10/11/12/61, errors ERR,6/ERR,7).
- **RTRNAM subroutine:** SST508 name assembly from the STCMST record.

### 2.3 STC676FM (DDS display file)

One record format SCRN1 (24x80): program id 'STC676' at row 1 col 2; centred system name
(CTLCTR) row 1 col 18; date/time row 1-2 col 63+; title 'Teacher Payroll Enquiry' row 2
col 18; Teacher # input (TNUM, row 8) with resolved name (TNAME, row 8 col 41); From
Payroll YYYYMM (FRYM, row 10) and To Payroll YYYYMM (TOYM, row 12) inputs; ERROR message
field (row 20, red); footer CTLSCR row 21; action-key line row 22: "Cmd 01 = Return",
"Cmd 03 = Search Teacher", "Cmd 07 = Accept". Function keys CF01, CF03, CF07. Error
indicators 21/22/23 drive display highlighting (DSPATR) on TNUM/FRYM/TOYM.

---

## 3. Functional Specification

### 3.1 Entry (SCRN1) and command routing

On entry the screen shows the teacher number, resolved teacher name, From/To payroll
months, system date/time, and the action-key line. Cmd01 returns to the menu. Cmd03 opens
the shared teacher search (STC501) and keeps the returned teacher number. Every return of
control runs the validation chain; the detail view is dispatched only on Cmd07 (Accept).

### 3.2 Franchise-view authority setup (startup)

Before the screen opens, the program computes one decision: does the user hold "franchise
view" authority (indicator 61, source label 'View FRC')? It chains SCHUALL1 for the user
with access flag 'Y' (access level 0 when no record); chains SCHPAL for program 'STC677'
and, when found, grants authority if the user's access level meets or exceeds the special
access level (SCHPSL); chains MKTSLP for the user and grants authority when the record type
(MKSTYP) is 'C'.

### 3.3 Validation chain (VALIDT)

1. Teacher number must not be zero (ERR,3); must exist in STCMST (ERR,4); on success the
   display name is assembled by SST508 from the three name components.
2. From Payroll YYYYMM must not be zero (ERR,1); expanded to day 01 and validated as a
   calendar date by SGM525 (ERR,8) and against the year range by DAT506 (its own error
   text is passed through).
3. To Payroll YYYYMM: same checks (ERR,2 / ERR,9 / DAT506).
4. To must not be earlier than From (ERR,5).
5. Authority scan (see 3.4).

### 3.4 Authority scan

YMS scan: SETLL STCLPRL3 at (teacher number, From month); READE loop over the teacher's
records; stop when the record's pay month (STCPYM) exceeds the To month; for each record in
period, set "records found" (indicator 10) and call SGM527 (user number, school number
work field, status flag). When SGM527 returns 'Y', set the authority flag (indicator 11)
and stop. NOTE: the school number work field is never assigned in this program (always
zero) -- see Section 23 and Known Gaps.

Licensee/Satellite fallback (only when no YMS record was found): reset "records found"
(indicator 12); SETLL/READE SFLPRDL7 over the teacher's records; skip records whose pay
month (SFLTPY) exceeds the To month (leave loop); skip records whose status (SFLSTS) is
not 'P'; when franchise view authority is absent, chain SFRUAL on (user number, licensee
ID SFLLID) -- the staged source sets the authority flag when this chain FAILS (apparently
inverted; see Section 23); set "records found" (indicator 12).

Outcome: no record in either source -> ERR,6 ("There is no payroll rec for this
teacher."). Records exist but authority flag off and franchise view off -> ERR,7 ("You are
not authorised to view this teacher payroll."). Otherwise validation completes and, on
Cmd07, STC677 is called.

### 3.5 Dispatch to STC677

STC677 receives: teacher number (TNUM), From payroll month (FRYM), To payroll month (TOYM).
Its behaviour (detail view and print) is not staged: Unable to determine from source code.
After it returns, the main loop redisplays SCRN1.

---

## 4. Logical Application Structure

```
STC676CL (CLP controller)
  +-- SGM580          auth gate (MINLVL 1, PRGNM 'STC676')
  +-- STC676          RPG OPM main program
        +-- DATE10    system date (century)
        +-- DAT507    date format conversion
        +-- SST508    teacher name assembly (RTRNAM)
        +-- STC501    teacher search popup (Cmd03)
        +-- SGM525    calendar date validation
        +-- DAT506    year range validation
        +-- SGM527    school access authority check
        +-- STC677    detail view/print (Cmd07, after validation)
```

Single-threaded, screen-driven, no batch processing, no database writes.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu selection -> STC676CL -> SGM580 check (silent exit on failure).
2. Startup: MENUCTL header; system date; franchise-view authority decision.
3. SCRN1 displayed; user routes via Cmd01/Cmd03/Enter/Cmd07.
4. On Enter/Cmd07: validation chain (teacher, From month, To month, range), then the
   YMS/Licensee authority scan.
5. On Cmd07 with a clean validation: CALL STC677 (teacher + period).
6. Loop back to SCRN1 after every action; Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: View/Print Individual Tchr Payroll] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Startup authority setup, read SCHUALL1, SCHPAL for STC677, MKTSLP]
    D --> E[SCRN1: Teacher Payroll Enquiry opens]
    E --> F{User action on SCRN1}
    F -- Cmd01 Return --> G[Exit module]
    F -- Cmd03 Search Teacher --> H[Open STC501, keep returned teacher number] --> E
    F -- Enter or Cmd07 --> I{Teacher number not zero and exists?}
    I -- no --> J[Error: teacher number blank or not exist] --> E
    I -- yes --> K{From and To YYYYMM present and valid, To not earlier than From?}
    K -- no --> L[Error: period blank, invalid format, or range reversed] --> E
    K -- yes --> M{YMS payroll records for teacher in period?}
    M -- yes --> N{School authority confirmed via SGM527 for any record?}
    N -- yes --> O[Authority flag set]
    N -- no --> P{Licensee records found?}
    M -- no --> Q{Licensee/Satellite payroll records with status P in period?}
    Q -- no --> R[Error: no payroll record for this teacher] --> E
    Q -- yes --> S{Franchise view authority or franchise user link result}
    S --> T{Authority established or franchise view?}
    O --> T
    P -- yes --> T
    T -- no --> U[Error: not authorised to view this teacher payroll] --> E
    T -- yes --> V{Cmd07 pressed?}
    V -- no --> E
    V -- yes --> W[Call STC677 with teacher number and From/To months] --> E
```

---

## 6. Decision Logic

| Decision Point | Condition | True | False |
|---|---|---|---|
| CL auth gate | CANCOD = 'OK' from SGM580 | CALL STC676 | End silently |
| Franchise view (startup) | SCHALN >= SCHPSL for 'STC677', or MKTSLP type 'C' | Indicator 61 on | Indicator 61 off |
| Teacher check | TNUM = 0 | ERR,3, back to START | continue |
| Teacher check | STCMST chain found | name via SST508, continue | ERR,4, back to START |
| From month | FRYM = 0 | ERR,1, back to START | continue |
| From month | SGM525 flags invalid | ERR,8, back to START | continue |
| From month | DAT506 flags year range | DAT506 error text, back to START | continue |
| To month | TOYM = 0 | ERR,2, back to START | continue |
| To month | SGM525 flags invalid | ERR,9, back to START | continue |
| Range | TOYM < FRYM | ERR,5, back to START | continue |
| YMS scan | record STCPYM > TOYM | stop scan | check authority on record |
| YMS scan | SGM527 returns 'Y' | indicator 11 on, stop scan | read next record |
| Licensee fallback | SFLTPY > TOYM | leave scan loop | continue record |
| Licensee fallback | SFLSTS not 'P' | skip record | authority branch |
| Licensee fallback | indicator 61 off and SFRUAL chain fails | indicator 11 on (as staged) | indicator 12 on |
| Outcome | no record found (indicator 12 off) | ERR,6, back to START | continue |
| Outcome | indicator 11 off and indicator 61 off | ERR,7, back to START | continue |
| Dispatch | Cmd07 (KG) active after clean validation | CALL STC677 | back to START |

---

## 7. State Transitions

This module holds no persistent state; its "states" are screen modes and indicator flags.

| State | Entry | Exit | Notes |
|---|---|---|---|
| Entry screen active (SCRN1) | Startup or after any action | Cmd01 (exit), Cmd03 (search), Enter/Cmd07 (validate) | Error indicators 21-26 cleared on every redisply |
| Validating | Enter/Cmd07 pressed | Back to SCRN1 on first failure; authority scan on success | VALIDT subroutine |
| Authority scan running | Validation passed | Scan complete (flags 10/11/12) | YMS first, Licensee fallback |
| Detail view (STC677) | Cmd07 + clean validation | Return to SCRN1 loop | STC677 internals unknown |
| Module ended | Cmd01 | -- | SETON LR, RETRN |

---

## 8. Business Rules

(Embedded from STC676-Business-Rules-Wiki.md; full detail with impact statements is in
that document.)

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. STC676CL retrieves
the IBM i user profile and calls SGM580 (school type 'SCH', minimum access level 1, program
name 'STC676') before launching STC676. If the check fails, the program ends silently.
Source: STC676CL.CLP lines 13-23.

### BR-002: Franchise View Authority Is Determined at Startup

The user holds "franchise view" authority (indicator 61, 'View FRC') when either their
access level (SCHUALL1 for flag 'Y'; zero when no record) meets or exceeds the special
access level required by program STC677 (SCHPAL), or they have a Sales Team/Staff record
(MKTSLP) of type 'C'.
Source: STC676.RPG lines 47-50, 75-94.

### BR-003: Teacher Number Is Required and Must Exist

The Teacher Number must not be zero and must exist in the Teacher Master; the display name
is assembled by SST508 from the three name components. Errors: "Teacher Number must not be
blank !" / "Teacher Not exist, please check !".
Source: STC676.RPG VALIDT lines 146-163.

### BR-004: From Payroll YYYYMM Is Required and Must Be Valid

Must not be zero; expanded to day 01 and validated as a real calendar date (SGM525) and
against the permitted year range (DAT506). Errors: ERR,1 / ERR,8 / DAT506 text.
Source: STC676.RPG VALIDT lines 167-204.

### BR-005: To Payroll YYYYMM Is Required and Must Be Valid

Same validation pattern as the From month. Errors: ERR,2 / ERR,9.
Source: STC676.RPG VALIDT lines 208-245.

### BR-006: To Period Must Not Precede From Period

TOYM < FRYM -> "Payroll YYYYMM To must not be earlier than YYYYMM From !".
Source: STC676.RPG VALIDT lines 247-251.

### BR-007: YMS Class Commission Records Are Checked First, Per-Record School Authority

STCLPRL3 is scanned for the teacher from the From month; per record in period, SGM527 is
called with the user number and a school number; authority confirmed ('Y') sets the
authority flag and stops the scan. Anomaly: the school number work field (STRNUM) is never
assigned in this program (always zero).
Source: STC676.RPG lines 255-279; STRNUM referenced once (line 272), never assigned.

### BR-008: Licensee/Satellite Payroll Is the Fallback Source

Only when no YMS record exists: SFLPRDL7 is scanned; only status 'P' records count; pay
month must not exceed the To month; when franchise view authority is absent, SFRUAL is
chained on (user number, licensee ID). Anomaly: as staged, the authority flag is set when
the SFRUAL link is NOT found (inverted relative to the YMS branch).
Source: STC676.RPG lines 282-314.

### BR-009: No Records / No Authority Errors

No record in either source -> "There is no payroll rec for this teacher." Records exist but
no authority and no franchise view -> "You are not authorised to view this teacher
payroll."
Source: STC676.RPG lines 309-319.

### BR-010: The Detail View Is Performed by STC677 on Cmd07 Only

Validation runs on every return of control; STC677 (teacher number, From month, To month)
is called only on Cmd07 with a clean validation. STC677 content: Unable to determine from
source code (not staged).
Source: STC676.RPG lines 122-131.

### BR-011: Teacher Search Fills the Teacher Number

Cmd03 opens STC501 with the current teacher number; the returned number is kept and the
screen redisplays for normal validation.
Source: STC676.RPG lines 111-116.

### BR-012: The Module Is Read-Only

All files are opened input-only; no WRITE/UPDAT/DELT operations exist in STC676.
Source: STC676.RPG F-specs lines 13-21; program body.

---

## 9. User Stories

(Embedded from STC676-User-Stories.md.)

### US-001 | Secure Access to View/Print Individual Tchr Payroll

**As a** School Administration user, **I want to** be sure that only authorised staff can
open the module, **so that** teacher payroll information is protected from unauthorised
viewing.

Acceptance criteria:
- Only users with a School User account and access level 1 or higher are allowed in (SGM580
  check); everyone else is turned away before the screen is shown, with no error message.
- On success the Teacher Payroll Enquiry screen (SCRN1) opens.

### US-002 | Look Up a Teacher from the Teacher Search

**As a** School Administration user, **I want to** open the shared teacher search from the
enquiry screen instead of typing a teacher number, **so that** I can select the correct
teacher without leaving the module.

Acceptance criteria:
- Cmd03 opens STC501 with the current teacher number; a picked teacher number is kept and
  the screen redisplays; cancel leaves the screen for normal validation.

### US-003 | View One Teacher's Payroll for a Chosen Period

**As a** School Administration user, **I want to** enter a teacher number and a From/To
payroll period, then open the payroll detail view, **so that** I can review or print one
teacher's payroll for that period.

Acceptance criteria:
- SCRN1 shows teacher number/name, From/To payroll months, date/time, and the action-key
  line (Cmd01/Cmd03/Cmd07).
- Cmd07 with valid inputs and passed authority checks calls STC677 with the teacher number
  and period months; Enter alone validates without opening the detail view.
- After STC677 returns, SCRN1 is re-displayed; Cmd01 exits the module.
- The content of STC677: Unable to determine from source code (not staged).

### US-004 | Payroll Data Is Protected by School and Franchise Authority

**As a** Teacher Payroll Administrator, **I want to** ensure that a user can only view a
teacher's payroll when the user's school access covers the payroll records, or holds
franchise view authority, **so that** payroll data of teachers outside the user's schools
stays confidential.

Acceptance criteria:
- Franchise view authority is decided at startup (SCHUALL1 level vs SCHPAL special level
  for STC677, or MKTSLP type 'C').
- YMS records undergo a per-record school authority check; Licensee/Satellite records
  (status 'P') fall back to franchise view / franchise user link rules.
- With records but no authority, "You are not authorised to view this teacher payroll." is
  shown and no detail view opens.
- Note: two source-level anomalies (unassigned school number; inverted link test) are
  flagged in the wiki; criteria state intended behaviour and require production
  verification.

### US-005 | Clear Error Guidance When the Request Cannot Be Processed

**As a** School Administration user, **I want** specific messages when my request is
rejected, **so that** I know exactly what to correct.

Acceptance criteria:
- Zero teacher -> ERR,3; unknown teacher -> ERR,4; zero/invalid From -> ERR,1/ERR,8;
  zero/invalid To -> ERR,2/ERR,9; reversed range -> ERR,5; no records -> ERR,6; no
  authority -> ERR,7. Entered values remain for correction.

---

## 9A. Embedded ERD (Business View)

(Full content of STC676-ERD.md -- not summarised.)

> **Module:** View/Print Individual Tchr Payroll (STC676CL / STC676)
> **Physical Files:** STCLPRL3, SFLPRDL7, STCMST, MENUCTL, SCHPAL, SCHUALL1 (over SCHUAL), MKTSLP, SFRUAL

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| YMS Class Commission Payroll | STCLPRL3 | SCSRC | Teacher Number + month (inferred) | Primary source scanned for the teacher in the period; drives the per-record school authority check |
| Licensee/Satellite Payroll | SFLPRDL7 | SCSRC | Teacher Number (inferred) | Fallback source when no YMS record exists; only status 'P' records count |
| Teacher Master | STCMST | SCSRC | Teacher Number (STCNUM) | Teacher existence validation; three name parts for display name (SST508) |
| Program Access Level | SCHPAL | SCSRC | Program Name (SCHPGM) | Startup franchise-view authority: special level required by STC677 |
| User School Access | SCHUALL1 (logical over SCHUAL) | SCSRC | User Number + Access Flag (+ School Number) | Startup franchise-view authority: user access level with flag 'Y' |
| Sales Team/Staff | MKTSLP | SCSRC | User Number (chained) | Startup franchise-view authority when record type is 'C' |
| Franchise User Link | SFRUAL | SCSRC | User Number + Licensee ID | Per-record authority for Licensee/Satellite payroll records |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

### 9A.2 Entity Definitions

#### 9A.2.1 YMS Class Commission Payroll (STCLPRL3)

Payroll records generated by the YMS class commission process. Scanned for the teacher from
the From month; drives the primary authority check. Read-only.

> **Gap:** file source not staged. Fields below are provable from STC676.RPG usage only.
> Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | TNUM (via KLIST KLPRL3) | Numeric | Key 1 (inferred) | Screen teacher number matched against this key field |
| From Month Position Key | FRYM (via KLIST KLPRL3) | Numeric 6,0 | Key 2 (inferred) | SETLL positions at teacher's first record at/after From month |
| Pay Month | STCPYM | Numeric 6,0 | -- | YYYYMM; scan stops when this exceeds the To month |

#### 9A.2.2 Licensee/Satellite Payroll (SFLPRDL7)

Payroll records for Licensee/Satellite teachers; fallback source. Read-only.

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | TNUM | Numeric | Key (inferred) | SETLL/READE position field |
| Pay Month | SFLTPY | Numeric 6,0 | -- | YYYYMM; scan stops when this exceeds the To month |
| Record Status | SFLSTS | Character 1 | -- | Only 'P' (payable) records are processed |
| Licensee ID | SFLLID | Character | -- | Second component of the franchise user link check (SFRUAL) |

#### 9A.2.3 Teacher Master (STCMST)

Register of teachers. Read-only; validates the teacher number and supplies the three name
parts. Source: 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | Unique identifier |
| First Name (Surname) | STFNAM | Character 12 | -- | Name part 1 for SST508 |
| Middle or Last Name | STLNAM | Character 16 | -- | Name part 2 for SST508 |
| Last or Maiden Name | STONAM | Character 16 | -- | Name part 3 for SST508 |

#### 9A.2.4 Program Access Level (SCHPAL)

Source: 01_SOURCE_FILE\_SUBPROGRAMS\SCHPAL.pf (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Program Name | SCHPGM | Character 8 | PK | Chained with 'STC677' |
| Program Access Level | SCHPCL | Numeric 1,0 | -- | Not used by STC676 |
| Special Access Level | SCHPSL | Numeric 1,0 | -- | Meeting it grants franchise view authority |

#### 9A.2.5 User School Access (SCHUALL1 over SCHUAL)

Source: 01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf (staged copy): UNIQUE logical, PFILE
(SCHUAL), keys SCHNUM, SCHDFS (DESCEND), STRNUM.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | Key 1 | Chained with INNUMB |
| Access Flag | SCHDFS | Character 1 | Key 2 (DESCEND) | Chained with 'Y' -- user-level access row |
| Store Number | STRNUM | Numeric 3,0 | Key 3 | Not supplied by the STC676 2-field KLIST |
| Access Level | SCHALN | Numeric | -- | Compared with SCHPSL for STC677 |

#### 9A.2.6 Sales Team/Staff (MKTSLP)

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | (chained by INNUMB) | Numeric | Key (inferred) | Chained with the current user's internal number |
| Staff Type | MKSTYP | Character 1 | -- | Value 'C' grants franchise view authority |

#### 9A.2.7 Franchise User Link (SFRUAL)

> **Gap:** file source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | INNUMB (via KLIST KFRC) | Numeric | Key 1 (inferred) | Current user's internal number |
| Licensee ID | SFLLID (via KLIST KFRC) | Character | Key 2 (inferred) | From the Licensee/Satellite payroll record |

#### 9A.2.8 System Control (MENUCTL)

Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | SCRN1 header row 1 |
| Screen Title | CTLSCR | Character 78 | SCRN1 footer row 21 |

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database-level constraints).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | YMS Class Commission Payroll | Teacher Master | STCLPRL3 -> STCMST | Many-to-one, read-only | Inferred | Payroll records carry a teacher number validated against the Teacher Master on SCRN1 |
| R-002 | Licensee/Satellite Payroll | Teacher Master | SFLPRDL7 -> STCMST | Many-to-one, read-only | Inferred | Same teacher validation applies to the fallback source |
| R-003 | Licensee/Satellite Payroll | Franchise User Link | SFLPRDL7 -> SFRUAL | Many-to-one, read-only | Confirmed | Each payable Licensee record's licensee ID is chained against SFRUAL with the user number when franchise view authority is absent |
| R-004 | YMS Class Commission Payroll | (school authority check) | STCLPRL3 -> SGM527 | n/a (utility check) | Confirmed with anomaly | The per-record check calls SGM527 with a school number work field that is never assigned (always zero) |
| R-005 | Program Access Level / User School Access / Sales Team/Staff | Franchise View Decision | SCHPAL + SCHUALL1 + MKTSLP | n/a (startup decision) | Confirmed | Three independent references combine into the franchise-view authority flag |
| R-006 | System Control | Entry Screen | MENUCTL -> SCRN1 | n/a (screen header) | Confirmed | Header/footer text read at startup; no writes |

### 9A.4 Key Design Notes

- Two-source scan order: YMS first, Licensee/Satellite only as fallback.
- Status filter ('P') applies to Licensee/Satellite records only.
- Authority flag (indicator 11) is set on authority confirmation in the YMS branch and, in
  the Licensee branch, when the franchise link is NOT found -- opposite meanings (flagged).
- Franchise view authority (indicator 61) is decided once at startup.
- Read-only module; all detail output happens in STC677.
- Periods are 6-digit YYYYMM numerics expanded to day 01 for validation.

### 9A.5 ERD Diagram (fig4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    YMS_CLASS_COMMISSION_PAYROLL {
        numeric TeacherNumber FK
        numeric FromMonthKey
        numeric PayMonth
    }
    LIC_SAT_PAYROLL {
        numeric TeacherNumber FK
        numeric PayMonth
        string RecordStatus
        string LicenseeId
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    FRANCHISE_USER_LINK {
        numeric UserNumber FK
        string LicenseeId FK
    }
    PROGRAM_ACCESS_LEVEL {
        string ProgramName PK
        numeric ProgramAccessLevel
        numeric SpecialAccessLevel
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        string AccessFlag PK
        numeric SchoolNumber PK
        numeric AccessLevel
    }
    SALES_TEAM_STAFF {
        numeric UserNumber PK
        string StaffType
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    YMS_CLASS_COMMISSION_PAYROLL }o--|| TEACHER_MASTER : "payroll of teacher"
    LIC_SAT_PAYROLL }o--|| TEACHER_MASTER : "payroll of teacher"
    LIC_SAT_PAYROLL }o--|| FRANCHISE_USER_LINK : "licensee checked against link"
    SYSTEM_CONTROL ||--o{ YMS_CLASS_COMMISSION_PAYROLL : "screen header for"
```

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | Failure Message |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number | Not zero | ERR,3 "Teacher Number must not be blank !" |
| V-002 | SCRN1 | Teacher Number | Exists in STCMST | ERR,4 "Teacher Not exist, please check !" |
| V-003 | SCRN1 | From Payroll YYYYMM | Not zero | ERR,1 "Payroll YYYYMM From must not be blank !" |
| V-004 | SCRN1 | From Payroll YYYYMM | Valid calendar month (SGM525, day 01) | ERR,8 "From YYYYMM must be in YYYYMM format." |
| V-005 | SCRN1 | From Payroll YYYYMM | Year range (DAT506) | DAT506 error text |
| V-006 | SCRN1 | To Payroll YYYYMM | Not zero | ERR,2 "Payroll YYYYMM To must not be blank !" |
| V-007 | SCRN1 | To Payroll YYYYMM | Valid calendar month (SGM525, day 01) | ERR,9 "To YYYYMM must be in YYYYMM format." |
| V-008 | SCRN1 | To Payroll YYYYMM | Year range (DAT506) | DAT506 error text |
| V-009 | SCRN1 | From vs To | To >= From | ERR,5 "Payroll YYYYMM To must not be earlier than YYYYMM From !" |
| V-010 | (program) | Payroll records | >= 1 YMS or payable Licensee record in period | ERR,6 "There is no payroll rec for this teacher." |
| V-011 | (program) | Authority | SGM527 confirmation or franchise view/link | ERR,7 "You are not authorised to view this teacher payroll." |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Teacher Payroll Enquiry request | Screen transaction | Teacher number + From/To period, validated and dispatched to STC677 |
| Franchise view authority | Derived flag (indicator 61) | Startup decision allowing broad payroll view |
| Authority flag | Derived flag (indicator 11) | Result of the per-record authority scan |
| Teacher display name | Derived value | SST508 assembly of STCMST name parts |

---

## 12. Database Analysis

### 12.1 STCLPRL3 -- YMS Class Commission Payroll

Scanned (SETLL/READE) for the teacher from the From month; per-record SGM527 school check.
File definition not staged: Unable to determine from source code (full layout). Fields used:
teacher number (key 1), month position key (key 2), STCPYM (pay month).

### 12.2 SFLPRDL7 -- Licensee/Satellite Payroll

Fallback scan; only SFLSTS='P' records; SFLTPY month limit; SFLLID used for the SFRUAL
link check. File definition not staged: Unable to determine from source code (full layout).

### 12.3 STCMST -- Teacher Master

CHAIN by teacher number; reads STFNAM/STLNAM/STONAM for SST508. Definition staged (SST930
copy); key STCNUM.

### 12.4 MENUCTL -- System Control

OPEN + CHAIN key 1 + CLOSE at startup for CTLCTR/CTLSCR. Definition staged (_SUBPROGRAMS).

### 12.5 SCHPAL -- Program Access Level Control

CHAIN for program 'STC677'; reads SCHPSL. Definition staged (_SUBPROGRAMS); key SCHPGM.

### 12.6 SCHUALL1 (over SCHUAL) -- User School Access

CHAIN for (user number, flag 'Y'); reads SCHALN. LF staged (_SUBPROGRAMS): keys SCHNUM,
SCHDFS (DESCEND), STRNUM.

### 12.7 MKTSLP -- Sales Team/Staff

CHAIN for the user; reads MKSTYP ('C' grants franchise view). Definition not staged.

### 12.8 SFRUAL -- Franchise User Link

CHAIN for (user number, licensee ID). Definition not staged.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    YMS_CLASS_COMMISSION_PAYROLL {
        numeric TeacherNumber FK
        numeric FromMonthKey
        numeric PayMonth
    }
    LIC_SAT_PAYROLL {
        numeric TeacherNumber FK
        numeric PayMonth
        string RecordStatus
        string LicenseeId
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    FRANCHISE_USER_LINK {
        numeric UserNumber FK
        string LicenseeId FK
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    YMS_CLASS_COMMISSION_PAYROLL }o--|| TEACHER_MASTER : "payroll of teacher"
    LIC_SAT_PAYROLL }o--|| TEACHER_MASTER : "payroll of teacher"
    LIC_SAT_PAYROLL }o--|| FRANCHISE_USER_LINK : "licensee checked against link"
    SYSTEM_CONTROL ||--o{ YMS_CLASS_COMMISSION_PAYROLL : "screen header for"
```

---

## 13. Data Flow

1. CLP: user profile -> SGM580 -> internal user number (INNBR) -> STC676.
2. Startup: MENUCTL (header text), DATE10/DAT507 (system date), SCHUALL1 + SCHPAL +
   MKTSLP (franchise view flag).
3. SCRN1: teacher number, From/To months (user input); TNAME (SST508 output); ERROR
   (message output).
4. Validation: STCMST (teacher), SGM525/DAT506 (dates).
5. Authority scan: STCLPRL3 + SGM527 (YMS); SFLPRDL7 + SFRUAL (Licensee fallback).
6. Dispatch: TNUM, FRYM, TOYM -> STC677 (output unknown).

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Teacher Payroll Enquiry

| Field (business name) | Physical | Position | Type | Notes |
|---|---|---|---|---|
| Teacher # | TNUM | Row 8 col 35 | Input, 5,0 | Zero-filled display; indicator 21 highlight on error |
| Teacher Name | TNAME | Row 8 col 41 | Output, 40 char | SST508-assembled name (blue) |
| From Payroll YYYYMM | FRYM | Row 10 col 35 | Input, 6,0 | Indicator 22 highlight on error |
| To Payroll YYYYMM | TOYM | Row 12 col 35 | Input, 6,0 | Indicator 23 highlight on error |
| System date | SYSDAT | Row 1 col 70 | Output, 8,0 | DD/MM/YYYY edit word |
| Error message | ERROR | Row 20 col 11 | Output, 60 char | Red, highlighted |
| System name centred | CTLCTR | Row 1 col 18 | Output | From MENUCTL |
| Footer title | CTLSCR | Row 21 col 2 | Output | From MENUCTL |

Action keys (row 22): Cmd01 = Return, Cmd03 = Search Teacher, Cmd07 = Accept. Program id
'STC676' shown at row 1 col 2; title 'Teacher Payroll Enquiry' at row 2.

No subfile, no roll keys (single-record enquiry prompt).

---

## 15. Reports

No report is produced by STC676 itself. Printing (implied by the menu name and the RPG
header comment "Print Teacher Payroll Listing") happens inside STC677, which is not
staged: Unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose |
|---|---|---|---|
| STC676CL | SGM580 | 'SCH', user profile, MINLVL=1, INNBR, USRLVL, 'STC676', CANCOD, STRNUM, SPELVL | Auth gate |
| STC676CL | STC676 | INNBR | Launch main program |
| STC676 | DATE10 | SYSDAT | System date with century |
| STC676 | DAT507 | SYSDAT/IN, 'DMY', 'YMD', OUT; and XYYMM/YMD->DMY for month validation | Date conversion |
| STC676 | SST508 | STFNAM, STLNAM, STONAM, TNAME | Teacher name assembly |
| STC676 | STC501 | TNUM | Teacher search popup (Cmd03) |
| STC676 | SGM525 | ZYYMM (DDMMYYYY), ERRFDT | Calendar date validation |
| STC676 | DAT506 | ZYYMM, ERRFDT, ERROR | Year range validation |
| STC676 | SGM527 | INNUMB->OUTNM1, STRNUM->OUTNM2, OUTCD1 | School access authority check |
| STC676 | STC677 | TNUM, FRYM, TOYM | Detail view/print (Cmd07) |

### 16.2 Display Files

| File | Record Formats | Used By |
|---|---|---|
| STC676FM | SCRN1 | STC676 (WORKSTN) |

---

## 17. Error Handling

- All messages come from the ERR array (15 entries, 60 chars; entries 1-9 assigned).
- Error indicators: 21 (teacher/record errors), 22 (From month errors), 23 (To month
  errors); cleared with MOVEA '000000' *IN,21 before each EXFMT; they drive DSPATR
  highlighting on TNUM/FRYM/TOYM in the DDS.
- Auth failure at CLP level: silent end (no message).
- No exception/logging framework in the module; errors are screen messages only.
- Records-lock handling: none present in this program (no file writes).

---

## 18. Security

| Layer | Mechanism |
|---|---|
| Module entry | SGM580 school user check, MINLVL=1, PRGNM='STC676' (silent exit on failure) |
| Data authority | Franchise view flag (startup: SCHUALL1 + SCHPAL 'STC677' + MKTSLP 'C'); per-record SGM527 school check (YMS); SFRUAL franchise link (Licensee fallback) |
| Writes | None in this module |
| Known anomaly | School number passed to SGM527 is never assigned (always zero); Licensee-branch link test appears inverted -- see Section 23 |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC676CL controller]
    CLP --> AUTH[SGM580 auth gate, min level 1]
    CLP --> MAIN[STC676 main program]
    MAIN --> D10[DATE10 date utility]
    MAIN --> D507[DAT507 date conversion]
    MAIN --> SST508[SST508 name assembly]
    MAIN --> STC501[STC501 teacher search, Cmd03]
    MAIN --> SGM525[SGM525 date validation]
    MAIN --> DAT506[DAT506 year range]
    MAIN --> SGM527[SGM527 school authority]
    MAIN --> STC677[STC677 detail view/print, Cmd07]
```

| Level | Program | Role |
|---|---|---|
| 0 | STC676CL | CL controller (auth + launch) |
| 1 | STC676 | Main interactive program |
| 2 | SGM580, DATE10, DAT507, SST508, STC501, SGM525, DAT506, SGM527, STC677 | Callee programs (see Appendix A for availability) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC676CLP[STC676CL CLP] --> SGM580[SGM580 auth]
    STC676CLP --> STC676RPG[STC676 RPG]
    STC676RPG --> STC676FM[STC676FM display file]
    STC676RPG --> FILES[(STCLPRL3, SFLPRDL7, STCMST, MENUCTL, SCHPAL, SCHUALL1, MKTSLP, SFRUAL)]
    STC676RPG --> UTILS[DATE10, DAT507, DAT506, SGM525, SST508, SGM527]
    STC676RPG --> PEERS[STC501 search, STC677 detail view]
```

---

## 21. Logical Architecture

- Presentation: single DDS screen (SCRN1), 24x80, command-key driven.
- Control: CLP wrapper for authentication; RPG for all logic.
- Data access: direct file access (CHAIN/SETLL/READE), no SQL, no journaling logic in
  program.
- Integration: peer programs (STC501, STC677) called directly; shared utilities (dates,
  authority, name assembly) called directly.
- No batch, no spooled file management, no message queue handling in this module.

---

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1_process_flow.jpg | Process Flow | Section 5.2 (also BR wiki section 5) |
| fig2_component_graph.jpg | Component Dependency Graph | Section 20 |
| fig3_call_hierarchy.jpg | Call Hierarchy | Section 19 |
| fig4_erd.jpg | Entity Relationship Diagram | Section 9A.5 and Section 12 |

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate: ~348 lines, one subroutine pair (VALIDT, RTRNAM), one main loop.
- The authority scan (VALIDT lines 253-319) is the most complex block: two sequential file
  scans with nested indicator logic (10/11/12/61) and two GOTO-exit tags.

### 23.2 Notable Patterns

- Indicator-letter function-key convention: KA=Cmd01, KC=Cmd03, KG=Cmd07 (house standard;
  confirmed by the SGM534 gold-standard documentation).
- Error indicators 21/22/23 are set per error group and cleared in bulk (MOVEA '000000'
  *IN,21 clears 21-26).
- GOTO out of a subroutine (VALIDT) jumps directly to the START tag on error.

### 23.3 Missing Documentation

- STC677 (detail view/print) source not staged -- the module's primary user-visible output
  is undocumented.
- STCLPRL3, SFLPRDL7, MKTSLP, SFRUAL file definitions not staged.
- Menu option number not present in source.

### 23.4 Commented-out / removed code

- STC676.RPG lines 303 and 306: the NXTSFL and ENDSFL tag definitions appear as comment
  lines ("C* NXTSFL TAG", "C* ENDSFL TAG") while GOTO statements at lines 290 and 293
  reference them. As staged, the program would not compile; the staged listing may be
  incomplete relative to the live member. Unable to determine from source code.
- Lines prefixed with a change-bar marker (e.g. "|") correspond to the 30/10/2014 and
  17/05/2016 amendments (authority check, Licensee/Satellite reading).
- No `-`-suppressed (excluded) code blocks were identified in this program.

### 23.5 Source-Level Anomalies (flagged, not corrected)

1. **Unassigned school number:** work field STRNUM (passed to SGM527 as the school number)
   is referenced once (line 272) and never assigned; it is zero throughout. The YMS
   per-record authority check therefore runs against a zero school number.
2. **Inverted franchise-link test:** in the Licensee branch, N95 (SFRUAL NOT found) sets
   the authority flag (indicator 11), opposite to the YMS branch where 'Y' from SGM527
   (authority found) sets it. As written, a user with a valid franchise link is rejected
   and a user without one passes the final N11N61 test.
3. Both anomalies are documented as-is; whether the live member matches the staged listing
   cannot be determined from source code.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Used For | Availability |
|---|---|---|---|
| STCLPRL3 | PF | YMS class commission payroll scan | Not found (definition not staged; file accessed by program) |
| SFLPRDL7 | PF | Licensee/Satellite payroll scan | Not found (definition not staged; file accessed by program) |
| STCMST | PF | Teacher validation/name parts | Available (staged copy in SST930 folder) |
| MENUCTL | PF | Screen header text | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SCHPAL | PF | Program access level (STC677) | Available (SCSRC; staged in _SUBPROGRAMS) |
| SCHUALL1 | LF (over SCHUAL) | User school access level | Available (SCSRC; staged in _SUBPROGRAMS) |
| SCHUAL | PF | Underlying access authority file | Not found as definition here (accessed via SCHUALL1/SCHUAL in SGM527) |
| MKTSLP | PF | Sales team/staff type check | Not found (definition not staged) |
| SFRUAL | PF | Franchise user link | Not found (definition not staged) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user auth (MINLVL 1) | Available (SCSRC) |
| STC677 | Detail view/print (Cmd07) | Not found |
| STC501 | Teacher search (Cmd03) | Available (staged in _SUBPROGRAMS) |
| SST508 | Teacher name assembly | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority check | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar date validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range validation | Available (staged in _SUBPROGRAMS) |
| DATE10 | System date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |

### A.3 Display Files

| File | Records | Availability |
|---|---|---|
| STC676FM | SCRN1 | Available (staged) |

### A.4 Printer Files

None used by this module.

### A.5 Summary

- 9 database objects referenced; 4 file definitions not staged (STCLPRL3, SFLPRDL7,
  MKTSLP, SFRUAL) plus SCHUAL layout not staged.
- 9 external programs; 1 not found (STC677).
- All "Not found" items are listed under Known Gaps (BR wiki section 11).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC676CL.CLP | 31 | 01_SOURCE_FILE\STC676_View_Print_Individual_Teacher_Payroll\STC676CL.CLP |
| STC676.RPG | 348 | 01_SOURCE_FILE\STC676_View_Print_Individual_Teacher_Payroll\STC676.RPG |
| STC676FM.DSPF | 56 | 01_SOURCE_FILE\STC676_View_Print_Individual_Teacher_Payroll\STC676FM.DSPF |

Full text: see the staged source folder. (Verbatim listings are not reproduced here per
batch convention; the staged files are the authoritative copy.)

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026 | Initial SGM534-based prompt standard |
| 2.0 | December 2026 | Business View v2: menu-name titles, BR/US embedding, embedded ERD (section 9A), mermaid-only diagrams |
| 2.0 | December 2026 | Copied+adapted from S406 set for S501 (same program, same menu name); S-No metadata updated, content spot-checked against staged source |

---

## Appendix D: Program Call Matrix

### D.1 STC676CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate ('SCH', MINLVL 1, 'STC676') | Available (SCSRC) |
| STC676 | Launch main program with INNBR | Available (staged) |

### D.2 STC676.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | System date with century | Available (CTLSRC) |
| DAT507 | Date conversion (startup + month validation) | Available (CTLSRC) |
| SST508 | Teacher name assembly (RTRNAM) | Available (_SUBPROGRAMS) |
| STC501 | Teacher search (Cmd03) | Available (_SUBPROGRAMS) |
| SGM525 | Calendar date validation (From/To months) | Available (_SUBPROGRAMS) |
| DAT506 | Year range validation (From/To months) | Available (_SUBPROGRAMS) |
| SGM527 | School access authority (YMS scan) | Available (_SUBPROGRAMS) |
| STC677 | Detail view/print (Cmd07) | Not found |

---

*End of STC676 Functional Specification (Business View v2.0)*
*Prepared from staged sources: STC676CL.CLP, STC676.RPG, STC676FM.DSPF*
*Document standard: Business View v2 | December 2026*