# Studio/Model Availability Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Studio/Model Availability Listing module (SXM535CL/SXM535) in plain business language. It
is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This module is a print-launch gate: it asks for a school/store, verifies the school exists
and that the user is authorised for it, shows a progress screen, and then launches the
listing program SXM534 which performs the actual printing. SXM535 itself never writes to
any file.

**Screen references:** SCRN1 (school/store selection; screen title "Printing
Studio/Model Availability List"), SCRN2 (progress screen) -- confirmed from local read of
01_SOURCE_FILE\SXM535_Studio_Model_Availability_Listing\SXM535FM.DSPF.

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

The Studio/Model Availability Listing module lets an authorised user produce a printed
listing of studio and model availability for one selected school or store. The user picks
the school (by typing its number or using the store search), the system confirms the
school exists and that the user is authorised to access it, shows a "report printing in
progress" screen, and then hands over to the listing program SXM534, passing only the
school number.

| Property | Value |
|---|---|
| Module Name | Studio/Model Availability Listing |
| Primary Program | SXM535 |
| Controller | SXM535CL |
| Screen File | SXM535FM |
| DDS Record Formats | SCRN1 (school selection), SCRN2 (progress) |
| Primary Database File | TBLSTR (School/Store Master) -- read only |
| Reference Files | MENUCTL (System Control), SCHUAL (User-School Access) |
| Listing Program | SXM534 (not staged) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration menu.
The exact menu option number was not confirmed from source code. Access requires a
registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Studio/Model Availability Listing |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1, program SXM535) |
| 5 | If authorised, the school selection screen (SCRN1) opens with the user's own school number pre-filled when one was returned by the access check |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM535-User-Stories.md.

- **US-001:** Secure access to Studio/Model Availability Listing
- **US-002:** Select the school to list
- **US-003:** Confirm the listing and see the progress screen
- **US-004:** Clear error guidance when the selection cannot be processed

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SXM535CL) retrieves the IBM i user profile and calls SGM580
(school type 'SCH', minimum access level 1, program name 'SXM535') before launching SXM535.
If the check fails, the program ends silently with no message. On success, SGM580's
returned school number is passed to SXM535 as its second parameter.

Source: SXM535CL.CLP lines 13-29 (&PRGNM VALUE('SXM535'), &MINLVL VALUE(1), RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK' GOTO END, CALL SXM535 PARM(&INNBR &STRNUM)).

---

### BR-002: The User's Own School Is Pre-filled at Startup

**Rule:** When the access check (SGM580) returns a school number, that number is loaded
into the School/Store field before the screen first opens. The school's short description
is looked up in the School/Store Master and shown next to the number. When the returned
number is zero, the field starts empty.

Source: SXM535.RPG entry parameters line 26-28 (PARM INNUMB, PARM STRNO), lines 48-51 (SETOF 94; STRNO CHAIN TBLSTR; found -> MOVEL STSHRT STRDSC).

---

### BR-003: School/Store Number Is Required

**Rule:** The School/Store number must not be zero before the listing can be launched.

**Business Impact:**
- Fail: "Store / School must not be blank !" is shown on SCRN1 and the field is highlighted.

Source: SXM535.RPG lines 91-96 (STRNO IFEQ *ZERO -> MOVEL ERR,1 ERROR, SETON 21, GOTO START).

---

### BR-004: School/Store Must Exist

**Rule:** The entered School/Store number must exist in the School/Store Master.

**Business Impact:**
- Fail: "Store / School not exist, please check !" is shown on SCRN1 and the field is
  highlighted.

Source: SXM535.RPG lines 98-108 (STRNO CHAIN TBLSTR, not found -> MOVEL ERR,2 ERROR, SETON 21, GOTO START).

---

### BR-005: School Description Is Displayed Automatically

**Rule:** When a valid school number is present, the school's short description from the
School/Store Master is displayed next to the number on SCRN1 (blue text at row 9).

Source: SXM535.RPG lines 101 and 50 (MOVEL STSHRT STRDSC); SXM535FM.DSPF line 49 (STRDSC O 9 37 COLOR(BLU)).

---

### BR-006: Store Search (Cmd02) Fills the School Number

**Rule:** Cmd02 opens the shared store search (SGM526) passing the user's internal number
and the current school number. If the search returns zero, the school number and
description are cleared. Otherwise the returned number is re-validated against the
School/Store Master; a number that does not exist produces the "not exist" error.

**Business Impact:**
- Search returns zero: field cleared, screen re-displayed.
- Search returns an existing number: description loaded, screen re-displayed.
- Search returns a number not in the School/Store Master: "Store / School must not be
  blank !" is shown (the search-specific error path uses indicator 23).

Source: SXM535.RPG lines 65-88 (KB: CALL SGM526 PARM INNUMB, STRNO; STRNO IFEQ *ZERO clear; else CHAIN TBLSTR, N89 -> ERR,1 SETON 23).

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
- As staged, the flag (OUTCDA) is never assigned anywhere in the program (the SGM527 call
  that would set it is commented out and the field is not declared in the staged source),
  so the effective runtime outcome of this check: Unable to determine from source code.

Source: SXM535.RPG lines 110-123 (SETOF 96; commented KEYSTR CHAIN SCHUAL and commented CALL SGM527 PARM INNUMB, OUTNMA, STRNO, OUTNMB, OUTCDA; active: OUTCDA IFNE 'Y' -> MOVEL ERR,3, SETON 21, GOTO START).

---

### BR-008: The Listing Is Performed by SXM534, After a Progress Screen

**Rule:** Only when Cmd07 (Accept) is pressed on SCRN1 and all validations and the
authority check have passed does the program display the SCRN2 progress screen
("Report printing in progress / Press <Enter> to continue......") and then call the
listing program SXM534 with the school number as its only parameter. When SXM534
returns, the program ends (returns to the menu).

**Business Impact:**
- The user is not returned to SCRN1 after the listing; the module runs once and exits.
- What SXM534 prints (layout, selection, printer): Unable to determine from source code
  (SXM534 not staged).

Source: SXM535.RPG lines 125-131 (NKG GOTO START; EXFMT SCRN2; CALL SXM534 PARM STRNO; END TAG SETON LR).

---

### BR-009: The Module Is Read-Only

**Rule:** SXM535 performs no writes to any file. All file access is read (chain). The
actual printing happens inside SXM534.

Source: SXM535.RPG file declaration lines 12-15 (all files opened input-only, IF E or WORKSTN) and absence of any WRITE/UPDAT/DELT operation in the program body.

---

### BR-010: Cmd01 Exits to the Menu

**Rule:** Cmd01 (Return) on SCRN1 ends the program and returns the user to the calling
menu.

Source: SXM535.RPG lines 60-61 (KA GOTO END; END TAG SETON LR).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Studio/Model Availability Listing] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[Pre-fill school number from SGM580 result, look up school description in TBLSTR]
    D --> E[SCRN1: school selection screen opens]
    E --> F{User action on SCRN1}
    F -- Cmd01 Return --> G[Exit module]
    F -- Cmd02 Store Search --> H[Call SGM526 store search]
    H --> I{Returned number zero?}
    I -- yes --> J[Clear field] --> E
    I -- no --> K{Number exists in TBLSTR?}
    K -- yes --> E
    K -- no --> L[Error: store / school must not be blank] --> E
    F -- Cmd07 Accept --> M{School number not zero?}
    M -- no --> N[Error: store / school must not be blank] --> E
    M -- yes --> O{School exists in TBLSTR?}
    O -- no --> P[Error: store / school not exist] --> E
    O -- yes --> Q{User authorised for this school?}
    Q -- no --> R[Error: not authorised to access this school] --> E
    Q -- yes --> S[SCRN2 progress screen: report printing in progress]
    S --> T[Call SXM534 with school number] --> G
```

Narrative:

1. The user selects the module from the menu. SXM535CL performs the SGM580 School User
   check (minimum level 1). On failure the program ends silently.
2. Before the screen opens, the school number returned by the access check is pre-filled
   and its short description looked up (BR-002).
3. SCRN1 opens. The user can: Cmd01 exit; Cmd02 search a store (SGM526); Cmd07 to
   validate and launch the listing.
4. Validation runs in order: number not zero; number exists in the School/Store Master;
   authority check for the selected school.
5. On success, the SCRN2 progress screen is shown and SXM534 is called with the school
   number. When SXM534 returns, the program ends.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School/Store number (Cmd07) | Must not be zero | "Store / School must not be blank !" |
| V-002 | SCRN1 | School/Store number (Cmd07) | Must exist in School/Store Master (TBLSTR) | "Store / School not exist, please check !" |
| V-003 | SCRN1 | School/Store number (Cmd02 result) | Must exist in School/Store Master (TBLSTR) | "Store / School must not be blank !" (indicator 23 path) |
| V-004 | SCRN1 | Authority | User must be authorised for the selected school (SGM527/SCHUAL as designed; flag test as staged) | "You are not authorised to access this school." |

---

## 7. Data Entities

### School/Store Master (TBLSTR)

**Purpose:** Register of schools and stores. Read-only in this module; validates the
selected school number and supplies the short description shown on SCRN1. Keyed by
school number (3-digit numeric).

### User-School Access (SCHUAL)

**Purpose:** Register of which schools each user may access. The original authority
implementation chained this file on user number plus school number (now commented out
with a 07032 stamp). Read-only.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on SCRN1 and
SCRN2. Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='SXM535'), called by SXM535CL | Available (SCSRC) |
| SXM534 | Studio/Model Availability listing program (Cmd07, after progress screen) | Not found (not staged) |
| SGM526 | Store search (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SGM527 | Per-school access authority check (call commented out in staged source; see BR-007) | Available (staged in _SUBPROGRAMS) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| TBLSTR | Read (CHAIN) | School/Store Master; existence check and description |
| MENUCTL | Read (CHAIN key 1) | Screen header text |
| SCHUAL | Read (CHAIN) | User-school access; chain call commented out in staged source (07032) |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM535' from SXM535CL; silent exit on failure |
| Per-school authority | Original design: SCHUAL chain + SGM527 call, flag test OUTCDA = 'Y'; in the staged source the chain and call are commented out but the flag test remains active (BR-007) |
| Write authority | No writes in this module; SXM534 (not staged) performs the printing |
| Delete | No delete function in this module |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each). Messages are displayed in the red ERROR field at SCRN1 row 19.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Store / School must not be blank !" | School/Store number is zero on Cmd07, or a Cmd02 search result does not exist in TBLSTR |
| ERR,2 | "Store / School not exist, please check !" | School/Store number not found in TBLSTR on Cmd07 |
| ERR,3 | "You are not authorised to access this school." | Authority flag test (OUTCDA) not 'Y' |

> **Note:** messages ERR,4 through ERR,15 are declared in the array but never assigned in
> the staged source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Authority check partly commented out | The SCHUAL chain and SGM527 call are commented out (07032 stamp) but the active test on the resulting flag remains. The flag is never assigned and is not declared in the staged source, so the effective behaviour of the "not authorised" check cannot be determined from the staged source. The live member may differ from the staged copy. | BR-007 |
| Listing program missing from staging | SXM534 (the program that actually produces the listing) is not staged. The user-visible output of this module cannot be documented. | BR-008 |
| One-shot module | After the listing is launched and SXM534 returns, the program ends. The user cannot select another school without re-entering the module. | BR-008 |
| Declared but unused screen features | SCRN1 declares Roll-Up/Roll-Down (indicators 88/89) and indicator 28 is cleared each loop but never used; no browse behaviour exists in the staged RPG. | BR-003, BR-004 |
| Shared utility dependencies | DATE10, SGM526, SGM527, SGM580 are shared programs. If they are unavailable in the target environment, date display, store search, and authority checks will not work. | BR-001, BR-006, BR-007 |

---

## 12. Considerations for Modernisation

1. **Repair or remove the dead authority check.** The commented-out SGM527/SCHUAL logic
   and the orphaned flag test should be reconciled: either restore a working
   per-school authority check or remove the stale test.

2. **Allow multiple listings per session.** Re-display SCRN1 after SXM534 returns so the
   user can list several schools without leaving and re-entering the module.

3. **Use the school's full description.** Only the 8-character short description is shown;
   a fuller label would reduce selection errors.

4. **Replace shared date and search utilities with native functions** (DATE10) and
   built-in search (SGM526) in a modern implementation.

5. **Standardise error messages.** Messages mix exclamation marks and periods; a
   modernised UI should use consistent wording.

---

*End of SXM535 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM535_Studio_Model_Availability_Listing\SXM535FM.DSPF*
*Business rules traced to local staged source: SXM535CL.CLP, SXM535.RPG, SXM535FM.DSPF*
*Document standard: Business View v2 | December 2026*
