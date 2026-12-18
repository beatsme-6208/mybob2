# View/Print Individual Tchr Payroll
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
View/Print Individual Tchr Payroll module (STC676CL/STC676) in plain business language. It
is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module is an enquiry gate: it validates the teacher and payroll period, verifies that
the current user is authorised to see that teacher's payroll, and then hands the request to
the detail view/print program STC677. It never writes to any file itself.

**Screen reference:** SCRN1 (teacher number, From/To payroll YYYYMM entry; screen title
'Teacher Payroll Enquiry') -- confirmed from local read of
01_SOURCE_FILE\STC676_View_Print_Individual_Teacher_Payroll\STC676FM.DSPF.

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

The View/Print Individual Tchr Payroll module allows an authorised user to view or print the
payroll details of one teacher over a payroll period (From Payroll YYYYMM to To Payroll
YYYYMM). The module answers two questions before showing anything: does this teacher have
payroll records in the period, and is the current user allowed to see them?

Two payroll sources are checked, in order:

1. **YMS class commission payroll** (STCLPRL3) -- records for the teacher within the period;
   the user's school access is checked per record.
2. **Licensee/Satellite payroll** (SFLPRDL7) -- checked only when no YMS records exist;
   only records with status 'P' (payable) count; access is granted through the franchise
   view authority set up at program start or through a franchise user link (SFRUAL).

When at least one record passes the access checks, the module calls the detail view/print
program STC677 with the teacher number and the two period months. The contents of the
detail view are defined in STC677 (not staged): Unable to determine from source code.

| Property | Value |
|---|---|
| Module Name | View/Print Individual Tchr Payroll |
| Primary Program | STC676 |
| Controller | STC676CL |
| Screen File | STC676FM |
| DDS Record Formats | SCRN1 (single entry screen) |
| Primary Database Files | STCLPRL3 (YMS class commission payroll), SFLPRDL7 (Licensee/Satellite payroll) |
| Reference Files | STCMST (Teacher Master), MENUCTL (System Control), SCHPAL (Program Access Level), SCHUALL1 (User School Access), MKTSLP (Sales Team/Staff), SFRUAL (Franchise User Link) |
| Business Area | Music School Administration -- Teacher Payroll |

---

## 2. How to Access This Module

This module is accessed from the Teacher Payroll area of the Music School Administration
menu. The exact menu option number was not confirmed from source code. Access requires a
registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers View/Print Individual Tchr Payroll |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program STC676) |
| 5 | If authorised, the Teacher Payroll Enquiry screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC676-User-Stories.md.

- **US-001:** Secure access to View/Print Individual Tchr Payroll
- **US-002:** Look up a teacher from the teacher search
- **US-003:** View one teacher's payroll for a chosen period
- **US-004:** Payroll data is protected by school and franchise authority
- **US-005:** Clear error guidance when the request cannot be processed

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (STC676CL) retrieves the IBM i user profile and calls SGM580
(school type 'SCH', minimum access level 1, program name 'STC676') before launching STC676.
If the check fails, the program ends silently with no message.

Source: STC676CL.CLP lines 13-23 (&PRGNM VALUE('STC676'), &MINLVL VALUE(1), RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK' GOTO END).

---

### BR-002: Franchise View Authority Is Determined at Startup

**Rule:** Before the entry screen opens, the module decides whether the user holds a
"franchise view" authority (implemented as indicator 61, labelled 'View FRC' in source).
Authority is granted when either:

- the user's access level (read from the User School Access view SCHUALL1 for the user with
  access flag 'Y'; zero when the user has no such record) meets or exceeds the special
  access level required by program STC677 (record in SCHPAL keyed 'STC677'), or
- the user has a Sales Team/Staff record (MKTSLP) of type 'C'.

Source: STC676.RPG lines 47-50 (KEYS1 = INNUMB + XSCDFS 'Y'), 75-94 (KEYS1 CHAIN SCHUALL1, SCHPGM='STC677' CHAIN SCHPAL, SCHALN IFGE SCHPSL SETON 61; INNUMB CHAIN MKTSLP, MKSTYP IFEQ 'C' SETON 61).

---

### BR-003: Teacher Number Is Required and Must Exist

**Rule:** The Teacher Number must not be zero, and it must exist in the Teacher Master.
The teacher's display name is assembled from the three name components by the shared
name-assembly utility (SST508).

**Business Impact:**
- Fail (zero): "Teacher Number must not be blank !" is shown.
- Fail (not found): "Teacher Not exist, please check !" is shown.

Source: STC676.RPG subroutine VALIDT lines 146-163 (TNUM IFEQ 0 -> ERR,3; TNUM CHAIN STCMST, not found -> ERR,4; found -> EXSR RTRNAM which calls SST508 with STFNAM/STLNAM/STONAM -> TNAME).

---

### BR-004: From Payroll YYYYMM Is Required and Must Be Valid

**Rule:** The From Payroll YYYYMM must not be zero. It is expanded to the first day of that
month and validated as a real calendar date (SGM525) and against the permitted year range
(DAT506).

**Business Impact:**
- Fail (zero): "Payroll YYYYMM From must not be blank !"
- Fail (invalid date): "From YYYYMM must be in YYYYMM format."
- Fail (year range): the year-range error text supplied by DAT506 is shown.

Source: STC676.RPG subroutine VALIDT lines 167-204 (FRYM IFEQ 0 -> ERR,1; build TEMMM=FRYM, TEMDD=01, DAT507 YMD->DMY, SGM525 -> ERR,8; DAT506 with ERROR parameter).

---

### BR-005: To Payroll YYYYMM Is Required and Must Be Valid

**Rule:** The To Payroll YYYYMM must not be zero. It is validated in the same way as the
From month (calendar date via SGM525 on day 01 of the month; year range via DAT506).

**Business Impact:**
- Fail (zero): "Payroll YYYYMM To must not be blank !"
- Fail (invalid date): "To YYYYMM must be in YYYYMM format."

Source: STC676.RPG subroutine VALIDT lines 208-245 (TOYM IFEQ 0 -> ERR,2; SGM525 -> ERR,9; DAT506).

---

### BR-006: To Period Must Not Precede From Period

**Rule:** The To Payroll YYYYMM must not be earlier than the From Payroll YYYYMM.

**Business Impact:**
- Fail: "Payroll YYYYMM To must not be earlier than YYYYMM From !"

Source: STC676.RPG subroutine VALIDT lines 247-251 (TOYM IFLT FRYM -> ERR,5).

---

### BR-007: YMS Class Commission Records Are Checked First, Per-Record School Authority

**Rule:** The module scans the YMS class commission payroll file (STCLPRL3) for the teacher
from the From month onward. For each record within the period it calls the shared school
access check (SGM527) with the current user number and a school number. If the check
confirms authority ('Y'), the authority flag is set and the scan stops. If the record's
pay month is later than the To month, the scan stops.

**Business Impact:**
- At least one record with confirmed authority: proceed to the detail view on Cmd07.
- Source-level anomaly (flagged, see Known Gaps): the school number passed to SGM527 (work
  field STRNUM) is never assigned anywhere in this program, so it is always zero. The
  per-record school authority confirmation therefore depends entirely on SGM527's fallback
  checks for a zero school number.

Source: STC676.RPG lines 255-279 (KLPRL3 = TNUM + FRYM; SETLL/READE STCLPRL3; STCPYM IFGT TOYM LEAVE; SETON 10; CALL SGM527 PARM INNUMB, STRNUM, OUTCD1; OUTCD1 IFEQ 'Y' SETON 11 LEAVE). STRNUM referenced once only (line 272), never assigned.

---

### BR-008: Licensee/Satellite Payroll Is the Fallback Source

**Rule:** Only when no YMS record was found for the teacher in the period does the module
scan the Licensee/Satellite payroll file (SFLPRDL7) for the same teacher. Only records with
status 'P' (payable) count, and the record's pay month must not exceed the To month. For
each qualifying record, if the user does not already hold franchise view authority, the
module chains the Franchise User Link file (SFRUAL) on user number plus the record's
licensee ID. A record found on either file sets the "records found" flag (indicator 12).

**Business Impact:**
- Qualifying licensee record found: proceed (subject to BR-009 authority test).
- Source-level anomaly (flagged): the SFRUAL result sets the authority flag when the link is
  NOT found -- the opposite of the YMS branch, where the flag is set when authority IS
  confirmed. As written, a user with a valid franchise user link would be rejected and a
  user without one would pass. Whether this is a source defect or an artefact of the staged
  listing cannot be determined from source code.

Source: STC676.RPG lines 282-314 (N10 block: SETLL/READE SFLPRDL7; SFLTPY IFGT TOYM GOTO ENDSFL; SFLSTS IFNE 'P' GOTO NXTSFL; *IN61 IFEQ '0' -> KFRC (INNUMB + SFLLID) CHAIN SFRUAL, N95 SETON 11; SETON 12).

---

### BR-009: No Records / No Authority Errors

**Rule:** After the scans:

- If no payroll record was found in either source: "There is no payroll rec for this
  teacher."
- If records were found but no authority was established and the user holds no franchise
  view authority: "You are not authorised to view this teacher payroll."

Source: STC676.RPG lines 309-319 (N12 -> ERR,6; N11N61 -> ERR,7; both SETON 21 and GOTO START).

---

### BR-010: The Detail View Is Performed by STC677 on Cmd07 Only

**Rule:** The entry screen validates on every return of control (Enter or Cmd07), but the
detail view/print program STC677 is called only when Cmd07 (Accept) is active and all
validations and authority checks have passed. STC677 receives the teacher number, the From
payroll month, and the To payroll month. After STC677 returns, the entry screen is
re-displayed so the user can query another teacher or period. The layout and print content
of STC677: Unable to determine from source code (STC677 not staged).

Source: STC676.RPG lines 122-131 (EXSR VALIDT; NKG GOTO START; CALL 'STC677' PARM TNUM, FRYM, TOYM; GOTO START). Function-key indicator convention (KG = Cmd07) per house standard.

---

### BR-011: Teacher Search Fills the Teacher Number

**Rule:** Cmd03 (Search Teacher) opens the shared teacher search (STC501) with the current
teacher number. Whatever number STC501 returns is kept, and the entry screen is
re-displayed for the normal validation chain.

Source: STC676.RPG lines 111-116 (KC: CALL 'STC501' PARM TNUM; GOTO START).

---

### BR-012: The Module Is Read-Only

**Rule:** STC676 performs no writes to any file. All file access is read (chain/read) or
delegated (STC501 search, STC677 detail view). Any payroll printing happens inside STC677.

Source: STC676.RPG file declarations lines 13-21 (all files opened input-only, IF E) and absence of any WRITE/UPDAT/DELT operation in the program body.

---

## 5. Process Flow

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

Narrative:

1. The user selects the module from the menu. STC676CL performs the SGM580 School User
   check (minimum level 1). On failure the program ends silently.
2. Before the screen opens, the program decides whether the user holds franchise view
   authority (BR-002).
3. SCRN1 opens. The user can: Cmd01 exit; Cmd03 search a teacher (STC501); Enter or Cmd07
   to validate.
4. Validation runs in order: teacher number present and existing; From month present and
   valid; To month present and valid; To not earlier than From.
5. The authority scan checks YMS class commission records first, then Licensee/Satellite
   records (status 'P') only if no YMS record exists.
6. Only Cmd07 calls STC677 (detail view/print). The entry screen is then re-displayed.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number | Must not be zero | "Teacher Number must not be blank !" |
| V-002 | SCRN1 | Teacher Number | Must exist in Teacher Master (STCMST) | "Teacher Not exist, please check !" |
| V-003 | SCRN1 | From Payroll YYYYMM | Must not be zero | "Payroll YYYYMM From must not be blank !" |
| V-004 | SCRN1 | From Payroll YYYYMM | Valid calendar month (SGM525, day 01) | "From YYYYMM must be in YYYYMM format." |
| V-005 | SCRN1 | From Payroll YYYYMM | Permitted year range (DAT506) | DAT506 error text |
| V-006 | SCRN1 | To Payroll YYYYMM | Must not be zero | "Payroll YYYYMM To must not be blank !" |
| V-007 | SCRN1 | To Payroll YYYYMM | Valid calendar month (SGM525, day 01) | "To YYYYMM must be in YYYYMM format." |
| V-008 | SCRN1 | To Payroll YYYYMM | Permitted year range (DAT506) | DAT506 error text |
| V-009 | SCRN1 | From vs To | To must not be earlier than From | "Payroll YYYYMM To must not be earlier than YYYYMM From !" |
| V-010 | (no screen) | Payroll records | At least one YMS or payable Licensee record for the teacher in the period | "There is no payroll rec for this teacher." |
| V-011 | (no screen) | Authority | School authority (SGM527) or franchise view authority established | "You are not authorised to view this teacher payroll." |

---

## 7. Data Entities

### YMS Class Commission Payroll (STCLPRL3)

**Purpose:** Payroll records generated by the YMS class commission process. Scanned for the
teacher within the requested period; drives the primary authority check. File definition
not staged; fields used by this module: teacher number, From-month key field, pay month,
school number (see Known Gaps). Complete layout: Unable to determine from source code.

### Licensee/Satellite Payroll (SFLPRDL7)

**Purpose:** Payroll records for Licensee/Satellite teachers. Fallback source when no YMS
record exists. Fields used: teacher number, pay month, record status ('P' = payable),
licensee ID. File definition not staged. Complete layout: Unable to determine from source
code.

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only; validates the teacher number and supplies the
three name components for display name assembly (SST508).

### School Master (TBLSTR)

Not accessed by STC676 itself (it is used inside the called programs). Listed here only to
distinguish it from STC542, a different module.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on SCRN1.
Read-only.

### Authority Reference Files

- **SCHPAL (Program Access Level Control):** read at startup for program 'STC677' (special
  access level SCHPSL).
- **SCHUALL1 (User School Access view):** read at startup for the user's access level with
  access flag 'Y'.
- **MKTSLP (Sales Team/Staff):** read at startup; type 'C' grants franchise view authority.
- **SFRUAL (Franchise User Link):** read per qualifying Licensee payroll record (user
  number + licensee ID). File definition not staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='STC676'), called by STC676CL | Available (SCSRC) |
| STC677 | Individual teacher payroll detail view/print (Cmd07) | Not found |
| STC501 | Teacher search popup (Cmd03) | Available (staged in _SUBPROGRAMS) |
| SST508 | Concatenate the three teacher name parts into a 40-character display name | Available (staged in _SUBPROGRAMS) |
| SGM527 | Per-school access authority check (user number + school number -> Y/N flag) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar date validation (DDMMYYYY in, Y/N flag out) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range validation (returns its own error text when out of range) | Available (staged in _SUBPROGRAMS) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCLPRL3 | Read (SETLL/READE scan) | YMS class commission payroll; primary source |
| SFLPRDL7 | Read (SETLL/READE scan) | Licensee/Satellite payroll; fallback source |
| STCMST | Read (CHAIN) | Teacher existence and name parts |
| MENUCTL | Read (CHAIN key 1) | Screen header text; opened then closed at startup |
| SCHPAL | Read (CHAIN) | Program access level for STC677 |
| SCHUALL1 | Read (CHAIN) | User access level for franchise view authority |
| MKTSLP | Read (CHAIN) | Sales Team/Staff type 'C' check |
| SFRUAL | Read (CHAIN) | Franchise user link per licensee record |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='STC676' from STC676CL; silent exit on failure |
| Franchise view authority | Startup check: SCHUALL1 access level vs SCHPAL special level for STC677, or MKTSLP type 'C' (BR-002) |
| Per-record authority | SGM527 school access check per YMS record (BR-007); SFRUAL franchise link per Licensee record (BR-008) |
| Write authority | No writes in this module; STC677 (not staged) performs the detail view/print |
| Delete | No delete function in this module |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each). Messages are displayed in the red ERROR field at SCRN1 row 20.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Payroll YYYYMM From must not be blank !" | From Payroll YYYYMM is zero |
| ERR,2 | "Payroll YYYYMM To must not be blank !" | To Payroll YYYYMM is zero |
| ERR,3 | "Teacher Number must not be blank !" | Teacher Number is zero |
| ERR,4 | "Teacher Not exist, please check !" | Teacher not found in Teacher Master |
| ERR,5 | "Payroll YYYYMM To must not be earlier than YYYYMM From !" | To month precedes From month |
| ERR,6 | "There is no payroll rec for this teacher." | No YMS and no payable Licensee record in the period |
| ERR,7 | "You are not authorised to view this teacher payroll." | Records exist but no authority established and no franchise view authority |
| ERR,8 | "From YYYYMM must be in YYYYMM format." | From month fails calendar validation (SGM525) |
| ERR,9 | "To YYYYMM must be in YYYYMM format." | To month fails calendar validation (SGM525) |

> **Note:** messages ERR,10 through ERR,15 are declared in the array but never assigned in
> the staged source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| School number never assigned in STC676 | The work field holding the school number passed to the per-record authority check (SGM527) is never assigned anywhere in the program; it is always zero. The YMS authority confirmation therefore relies on SGM527's fallback logic for a zero school number. Whether production behaviour matches intent is not provable from this source. | BR-007 |
| Licensee/Satellite authority branch appears inverted | In the Licensee branch, the authority flag is set when the franchise user link (SFRUAL) is NOT found. As written, a user with a valid link is rejected and a user without one passes. This contradicts the YMS branch and the error message intent. Whether the staged listing matches the live member cannot be determined from source code. | BR-008, BR-009 |
| Detail view program missing from staging | STC677 (the program that actually shows/prints the payroll detail) is not staged. The user-visible output of this module cannot be fully documented. | BR-010 |
| Staged listing anomaly (tags) | The staged STC676.RPG shows the NXTSFL and ENDSFL tag definitions as comment lines while GOTO statements reference them; as staged, the program would not compile. The staged copy may be incomplete relative to the live member. | BR-008 |
| Payroll file definitions missing | STCLPRL3, SFLPRDL7, MKTSLP and SFRUAL file definitions are not staged; their full layouts and key definitions cannot be confirmed. | BR-007, BR-008 |
| Module name vs screen title | The menu name is "View/Print Individual Tchr Payroll" but the screen title is "Teacher Payroll Enquiry"; the RPG header comment says "Print Teacher Payroll Listing". The module's print capability lives in STC677. | BR-010 |
| Shared utility dependencies | DATE10, DAT507, DAT506, SGM525, SGM527, SST508 are shared programs. If they are unavailable in the target environment, date handling and authority checks will not work. | BR-004, BR-005, BR-007 |

---

## 12. Considerations for Modernisation

1. **Fix or re-implement the per-record school authority check.** The unassigned school
   number (BR-007) and the apparently inverted franchise-link test (BR-008) should be
   clarified with business owners and corrected before any migration.

2. **Unify the two payroll sources.** YMS and Licensee/Satellite payroll are scanned with
   different authority rules in one subroutine; a modern design would apply one consistent
   authority model to both sources.

3. **Replace the indicator-driven control flow.** The program uses bare indicators (10, 11,
   12, 21, 22, 23, 61) for state; named status values would be safer to maintain.

4. **Make the access level configurable.** MINLVL=1 and the STC677 special-level check are
   hard-wired; a configuration table would be easier to administer.

5. **Replace shared date utilities with built-in date handling.** DATE10, DAT507, DAT506
   and SGM525 can be replaced by native IBM i RPG IV date built-ins.

6. **Standardise error messages.** Messages mix exclamation marks, periods, and wording
   ("must not be blank" vs "cannot be zero"); a modernised UI should use consistent,
   complete sentences.

---

*End of STC676 Business Rules Wiki (Business View v2.0)*
*Screen reference confirmed from local read of 01_SOURCE_FILE\STC676_View_Print_Individual_Teacher_Payroll\STC676FM.DSPF*
*Business rules traced to local staged source: STC676CL.CLP, STC676.RPG, plus staged references STCMST.pf, SCHPAL.pf, SCHUALL1.lf, MENUCTL.pf, SGM527.rpg, SGM525.rpg, DAT506.rpg, DAT507.rpg, SST508.rpg*
*Document standard: Business View v2 | December 2026*