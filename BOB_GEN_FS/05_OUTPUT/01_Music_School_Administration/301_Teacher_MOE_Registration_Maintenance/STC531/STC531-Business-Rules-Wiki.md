# Teacher MOE Registration Maint
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher MOE
Registration Maintenance module (STC531) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

A Teacher MOE Registration record links a teacher, a school, and a course to an MOE
(Ministry of Education) effective date. The module is a single-screen (SCRN1) module; the
actual add/update write is delegated to a separate maintenance program (STC532).

**DDS screen references:** SCRN1 (teacher / course / school / MOE effective date entry) --
confirmed from local read of 01_SOURCE_FILE\STC531_Teacher_MOE_Registration_Maintenance\STC531FM.DSPF.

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

The Teacher MOE Registration Maintenance module allows authorised users to maintain the
records that register a teacher's MOE (Ministry of Education) course registration. Each
record identifies a teacher, a school, and a course, together with the MOE effective date
from which the registration applies.

The screen shows, for the selected teacher: the teacher's name (looked up from the Teacher
Master), the course number and course description (looked up from the Course Master by
Course Short Name), and the school name (looked up from the School Master).

Two ways of saving exist:

- **Cmd09 (Add):** opens a new registration and hands the entry to the maintenance
  program (STC532) with an "add" flag. No field validation is performed in this module
  before the call.
- **Cmd07 (Accept):** validates every field against the reference masters and requires
  that the MOE registration record already exists (full 4-part key: teacher + school +
  course + effective date). It then hands the entry to STC532 as an update.

In addition, Cmd03 (Srch Tchr MOE) opens the MOE registration search (STC533); a
picked record is handed to STC532 immediately as an update. Cmd04 (Srch Tchr) opens
the teacher search (STC501) and fills the Teacher Number for the entry screen.

A background print listing of all MOE registrations is submitted via Cmd05.

| Property | Value |
|---|---|
| Module Name | Teacher MOE Registration Maint |
| Primary Program | STC531 |
| Controller | STC531CL |
| Screen File | STC531FM |
| DDS Record Formats | SCRN1 (entry and browse) |
| Primary Database File | STCMOE -- Teacher MOE Registration |
| Related Files | STCMST (Teacher Master), SGMCCT (Course Master), SGMCCTL (Course Short Name index), TBLSTR (School Master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Teacher |

---

## 2. How to Access This Module

This module is accessed from the Teacher Administration area of the Music School
Administration menu. The exact menu option number was not confirmed from source code.
Access requires a registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Teacher MOE Registration Maint |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1) |
| 5 | If authorised, the Teacher MOE Registration screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC531-User-Stories.md.

- **US-001:** Secure access to Teacher MOE Registration Maintenance
- **US-002:** Browse MOE registration records with the roll keys
- **US-003:** Add a new MOE registration (Cmd09)
- **US-004:** Accept an existing MOE registration with full validation (Cmd07)
- **US-005:** Print the MOE registration listing (Cmd05)
- **US-006:** Search an MOE registration or a teacher (Cmd03, Cmd04)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (STC531CL) retrieves the IBM i user profile and calls SGM580
before launching STC531. If the check fails, the program ends silently with no message.

**Business Impact:**
- Pass: SCRN1 opens.
- Fail: The program exits silently and the user returns to the calling menu.

Source: STC531CL.CLP lines 20-29 (RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK' GOTO END, CALL STC531).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: STC531CL.CLP line 6 (DCL &MINLVL VALUE(1)).

---

### BR-003: Teacher Number Cannot Be Zero on Accept

**Rule:** When pressing Enter or Cmd07, the Teacher Number must not be zero.

**Business Impact:**
- Fail: "Teacher Number cannot be zero !" is shown on SCRN1.

Source: STC531.RPG lines 145-149 (TCHNUM IFEQ 0 -> ERR,1, indicator 21).

---

### BR-004: Teacher Must Exist in the Teacher Master

**Rule:** The Teacher Number entered must exist in the Teacher Master file. The teacher's
name is resolved from the three name components (first name, middle/last name, other name)
concatenated by the shared name-assembly utility (SST508).

**Business Impact:**
- Fail: "Teacher Number not exist, please check !" is shown on SCRN1.

Source: STC531.RPG lines 151-165 (CHAIN STCMST, not found -> ERR,4; found -> CALL SST508).

---

### BR-005: Course Short Name Cannot Be Blank on Accept

**Rule:** When pressing Enter or Cmd07, the Course Short Name must not be blank.

**Business Impact:**
- Fail: "Course Short Name cannot be blank !" is shown on SCRN1.

Source: STC531.RPG lines 169-173 (CCODE IFEQ *BLANK -> ERR,2, indicator 22).

---

### BR-006: Course Short Name Must Exist and Drives Course Number Lookup

**Rule:** The Course Short Name must exist in the Course Master (looked up via the Course
Short Name index). The Course Number and Course Description are then derived from the
Course Master; the user cannot enter a course number directly.

**Business Impact:**
- Fail: "Course Short Name not exist, please check !" is shown on SCRN1.
- Pass: Course Number and Course Description are displayed on the screen.

Source: STC531.RPG lines 175-186 (CHAIN CRSTBL on SGMCCTL, found -> SGCNUM/SGCDSC; RTRCRS re-chain of SGMCCT).

---

### BR-007: Str/School Number Cannot Be Zero on Accept

**Rule:** When pressing Enter or Cmd07, the Str/School Number must not be zero.

**Business Impact:**
- Fail: "Str/School Number cannot be zero !" is shown on SCRN1.

Source: STC531.RPG lines 188-192 (SCH# IFEQ 0 -> ERR,3, indicator 23).

---

### BR-008: School Must Exist in the School Master

**Rule:** The Str/School Number must exist in the School Master (Store Table). The school
name is displayed when found.

**Business Impact:**
- Fail: "Str/School Number not exist, please check !" is shown on SCRN1.

Source: STC531.RPG lines 194-202 (CHAIN TBLSTR, not found -> ERR,6).

---

### BR-009: MOE Effective Date Cannot Be Blank on Accept

**Rule:** When pressing Enter or Cmd07, the MOE Effective Date must not be blank (zero).

**Business Impact:**
- Fail: "MOE Effective Date cannot be blank !" is shown on SCRN1.

Source: STC531.RPG lines 204-207 (EFFDTE IFEQ 0 -> ERR,8, indicator 24).

---

### BR-010: MOE Effective Date Must Be a Valid Calendar Date

**Rule:** The MOE Effective Date (entered as DD/MM/YYYY) is validated for calendar
correctness (valid month 1-12, valid day within the month including leap-year handling) by
the shared date-check program SGM525.

**Business Impact:**
- Fail: "Invalid Date key in, please check !" is shown on SCRN1.

Source: STC531.RPG lines 210-221 (CALL SGM525 PARM EFFDTE, FLG; FLG 'Y' -> ERR,9). SGM525.rpg (staged) confirms day/month/leap-year checks.

---

### BR-011: Accept (Cmd07) Requires the MOE Registration Record to Already Exist

**Rule:** On the Cmd07 (Accept) path, after all reference checks pass, the system looks up
the MOE registration by the full 4-part key (Teacher Number, Str/School Number, Course
Number, MOE Effective Date in YYYYMMDD). If the record is not found, the operation is
rejected. New records are therefore NOT created through Cmd07 -- they are created through
Cmd09 (Add) only.

**Business Impact:**
- Fail: "Teacher MOE record not exist, please check !" is shown on SCRN1.

Source: STC531.RPG lines 223-238 (KLIST TCHMOE 4-part key, DAT507 DMY->YMD, CHAIN STCMOE, not found -> ERR,7).

---

### BR-012: Add (Cmd09) Performs No Field Validation in This Module

**Rule:** Pressing Cmd09 (Add) sets the add flag and passes the entry directly to the
maintenance program STC532. None of the reference-master or date validations listed in
BR-003 to BR-011 is executed before this call. Whatever validation applies to the add
operation is performed inside STC532, whose source is not available in staging.

**Business Impact:**
- The add path can be invoked with blank or invalid fields from this screen. The effective
  behaviour of the add depends on STC532: Unable to determine from source code (STC532 not
  staged).

Source: STC531.RPG lines 108-111 (KI -> MOVEL 'A' ADDFLG 1, GOTO ADDREC) and 244-253 (ADDREC -> CALL STC532).

---

### BR-013: Save Processing Is Delegated to STC532

**Rule:** This module never writes to the MOE registration file itself. Both the add path
(Cmd09) and the accept path (Cmd07) call STC532, passing: the authenticated school user
internal number, the Teacher Number, the Str/School Number, the Course Number, the MOE
Effective Date (YYYYMMDD numeric), and the add flag ('A' for add, blank for accept). After
the call, all screen fields are cleared and the module returns to the entry screen.

Source: STC531.RPG lines 244-263 (ADDREC tag: CALL STC532 PARM INNUMB, TCHNUM, SCH#, CRSNUM, EFFDTX, ADDFLG; then fields blanked, GOTO START).

---

### BR-014: Roll-Up and Roll-Down Browse Wraps at Both Ends

**Rule:** The Roll-Up and Roll-Down keys page through all MOE registration records
sequentially. Forward past the last record wraps to the first; backward past the first
wraps to the last. Each browsed record shows the teacher name, course details, school name,
and the MOE date converted from YYYYMMDD to DD/MM/YYYY.

Source: STC531.RPG lines 113-143 (READ/READP STCMOE with wrap via SETLL *LOVAL / SETGT *HIVAL; EXSR CONDTE/RTRTCH/RTRCRS/RTRSTR).

---

### BR-015: Print (Cmd05) Submits the Listing Program to Batch

**Rule:** Pressing Cmd05 (Print) submits the MOE registration listing program STC534 to
run in the background via the shared batch submission utility (SBMPGM). The user is not
blocked while the report runs. The contents and layout of the listing are defined in
STC534: Unable to determine from source code (STC534 not staged).

Source: STC531.RPG lines 64-68 (KE -> CALL SBMPGM PARM 'STC534', GOTO START).

---

### BR-016: MOE Registration Search (Cmd03) Immediately Re-Saves the Picked Record

**Rule:** Pressing Cmd03 (Srch Tchr MOE) opens the MOE registration search program
STC533, passing the current teacher, school, course, and MOE date fields. If the user
cancels the search (no teacher returned), all screen fields are cleared and the entry
screen is re-displayed. If the user picks a record, the add flag is cleared and the
picked registration is handed to the maintenance program STC532 immediately as an
update -- with no validation in this module before the call.

**Business Impact:**
- A search pick is not just a fill-in: it triggers the save call right away.
- The layout and search criteria of STC533 are Unable to determine from source code
  (STC533 not staged).

Source: STC531.RPG lines 73-94 (Cmd03 handler: CALL STC533; cancel clears fields; found clears add flag and jumps to the save point).

---

### BR-016A: Teacher Search (Cmd04) Fills the Teacher Number

**Rule:** Pressing Cmd04 (Srch Tchr) opens the teacher search program STC501. If the
user picks a teacher, the Teacher Number is filled and the screen is re-displayed so
the normal Enter/Cmd07 validation chain can run. If the user cancels (no teacher
returned), the program continues on the validation path with the Teacher Number still
zero, which raises the "Teacher Number cannot be zero !" error.

Source: STC531.RPG lines 98-104 (Cmd04 handler: CALL STC501 PARM TCHNUM; if not zero, continue at start; otherwise fall through to validation).

---

### BR-017: Dates Stored as YYYYMMDD Numeric, Displayed as DD/MM/YYYY

**Rule:** The MOE Effective Date is stored as an 8-digit numeric in year-month-day order.
The screen shows and accepts day/month/year. Conversion is done by the shared date
formatting program (DAT507) on both the browse and save paths.

Source: STC531.RPG lines 225-231 (DMY->YMD before CHAIN/STC532) and subroutine CONDTE lines 305-314 (YMD->DMY on browse).

---

### BR-018: Reference Names Are Best-Effort During Browse

**Rule:** When a record is reached by the roll keys, the teacher name, course details, and
school name are looked up, but if a reference record is missing the fields are simply
left blank -- no error is shown on the browse path.

Source: STC531.RPG subroutines RTRTCH (270-279), RTRCRS (284-290), RTRSTR (295-300) -- all set blank fields when the chain fails.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Teacher MOE Registration Maint] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SCRN1: entry screen opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd05 Print --> G[Submit STC534 listing to batch via SBMPGM] --> D
    E -- Cmd09 Add --> H[Set add flag, call STC532 with entry fields] --> I[Clear screen fields, return to SCRN1]
    E -- Cmd03 Srch Tchr MOE --> J1[Open MOE search STC533] --> J2{Record picked?}
    J2 -- no --> J3[Clear all entry fields, return to SCRN1] --> D
    J2 -- yes --> H2[Clear add flag, call STC532 as update without validation] --> I
    E -- Cmd04 Srch Tchr --> J4[Open teacher search STC501] --> J5{Teacher picked?}
    J5 -- yes --> J6[Fill Teacher Number, return to SCRN1] --> D
    J5 -- no --> M
    E -- Roll keys --> K[Page through MOE records with wrap, refresh names and dates] --> D
    E -- Enter or Cmd07 --> L{Teacher Number not zero?}
    L -- no --> M[Error: Teacher Number cannot be zero] --> D
    L -- yes --> N{Teacher exists in Teacher Master?}
    N -- no --> O[Error: Teacher Number not exist] --> D
    N -- yes --> P{Course Short Name not blank and exists?}
    P -- no --> Q[Error: Course Short Name blank or not exist] --> D
    P -- yes --> R{School Number not zero and exists?}
    R -- no --> S[Error: School Number zero or not exist] --> D
    R -- yes --> T{MOE Effective Date present and valid?}
    T -- no --> U[Error: date blank or invalid] --> D
    T -- yes --> V{MOE record exists for teacher + school + course + date?}
    V -- no --> W[Error: Teacher MOE record not exist] --> D
    V -- yes --> X{Cmd07 pressed?}
    X -- no --> D
    X -- yes --> H
```

Narrative:

1. The user selects the module from the menu. STC531CL performs the SGM580 School User
   check (minimum level 1). On failure the program ends silently.
2. SCRN1 opens. The user can: Cmd01 exit; Cmd05 print (batch); Cmd09 add; Enter or Cmd07
   accept; Cmd03 search an MOE registration (STC533); Cmd04 search a teacher (STC501);
   Roll keys to browse.
3. On Enter/Cmd07 the system validates, in order: teacher number present and existing,
   course short name present and existing, school number present and existing, MOE
   effective date present and a valid calendar date, and finally that the MOE registration
   record exists for the full 4-part key. Any failure shows the corresponding error and
   returns to SCRN1.
4. If Cmd07 passed all checks (or Cmd09 was pressed), STC532 is called to perform the
   actual add or update. The screen is cleared and SCRN1 is re-displayed.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number (Enter or Cmd07) | Must not be zero | "Teacher Number cannot be zero !" |
| V-002 | SCRN1 | Teacher Number (Enter or Cmd07) | Must exist in Teacher Master (STCMST) | "Teacher Number not exist, please check !" |
| V-003 | SCRN1 | Course Short Name (Enter or Cmd07) | Must not be blank | "Course Short Name cannot be blank !" |
| V-004 | SCRN1 | Course Short Name (Enter or Cmd07) | Must exist in Course Master (SGMCCT via SGMCCTL) | "Course Short Name not exist, please check !" |
| V-005 | SCRN1 | Str/School Number (Enter or Cmd07) | Must not be zero | "Str/School Number cannot be zero !" |
| V-006 | SCRN1 | Str/School Number (Enter or Cmd07) | Must exist in School Master (TBLSTR) | "Str/School Number not exist, please check !" |
| V-007 | SCRN1 | MOE Effective Date (Enter or Cmd07) | Must not be blank | "MOE Effective Date cannot be blank !" |
| V-008 | SCRN1 | MOE Effective Date (Enter or Cmd07) | Must be a valid calendar date (SGM525) | "Invalid Date key in, please check !" |
| V-009 | SCRN1 | MOE registration (Cmd07) | Record must exist for teacher + school + course + effective date | "Teacher MOE record not exist, please check !" |

Note: the Cmd09 (Add) path performs none of the above validations in this module (see
BR-012).

---

## 7. Data Entities

### Teacher MOE Registration (STCMOE)

**Purpose:** The central data store. Each record registers a teacher's MOE course
registration for a school and course, effective from a given date. Not written directly by
this module -- all writes go through STC532. Fields confirmed from this module's source:
Teacher Number, course number, Str/School Number, and an MOE date field (used as the
4th key). The complete physical layout is Unable to determine from source code (STCMOE
file source is not staged).

| Business Field Name | Description | Rule |
|---|---|---|
| Teacher Number | Links the record to a teacher | Must reference the Teacher Master |
| Course Number | Links the record to a course | Derived from the Course Short Name |
| Str/School Number | Links the record to a school | Must reference the School Master |
| MOE Effective Date | Date from which the MOE registration applies (stored YYYYMMDD) | Displayed as DD/MM/YYYY |
| MOE Date (4th key) | MOE date used as part of the unique key | Part of the 4-part lookup key |

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module; used to validate the teacher
number and resolve the display name (via SST508).

### Course Master (SGMCCT) / Course Short Name Index (SGMCCTL)

**Purpose:** Register of courses, keyed by Course Number; the SGMCCTL logical file
provides lookup by Course Short Name. Read-only in this module; used to validate the
Course Short Name and resolve the Course Number and Course Description.

### School Master (TBLSTR)

**Purpose:** Register of schools/stores (JDA Store Table). Read-only in this module; used
to validate the Str/School Number and resolve the school name.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on SCRN1.
Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1), called by STC531CL | Available (SCSRC) |
| STC532 | MOE registration add/update processor (Cmd09 and Cmd07) | Not found |
| STC534 | MOE registration listing (Cmd05, submitted via SBMPGM) | Not found |
| STC533 | MOE registration search popup (Cmd03) | Not found |
| STC501 | Teacher search popup (Cmd04) | Available (SCSRC, staged in _SUBPROGRAMS) |
| SST508 | Concatenate the three teacher name parts into a 40-character display name | Available (SCSRC, staged in _SUBPROGRAMS) |
| SGM525 | Calendar date validation (DD/MM/YYYY in, Y/N flag out) | Available (staged in _SUBPROGRAMS; library not recorded) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC) |
| SBMPGM | Batch job submission (Cmd05 print) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCMOE | Read (browse and existence check only) | Primary entity; writes delegated to STC532 |
| STCMST | Read | Teacher existence check and name resolution |
| SGMCCT | Read | Course number/description resolution |
| SGMCCTL | Read | Course lookup by short name |
| TBLSTR | Read | School existence check and name resolution |
| MENUCTL | Read | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 from STC531CL |
| Access level | Hardcoded as 1 in STC531CL; requires a source change to modify |
| Write authority | No direct writes in this module; STC532 performs all file updates |
| Delete | No delete function in this module |
| Search functions | Cmd03 (MOE search, STC533) and Cmd04 (teacher search, STC501) are active. A Cmd03 pick saves the record immediately as an update; a Cmd04 pick only fills the Teacher Number |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Teacher Number cannot be zero !" | Teacher Number is zero on Enter/Cmd07 | SCRN1 row 19 |
| ERR,2 | "Course Short Name cannot be blank !" | Course Short Name blank on Enter/Cmd07 | SCRN1 row 19 |
| ERR,3 | "Str/School Number cannot be zero !" | Str/School Number is zero on Enter/Cmd07 | SCRN1 row 19 |
| ERR,4 | "Teacher Number not exist, please check !" | Teacher not found in Teacher Master | SCRN1 row 19 |
| ERR,5 | "Course Short Name not exist, please check !" | Course short name not found in Course Master | SCRN1 row 19 |
| ERR,6 | "Str/School Number not exist, please check !" | School not found in School Master | SCRN1 row 19 |
| ERR,7 | "Teacher MOE record not exist, please check !" | Cmd07: no MOE record for the 4-part key | SCRN1 row 19 |
| ERR,8 | "MOE Effective Date cannot be blank !" | MOE Effective Date blank on Enter/Cmd07 | SCRN1 row 19 |
| ERR,9 | "Invalid Date key in, please check !" | SGM525 flags the MOE Effective Date as invalid | SCRN1 row 19 |

> **Note:** messages ERR,10 through ERR,15 are declared in the array but never assigned in
> the staged source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Add path has no in-module validation | Cmd09 (Add) passes the entry straight to STC532 without checking teacher, course, school, or date validity in this module. STC532 source is not staged, so the effective add-time validation is unknown. | BR-012 |
| Key add/update programs missing from staging | STC532 (save processor), STC533 (MOE search), STC534 (print) have no staged source. The behaviour of saving, searching, and printing cannot be fully documented. | BR-012, BR-015, BR-016 |
| Primary file definition missing | The STCMOE physical file source is not staged; the complete record layout and key definition cannot be confirmed. | BR-011 |
| Search pick bypasses all validation | Pressing Cmd03 and picking an MOE record hands it to STC532 as an update without running any of the reference or date validations of this module. The effective update-time validation depends on STC532, whose source is not staged. | BR-016 |
| Cmd07 cannot create records | Because Cmd07 requires the record to already exist, the only creation path is Cmd09 -- which does the least validation. The riskier path is the creation path. | BR-011, BR-012 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in STC531CL. Changing the security threshold requires a programmer to edit and recompile. | BR-002 |
| Date utilities are shared dependencies | DATE10, DAT507, SGM525 are shared utility programs. If they are unavailable in the target environment, date display, validation, and storage will not work. | BR-010, BR-017 |

---

## 12. Considerations for Modernisation

1. **Move validation before the STC532 call on the add path.** The Cmd09 add path should
   run the same reference and date validations as the Cmd07 path before the record is
   handed over, so invalid registrations cannot be submitted from the screen.

2. **Reconcile the creation and update paths.** Currently Cmd07 only updates existing
   records and Cmd09 only creates. A single "save" with create-or-update semantics and
   uniform validation would be simpler to operate and test.

3. **Add a confirmation or validation step to the search-pick save.** A Cmd03 pick
   currently re-saves the picked MOE record as an update with no validation in this
   module. A modern system should validate (or at least confirm) before persisting.

4. **Make the access level configurable.** MINLVL=1 is hardcoded in the controller. A
   modern system should keep per-menu authority in a configuration table.

5. **Replace shared date utilities with built-in date handling.** DATE10, DAT507 and
   SGM525 can be replaced by native IBM i RPG IV date types and built-in functions,
   removing external dependencies.

6. **Standardise error messages.** Several messages use inconsistent punctuation ("!" with
   a leading space, "key in" wording). A modernised UI should use consistent, complete
   sentences.

---

*End of STC531 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC531_Teacher_MOE_Registration_Maintenance\STC531FM.DSPF*
*Business rules traced to local staged source: STC531.RPG, STC531CL.CLP, plus staged references STCMST.pf, SGMCCT.pf, SGMCCTL1.lf, TBLSTR.pf, SGM525.rpg*
*Document standard: Business View v2 | December 2026*
