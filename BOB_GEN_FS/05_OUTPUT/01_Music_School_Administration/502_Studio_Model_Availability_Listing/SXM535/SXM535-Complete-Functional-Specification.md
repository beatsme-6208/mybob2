# SXM535 -- Studio/Model Availability Listing
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Area:** Music School Administration -- Examination | **Menu S No:** 502
> **Library:** BIBASSRC/SCSRC | **System:** Yamaha Music (Asia) AS/400

---

## Diagram Files

The following diagrams are represented in this document as mermaid source blocks with
placeholders; rendered images are to be created separately.

| Figure | File | Section | Status |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | 5.2 | to be rendered separately (mermaid source in section 5.2) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | 20 | to be rendered separately (mermaid source in section 20) |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | 19 | to be rendered separately (mermaid source in section 19) |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | 9A.5 / 12.1 | to be rendered separately (mermaid source in section 9A.5) |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Studio/Model Availability Listing module (SXM535CL/SXM535, menu S No 502) lets an
authorised school administration user produce a printed listing of studio and model
availability for one selected school or store. The module is a two-screen gate: SCRN1
collects and validates the school number (typed or found via the shared store search),
SCRN2 is a progress screen shown while the listing program runs. On Cmd07 with all
checks passed, the module calls the listing program SXM534 with the school number and
ends when it returns. SXM535 performs no writes of its own.

### 1.1 Source Files Analyzed

| File | Type | Lines | Library | Purpose |
|---|---|---|---|---|
| SXM535CL | CLP | 31 | BIBASSRC/SCSRC | CL controller -- authentication and program launch |
| SXM535 | RPG OPM | 139 | BIBASSRC/SCSRC | School selection, validation, authority check, listing launch |
| SXM535FM | DDS DSPF | 92 | BIBASSRC/SCSRC | Display file (SCRN1 selection + SCRN2 progress) |
| TBLSTR | DDS PF | 99 | BIBASSRC/MMSRC | School/Store Master (read-only reference) |
| SCHUAL | DDS PF | 9 | BIBASSRC (staged) | User Access Level Control (read-only; chain commented out) |
| MENUCTL | DDS PF | -- | BIBASSRC/CTLSRC | System Control (screen header) |

### 1.2 Scope

This document covers all staged source members of the SXM535 family. The listing program
SXM534 is called but not staged: its behaviour (layout, selection, printer file) is out
of scope and marked "Unable to determine from source code". Callee programs SGM580,
SGM526, SGM527, and DATE10 are catalogued in Appendix A.

---

## 2. Program Overview

### 2.1 SXM535CL -- CL Controller

| Attribute | Value |
|---|---|
| Program Name | SXM535CL |
| Program Type | CL (Control Language) |
| Library | BIBASSRC/SCSRC |
| Lines | 31 |
| Purpose | Retrieves the AS/400 user profile, calls SGM580 for School User authentication, and passes the authenticated user number and returned school number to SXM535 |
| Entry Parameters | None (user profile via RTVUSRPRF) |
| External Calls | SGM580 (auth), SXM535 (main program) |
| Auth Check | SGM580 called with MINLVL=1 and PRGNM='SXM535'; if CANCOD not 'OK', program exits without calling SXM535 |

### 2.2 SXM535 -- School Selection and Listing Launch (OPM RPG)

| Attribute | Value |
|---|---|
| Program Name | SXM535 |
| Program Type | OPM RPG (Fixed-format RPG/400) |
| Library | BIBASSRC/SCSRC |
| Lines | 139 |
| Purpose | Validate the selected school, check per-school authority, show progress screen, launch SXM534 |
| Entry Parameters | INNUMB (5,0 school user number), STRNO (3,0 school number from SGM580) |
| Subroutines | None |
| Files Accessed | MENUCTL (read), TBLSTR (read), SCHUAL (read; chain commented out), SXM535FM (workstation) |
| External Calls | DATE10, SGM526 (store search), SXM534 (listing), SGM527 (commented out) |

### 2.3 SXM535FM -- Display File

| Attribute | Value |
|---|---|
| File Name | SXM535FM |
| File Type | DDS Display File (DSPF) |
| Library | BIBASSRC/SCSRC |
| Lines | 92 |
| Record Formats | SCRN1 (school selection, 24x80), SCRN2 (progress, 24x80) |
| Screen Title | "Printing Studio/Model Availability List" (both formats, row 2) |

---

## 3. Functional Specification

### 3.1 SXM535CL -- User Authentication and Program Launch

| Field | Description |
|---|---|
| Function Name | SXM535CL -- Controller |
| Description | Authenticates the user as a registered School User and launches SXM535 |
| Trigger | Called from menu option |
| Inputs | None -- user profile retrieved via RTVUSRPRF |
| Processing | 1. RTVUSRPRF to get &ASUSR. 2. CALL SGM580 with PARM('SCH', &ASUSR, MINLVL=1, &INNBR, &USRLVL, 'SXM535', &CANCOD, &STRNUM, &SPELVL). 3. IF &CANCOD *NE 'OK' GOTO END. 4. CALL SXM535 PARM(&INNBR &STRNUM). |
| Outputs | Launches SXM535 with school user number and SGM580-returned school number |
| Programs Called | SGM580 (auth), SXM535 (main) |
| Error Conditions | If CANCOD not 'OK', program exits silently with no message to user |

### 3.2 SXM535 -- Mainline Processing (Initial Setup)

| Field | Description |
|---|---|
| Function Name | Mainline |
| Description | Chains MENUCTL for screen header, retrieves system date and time, pre-fills the school description, then enters the SCRN1 loop |
| Trigger | Called by SXM535CL |
| Inputs | INNUMB (5,0), STRNO (3,0) |
| Processing | 1. MOVEL *BLANK STRDSC. 2. CHAIN MENUCTL key 1 (99 on error). 3. CALL DATE10 -> SCDATE; TIME -> TTIME. 4. If STRNO is present, CHAIN TBLSTR; if found load short name (STSHRT) into STRDSC. 5. EXFMT SCRN1; enter key routing loop. |
| Files Used | MENUCTL (chain), TBLSTR (chain) |
| Programs Called | DATE10 |

### 3.3 SXM535 -- SCRN1 Command Key Routing

| Field | Description |
|---|---|
| Function Name | SCRN1 Key Routing |
| Description | Routes processing based on the command key pressed on SCRN1 |
| Trigger | Each EXFMT SCRN1 return |
| Inputs | Indicators *IN(KA)=CF01, *IN(KB)=CF02, *IN(KG)=CF07 |
| Processing | CF01: GOTO END (exit). CF02: CALL SGM526 (store search) with INNUMB and STRNO; if STRNO returns zero clear the description; else CHAIN TBLSTR to load description or raise ERR,1 (indicator 23). CF07 (Enter): full validation chain (number not zero -> exists in TBLSTR -> authority flag test), then, if all pass and Cmd07 active: EXFMT SCRN2 and CALL SXM534 PARM STRNO. |
| Programs Called | SGM526 (store search, CF02), SXM534 (listing, CF07) |

### 3.4 SXM535 -- Validation and Authority Subroutine (in-line on Cmd07)

| Field | Description |
|---|---|
| Function Name | Cmd07 validation |
| Description | Validates the school number and the user's authority before launching the listing |
| Trigger | SCRN1 return where Cmd07 is active |
| Processing | 1. STRNO zero -> ERR,1, indicator 21, re-display SCRN1. 2. STRNO non-zero -> CHAIN TBLSTR; not found -> ERR,2, indicator 21, re-display SCRN1. 3. Authority block: SETOF 96; (commented: KEYSTR CHAIN SCHUAL; commented: CALL SGM527 PARM INNUMB, OUTNMA, STRNO, OUTNMB, OUTCDA); active: IF OUTCDA *NE 'Y' -> ERR,3, indicator 21, re-display SCRN1. 4. If Cmd07 not active -> re-display SCRN1. |
| Files Used | TBLSTR (chain), SCHUAL (chain commented out) |
| Programs Called | SGM527 (commented out in staged source) |
| Error Codes | ERR,1, ERR,2, ERR,3 |

### 3.5 SXM535 -- Listing Launch

| Field | Description |
|---|---|
| Function Name | Listing Launch |
| Description | Shows the progress screen and calls the listing program |
| Trigger | All validations passed with Cmd07 active |
| Processing | EXFMT SCRN2 (progress screen), CALL SXM534 PARM STRNO. When SXM534 returns: GOTO END, SETON LR, program ends. |
| Programs Called | SXM534 (listing program -- not staged) |

---

## 4. Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Authentication (SXM535CL) | Verify user identity; gate entry | IBM i user profile | Authenticated user number + school number; go/no-go | SGM580 |
| Screen Controller (SXM535 mainline) | Drive SCRN1/SCRN2 display loop; route command keys | User keystrokes | Screen display, subroutine calls | MENUCTL, DATE10 |
| School Validator | Check STRNO not zero and present in TBLSTR | STRNO from SCRN1 | Existence result; error messages | TBLSTR |
| Store Search Router | Open shared store search and fill the number | CF02 | STRNO filled or cleared | SGM526, TBLSTR |
| Authority Checker | Confirm user authorised for the selected school | INNUMB, STRNO | Pass/fail (ERR,3) | SCHUAL (by design), SGM527 (commented out) |
| Listing Launcher | Show progress screen and call SXM534 | STRNO | Listing run; program end | SXM534 |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. **SXM535CL** retrieves the AS/400 user profile and calls SGM580 to validate the user
   as a School User with minimum access level 1. If validation fails (CANCOD not 'OK'),
   the program exits silently.
2. On success, SXM535CL calls SXM535 with the user number and the school number returned
   by SGM580.
3. **SXM535** chains MENUCTL for the screen header, calls DATE10 for the current date,
   TIME for the current time, and -- if a school number was returned -- chains TBLSTR to
   load the short description.
4. **SCRN1** is displayed with the School/Store number field.
5. **Key routing:** Cmd01 exits. Cmd02 opens SGM526 store search; the returned number is
   re-validated against TBLSTR. Enter/Cmd07 runs the validation chain.
6. **Cmd07 validation:** number not zero (ERR,1); exists in TBLSTR (ERR,2); authority
   flag test (ERR,3).
7. On success with Cmd07 active: **SCRN2** progress screen is displayed and **SXM534**
   is called with the school number.
8. When SXM534 returns, the program ends and the user is returned to the calling menu.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Studio/Model Availability Listing] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Pre-fill school number, look up TBLSTR short name]
    D --> E[SCRN1 school selection]
    E --> F{User action}
    F -- Cmd01 --> G[Exit module]
    F -- Cmd02 --> H[SGM526 store search]
    H --> I{Returned number zero}
    I -- yes --> E
    I -- no --> J{Exists in TBLSTR}
    J -- no --> K[Error ERR,1] --> E
    J -- yes --> E
    F -- Cmd07 --> L{Number not zero}
    L -- no --> K
    L -- yes --> J2{Exists in TBLSTR}
    J2 -- no --> M[Error ERR,2] --> E
    J2 -- yes --> N{Authority flag is Y}
    N -- no --> O[Error ERR,3 not authorised] --> E
    N -- yes --> P[SCRN2 progress screen]
    P --> Q[CALL SXM534 with school number] --> G
```

---

## 6. Decision Logic

| Step | Condition | Action |
|---|---|---|
| 1 | STRNO zero on Cmd07 | ERR,1, indicator 21, re-display SCRN1 |
| 2 | STRNO non-zero, CHAIN TBLSTR not found | ERR,2, indicator 21, re-display SCRN1 |
| 3 | CHAIN TBLSTR found | Load short name (STSHRT) into STRDSC |
| 4 | OUTCDA *NE 'Y' (authority flag test; flag never assigned in staged source) | ERR,3, indicator 21, re-display SCRN1 |
| 5 | Cmd07 not active | Re-display SCRN1 |
| 6 | Cmd02 search returns zero | Clear STRDSC, re-display SCRN1 |
| 7 | Cmd02 search returns non-zero, not in TBLSTR | ERR,1, indicator 23, re-display SCRN1 |
| 8 | Cmd02 search returns non-zero, in TBLSTR | Load short name, re-display SCRN1 |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| SCRN1 selection (initial) | Program start | Waiting for user input |
| SCRN1 selection | Cmd01 | Program end (return to menu) |
| SCRN1 selection | Cmd02 | Store search (SGM526), then SCRN1 |
| SCRN1 selection | Cmd07 with validation error | SCRN1 with error |
| SCRN1 selection | Cmd07 all checks passed | SCRN2 progress |
| SCRN2 progress | SXM534 running | Waiting for SXM534 |
| SCRN2 progress | SXM534 returned | Program end (return to menu) |

---

## 8. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SXM535CL) retrieves the IBM i user profile and calls SGM580
(school type 'SCH', minimum access level 1, program name 'SXM535') before launching SXM535.
If the check fails, the program ends silently with no message. On success, SGM580's
returned school number is passed to SXM535 as its second parameter.

Source: SXM535CL.CLP lines 13-29.

---

### BR-002: The User's Own School Is Pre-filled at Startup

**Rule:** When the access check (SGM580) returns a school number, that number is loaded
into the School/Store field before the screen first opens. The school's short description
is looked up in the School/Store Master and shown next to the number. When the returned
number is zero, the field starts empty.

Source: SXM535.RPG entry parameters lines 26-28, lines 48-51.

---

### BR-003: School/Store Number Is Required

**Rule:** The School/Store number must not be zero before the listing can be launched.

**Business Impact:**
- Fail: "Store / School must not be blank !" is shown on SCRN1 and the field is highlighted.

Source: SXM535.RPG lines 91-96.

---

### BR-004: School/Store Must Exist

**Rule:** The entered School/Store number must exist in the School/Store Master.

**Business Impact:**
- Fail: "Store / School not exist, please check !" is shown on SCRN1 and the field is highlighted.

Source: SXM535.RPG lines 98-108.

---

### BR-005: School Description Is Displayed Automatically

**Rule:** When a valid school number is present, the school's short description from the
School/Store Master is displayed next to the number on SCRN1.

Source: SXM535.RPG lines 50, 101; SXM535FM.DSPF SCRN1 row 9.

---

### BR-006: Store Search (Cmd02) Fills the School Number

**Rule:** Cmd02 opens the shared store search (SGM526) passing the user's internal number
and the current school number. If the search returns zero, the school number and
description are cleared. Otherwise the returned number is re-validated against the
School/Store Master; a number that does not exist produces an error (indicator 23 path).

Source: SXM535.RPG lines 65-88.

---

### BR-007: Access Authority Check Per Selected School

**Rule:** Before the listing is launched the program checks whether the user is authorised
for the selected school. The original implementation (still visible, commented out with a
07032 stamp) chained the User-School Access view (SCHUAL) on user number plus school
number and called the shared school access check (SGM527). In the staged source the
SCHUAL chain and the SGM527 call are commented out, but the test on the resulting flag
(OUTCDA) remains active; a failed test shows "You are not authorised to access this
school."

**Business Impact:**
- Fail: "You are not authorised to access this school." is shown on SCRN1.
- As staged, the flag (OUTCDA) is never assigned anywhere in the program and is not
  declared in the staged source, so the effective runtime outcome of this check: Unable
  to determine from source code.

Source: SXM535.RPG lines 110-123.

---

### BR-008: The Listing Is Performed by SXM534, After a Progress Screen

**Rule:** Only when Cmd07 (Accept) is pressed on SCRN1 and all validations and the
authority check have passed does the program display the SCRN2 progress screen and then
call the listing program SXM534 with the school number as its only parameter. When SXM534
returns, the program ends (returns to the menu).

**Business Impact:**
- The user is not returned to SCRN1 after the listing; the module runs once and exits.
- What SXM534 prints (layout, selection, printer): Unable to determine from source code
  (SXM534 not staged).

Source: SXM535.RPG lines 125-131.

---

### BR-009: The Module Is Read-Only

**Rule:** SXM535 performs no writes to any file. All file access is read (chain). The
actual printing happens inside SXM534.

Source: SXM535.RPG file declaration lines 12-15; absence of any WRITE/UPDAT/DELT operation.

---

### BR-010: Cmd01 Exits to the Menu

**Rule:** Cmd01 (Return) on SCRN1 ends the program and returns the user to the calling
menu.

Source: SXM535.RPG lines 60-61, 131-132.

---

## 9. User Stories

### US-001 | Secure Access to Studio/Model Availability Listing

**As a** school administration user,
**I want to** be sure that only authorised staff can open the Studio/Model Availability
Listing module,
**so that** examination studio and model availability data is protected from unauthorised
users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (minimum access level 1), then only
  authorised users are allowed in. Everyone else is turned away before the screen is
  shown, with no error message.
- Given an authorised user passes the access check and the check returned a school
  number, then the school selection screen opens with that school pre-filled and its
  short description shown.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

No screen is presented during the access check. If the user passes, the school selection
screen opens immediately (green-screen title: "Printing Studio/Model Availability List",
DDS record format: SCRN1). If the user does not pass, the system returns quietly to the
calling menu.

---

### US-002 | Select the School to List

**As a** school administration user,
**I want to** choose the school the listing will cover -- by typing its number or using
the store search --
**so that** I can get the listing for exactly the school I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a school number that exists, then the school's short description appears
  next to the number.
- Given I press Cmd02, then a store search opens. If I select a store, its number and
  description are filled in on the screen.
- Given the store search returns nothing, then the school field is cleared.
- Given I type a number that does not exist in the school register, then "Store / School
  not exist, please check !" is shown and I stay on the screen.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006

#### User Interface

**Screen:** Studio/Model Availability Listing (green-screen title: "Printing
Studio/Model Availability List", DDS record format: SCRN1). School/Store number entry at
row 9, column 33 (3-digit, zero-decimal), short description displayed at row 9, column 37
(blue). "To Print Listing For:" label at row 6. Action keys: Cmd01 (Return), Cmd02
(Srch Store), Cmd07 (Accept).

---

### US-003 | Confirm the Listing and See the Progress Screen

**As a** school administration user,
**I want to** confirm my school selection and see a clear indication that the report is
being produced,
**so that** I know the listing is running and do not think the system has frozen.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 with a valid, authorised school, then the screen changes to a
  progress screen showing "Report printing in progress" and "Press <Enter> to
  continue......".
- Given the listing program finishes, then the module ends and I am returned to the
  calling menu.
- Given I press Cmd01 at any time on the selection screen, then the module ends and I
  am returned to the menu.

**Business Rules Covered:** BR-008, BR-010

#### User Interface

**Screen:** progress screen (green-screen title: "Printing Studio/Model Availability
List", DDS record format: SCRN2). "Report printing in progress" at row 9 (red), "Press
<Enter> to continue......" at row 11 (red).

**Note for Business Owners:** the content and layout of the actual printed listing are
defined in the listing program (SXM534), whose source is not staged. Unable to determine
from source code.

---

### US-004 | Clear Error Guidance When the Request Cannot Be Processed

**As a** school administration user,
**I want to** see a clear error when my selection is incomplete, invalid, or not
authorised,
**so that** I can correct my entry instead of wondering why nothing happens.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the school number is blank and I press Cmd07, then "Store / School must not be
  blank !" is shown and the field is highlighted.
- Given the school number does not exist, then "Store / School not exist, please check !"
  is shown.
- Given the user is not authorised for the selected school, then "You are not authorised
  to access this school." is shown.

**Business Rules Covered:** BR-003, BR-004, BR-007

**Note for Business Owners:** in the staged source the authority check is partly
commented out and the flag it tests is never assigned, so the effective runtime
behaviour of the "not authorised" message cannot be determined from the staged source.

#### User Interface

Errors appear in the red ERROR field at SCRN1 row 19 with the offending field highlighted
(reverse image + position cursor).

---

## 9A. Embedded ERD (Business View)

> **Note:** Full ERD also available as SXM535-ERD.md. Embedded below in full.

### 9A.1 Entity Overview

| Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School/Store | TBLSTR | STRNUM | Read-only -- validates the selected school number and supplies the short description |
| User School Access | SCHUAL | SCHNUM + STRNUM | Read-only (by design) -- per-school authority reference; chain call commented out in staged source |
| System Control | MENUCTL | (none; positional) | Screen header text for SCRN1 and SCRN2 |

### 9A.2 Entity Definitions

#### 9A.2.1 School/Store (TBLSTR)

**Purpose:** Register of schools and stores. Read-only in this module.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Field | Type | Business meaning |
|---|---|---|
| SchoolNumber (STRNUM) | Numeric 3,0 | Primary key; unique school/store identifier; entered on SCRN1 |
| SchoolName (STRNAM) | Character 30 | Full school/store name |
| ShortName (STSHRT) | Character 8 | Short name displayed on SCRN1 row 9 |
| RegionNumber (REGNUM) | Numeric 3,0 | Region the store belongs to |
| CountryCode (STCNTR) | Character 3 | Country code |

#### 9A.2.2 User School Access (SCHUAL)

**Purpose:** Register of the schools each user may access, with the user's access level
per school. The original authority design chained this file; in the staged source that
chain is commented out. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf`.

| Field | Type | Business meaning |
|---|---|---|
| UserNumber (SCHNUM) | Numeric 5,0 | PK part 1; school user number |
| SchoolNumber (STRNUM) | Numeric 3,0 | PK part 2; school the user may access |
| UserAccessLevel (SCHALN) | Numeric 1,0 | User's access level for that school |
| DefaultFlag (SCHDFS) | Character 1 | Default school flag |

#### 9A.2.3 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on SCRN1 and
SCRN2. Accessible as a single control record; read-only. Source library:
BIBASSRC/CTLSRC.

| Field | Type | Business meaning |
|---|---|---|
| SystemNameCentred (CTLCTR) | Character 40 | Centred system name displayed in the screen header |
| ScreenTitle (CTLSCR) | Character 78 | Footer title line displayed at row 21 |

### 9A.3 Relationship Descriptions

| ID | From | To | Type | Status | Description |
|---|---|---|---|---|---|
| R-001 | User School Access | School/Store | Many-to-one | Confirmed | SCHUAL.STRNUM references TBLSTR.STRNUM. |
| R-002 | SXM535 (module) | School/Store | Read-only lookup | Confirmed | SXM535 chains TBLSTR on the selected school number to validate existence and display the short name. |
| R-003 | SXM535 (module) | User School Access | Read-only lookup (by design) | Inactive in staged source | The chain of SCHUAL on user number + school number (and the SGM527 call) is commented out with a 07032 stamp; the flag test on its result remains active. Whether the live member behaves as staged: Unable to determine from source code. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | SXM535 performs no writes to any file. |
| Single key on TBLSTR | STRNUM is the unique key; the module chains on it directly. |
| SCHUAL composite key | SCHNUM + STRNUM; the original authority chain used both parts -- now commented out. |
| MENUCTL positional access | No key field; chained on key 1 at program start. |
| Listing output not in ERD | The studio/model availability records that SXM534 lists are not identified in the staged source of this module. |

### 9A.5 ERD Diagram (fig4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_STORE {
        numeric SchoolNumber PK
        string SchoolName
        string ShortName
        string RegionNumber
        string CountryCode
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        numeric SchoolNumber PK
        numeric UserAccessLevel
        char DefaultFlag
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    USER_SCHOOL_ACCESS }o--|| SCHOOL_STORE : "grants access to"
    SCHOOL_STORE }o--|| SYSTEM_CONTROL : "screen header for"
```

---

## 10. Validation Rules

| ID | Validation | Condition | Action if Fails |
|---|---|---|---|
| V-001 | School/Store number not zero (SCRN1 Cmd07) | STRNO = 0 | ERR,1 "Store / School must not be blank !" |
| V-002 | School/Store exists in TBLSTR (Cmd07) | CHAIN TBLSTR not found | ERR,2 "Store / School not exist, please check !" |
| V-003 | Store search result exists in TBLSTR (Cmd02) | CHAIN TBLSTR not found | ERR,1 (indicator 23 path) |
| V-004 | Authority flag is 'Y' | OUTCDA *NE 'Y' | ERR,3 "You are not authorised to access this school." |

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| School/Store | School or store master record | STRNUM, STSHRT | TBLSTR | Existence check, description display |
| User School Access | Per-school user access register | SCHNUM, STRNUM, SCHALN | SCHUAL | Authority design (chain commented out) |
| System Control | Screen header data | CTLCTR, CTLSCR | MENUCTL | Screen header display |

---

## 12. Database Analysis

### 12.1 ERD Diagram

See section 9A.5 (Figure 4 -- ERD), embedded in full in section 9A. The TBLSTR physical
layout (JDA MMS store table, 99 lines) is fully available in staging; SCHUAL (9 lines)
and MENUCTL are standard system files.

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Startup | IBM i user profile | SGM580 auth check; MENUCTL chain; DATE10; TBLSTR chain | Authenticated user number, school number, screen header, school short name |
| SCRN1 display | (none) | EXFMT SCRN1 | STRNO from user |
| Store search (CF02) | INNUMB, STRNO | CALL SGM526; TBLSTR chain | STRNO filled/cleared, STRDSC updated |
| Cmd07 validation | STRNO | Zero check, TBLSTR chain, authority flag test | Pass or error message |
| Listing launch | STRNO | EXFMT SCRN2; CALL SXM534 | Listing run by SXM534; program end |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- School Selection (SXM535FM, record format: SCRN1)

**Screen identifier:** `SXM535` (row 2, column 2, WHITE)
**Title:** "Printing Studio/Model Availability List" (row 2, columns 18-62, Reverse Image)
**Screen size:** 24 rows x 80 columns, DS3

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 18 | CTLCTR (40A) | Output | System name centred (Reverse Image) |
| 1 | 65 | 'Date:' | Literal | |
| 1 | 71 | SCDATE (8Y,0) | Output | Current date, EDTWRD('  /  /    ') |
| 2 | 18 | 'Printing Studio/Model Availability List' | Literal | Reverse Image |
| 2 | 65 | 'Time:' | Literal | |
| 2 | 71 | TIME | Output | Current time, YELLOW |
| 6 | 15 | 'To Print Listing For:' | Literal | |
| 9 | 15 | 'School / Store..:' | Literal | |
| 9 | 33 | STRNO (3Y,0) | Input/Output | *IN21/*IN23: Reverse Image + Position Cursor |
| 9 | 37 | STRDSC (8A) | Output | Short name, BLUE |
| 19 | 11 | ERROR (60A) | Output | Error message, RED, HIGHLIGHT |
| 21 | 2 | CTLSCR (78A) | Output | Screen footer |
| 22 | 2 | 'Cmd 01 = Return' | Literal | |
| 22 | 34 | 'Cmd 02 = Srch Store' | Literal | |
| 22 | 66 | 'Cmd 07 = Accept' | Literal | HIGHLIGHT + BLINK, RED |

#### SCRN1 Function Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | KA | Exit program |
| CF02 | KB | Store search (SGM526) |
| CF07 | KG | Accept -- validate and launch listing |

### 14.2 SCRN2 -- Progress (SXM535FM, record format: SCRN2)

**Screen identifier:** `SXM535` (row 2, column 2)
**Title:** "Printing Studio/Model Availability List" (row 2)

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 9 | 18 | 'Report printing in progress' | Literal | RED |
| 11 | 18 | 'Press <Enter> to continue......' | Literal | RED |

---

## 15. Reports

| Report | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Studio/Model Availability List | SXM534 | Cmd07 on SCRN1 (after SCRN2 progress screen) | Run within the calling job | Prints studio/model availability for the selected school. Layout and printer file: Unable to determine from source code (SXM534 not staged). |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Available |
|---|---|---|---|
| SGM580 | SXM535CL | School User authentication gate (MINLVL=1, PRGNM='SXM535') | Available (SCSRC) |
| DATE10 | SXM535 mainline | Retrieve current date with century | Available (CTLSRC) |
| SGM526 | SXM535 (CF02) | Store search popup | Available (staged in _SUBPROGRAMS) |
| SGM527 | SXM535 (Cmd07 authority) | Per-school access authority check | Available (staged in _SUBPROGRAMS); call commented out in staged source |
| SXM534 | SXM535 (after SCRN2) | Studio/Model Availability listing | Not found (not staged) |

### 16.2 Display Files

| File | Program | Purpose |
|---|---|---|
| SXM535FM | SXM535 | Main display file (SCRN1 + SCRN2) |
| SGM526FM | SGM526 | Store search display file |

---

## 17. Error Handling

| ID | Error Message | Condition | Display Location |
|---|---|---|---|
| ERR,1 | "Store / School must not be blank !" | STRNO zero on Cmd07, or Cmd02 result not in TBLSTR | SCRN1 row 19, indicators 21/23 |
| ERR,2 | "Store / School not exist, please check !" | CHAIN TBLSTR not found on Cmd07 | SCRN1 row 19, indicator 21 |
| ERR,3 | "You are not authorised to access this school." | Authority flag (OUTCDA) not 'Y' | SCRN1 row 19, indicator 21 |

All error messages are stored in a compile-time array (ERR, 15 elements, 60 chars each);
ERR,4 through ERR,15 are declared but never assigned in the staged source.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 auth check in SXM535CL (MINLVL=1, PRGNM='SXM535') | Silent exit on failure |
| Per-school authority | Flag test OUTCDA = 'Y'; original SCHUAL chain + SGM527 call commented out (07032) | Effective behaviour as staged: Unable to determine from source code |
| Write authority | None -- read-only module | Printing delegated to SXM534 |
| Delete | No delete function | -- |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CLP[SXM535CL] --> AUTH[SGM580 auth]
    CLP --> MAIN[SXM535]
    MAIN --> D10[DATE10 date utility]
    MAIN --> S26[SGM526 store search, CF02]
    MAIN --> S34[SXM534 listing, after SCRN2]
```

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| SXM535CL | SGM580 | School User authentication | Program entry |
| SXM535CL | SXM535 | Main program | After auth success |
| SXM535 | DATE10 | Get current date | Mainline startup |
| SXM535 | SGM526 | Store search | CF02 on SCRN1 |
| SXM535 | SXM534 | Listing run | Cmd07 after SCRN2 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM535CL] --> MAIN[SXM535 RPG]
    MAIN --> FM[SXM535FM DSPF]
    MAIN --> TBL[TBLSTR school master]
    MAIN --> SCH[SCHUAL user-school access, commented chain]
    MAIN --> MEN[MENUCTL system control]
    CLP --> AUTH[SGM580]
    MAIN --> D10[DATE10]
    MAIN --> S26[SGM526]
    MAIN --> S27[SGM527, commented call]
    MAIN --> S34[SXM534, not staged]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| SXM535CL | CLP | Controller | Available |
| SXM535 | RPG OPM | Main program | Available |
| SXM535FM | DSPF | Display file | Available |
| TBLSTR | PF | School/Store Master | Available (MMSRC) |
| SCHUAL | PF | User Access Level Control | Available (staged) |
| MENUCTL | PF | System Control | Available (CTLSRC) |
| SGM580 | RPG OPM | Auth gate | Available (SCSRC) |
| DATE10 | RPG OPM | Date utility | Available (CTLSRC) |
| SGM526 | RPG OPM | Store search | Available (_SUBPROGRAMS) |
| SGM527 | RPG OPM | School access check | Available (_SUBPROGRAMS) |
| SXM534 | RPG OPM | Listing program | Not found |

---

## 21. Logical Architecture

SXM535CL/SXM535 follows the standard JDA two-tier architecture:

**Tier 1 -- Controller (CLP):** SXM535CL handles authentication (SGM580) and program
invocation only. No business logic lives in the CLP.

**Tier 2 -- Gate Program (OPM RPG):** SXM535 contains all screen logic, school
validation, and the authority flag test. It is a single-screen-plus-progress OPM RPG
program with no subroutines.

**Listing Delegate:** SXM534 performs the actual listing; it is called within the
interactive job (not submitted to batch from this module).

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | diagrams/fig1_process_flow.jpg | 5.2 | Main process flow |
| Figure 2 | diagrams/fig2_component_graph.jpg | 20 | Component dependency graph |
| Figure 3 | diagrams/fig3_call_hierarchy.jpg | 19 | Program call hierarchy |
| Figure 4 | diagrams/fig4_erd.jpg | 9A.5 / 12.1 | Entity relationship diagram |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total RPG source lines | 139 |
| Subroutines | 0 |
| External program calls | 4 active (DATE10, SGM526, SXM534; SGM527 commented out) |
| Files accessed | 3 (MENUCTL, TBLSTR, SCHUAL) + workstation file |
| Indicators used | *IN21, *IN23, *IN28 (cleared, unused), *IN88/*IN89 (declared in DSPF, unhandled in RPG), *IN94, *IN96 (cleared), *IN99, KA, KB, KG, LR |
| Error messages | 3 assigned (of 15 declared) |
| Screen formats | 2 (SCRN1, SCRN2) |

### 23.2 Notable Patterns

| Pattern | Detail |
|---|---|
| Partly commented authority block | The 07032-modified authority block keeps the flag test (OUTCDA IFNE 'Y') active while the SCHUAL chain and SGM527 call that would set the flag are commented out. OUTCDA is not declared in the staged I-spec area either. The staged member as-is would not pass RPG compile-time name resolution; the live member may differ. |
| One-shot execution | The program ends after one listing; SCRN1 is not re-displayed after SXM534 returns. |
| Unused screen features | SCRN1 declares ROLLUP(88)/ROLLDOWN(89); no roll logic exists in the staged RPG. Indicator 28 is cleared each loop but never set or tested. |
| Progress screen before call | EXFMT SCRN2 is used purely as a "report printing in progress" hold screen while SXM534 runs in the same job. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SXM534 | Listing program not staged; layout, selection, and printer file unknown |
| MENUCTL PF | Referenced but PF not staged in this module folder (CTLSRC standard file) |
| OUTCDA declaration | Not visible in the staged source; see 23.2 |

### 23.4 Commented-out / removed code

- Lines 111-117 and 123: `KEYSTR CHAIN SCHUAL`, `MOVEL *BLANK OUTCDA`, `CALL SGM527
  PARM INNUMB, OUTNMA, STRNO, OUTNMB, OUTCDA`, and `ENDDO` are all commented out with
  the 07032 (March 2007) stamp, while the flag test on line 118 remains active. The 07/03/2012
  modification note ("Include check for sales team/staff file for user access stores")
  has no matching active code in the staged listing.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| TBLSTR | BIBASSRC/MMSRC | PF | School/Store Master | Available (MMSRC) |
| SCHUAL | BIBASSRC | PF | User Access Level Control | Available (staged) |
| MENUCTL | BIBASSRC/CTLSRC | PF | System Control | Available (CTLSRC) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SXM535CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| SXM535 | BIBASSRC/SCSRC | RPG OPM | Main gate program | Available |
| SGM580 | BIBASSRC/SCSRC | RPG OPM | Auth gate | Available |
| DATE10 | BIBASSRC/CTLSRC | RPG OPM | Date utility | Available (CTLSRC) |
| SGM526 | BIBASSRC (staged) | RPG OPM | Store search | Available |
| SGM527 | BIBASSRC (staged) | RPG OPM | School access check | Available |
| SXM534 | Unknown | RPG OPM | Listing program | Not found |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SXM535FM | BIBASSRC/SCSRC | SXM535 | Available |
| SGM526FM | BIBASSRC (staged) | SGM526 | Available |

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| (none identified) | -- | SXM534 not staged | Unable to determine from source code |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 3 | 0 | 3 |
| Programs | 6 | 1 (SXM534) | 7 |
| Display Files | 2 | 0 | 2 |
| Printer Files | 0 | 1 (unknown) | 1 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Staged Path | Notes |
|---|---|---|---|---|
| SXM535CL | CLP | 31 | 01_SOURCE_FILE\SXM535_Studio_Model_Availability_Listing\SXM535CL.CLP | Controller |
| SXM535 | RPG OPM | 139 | 01_SOURCE_FILE\SXM535_Studio_Model_Availability_Listing\SXM535.RPG | Main program; 07032 stamps |
| SXM535FM | DDS DSPF | 92 | 01_SOURCE_FILE\SXM535_Studio_Model_Availability_Listing\SXM535FM.DSPF | SCRN1 + SCRN2 |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2: menu-name title, full BR/US embedding, embedded ERD (section 9A), mermaid-only diagrams |

---

## Appendix D: Program Call Matrix

### D.1 SXM535CL (2 called programs)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | SGM580 | 'SCH', &ASUSR, MINLVL=1, &INNBR, &USRLVL, 'SXM535', &CANCOD, &STRNUM, &SPELVL | School User authentication |
| 2 | SXM535 | &INNBR, &STRNUM | Main gate program |

### D.2 SXM535 (4 external calls; 1 commented)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | DATE10 | SCDATE | Get current date with century |
| CF02 | SGM526 | INNUMB, STRNO | Store search |
| Cmd07 authority | SGM527 | INNUMB, OUTNMA, STRNO, OUTNMB, OUTCDA | School access check (commented out in staged source) |
| After SCRN2 | SXM534 | STRNO | Studio/Model Availability listing |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree | 7 (SXM535CL, SXM535, SGM580, DATE10, SGM526, SGM527, SXM534) |
| Programs available | 6 of 7 (SXM534 not found) |
| Total database files | 3 |
| Total display files | 2 |
| Total printer files | Unable to determine from source code |

---

*End of SXM535 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SXM535_Studio_Model_Availability_Listing\**
*Document standard: Business View v2 | December 2026*
