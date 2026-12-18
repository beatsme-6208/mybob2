# LIC/SAT Teacher Token Pay Rate Enq
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the LIC/SAT
Teacher Token Pay Rate Enquiry module (SFC815CL / SFC815) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lists the Licence/Satellite (LIC/SAT) teacher token incentive pay rate records
held in the rate file (SFCTPX) from a chosen effective date onward, with a drill-down
detail screen per record. It is read-only.

**DDS screen references:** SCRN1/SCRN2/SCRN3/SCRN4 (subfile enquiry with Sel column,
plus detail screen) -- confirmed from local read of
01_SOURCE_FILE\SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq\SFC815FM.DSPF.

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

The LIC/SAT Teacher Token Pay Rate Enq module lets an authorised user browse the
effective-dated pay rate records for the Licence/Satellite teacher token incentive
scheme. Each rate record covers an effective date and an end date (open-ended records
have an end date of zero), and carries a description, the working-hours band it applies
to (From / To hours), and the token percentage rate.

The screen has one entry field: "Start at Effective Date" (DD/MM/YYYY). When the module
is opened without a date, the program defaults to the effective date of the first rate
record whose end date is open or still current (end date zero or on/after today). Each
listed row shows: selection marker, effective date, end date, description, hours from,
hours to, and token %. Typing 'I' in the Sel column of a row and pressing Enter opens
the detail screen for that record (dates, hours band, token %, and last-updated
audit information).

The module is read-only: no file is written and no batch job is submitted.

| Property | Value |
|---|---|
| Module Name | LIC/SAT Teacher Token Pay Rate Enq |
| Primary Program | SFC815 |
| Controller | SFC815CL (parameter pass-through; no authority check) |
| Screen File | SFC815FM |
| DDS Record Formats | SCRN1 (control), SCRN2 (subfile detail with Sel), SCRN3 (footer), SCRN4 (record detail) |
| Primary Database File | SFCTPX -- LIC/SAT token pay rate records |
| Related Files | SCHUSR (School User master, last-updated-by name), MENUCTL (System Control, screen header/footer) |
| Business Area | Music School Administration -- Teacher Token Pay (LIC/SAT) |

---

## 2. How to Access This Module

This module is accessed from the menu area that offers the LIC/SAT teacher token pay
enquiries. The exact menu option number was not confirmed from source code.

The CL controller (SFC815CL) performs NO authority check: it declares the three
parameters, hard-codes the mode parameter to 'I' (enquiry), and calls SFC815 directly.
Access is therefore governed by the calling menu and IBM i object authority.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers LIC/SAT Teacher Token Pay Rate Enq |
| 3 | Select the option; SFC815CL runs and calls SFC815 |
| 4 | The rate enquiry screen opens, defaulted to the first current rate |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SFC815-User-Stories.md.

- **US-001:** Browse LIC/SAT token pay rate records from a chosen effective date
- **US-002:** View the full detail of one rate record, including its update audit trail
- **US-003:** Validate the entered effective date before listing
- **US-004:** Exit the enquiry at any time with the Return key

---

## 4. Business Rules

### BR-001: Controller Performs No Authority Check

**Rule:** SFC815CL contains no School User (SGM580) or any other authority check. It
only declares the three parameters and calls SFC815. Access control is whatever the
calling menu and IBM i object authority enforce.

Source: SFC815CL.CLP lines 1-12 (whole program: DCL FPSDT/FPFRH/MTDEQ, CALL PGM(SFC815)
PARM, ENDPGM).

### BR-002: Controller Hard-Codes Enquiry Mode

**Rule:** The controller passes the mode parameter as 'I' (enquiry). The program's
selection/return mode ('M') -- which lets a caller pick a rate row and receive its
effective date and from-hours back -- can never be reached through this controller. The
start-date and from-hours parameters are passed uninitialised, so the module always
starts in defaulted mode.

Source: SFC815CL.CLP line 6 (MTDEQ VALUE('I')); SFC815.RPG lines 51-53 (indicator 61
set only when mode = 'M'), 146-151 (SEL 'X' + mode 'M' return path), and DSPF SCRN3
rows 88-90 (footer hints 'Sel: I-Enq' vs 'Sel: I-Enq  X-Sel Rec' by indicator 61).

### BR-003: Default Start Effective Date Is the First Current Rate

**Rule:** When no start date is supplied, the program scans the rate file sequentially
and picks the effective date of the first record whose end date is zero (open-ended) or
on/after the current system date. If no such record exists, it uses the effective date
of the last record scanned. The chosen date is displayed on the screen (DD/MM/YYYY).

Source: SFC815.RPG lines 58-73 (JFPSDT zero branch: READ SFCTPX loop testing SFPEDT =
0 OR GE WSYSDT; fallback XFPSDT).

### BR-004: Entered Effective Date Must Pass Calendar and Year-Range Checks

**Rule:** When a non-blank Start at Effective Date is entered, the program converts it
from DD/MM/YYYY to YYYYMMDD and checks it twice: (1) calendar validity via the shared
date checker SGM525 -- on failure the message "Invalid date entered." is shown and the
entry field is highlighted red/reverse-video; (2) year-range validity via the shared
utility DAT506 -- on failure DAT506 writes its own message into the error field and the
same highlight is set. The list is not reloaded on failure.

Source: SFC815.RPG lines 96-124 (SGM525 call, ERR,1 = "Invalid date entered.", DAT506
call, indicator 21), DSPF lines 66-69 (VFPSDT with indicator 21 highlighting).

### BR-005: The Listing Starts at the Effective Date and Runs to End of File

**Rule:** When the subfile is (re)loaded, the program positions the rate file at the
(validated) effective date and reads every record from that position forward until the
end of the file, displaying 15 rows per page (subfile size 16). Earlier records are
never shown.

Source: SFC815.RPG lines 181 (WFPSDT SETLL SFCTPX), 193-234 (LDSFLE read loop),
SFC815FM.DSPF lines 34-35 (SFLSIZ 16, SFLPAG 15).

### BR-006: Each Detail Row Shows the Rate and Its Validity Period

**Rule:** Every listed record shows: the selection marker column, effective date and end
date (both converted from YYYYMMDD to DD/MM/YYYY), description (33 characters), working
hours From and To, and the token percentage rate. The hidden effective/end-date and
from-hours values of each row are retained as selection keys.

Source: SFC815.RPG lines 198-223 (moves and DAT507 conversions); SFC815FM.DSPF SCRN2
layout (Sel col 2, Eff Date col 4, End Date col 15, Description col 26, From col 60,
To col 67, Token% col 74; hidden ZFPSDT/ZFPEDT).

### BR-007: Sel Column 'I' Opens the Record Detail Screen

**Rule:** Typing 'I' in the Sel column of a listed row and pressing Enter opens the
detail screen (SCRN4) for that record: description, effective date, end date, working
hours From/To, token %, last updated by (user number and name), last updated date and
time. After the detail screen closes, the selection marker is cleared and the list is
redisplays. Any other character typed in Sel is silently cleared.

Source: SFC815.RPG lines 142-169 (READC loop; SEL 'I' -> DSPDTL; SEL other non-blank ->
clear + UPDAT), lines 238-280 (DSPDTL: CHAIN SFCTPX on the row's hidden keys, format
all detail fields, EXFMT SCRN4).

### BR-008: Last-Updated Name Is Looked Up from the School User Master

**Rule:** The detail screen resolves the last-updated-by user name by chaining the rate
record's update user number against the School User master. As written in the source,
the name is moved to the display field when the chain does NOT find a match -- the
opposite of the expected behaviour. Documented as-written and flagged as a technical
observation (same pattern as the sibling module SFC814).

Source: SFC815.RPG lines 272-274 (SFPDUI CHAIN SCHUSR 92; N92 MOVEL SCHNAM QFPDUN).

### BR-009: The Module Is Strictly Read-Only

**Rule:** All database files are opened for input only. The module never inserts,
updates, or deletes any record and never submits a batch job.

Source: SFC815.RPG lines 16-20 (F-specs: SFC815FM E WORKSTN; MENUCTL IF; SCHUSR IF;
SFCTPX IF); no WRITE/UPDATE/DELT operations.

### BR-010: Detail Screen Loop Has No Visible Exit Test

**Rule:** The detail routine wraps the detail screen display in an unconditional
loop. The staged source contains no test that leaves the loop when a key is pressed on
the detail screen (which declares function key CF01). How the user exits the detail
screen in normal operation cannot be proven from the staged source.

Source: SFC815.RPG lines 246-278 (N91 DO ... EXFMT SCRN4 ... ENDDO -- no indicator
test); SFC815FM.DSPF line 94 (CF01 on SCRN4). Exit behaviour: Unable to determine from
source code.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls SFC815CL] --> B[CLP sets mode I, uninitialised date and hours]
    B --> C[CALL SFC815, chain MENUCTL for header and footer]
    C --> D{Start date parameter supplied?}
    D -- no --> E[Scan SFCTPX for first record with open or current end date, use its effective date]
    D -- yes --> F[Use supplied date]
    E --> G[SCRN1 opens with Start at Effective Date filled]
    F --> G
    G --> H{User action}
    H -- Cmd01 Return --> I[Program ends, return to menu]
    H -- Date changed and entered --> J{SGM525 calendar check}
    J -- invalid --> K[Error Invalid date entered, highlight field] --> G
    J -- valid --> L{DAT506 year range check}
    L -- invalid --> M[DAT506 message, highlight field] --> G
    L -- valid --> N[Position SFCTPX at date, clear and reload subfile 15 rows]
    N --> G
    H -- Sel I entered --> O[Chain SFCTPX on hidden row keys, open SCRN4 detail]
    O --> P[Show dates, hours band, token pct, last updated by date time] --> G
    H -- Sel X with mode M --> Q[Return selected date and hours to caller and end -- unreachable via SFC815CL]
```

Narrative:

1. SFC815CL passes mode 'I' and calls SFC815; no authority check runs.
2. SFC815 defaults the start effective date to the first current rate record, or uses
   the supplied date.
3. Entered dates are validated (calendar, then year range) before the list is (re)loaded.
4. The list reads SFCTPX from the effective date forward; Sel 'I' opens the detail
   screen for a row. Nothing is ever written.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Start at Effective Date (non-blank) | Must be a valid calendar date (SGM525) | "Invalid date entered." shown at row 22; entry field highlighted (indicator 21) |
| V-002 | SCRN1 | Start at Effective Date (non-blank) | Must be within the allowed year range (DAT506) | DAT506's message shown; entry field highlighted |

Note: no other validation exists; a blank date simply keeps the current default.

---

## 7. Data Entities

### LIC/SAT Token Pay Rate Record (SFCTPX)

**Purpose:** The central data store. Each record is one effective-dated pay rate for the
LIC/SAT teacher token incentive scheme: effective date, end date (zero = open-ended),
description, working hours From/To, token percentage, and update audit fields
(date/time/user). Fields confirmed from this module's source by name only (the SFCTPX
file definition is not staged): full record layout: Unable to determine from source
code.

### School User Master (SCHUSR)

**Purpose:** Register of school users. Read-only here; chained by the update user number
to resolve the display name on the detail screen. Staged copy:
01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf (key SCHNUM, name SCHNAM).

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer text. Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Return the current system date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC) |
| SGM525 | Calendar date validity check (Y/N flag out) | Available (staged in _SUBPROGRAMS\SGM525.rpg) |
| DAT506 | Year-range check on a date (writes its own error message) | Available (staged in _SUBPROGRAMS\DAT506.rpg) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SFCTPX | Read (sequential from positioned effective date; keyed chain for detail) | Primary entity |
| SCHUSR | Read (keyed chain by user number) | Last-updated-by name resolution |
| MENUCTL | Read (chain key 1) | Screen header/footer text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None. SFC815CL performs no authority check; authorisation is enforced by the calling menu and IBM i object authority. |
| Access level | Not applicable -- no level check exists in the module |
| Write authority | None -- the module opens every file for input only |
| Delete | No delete function |
| Mode parameter | The controller hard-codes enquiry mode 'I'; the 'M' selection-return mode exists in the program but is unreachable through this controller |

---

## 10. Error Messages

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Invalid date entered." | SGM525 flags the entered Start at Effective Date as not a valid calendar date | SCRN1 row 22 (red), entry field highlighted |

> **Note:** the DAT506 year-range failure writes its own message text into the error
> field; the exact wording comes from DAT506 (staged) and is displayed the same way.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Primary file definition missing | The SFCTPX physical file source is not staged; field meanings are inferred from field names and screen labels only. | BR-006 |
| Last-updated name logic reversed | As written, the user name is moved to the display field when the School User lookup FAILS (BR-008). The detail screen's "Last Updated By" name may show a stale or blank value. | BR-008 |
| Detail screen exit unproven | The detail routine loops without a visible exit test; normal exit behaviour cannot be proven from source (BR-010). | BR-010 |
| No authorisation gate | No School User check anywhere in the module; anyone with menu access and object authority can view all LIC/SAT token rates. | BR-001 |
| Unreachable selection mode | The 'M' mode return path is dead code when launched via SFC815CL; if some other caller uses it, its behaviour is outside this module's staged scope. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Add a standard authorisation wrapper.** Other enquiry modules in the family gate
   access with SGM580; this module does not.
2. **Fix the last-updated name lookup** so the name is shown only on a successful match.
3. **Give the detail screen an explicit exit key** (e.g. F12/F3 handling) instead of
   relying on an untested loop.
4. **Remove or wire up the dead 'M' mode** -- either delete the selection-return path or
   expose it through a proper controller.
5. **Use native date handling** instead of DAT506/DAT507/DAT508/SGM525.

---

*End of SFC815 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SFC815_LIC_SAT_Teacher_Token_Pay_Rate_Enq\SFC815FM.DSPF*
*Business rules traced to local staged source: SFC815CL.CLP, SFC815.RPG, SFC815FM.DSPF*
*Document standard: Business View v2 | December 2026*