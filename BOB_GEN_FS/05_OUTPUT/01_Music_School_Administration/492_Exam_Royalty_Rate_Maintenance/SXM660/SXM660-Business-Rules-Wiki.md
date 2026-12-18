# Exam Royalty Rate Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Royalty Rate Maintenance module (S492, SXM660CL / SXM660) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module maintains the exam royalty rates (royalty payable per exam grade) held in
the Exam Royalty Payable file. From a search screen the user can locate an existing
royalty-rate record (by exam grade code and royalty start date, optionally using the
Exam Royalty search screen or the Exam Grade search screen) and change it, start a new
royalty rate for a grade (Add), or delete a future-dated record. Every change is
validated (grade existence, date validity, grade level range, syllabus and charge type
against business tables, non-zero royalty amount, required currency, end-date rules,
and Add-mode date-range clash checks) and audit-stamped with the signed-on user's
number, dates, and the system time.

**DDS screen references:** SCRN1 (search / entry screen), SCRN2 (royalty rate
maintenance detail screen) -- confirmed from local read of
01_SOURCE_FILE\SXM660_Exam_Royalty_Rate_Maintenance\SXM660FM.DSPF.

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

The Exam Royalty Rate Maintenance module maintains the royalty rates per exam grade.
A royalty-rate record holds: exam grade, royalty start date, optional end date (0 =
open-ended), royalty amount, charge type, currency, optional grade syllabus, grade
level (1-15), and create/update audit fields.

The user can:

- on the search screen (SCRN1), enter an Exam Grade Code and a Royalty Start Date and
  press Cmd07 (Accept) to load an existing record for change -- the record must exist;
- press Cmd03 to open the Exam Royalty search screen (SXM658 in maintenance mode) and
  pick a record, which returns the grade number and royalty effective date;
- press Cmd04 to open the Exam Grade search screen (SXM508) and pick a grade code;
- use the Roll up / Roll down keys to step to the previous / next royalty record
  (wrapping at the ends of the file);
- press Cmd09 to start a new royalty rate (Add mode: all fields cleared);
- on the detail screen (SCRN2), review the record with its syllabus/type descriptions
  and full create/update audit trail, change the fields, then press Cmd07 (Accept) to
  save;
- press Cmd24 (Delete) on the detail screen to delete a future-dated record;
- press Cmd01 to return / exit.

| Property | Value |
|---|---|
| Module Name | Exam Royalty Rate Maintenance (S492) |
| Primary Program | SXM660 |
| Controller | SXM660CL |
| Screen File | SXM660FM (SCRN1/SCRN2) |
| Primary Database File | SXMRYT -- Exam Royalty Payable records (read, add, change, delete) |
| Related Files | SGMGRD (Exam Grade Master), SGMGRDL1 (declared), SCHUSR (School User Master), MENUCTL (System Control), MENUPRF (Menu User Profile) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Royalty Rate Maintenance |
| 3 | Select the option; the system runs SXM660CL |
| 4 | SXM660CL checks the School User registration via SGM580 (minimum level 1) |
| 5 | If authorised, SXM660 is called (no parameters) and the search screen opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM660-User-Stories.md.

- **US-001:** Secure access to the Exam Royalty Rate Maintenance
- **US-002:** Locate an existing royalty rate (search screens, grade search, roll keys)
- **US-003:** Change an existing royalty rate
- **US-004:** Add a new royalty rate with clash protection
- **US-005:** Delete a future-dated royalty rate

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only registered School Users with access level 1 or higher can open this
module. The controller retrieves the IBM i user profile and calls SGM580 with the
program name 'SXM660' and minimum level 1 before launching SXM660. If the check fails,
the program ends silently.

Source: SXM660CL.CLP lines 12, 19-22 (RTVUSRPRF, CALL SGM580 'SCH', MINLVL=1,
PRGNM='SXM660', IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Signed-on User Number Stamped on Every Write

**Rule:** At startup the program looks up the signed-on user profile in the Menu User
Profile file; when found, the user number is taken from that record and used as the
Created By / Updated By value on every save. When the profile is not found, the user
number defaults to 0.

Source: SXM660.RPG lines 32-34 (QUSER CHAIN MENUPRF 97; N97 Z-ADDMENUSR INUSR# 50;
97 Z-ADD0 INUSR#), lines 492, 508, 511.

### BR-003: Adding Requires Cmd09; Enter on the Search Screen Changes an Existing Record

**Rule:** Proceeding from the search screen (SCRN1) with Cmd07 (Accept) requires the royalty record for
the entered grade + start date to already exist; if it does not, the program shows
"Examiner Fee Record not exist, please check." (reused message text, see Technical
Observations) and reloads the screen. A new record can only be started with Cmd09
(Add), which clears all fields and opens the blank detail screen.

Source: SXM660.RPG lines 223-235 (ROYKEY CHAIN SXMRYT; not found -> ERR,3), lines
106-131 (Cmd09: ADDFLG='A', clear all fields, GOTO SCR02).

### BR-004: Exam Grade Code Validation

**Rule:** The Exam Grade Code must not be blank ("Exam Grade Code must not be blank."),
and it must exist in the Exam Grade Master ("Exam Grade Code is not exist, please
check."). When found, the numeric grade number, grade description, and exam number are
filled in from the master.

Source: SXM660.RPG lines 176-195 (SCRN1 Enter), lines 265-284 (SCRN2 Enter, also sets
the exam number work field from the master).

### BR-005: Royalty Start Date Must Not Be Blank and Must Be a Valid Date

**Rule:** The royalty start date must not be blank ("Examiner Fee Start Date must not
be blank." -- reused message text). The date is format-checked by SGM525 (valid
DD/MM/YYYY); an invalid date is rejected. On the search screen the rejection message is
"Fee Record already exist, <ADD> is not allow, please check." (reused text; message and
condition do not match); on the detail screen it is "Invalid Date key in, please
check."

Source: SXM660.RPG lines 197-213 (ERR,2 / ERR,6), lines 287-301 (ERR,2 / ERR,4);
_SUBPROGRAMS\SGM525.rpg.

### BR-006: End Date Rules -- Valid, Not Before Start, Not in the Past

**Rule:** The royalty end date may be blank (stored as 0 = open-ended). If entered, it
is format-checked by SGM525 ("Invalid Date key in, please check."), must not be earlier
than the start date ("End Date must be later than Start Date, please check."), and --
unlike the sibling examiner-fee module -- must be the current date or a future date
("End Date must be current or future date."). This end-date-in-past check is ACTIVE in
SXM660 (it was removed in the sibling program SXM659 in 2016).

Source: SXM660.RPG lines 343-380 (SGM525 -> ERR,4; WXYNDT IFLT WSYSDT -> ERR,9, lines
365-371; WXYNDT IFLT WXYEDT -> ERR,5).

### BR-007: Date-Range Clash Protection When Adding

**Rule:** In Add mode the program scans every royalty record of the same grade. An add
is rejected when an existing record for the grade is open-ended ("Active Examiner Fee
Rate record exist." -- reused text) or when the new start/end date range clashes with
an existing record's range ("New Examiner Fee Rate record clash with existing rec." --
reused text). An open-ended end date (0) is treated as 99999999 for the comparison.
Change mode does not run the clash scan. Note: in this program the clash scan runs
BEFORE the end-date validations.

Source: SXM660.RPG lines 313-341 (Do 13 = Add mode: YXYNDT=99999999 when 0; SETLL/READE
SXMRYT per grade; SXYNDT=0 -> ERR,11; range-clash condition -> ERR,12).

### BR-008: Grade Syllabus Optional; If Given Must Be Valid (Table SXYSYL)

**Rule:** The Grade Syllabus is optional. When blank, its description is cleared. When
entered, '?' inserts the first valid value of business table SXYSYL (TBLF03), and the
value is checked via TBLF04; an invalid syllabus is rejected ("Exam Syllabus not
valid."). The matching description is shown beside the field.

Source: SXM660.RPG lines 382-414 (blank skip; '?' -> TBLF03 'SXYSYL'; TBLF04 -> WXYSYT;
not 'Y' -> ERR,15).

### BR-009: Grade Level Must Be Between 1 and 15

**Rule:** The Exam Grade Level must be a whole number between 1 and 15 inclusive;
anything else is rejected ("Exam Grade level must be range between 1 and 15."). Change
of 2 Mar 2022 tightened the check from "less than 0" to "less than or equal to 0", so
a level of 0 is now also rejected.

Source: SXM660.RPG lines 416-424 (change tag "22036C***": WXYLVL IFLE 0 ORGT 15 ->
ERR,13).

### BR-010: Royalty Charge Type Must Be Valid (Table SXYTYP)

**Rule:** The Royalty Charge Type must not be blank ("Type is not valid."). '?' inserts
the first valid value of business table SXYTYP (TBLF03); the value is checked via TBLF04
and its description is displayed.

Source: SXM660.RPG lines 426-461.

### BR-011: Royalty Rate Amount Must Not Be Zero

**Rule:** The Royalty Rate amount must not be zero ("Examiner Fee Amount must not be
zero, please check." -- reused text).

Source: SXM660.RPG lines 463-468.

### BR-012: Royalty Currency Is Required

**Rule:** The Royalty Currency (3 characters) must not be blank ("Exam Royalty Rate
Currency must not be blank.").

Source: SXM660.RPG lines 470-475 (ERR,14); SXM660FM.DSPF lines 181-183 (WXYCUR 3A,
CHECK(LC) on SCRN2).

### BR-013: Save Writes or Updates With Audit Stamp

**Rule:** On Cmd07 (Accept) the program chains the record on grade + effective date:
when it exists it is UPDATED (amount, level, type, currency, syllabus, dates,
updated-by/date/time); when it does not exist it is WRITTEN as a new record (all fields
plus full create and update audit). Add stamps Created and Updated Date with the system
date; the UPDATE path stamps Updated Date from the work date field left by the most
recent date conversion (see Technical Observations). Both stamps use the current system
time and the signed-on user number. After a successful save the fields are cleared and
the program returns to the search screen.

Source: SXM660.RPG lines 479-526 (found -> UPDATR with SXYUDT = OTDATE, line 491; not
found -> WRITE with SXYCDT/SXYUDT = WSYSDT, lines 507, 510; then clear fields, GOTO
START).

### BR-014: Delete Only for Future-Dated Records via Cmd24

**Rule:** Cmd24 (Delete) is only active in change mode (not Add mode) and only when the
loaded record's effective date is after today. The program chains the record and, when
its stored effective date is greater than the current system date, deletes it; otherwise
nothing is deleted. The program then returns to the search screen.

Source: SXM660.RPG lines 253-263 (Cmd24 with 14N13: ROYKEY CHAIN SXMRYT; SXYEDT IFGT
WSYSDT -> DELETSXMRYT), lines 533-546 (GETRYT: allow-delete indicator set only when
SXYEDT > today).

### BR-015: Field Protection Reflects Record Status

**Rule:** On the detail screen in change mode the Exam Grade Code and Royalty Start
Date cannot be re-keyed (Add mode only); the Royalty End Date, syllabus, level, type,
amount, and currency are protected unless the record is future-dated or still open/
active; Delete is only offered for future-dated records.

Source: SXM660.RPG lines 533-546 (indicators 13/14/15); SXM660FM.DSPF lines 100-192
(field protection under 13/15 indicators), line 216 (Cmd24 text under 14N13).

### BR-016: Search Helpers -- Royalty Search and Grade Search

**Rule:** Cmd03 calls the Exam Royalty Payable Enquiry program (SXM658) in maintenance
mode (flag 'M'), which returns the picked grade number and effective date; when nothing
is picked the search screen is re-displayed. Cmd04 calls the Exam Grade Enquiry program
(SXM508); a returned grade name that exists in the Exam Grade Master fills the code,
description, and grade number.

Source: SXM660.RPG lines 64-91 (Cmd03: CALL SXM658 par 0,0,'M'), lines 93-104 (Cmd04:
CALL SXM508).

### BR-017: Roll Keys Step Through Royalty Records

**Rule:** The Roll up / Roll down keys move the search screen to the previous / next
royalty record in file order, wrapping at the file boundaries, and reposition the
screen on that record's grade and start date.

Source: SXM660.RPG lines 133-152 (Roll up 88), lines 154-173 (Roll down 89);
SXM660FM.DSPF lines 9-10 (ROLLUP(88) ROLLDOWN(89)).

### BR-018: Date Display Conversion

**Rule:** Dates are stored as YYYYMMDD numerics and displayed as DD/MM/YYYY; all
conversions run through DAT507 (DAT508 supplies the current screen date with century).

Source: SXM660.RPG lines 38-47, 82-87, 145-150, 215-221, 303-309, 356-363, 589-619.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Royalty Rate Maintenance] --> B{SGM580 School User check, minimum level 1, program SXM660}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM660 called, SCRN1 search screen opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd03 royalty search --> G[SXM658 maintenance mode pick or cancel] --> E
    E -- Cmd04 grade search --> H[SXM508 grade pick fills code, name, number] --> E
    E -- Roll up or down --> I[Step to adjacent royalty record, reposition] --> E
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
    N -- Cmd07 Accept --> Q[Validate grade, dates, syllabus, level, type, amount, currency, clash scan in add mode]
    Q -- any failure --> R[Show error message, stay on SCRN2] --> N
    Q -- valid --> S[Update existing or Write new record with audit stamp]
    S --> T[Clear fields, return to SCRN1] --> E
```

Narrative:

1. SXM660CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently.
2. SCRN1 is the search/entry screen: grade code + royalty start date and Enter to
   change an existing record, or Cmd03/Cmd04/roll keys to find one, or Cmd09 to add.
3. SCRN2 shows the record with audit trail; Cmd07 validates and saves, Cmd24 deletes
   future-dated records, Cmd01 returns.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM660' | Program ends silently, no screen shown |
| V-002 | SCRN1/SCRN2 | Exam Grade Code | Not blank; must exist in Exam Grade Master | "Exam Grade Code must not be blank." / "Exam Grade Code is not exist, please check." |
| V-003 | SCRN1/SCRN2 | Royalty start date | Not blank | "Examiner Fee Start Date must not be blank." (reused text) |
| V-004 | SCRN1/SCRN2 | Start date value | Valid DD/MM/YYYY via SGM525 | SCRN1: "Fee Record already exist, <ADD> is not allow, please check." / SCRN2: "Invalid Date key in, please check." |
| V-005 | SCRN1 | Royalty record (grade + start date) | Must already exist (Cmd07 = change path) | "Examiner Fee Record not exist, please check." (reused text) |
| V-006 | SCRN2 | End date (when entered) | Valid date; not before start; not in the past | "Invalid Date key in, please check." / "End Date must be later than Start Date, please check." / "End Date must be current or future date." |
| V-007 | SCRN2 (Add mode) | Existing records for the grade | No open-ended record; no date-range clash | "Active Examiner Fee Rate record exist." / "New Examiner Fee Rate record clash with existing rec." (reused texts) |
| V-008 | SCRN2 | Grade Syllabus (when entered) | Valid value of business table SXYSYL | "Exam Syllabus not valid." |
| V-009 | SCRN2 | Grade Level | Whole number 1-15 | "Exam Grade level must be range between 1 and 15." |
| V-010 | SCRN2 | Royalty Charge Type | Not blank; valid value of business table SXYTYP | "Type is not valid." |
| V-011 | SCRN2 | Royalty Rate amount | Not zero | "Examiner Fee Amount must not be zero, please check." (reused text) |
| V-012 | SCRN2 | Royalty Currency | Not blank | "Exam Royalty Rate Currency must not be blank." |

---

## 7. Data Entities

### Exam Royalty Payable (SXMRYT)

**Purpose:** The central data store. Each record holds one royalty rate for an exam
grade: start date, optional end date (0 = open-ended), amount, charge type, currency,
optional syllabus, grade level, and full create/update audit fields. Read, added,
changed, and deleted by this module. Fields confirmed from usage: Grade Number (1st
key), Effective Date (2nd key), Exam Number, End Date, Amount, Level, Type, Currency,
Syllabus, Created/Updated By/Date/Time. Complete layout: Unable to determine from
source code (SXMRYT file source is not staged).

### Exam Grade Master (SGMGRD)

**Purpose:** Register of exam grades. Read-only; chained by the on-screen Exam Grade
Code to validate the grade and fill grade number, name, description, and exam number.
Not staged; full layout: Unable to determine from source code.

### Exam Grade Lookup View (SGMGRDL1)

**Purpose:** Declared as an input file; no operation on it is visible in the staged
program body. Role: Unable to determine from source code.

### School User Master (SCHUSR)

**Purpose:** Resolves Created By / Updated By user numbers to user names on the detail
screen. Read-only; staged in _SUBPROGRAMS.

### Menu User Profile (MENUPRF)

**Purpose:** Maps the IBM i user profile to the internal user number stamped on saves.
Staged in _SUBPROGRAMS.

### System Control (MENUCTL)

**Purpose:** Screen header and footer text. Read-only; staged in _SUBPROGRAMS.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM658 | Exam Royalty Payable search / pick, maintenance mode (Cmd03) | Available (SCSRC, staged: SXM658_Exam_Royalty_Payable_Enquiry) |
| SXM508 | Exam Grade search / pick (Cmd04) | Available (SCSRC, staged: SXM508_Exam_Grade_Enquiry) |
| SGM580 | School User authentication gate (MINLVL=1), called by SXM660CL | Available (SCSRC) |
| SGM525 | Date format validation (DD/MM/YYYY), returns 'Y' when invalid | Available (staged in _SUBPROGRAMS) |
| TBLF03 | First value of business tables SXYSYL / SXYTYP ('?' help) | Available (MMSRC) |
| TBLF04 | Business-table value/description lookup (SXYSYL, SXYTYP) | Available (MMSRC) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |
| DAT508 | Retrieve current screen date with century | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMRYT | Read, add, change, delete (keyed on Grade Number + Effective Date) | Primary entity; not staged |
| SGMGRD | Read (chained by grade code) | Not staged |
| SGMGRDL1 | Declared input; usage not visible | Not staged |
| SCHUSR | Read | User-name resolution; staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header; staged in _SUBPROGRAMS |
| MENUPRF | Read (keyed by user profile) | User-number resolution; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM660' from SXM660CL |
| Access level | Hardcoded as 1 in SXM660CL; requires a source change to modify |
| Write authority | SXMRYT opened for update: add, change, and delete permitted after the gate |
| Audit trail | Every save stamps Created/Updated By with the signed-on user's number (from MENUPRF, 0 when unknown), plus dates and system time |
| Delete safeguard | Cmd24 only active for records whose effective date is after today |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, 20 elements, 60 characters
each); 15 are assigned in the staged source.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Exam Grade Code must not be blank." | Grade code blank on Enter | SCRN1/SCRN2 (indicator 21) |
| ERR,2 | "Examiner Fee Start Date must not be blank." | Start date blank on Enter (reused text) | SCRN1/SCRN2 (indicator 22) |
| ERR,3 | "Examiner Fee Record not exist, please check." | SCRN1 Enter: record not found (reused text) | SCRN1 (indicator 21) |
| ERR,4 | "Invalid Date key in, please check." | Invalid start/end date on SCRN2 | SCRN2 (indicators 22/23) |
| ERR,5 | "End Date must be later than Start Date, please check." | End date before start date | SCRN2 (indicator 23) |
| ERR,6 | "Fee Record already exist, <ADD> is not allow, please check." | Invalid start date on SCRN1 (reused text; mismatch with condition) | SCRN1 (indicator 25) |
| ERR,7 | "Examiner Fee Amount must not be zero, please check." | Amount zero on save (reused text) | SCRN2 (indicator 24) |
| ERR,8 | "Exam Grade Code is not exist, please check." | Grade code not in Exam Grade Master | SCRN1/SCRN2 (indicator 21) |
| ERR,9 | "End Date must be current or future date." | End date in the past (ACTIVE here) | SCRN2 (indicator 23) |
| ERR,10 | "Type is not valid." | Charge type blank or not in SXYTYP | SCRN2 (indicator 28) |
| ERR,11 | "Active Examiner Fee Rate record exist." | Add: open-ended record exists for grade (reused text) | SCRN2 (indicators 21,22,23) |
| ERR,12 | "New Examiner Fee Rate record clash with existing rec." | Add: date range clash (reused text) | SCRN2 (indicators 21,22,23) |
| ERR,13 | "Exam Grade level must be range between 1 and 15." | Level outside 1-15 | SCRN2 (indicator 27) |
| ERR,14 | "Exam Royalty Rate Currency must not be blank." | Currency blank on save | SCRN2 (indicator 29) |
| ERR,15 | "Exam Syllabus not valid." | Syllabus not in SXYSYL | SCRN2 (indicator 26) |

> **Note:** ERR,16 through ERR,20 are declared but never assigned. Several messages
> (ERR,2/3/6/7/11/12) carry "Examiner Fee" wording copied from the sibling examiner-fee
> module; the conditions they guard are royalty-record conditions.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Primary file definition missing | SXMRYT and SGMGRD sources are not staged; full layouts and keys cannot be confirmed. | BR-004, BR-013 |
| Reused error wording | Several messages say "Examiner Fee ..." although the module maintains royalty rates; users may be confused. | BR-003, BR-005, BR-007, BR-011 |
| Message mismatch on SCRN1 | An invalid start date on the search screen shows "Fee Record already exist, <ADD> is not allow" -- misleading for a date-format failure. | BR-005 |
| Update-date stamp quirk | The UPDATE path stamps Updated Date from a work date field (left by the most recent conversion) rather than the system date used on ADD. | BR-013 |
| Clash scan is Add-mode only | Editing an existing record's dates does not re-run the clash scan, so an edit can create an overlap. | BR-007 |
| Delete guard depends on system date | Only records with effective date after today can be deleted through this module. | BR-014 |
| User number defaults to 0 | If the user profile is not in MENUPRF, saves are stamped with user number 0. | BR-002 |
| SGMGRDL1 declared but unused in body | A declared input file has no visible operation; likely a leftover. | -- |
| Minimum access level hardcoded | MINLVL=1 is fixed in SXM660CL; changing it requires a source change and recompile. | BR-001 |

---

## 12. Considerations for Modernisation

1. **Recover the missing file definitions** (SXMRYT, SGMGRD) before migration.
2. **Correct the reused error texts** so royalty screens say "Royalty" not "Examiner
   Fee".
3. **Standardise the update-date stamp** to the system date on both ADD and UPDATE
   paths.
4. **Run the clash scan on edits too,** or make overlap checking a database constraint.
5. **Make the access level configurable** instead of hardcoding MINLVL=1.
6. **Replace shared date utilities** (DAT507, DAT508, SGM525) with native IBM i date
   handling.
7. **Normalise open-ended dates.** Using 0 as "open-ended" and 99999999 as the clash
   sentinel should become an explicit nullable end date in a modern schema.

---

*End of SXM660 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM660_Exam_Royalty_Rate_Maintenance\SXM660FM.DSPF*
*Business rules traced to local staged source: SXM660.RPG, SXM660CL.CLP*
*Document standard: Business View v2 | December 2026*
*Provenance: copy+adapt of the S467 doc set (SXM660); S-No metadata updated 467 -> 492.*
