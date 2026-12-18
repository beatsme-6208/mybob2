# Examiner Fee Rate Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Examiner
Fee Rate Maintenance module (S493, SXM659CL / SXM659) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module maintains the examiner fee rates held per exam grade. From a search screen
the user can locate an existing fee-rate record (by exam grade code and fee start date,
optionally using the Examiner Fee Rate search screen or the Exam Grade search screen)
and change it, start a new fee rate for a grade (Add), or delete a future-dated fee
rate. Every change is validated (grade existence, date validity, end-date ordering,
fee type, fee amount, and date-range clash checks) and fully audit-stamped with the
signed-on user's number, the system date, and the system time.

**DDS screen references:** SCRN1 (search / entry screen), SCRN2 (fee rate maintenance
detail screen) -- confirmed from local read of
01_SOURCE_FILE\SXM659_Examiner_Fee_Rate_Maintenance\SXM659FM.DSPF.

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

The Examiner Fee Rate Maintenance module maintains the examiner fee rates per exam
grade. A fee-rate record holds: exam grade, fee start (effective) date, optional end
date (0 = open-ended), fee amount, fee type, and create/update audit fields.

The user can:

- on the search screen (SCRN1), enter an Exam Grade Code and a Rate Start Date and
  press Cmd07 (Accept) to load an existing fee-rate record for change -- the record must exist;
- press Cmd03 to open the Examiner Fee Rate search screen (SXM657 in maintenance mode)
  and pick a record, which returns the grade number and fee-rate effective date;
- press Cmd04 to open the Exam Grade search screen (SXM508) and pick a grade code,
  which fills the grade name, description, and resolved grade number;
- use the Roll up / Roll down keys to step to the previous / next fee-rate record
  (wrapping at the ends of the file) and reposition the search screen on it;
- press Cmd09 to start a new fee rate (Add mode: all fields cleared);
- on the detail screen (SCRN2), review the record with its fee-type description and
  full create/update audit trail, change the fee amount, end date, and (add mode only)
  the grade code, then press Cmd07 (Accept) to save;
- press Cmd24 (Delete) on the detail screen to delete the record -- only when the
  record's effective date is in the future;
- press Cmd01 to return / exit.

Fields are protect-controlled by mode: in change mode the exam grade and (for records
that are no longer open or active) the end date are protected; delete is only offered
when the record is future-dated.

| Property | Value |
|---|---|
| Module Name | Examiner Fee Rate Maintenance (S493) |
| Primary Program | SXM659 |
| Controller | SXM659CL |
| Screen File | SXM659FM (SCRN1/SCRN2) |
| Primary Database File | SXMERF -- Examiner Fee Rate records (read, add, change, delete) |
| Related Files | SGMGRD (Exam Grade Master), SGMGRDL1 (declared), SCHUSR (School User Master), MENUCTL (System Control), MENUPRF (Menu User Profile) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Examiner Fee Rate Maintenance |
| 3 | Select the option; the system runs SXM659CL |
| 4 | SXM659CL checks the School User registration via SGM580 (minimum level 1) |
| 5 | If authorised, SXM659 is called (no parameters) and the search screen opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM659-User-Stories.md.

- **US-001:** Secure access to the Examiner Fee Rate Maintenance
- **US-002:** Locate an existing fee rate (search screens, grade search, roll keys)
- **US-003:** Change an existing fee rate
- **US-004:** Add a new fee rate with clash protection
- **US-005:** Delete a future-dated fee rate

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this
module. The controller retrieves the IBM i user profile and calls SGM580 with the
program name 'SXM659' and minimum level 1 before launching SXM659. If the check fails,
the program ends silently.

Source: SXM659CL.CLP lines 12, 19-22 (RTVUSRPRF, CALL SGM580 'SCH', MINLVL=1,
PRGNM='SXM659', IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Signed-on User Number Stamped on Every Write

**Rule:** At startup the program looks up the signed-on user profile in the Menu User
Profile file; when found, the user number is taken from that record and used as the
Created By / Updated By value on every save. When the profile is not found, the user
number defaults to 0.

Source: SXM659.RPG lines 35-37 (QUSER CHAIN MENUPRF 97; N97 Z-ADDMENUSR INUSR# 50;
97 Z-ADD0 INUSR#), lines 435, 447, 450 (SXFUID/SXFCID = INUSR#).

### BR-003: Adding a Fee Rate Requires Cmd09; Enter on the Search Screen Changes an Existing Record

**Rule:** Proceeding from the search screen (SCRN1) with Cmd07 (Accept) requires the fee-rate record for
the entered grade + start date to already exist; if it does not, the program shows
"Examiner Fee Record not exist, please check." and reloads the screen. A new fee rate
can only be started with Cmd09 (Add), which clears the grade, dates, amount, type, and
all audit fields and opens the blank detail screen.

Source: SXM659.RPG lines 223-235 (FEEKEY CHAIN SXMERF; not found -> ERR,3, GOTO START),
lines 110-130 (Cmd09: ADDFLG='A', clear all fields, GOTO SCR02).

### BR-004: Exam Grade Code Validation

**Rule:** The Exam Grade Code must not be blank ("Exam Grade Code must not be blank."),
and it must exist in the Exam Grade Master ("Exam Grade Code is not exist, please
check."). When found, the numeric grade number and grade description are filled in
from the master.

Source: SXM659.RPG lines 176-195 (SCRN1 Enter: blank -> ERR,1; CHAIN EXMGRD found ->
description + number, not found -> ERR,8), lines 265-282 (SCRN2 Enter: same checks).

### BR-005: Fee Start Date Must Not Be Blank and Must Be a Valid Date

**Rule:** The fee-rate start date must not be blank ("Examiner Fee Start Date must not
be blank."). The date is then format-checked by SGM525 (valid DD/MM/YYYY, including
leap-year day counts); an invalid date is rejected. On the search screen the rejection
message is "Fee Record already exist, <ADD> is not allow, please check." (see Technical
note: message/condition mismatch in source); on the detail screen it is "Invalid Date
key in, please check."

Source: SXM659.RPG lines 197-213 (VXFEDT zero -> ERR,2; SGM525 flag 'Y' -> ERR,6),
lines 284-299 (SCRN2: zero -> ERR,2; SGM525 flag 'Y' -> ERR,4); _SUBPROGRAMS\SGM525.rpg
(date format check, ERRYN='Y' if invalid); error text lines 560-566.

### BR-006: End Date Optional; If Given It Must Be Valid and Not Before the Start Date

**Rule:** The fee end date may be blank (stored as 0 = open-ended). If entered, it is
format-checked by SGM525 ("Invalid Date key in, please check.") and must not be earlier
than the fee start date ("End Date must be later than Start Date, please check."). A
former validation that required the end date to be the current or a future date was
commented out of the source in 2016 (message ERR,9 "End Date must be current or future
date." is no longer triggered).

Source: SXM659.RPG lines 309-345 (SGM525 on VXFNDT -> ERR,4; commented-out block
lines 332-336 "22016C***" (end date >= current date, ERR,9); WXFNDT IFLT WXFEDT ->
ERR,5).

### BR-007: Date-Range Clash Protection When Adding

**Rule:** In Add mode the program scans every fee-rate record of the same grade. An
add is rejected when an existing record for the grade is open-ended ("Active Examiner
Fee Rate record exist.") or when the new start/end date range clashes with an existing
record's range ("New Examiner Fee Rate record clash with existing rec."). An open-ended
end date (0) is treated as 99999999 (far future) for the comparison. Change mode
(existing record) does not run the clash scan in the staged source.

Source: SXM659.RPG lines 347-375 (Do 13 = Add mode: YXFNDT=99999999 when 0; SETLL/READE
SXMERF per grade; SXFNDT=0 -> ERR,11; range-clash condition -> ERR,12).

### BR-008: Fee Type Must Be a Valid Entry of Business Table SXFTYP

**Rule:** The Fee Rate Type must not be blank. The user may type '?' to have the first
valid type value of business table SXFTYP inserted (TBLF03), and the typed value is
then checked against the table via TBLF04; an unknown type is rejected ("Type is not
valid."). The matching type description is shown beside the field.

Source: SXM659.RPG lines 377-412 (blank -> ERR,10; '?' -> TBLF03 'SXFTYP'; TBLF04 'SXFTYP'
-> WXFTYT description; not 'Y' -> ERR,10).

### BR-009: Examiner Fee Amount Must Not Be Zero

**Rule:** The Examiner Fee Rate amount must not be zero ("Examiner Fee Amount must not
be zero, please check.").

Source: SXM659.RPG lines 414-419 (WXFEEA IFEQ *ZERO -> ERR,7).

### BR-010: Save Writes or Updates With Full Audit Stamp

**Rule:** On Cmd07 (Accept) the program chains the record on grade + effective date:
when the record exists it is UPDATED (fee amount, type, end date, updated-by/
date/time); when it does not exist it is WRITTEN as a new record (all fields plus
created-by/date/time and updated-by/date/time). The audit date is the current system
date (YYYYMMDD), the audit time is the current system time, and the audit user is the
signed-on user number from BR-002. (Modification of 28 Jul 2016: the update date is
stamped with the system date, replacing the former converted input date.) After a
successful save the screen fields are cleared and the program returns to the search
screen.

Source: SXM659.RPG lines 423-464 (TIME TTIME; FEEKEY CHAIN SXMERF: found -> UPDATR with
SXFUTI/SXFUDT/SXFUID, change tag "28076C" Z-ADDWSYSDT SXFUDT (OTDATE line commented
out); not found -> WRITE with SXFCID/SXFCDT/SXFCTI + update stamp; then clear fields,
GOTO START).

### BR-011: Delete Only for Future-Dated Records via Cmd24

**Rule:** Cmd24 (Delete) is only active in change mode (not Add mode) and only when
the loaded record's effective date is after today. The program chains the record and,
when its stored effective date is greater than the current system date, deletes it;
otherwise nothing is deleted. After the attempt the program returns to the search
screen.

Source: SXM659.RPG lines 253-263 (Cmd24 with 14N13: FEEKEY CHAIN SXMERF; SXFEDT IFGT
WSYSDT -> DELETSXMERF; GOTO START), lines 471-484 (GETERF: indicator 14 (allow delete)
set only when SXFEDT > today).

### BR-012: Field Protection Reflects Record Status

**Rule:** The detail screen protects fields according to mode and record status: in
change mode the Exam Grade Code cannot be re-keyed (Add mode only); the End Date is
protected unless the record is future-dated or still open/active; Delete (Cmd24) is
only offered when the record is future-dated. Records that are effective today or
earlier and closed (end date in the past) can be viewed but not deleted, and their end
date cannot be changed.

Source: SXM659.RPG lines 52, 112, 471-484 (indicators 13=Add, 14=allow delete,
15=allow change; 15 set when SXFEDT > today OR SXFNDT > today OR SXFNDT = 0);
SXM659FM.DSPF lines 131-160 (WXMGNM input under 13; VXFEDT under 13; VXFNDT protected
under N15; Cmd24 text under 14N13, lines 77, 178).

### BR-013: Search Helpers -- Fee Search and Grade Search

**Rule:** Cmd03 calls the Examiner Fee Rate Enquiry program (SXM657) in maintenance
mode (flag 'M'), which returns the picked grade number and fee-rate effective date;
when nothing is picked the search screen is simply re-displayed. Cmd04 calls the Exam
Grade Enquiry program (SXM508); when a grade name is returned and exists in the Exam
Grade Master, the description and numeric grade number are filled in.

Source: SXM659.RPG lines 67-94 (Cmd03: CALL SXM657 par 0,0,'M'; zero return -> GOTO
START; else set grade/date, DAT507 convert, GETERF, GOTO SCR02), lines 96-107 (Cmd04:
CALL SXM508; QXMGNM CHAIN EXMGRD -> name/desc/number).

### BR-014: Roll Keys Step Through Fee-Rate Records

**Rule:** The Roll up / Roll down keys move the search screen to the previous / next
fee-rate record in file order, wrapping to the end / beginning of the file at the
boundaries. The screen is repositioned on that record's grade (with name/description
from the Exam Grade Master) and start date.

Source: SXM659.RPG lines 132-152 (Roll up 88: READ SXMERF; on end-of-file grade 0 +
SETLL + first READ), lines 154-173 (Roll down 89: READP; on boundary WXFGRN=*HIVAL +
SETGT + READP); SXM659FM.DSPF lines 9-10 (ROLLUP(88) ROLLDOWN(89)).

### BR-015: Date Display Conversion

**Rule:** Dates are stored as YYYYMMDD numerics and displayed as DD/MM/YYYY; all
conversions run through the shared date utility DAT507 (and DAT508 for the current
system date with century shown at the top of each screen).

Source: SXM659.RPG lines 41-50 (DAT508 + DAT507 to WSYSDT), lines 85-90, 145-150,
215-221, 301-328, 506-536 (DAT507 DMY/YMD conversions); DSPF lines 41-43 (SCDATE with
'  /  /    ' edit).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Examiner Fee Rate Maintenance] --> B{SGM580 School User check, minimum level 1, program SXM659}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM659 called, SCRn1 search screen opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd03 fee search --> G[SXM657 maintenance mode pick or cancel] --> E
    E -- Cmd04 grade search --> H[SXM508 grade pick fills code, name, number] --> E
    E -- Roll up or down --> I[Step to adjacent fee rate record, reposition] --> E
    E -- Cmd09 Add --> J[Clear all fields, open blank SCRN2 in add mode]
    E -- Cmd07 Accept with grade and start date --> K{Grade exists and record exists?}
    K -- no --> L[Error: grade not exist or record not exist] --> E
    K -- yes --> M[Load record, open SCRN2 in change mode]
    J --> N{User action on SCRN2}
    M --> N
    N -- Cmd01 --> D
    N -- Cmd24 Delete --> O{Effective date after today?}
    O -- yes --> P[Delete record, return to SCRN1]
    O -- no --> D
    N -- Cmd07 Accept --> Q[Validate grade, dates, type, amount, clash check in add mode]
    Q -- any failure --> R[Show error message, stay on SCRN2] --> N
    Q -- valid --> S[Update existing or Write new record with audit stamp]
    S --> T[Clear fields, return to SCRN1] --> E
```

Narrative:

1. SXM659CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SCRN1 is the search / entry screen: type a grade code and fee start date and press Cmd07 (Accept) to change an existing record, or use Cmd03/Cmd04/roll keys to find one, or
   Cmd09 to add a new one.
3. SCRN2 shows the full record with audit trail; Cmd07 validates and saves (update or
   add), Cmd24 deletes future-dated records, Cmd01 returns to SCRN1.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM659' | Program ends silently, no screen shown |
| V-002 | SCRN1/SCRN2 | Exam Grade Code | Not blank; must exist in Exam Grade Master | "Exam Grade Code must not be blank." / "Exam Grade Code is not exist, please check." |
| V-003 | SCRN1 | Fee start date | Not blank | "Examiner Fee Start Date must not be blank." |
| V-004 | SCRN1/SCRN2 | Start date value | Valid DD/MM/YYYY via SGM525 | SCRN1: "Fee Record already exist, <ADD> is not allow, please check." / SCRN2: "Invalid Date key in, please check." |
| V-005 | SCRN1 | Fee-rate record (grade + start date) | Must already exist (Cmd07 = change path) | "Examiner Fee Record not exist, please check." |
| V-006 | SCRN2 | End date (when entered) | Valid DD/MM/YYYY via SGM525; must not be before start date | "Invalid Date key in, please check." / "End Date must be later than Start Date, please check." |
| V-007 | SCRN2 (Add mode) | Existing records for the grade | No open-ended record; no date-range clash | "Active Examiner Fee Rate record exist." / "New Examiner Fee Rate record clash with existing rec." |
| V-008 | SCRN2 | Fee Rate Type | Not blank; valid value of business table SXFTYP | "Type is not valid." |
| V-009 | SCRN2 | Examiner Fee Amount | Not zero | "Examiner Fee Amount must not be zero, please check." |

---

## 7. Data Entities

### Examiner Fee Rate (SXMERF)

**Purpose:** The central data store. Each record holds one examiner fee rate for an
exam grade, with a start date, an optional end date (0 = open-ended), an amount, a fee
type, and full create/update audit fields. Read, added, changed, and deleted by this
module. Fields confirmed from usage: Grade Number (1st key), Effective Date (2nd key),
End Date, Fee Amount, Fee Type, Created By/Date/Time, Updated By/Date/Time. Complete
layout: Unable to determine from source code (SXMERF file source is not staged).

### Exam Grade Master (SGMGRD)

**Purpose:** Register of exam grades. Read-only here; chained by the on-screen Exam
Grade Code to validate the grade and to fill grade number, grade name, and grade
description. Not staged; the physical key layout of SGMGRD is Unable to determine from
source code.

### Exam Grade Lookup View (SGMGRDL1)

**Purpose:** Declared as an input file in the staged source, but no read operation on
it is visible in the staged program body. Its role in this module: Unable to determine
from source code.

### School User Master (SCHUSR)

**Purpose:** Resolves Created By / Updated By user numbers to user names on the detail
screen. Read-only; staged in _SUBPROGRAMS.

### Menu User Profile (MENUPRF)

**Purpose:** Maps the IBM i user profile to the internal user number stamped on saves.
Keyed by user profile; the User Number field is the audit value. Staged in
_SUBPROGRAMS.

### System Control (MENUCTL)

**Purpose:** Screen header and footer text. Read-only; staged in _SUBPROGRAMS.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM657 | Examiner Fee Rate search / pick, maintenance mode (Cmd03) | Available (SCSRC, staged: SXM657_Examiner_Fee_Rate_Enquiry) |
| SXM508 | Exam Grade search / pick (Cmd04) | Available (SCSRC, staged: SXM508_Exam_Grade_Enquiry) |
| SGM580 | School User authentication gate (MINLVL=1), called by SXM659CL | Available (SCSRC) |
| SGM525 | Date format validation (DD/MM/YYYY), returns 'Y' when invalid | Available (staged in _SUBPROGRAMS) |
| TBLF03 | List first value of business table SXFTYP (for '?' help) | Available (MMSRC) |
| TBLF04 | Business-table value/description lookup (SXFTYP) | Available (MMSRC) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |
| DAT508 | Retrieve current screen date with century | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMERF | Read, add, change, delete (keyed on Grade Number + Effective Date) | Primary entity; not staged |
| SGMGRD | Read (chained by grade code) | Not staged |
| SGMGRDL1 | Declared input; usage not visible in staged body | Not staged |
| SCHUSR | Read | User-name resolution; staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header; staged in _SUBPROGRAMS |
| MENUPRF | Read (keyed by user profile) | User-number resolution; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM659' from SXM659CL |
| Access level | Hardcoded as 1 in SXM659CL; requires a source change to modify |
| Write authority | SXMERF opened for update: add, change, and delete permitted after the gate |
| Audit trail | Every save stamps Created By / Updated By with the signed-on user's number (from MENUPRF, 0 when unknown), plus system date and time |
| Delete safeguard | Cmd24 only active for records whose effective date is after today |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, 20 elements, 60 characters
each); 12 are assigned in the staged source.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Exam Grade Code must not be blank." | Grade code blank on Enter | SCRN1/SCRN2 (indicator 21) |
| ERR,2 | "Examiner Fee Start Date must not be blank." | Start date blank on Enter | SCRN1/SCRN2 (indicator 22) |
| ERR,3 | "Examiner Fee Record not exist, please check." | SCRN1 Cmd07: no record for grade + start date | SCRN1 (indicator 21) |
| ERR,4 | "Invalid Date key in, please check." | Invalid start/end date on SCRN2 | SCRN2 (indicators 22/23) |
| ERR,5 | "End Date must be later than Start Date, please check." | End date before start date | SCRN2 (indicator 23) |
| ERR,6 | "Fee Record already exist, <ADD> is not allow, please check." | Invalid start date on SCRN1 (see Technical Observations: message/condition mismatch) | SCRN1 (indicator 25) |
| ERR,7 | "Examiner Fee Amount must not be zero, please check." | Amount zero on save | SCRN2 (indicator 24) |
| ERR,8 | "Exam Grade Code is not exist, please check." | Grade code not in Exam Grade Master | SCRN1/SCRN2 (indicator 21) |
| ERR,9 | "End Date must be current or future date." | Not triggered -- validation commented out in 2016 | (unused) |
| ERR,10 | "Type is not valid." | Type blank or not in business table SXFTYP | SCRN2 (indicator 28) |
| ERR,11 | "Active Examiner Fee Rate record exist." | Add mode: open-ended record exists for the grade | SCRN2 (indicators 21,22,23) |
| ERR,12 | "New Examiner Fee Rate record clash with existing rec." | Add mode: date range clashes with an existing record | SCRN2 (indicators 21,22,23) |

> **Note:** ERR,13 through ERR,20 are declared in the array but never assigned in the
> staged source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Primary file definition missing | SXMERF and SGMGRD sources are not staged; full layouts and keys cannot be confirmed. | BR-004, BR-010 |
| End-date-in-past rule removed | The 2016 change commented out the "end date must be current or future" check; past end dates are now accepted silently. | BR-006 |
| Message mismatch on SCRN1 | An invalid start date on the search screen shows "Fee Record already exist, <ADD> is not allow" -- a misleading message for a date-format failure. | BR-005 |
| Clash scan is Add-mode only | The date-range clash scan runs only in Add mode; editing an existing record's dates does not re-run it, so an edit can create an overlap. | BR-007 |
| Delete guard depends on system date | Only records with effective date after today can be deleted; past or current-dated records cannot be removed through this module. | BR-011 |
| User number defaults to 0 | If the user profile is not in MENUPRF, saves are stamped with user number 0. | BR-002 |
| SGMGRDL1 declared but unused in body | A declared input file has no visible operation; likely a leftover. | -- |
| Minimum access level hardcoded | MINLVL=1 is fixed in SXM659CL; changing it requires a source change and recompile. | BR-001 |

---

## 12. Considerations for Modernisation

1. **Recover the missing file definitions** (SXMERF, SGMGRD) before migration; the
   central data model cannot be rebuilt from staging alone.
2. **Restore an explicit end-date policy.** The removed "end date must be current or
   future" check should be re-stated as a business decision before migration.
3. **Run the clash scan on edits too,** or make overlap checking a database constraint,
   so editing dates cannot create silent overlaps.
4. **Fix the SCRN1 error message** so a date-format failure shows a date message.
5. **Make the access level configurable** instead of hardcoding MINLVL=1 in the
   controller.
6. **Replace shared date utilities** (DAT507, DAT508, SGM525) with native IBM i date
   handling.
7. **Normalise open-ended dates.** Using 0 as "open-ended" and 99999999 as the clash
   sentinel should become an explicit nullable end date in a modern schema.

---

*End of SXM659 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM659_Examiner_Fee_Rate_Maintenance\SXM659FM.DSPF*
*Business rules traced to local staged source: SXM659.RPG, SXM659CL.CLP*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S466 doc set (SXM659); S-No metadata updated 466 -> 493.*
