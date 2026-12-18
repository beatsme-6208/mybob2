# LIC/SAT Tchr Token Pay Gen Dt Enq
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the LIC/SAT
Teacher Token Pay Generate Date Enquiry module (SFC814) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a read-only enquiry: it lists the Licence/Satellite (LIC/SAT) teacher token
pay generation process dates starting from a chosen process month, held in the token pay
generation timing file (SFCTPT). There is no maintenance, no print function, and no CL
controller.

**DDS screen references:** SCRN1/SCRN2/SCRN3 (subfile enquiry: start process month entry
and detail rows) -- confirmed from local read of
01_SOURCE_FILE\SFC814_LIC_SAT_Teacher_Token_Pay_Gen_Dt_Enq\SFC814FM.DSPF.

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

The LIC/SAT Tchr Token Pay Gen Dt Enq module lets an authorised user browse the
generation-process timing records for the Licence/Satellite teacher token incentive
scheme. Each record in the timing file describes one process item: the process month it
belongs to, the process item day, the start month and end month of the covered period,
the number of months covered, and the date, time, and user who last updated it.

The screen has one entry field: "Start at Process Month" (a 6-digit year-month value).
When the screen opens, this field is pre-filled with the current system month. The module
then lists every timing record from that month onward, one subfile page (15 rows) at a
time, using the roll keys. Each row shows the process month, process item day, start
month, end month, number of months, and the update date, update time, and update-by user
name (the user name is looked up from the School User master).

The module is strictly read-only. No file is ever written and no batch job is submitted.

| Property | Value |
|---|---|
| Module Name | LIC/SAT Tchr Token Pay Gen Dt Enq |
| Primary Program | SFC814 |
| Controller | None -- no CLP wrapper (called directly from the menu/job) |
| Screen File | SFC814FM |
| DDS Record Formats | SCRN1 (control), SCRN2 (subfile detail), SCRN3 (footer) |
| Primary Database File | SFCTPT -- LIC/SAT token pay generation process timing |
| Related Files | SCHUSR (School User master, update-by name), MENUCTL (System Control, screen header/footer) |
| Business Area | Music School Administration -- Teacher Token Pay (LIC/SAT) |

---

## 2. How to Access This Module

This module is accessed from the menu area that offers the LIC/SAT teacher token pay
enquiries. The exact menu option number was not confirmed from source code.

No CLP wrapper -- called directly from the menu/job; authorisation is enforced by the
calling menu and IBM i object authority. There is no School User (SGM580) check inside
this module.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers LIC/SAT Tchr Token Pay Gen Dt Enq |
| 3 | Select the option; SFC814 is called directly |
| 4 | The enquiry screen opens with the current system month pre-filled |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SFC814-User-Stories.md.

- **US-001:** Browse LIC/SAT token pay generation timing records from a chosen month
- **US-002:** See when each generation process item was last updated and by whom
- **US-003:** Exit the enquiry at any time with the Return key

---

## 4. Business Rules

### BR-001: No Module-Level Authorisation Check

**Rule:** The module has no CL controller and performs no School User authority check of
its own. Access control is whatever the calling menu and the IBM i object authority on
SFC814 enforce.

Source: staged folder contains only SFC814.RPG and SFC814FM.DSPF (no CLP member);
SFC814.RPG contains no CALL to SGM580 or any other authority program.

### BR-002: Start Process Month Defaults to the Current System Month

**Rule:** When the screen opens, the "Start at Process Month" field is pre-filled with
the current system month. The program obtains the system date with century from the
shared utility DAT508, converts it from day/month/year to year/month/day with DAT507,
and divides by 100 to obtain the 6-digit year-month value.

Source: SFC814.RPG lines 31-44 (CALL DAT508 PARM SCDATE; CALL DAT507 DMY->YMD into
WSYSDT; WSYSDT DIV 100 -> WFTPYM).

### BR-003: The Listing Starts at the Entered Process Month and Runs to End of File

**Rule:** When the subfile is (re)loaded, the program positions the timing file at the
entered process month and reads every record from that position forward until the end of
the file. Records for earlier process months are never shown.

Source: SFC814.RPG lines 79 (WFTPYM SETLL SFCTPT) and 93-119 (READ SFCTPT loop, DOWEQ
on end-of-file indicator 55).

### BR-004: Each Detail Row Shows Period and Update Audit Information

**Rule:** Every listed record shows: process month, process item day, start month, end
month, number of months covered, update date (converted from year-month-day to
day/month/year for display), update time, and the update-by user name.

Source: SFC814.RPG lines 98-113 (moves of SFTPYM, SFTPDY, SFTSYM, SFTEYM, SFTNMN,
SFTUTI; DAT507 YMD->DMY for SFTUDT; SCHUSR chain for the name) and SFC814FM.DSPF
SCRN2 field layout row 7.

### BR-005: Update-By Name Is Looked Up from the School User Master

**Rule:** The update-by user number on each timing record is chained against the School
User master (SCHUSR) to resolve the display name. As written in the source, the name is
moved to the display field when the chain does NOT find a match -- the opposite of the
expected behaviour; on a successful match the field keeps its previous value. This is
documented as-written and flagged as a technical observation (see SFC814
Complete-Functional-Specification, Section 23).

Source: SFC814.RPG lines 111-113 (MOVEL *BLANKS YFTUIT; SFTUID CHAIN SCHUSR 99; N99
MOVEL SCHNAM YFTUIT).

### BR-006: Subfile Paging -- 15 Rows Per Page, 16-Entry Subfile

**Rule:** The detail list is a subfile holding 15 rows per page (subfile size 16). The
subfile is displayed only when records have been loaded; it is cleared automatically
whenever a new search month is entered.

Source: SFC814FM.DSPF lines 37-41 (SFLSIZ(0016), SFLPAG(0015), N50/51 SFLDSP, 50
SFLCLR); SFC814.RPG lines 82-85, 115-122 (indicator handling in NEWOPT/LDSFLE).

### BR-007: The Module Is Strictly Read-Only

**Rule:** All three database files are opened for input only. The module never inserts,
updates, or deletes any record, and never submits a batch job.

Source: SFC814.RPG lines 14-18 (F-specs: SFC814FM E WORKSTN; MENUCTL IF; SFCTPT IF;
SCHUSR IF); no WRITE/UPDATE/DELT operations anywhere in the program.

### BR-008: No Field Validation Is Performed

**Rule:** The entered process month is not validated (no calendar or format check). If
the field is left blank or holds zero, the positioning uses that value as-is. Any error
behaviour for a blank month arises only from the file positioning, not from an explicit
message -- the module has no error message table at all.

Source: SFC814.RPG (no validation logic between EXFMT and SETLL; no ERR array declared).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls SFC814 directly, no CLP] --> B[Chain MENUCTL for screen header and footer]
    B --> C[DAT508 system date, DAT507 convert, default Start at Process Month = current month]
    C --> D[SCRN1 opens with current month pre-filled]
    D --> E{User action}
    E -- Cmd01 Return --> F[Program ends, return to menu]
    E -- New search month entered --> G[Position SFCTPT at entered month, clear subfile]
    G --> H[Read timing records forward to end of file, one page of 15 rows]
    H --> I[For each record: show month, day, start/end month, months, update date and time]
    I --> J[Chain SCHUSR for update-by user name, as written see BR-005]
    J --> D
    E -- Roll keys --> K[Page through loaded subfile rows] --> D
```

Narrative:

1. The menu calls SFC814 directly; there is no controller and no authority check inside
   the module.
2. The program reads the screen header/footer text from System Control and derives the
   current system month to pre-fill "Start at Process Month".
3. The subfile is loaded from the timing file starting at that month and read forward to
   the end of the file, 15 rows per page.
4. Re-entering a different month reloads the list. Cmd01 exits.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| -- | -- | -- | No validation is performed anywhere in this module | Not applicable -- there are no error messages |

---

## 7. Data Entities

### Token Pay Generation Process Timing (SFCTPT)

**Purpose:** The central data store. Each record describes one LIC/SAT teacher token pay
generation process item for a process month. Fields confirmed from this module's source
by name only (the SFCTPT file definition is not staged): process month, process item day,
a 6-digit "start month" field, a 6-digit "end month" field, a 3-digit "number of months"
field, update date, update time, and update-by user number. Full record layout: Unable to
determine from source code.

### School User Master (SCHUSR)

**Purpose:** Register of school users. Read-only here; chained by the update-by user
number to resolve the display name for the "By" column.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and the screen footer text. Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Return the current system date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SFCTPT | Read (sequential from positioned start month) | Primary entity |
| SCHUSR | Read (keyed chain by user number) | Update-by name resolution |
| MENUCTL | Read (chain key 1) | Screen header/footer text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in-module. No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling menu and IBM i object authority. |
| Write authority | None -- the module opens every file for input only |
| Delete | No delete function |
| Search functions | Only the "Start at Process Month" field; no teacher/user search popups |

---

## 10. Error Messages

None. The module declares no error message table and raises no on-screen messages.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Primary file definition missing | The SFCTPT physical file source is not staged; field meanings are inferred from field names and screen column labels only. | BR-004 |
| Update-by name logic reversed | As written, the user name is moved to the display field when the School User lookup FAILS (BR-005). The "By" column may show a stale or blank name. This needs confirmation on the live system. | BR-005 |
| No input validation | A blank or nonsense process month is accepted silently; behaviour for out-of-range values is undefined by the source. | BR-008 |
| No authorisation gate | Anyone with object authority and menu access can view the listing; there is no school-level or user-level check inside the module. | BR-001 |
| DAT508 availability | DAT508 is staged in _SUBPROGRAMS but is a shared utility; if it is unavailable in the target environment, the default month will not be derived. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Confirm and fix the update-by name lookup.** The N99 condition on the SCHUSR chain
   contradicts the apparent intent; a modernised version should display the name only on
   a successful match.
2. **Add input validation.** The process month field should be validated (6 digits,
   plausible year range) before the file is positioned.
3. **Add an authorisation gate.** If the listing is sensitive, wrap the program in a CL
   with the standard School User check as used by other modules.
4. **Replace shared date utilities.** DAT507/DAT508 can be replaced by native IBM i
   date types and built-in functions.
5. **Publish the timing data.** This enquiry exists only to read SFCTPT; a modernised
   UI could expose the generation schedule directly from the payroll configuration.

---

*End of SFC814 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SFC814_LIC_SAT_Teacher_Token_Pay_Gen_Dt_Enq\SFC814FM.DSPF*
*Business rules traced to local staged source: SFC814.RPG, SFC814FM.DSPF*
*Document standard: Business View v2 | December 2026*