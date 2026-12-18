# Teacher Token Payment Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Token Payment Enquiry module (STC887) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a read-only subfile enquiry over teacher token payment records: it lists,
for a teacher and/or a process year/month, each teacher's token incentive position --
3-month average hours, commission amount, token percentage, entitled token amount, and
paid amount -- with a grand total of entitled amounts. Row selections open viewer
programs or email a PDF commission list.

**DDS screen references:** SCRN1/SCRN2/SCRN3 (subfile enquiry: Teacher#, Process Yr/Mth,
Sel Eligible flag, detail rows, grand total) -- confirmed from local read of
01_SOURCE_FILE\STC887_Teacher_Token_Payment_Enquiry\STC887FM.DSPF.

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

The Teacher Token Payment Enquiry module lets an authorised user review token payment
positions per teacher and process month. At start-up the program identifies the
signing-on user (internal user number from the User Profile file, default school from
the School User all-list, company number from the General Control file, and the user's
email address from the Employee master). The listing defaults to the LATEST process
month found in the token payment header file and to "eligible records only" (entitled
token amount greater than zero).

Search rules: the user may search by teacher number and/or process year/month. If both
are blank the search is rejected. The eligibility flag accepts Y (entitled amounts only),
N (zero entitled amounts only), or blank (all). Each candidate record is checked against
the user's school access authority -- records for schools the user is not authorised for
are silently skipped.

Each listed row shows: process month, teacher number, teacher name (assembled from the
Teacher Master name parts), 3-month average hours, commission amount, token %, entitled
token amount, and paid amount (summed from the payment detail records whose payment
code is 'M' via the payment record file). A grand total of entitled amounts is displayed
on the footer. Typing I / H / C / P in the Sel column opens the detail viewer, the
teaching-hours viewer, the token-commission viewer, or emails a PDF commission list to
the user's registered email address respectively.

| Property | Value |
|---|---|
| Module Name | Teacher Token Payment Enquiry |
| Primary Program | STC887 |
| Controller | None -- no CLP wrapper (called directly from the menu/job) |
| Screen File | STC887FM |
| DDS Record Formats | SCRN1 (control), SCRN2 (subfile detail with Sel), SCRN3 (footer + grand total) |
| Primary Database Files | STCTPH (token payment header), STCTPHL1 (teacher-keyed view), STCTPDL1 (detail-keyed view), STCPRD (payment records) |
| Related Files | STCMST (Teacher Master), MENUPRF (User Profile), SCHUALL1 (School User all-list), GLCNTL (General Control), SYSEMP (Employee master, email) |
| Business Area | Music School Administration -- Teacher Token Pay |

---

## 2. How to Access This Module

This module is accessed from the Teacher Token Pay area of the Music School
Administration menu. The exact menu option number was not confirmed from source code.

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the
calling menu and IBM i object authority. There is no SGM580 check inside this module,
but per-record school access IS enforced during the listing (BR-007).

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Teacher Token Payment Enquiry |
| 3 | Select the option; STC887 is called directly |
| 4 | The enquiry screen opens, defaulted to the latest process month, eligible records only |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC887-User-Stories.md.

- **US-001:** Browse token payment positions by teacher and/or process month
- **US-002:** Filter by eligibility (entitled amount present or not)
- **US-003:** See the grand total of entitled token amounts
- **US-004:** Drill into a row: details, teaching hours, or token commission
- **US-005:** Email the token commission list as a PDF
- **US-006:** Search a teacher by name/number with the teacher search

---

## 4. Business Rules

### BR-001: No CLP Wrapper and No Module-Level Authority Check

**Rule:** The module has no CL controller and performs no School User (SGM580) check.
Access is governed by the calling menu and IBM i object authority. Record-level school
access IS enforced during listing (BR-007).

Source: staged folder contains only STC887.RPG and STC887FM.DSPF (no CLP member); no
authority-program call at start-up.

### BR-002: The Signing-On User Is Resolved at Start-Up

**Rule:** At start-up the program: looks up the IBM i user profile name in the User
Profile file (MENUPRF) to obtain the internal user number (zero if not found); reads
the user's default school from the School User all-list (SCHUALL1); takes the company
number from the first General Control (GLCNTL) record; and reads the user's email
address from the Employee master (SYSEMP, keyed by company + staff number). The email
address is only used later by the 'P' (print/email) selection.

Source: STC887.RPG lines 43-65 (KEYEMP chain MENUPRF/SYSEMP; SCHUALL1 chain; GLCNTL
READ).

### BR-003: Defaults -- Latest Process Month and Eligible-Only

**Rule:** The Process Yr/Mth field defaults to the latest (highest) process month found
in the token payment header file (positioned at the highest value and read backwards).
The "Sel Eligible records" flag defaults to 'Y' (entitled records only).

Source: STC887.RPG lines 81-90 (ZPROYM *HIVAL SETGT STCTPH; READP -> WTPPYM/XTPPYM =
STPPYM; WTPETS/XTPETS = 'Y').

### BR-004: Search Input Validation

**Rule:** (1) If the Teacher# is blank AND the Process Yr/Mth is zero, the search is
rejected with "Process Yr/Mth must be input if teacher # is blank." (2) A non-zero
Process Yr/Mth is converted to a first-of-month date and checked as a calendar date
(SGM525) -- failure shows "Process Yr/Mth must be in YYYYMM format." -- and then for
year range (DAT506, which writes its own message). (3) The eligibility flag must be
blank, Y, or N -- otherwise "Pls enter Y (YES) or N (No) or Blank for all."

Source: STC887.RPG lines 116-178 (validation chain; ERR,1/ERR,2/ERR,3), lines 421-424
(message table).

### BR-005: Two Search Modes

**Rule:** When a Teacher# is entered, the header file is read through the teacher-keyed
logical (STCTPHL1) positioned at (teacher, month). When the Teacher# is blank (month
only), the header file is read sequentially from the entered month through the base
file (STCTPH).

Source: STC887.RPG lines 274-291 (NEWOPT: KTPHL1 SETLL STCTPHL1 when teacher present;
else SETLL STCTPH with indicator 71), lines 312-313 (READE selection by indicator 71).

### BR-006: Eligibility Filter -- Y / N / Blank

**Rule:** With flag 'Y', only records with a NON-ZERO entitled token amount are listed
(zero-entitled records are skipped). With flag 'N', only records with a ZERO entitled
amount are listed. With a blank flag, all records pass the filter.

Source: STC887.RPG lines 316-324 (WTPETS 'Y' + STPETA = 0 -> skip; 'N' + STPETA > 0 ->
skip).

### BR-007: Per-Record School Access Authority

**Rule:** For each candidate record, if the teacher's school equals 150 and the user's
default school also equals 150, the record is shown. Otherwise the shared authority
checker SGM527 is called with the user's internal number and the teacher's school; if
the returned status flag is not 'Y', the record is silently skipped (no error, the row
is never shown).

Source: STC887.RPG lines 333-346 (comment: "If user does not have sch access authority,
not allow to view"; STCSTR/DEFSCH = 150 special case; SGM527 call; OUTCD1 NE 'Y' ->
GOTO READER).

### BR-008: Teacher Name Is Assembled by the Shared Name Utility

**Rule:** When the Teacher Master lookup for a listed record succeeds, the 40-character
display name is assembled from the three name parts by the shared program ARR004 and
shown in the Name column. If the Teacher Master lookup fails, the row's name fields are
left blank (the row is still listed).

Source: STC887.RPG lines 326-355 (CHAIN STCMST 90; N90 DO -> ARR004 PARM STFNAM,
STLNAM, STONAM -> TNAME1; YTCNAM/YTPNAM = TNAME1).

### BR-009: Row Content and the Paid Amount Calculation

**Rule:** Each listed row shows: process month, teacher number, name, 3-month average
hours, commission amount, token %, entitled token amount, and paid amount. The paid
amount starts at zero and is increased by the amount of every payment detail record
(read from the detail-keyed logical STCTPDL1 for that teacher and month, chained to the
payment record file STCPRD) whose payment code is 'M'. Other detail codes do not
contribute to the displayed paid amount.

Source: STC887.RPG lines 357-382 (moves of header fields; YTPPAD zeroed; SETLL/READ
STCTPDL1; CHAIN STCPRD; STPPCF 'M' -> ADD STPAMT to YTPPAD).

### BR-010: Grand Total of Entitled Token Amounts

**Rule:** While records are listed, the entitled token amount of every record that
passes the filters is accumulated. The accumulation happens AFTER the school-authority
check, so records silently skipped for lack of authority are NOT counted. However, when
the Teacher Master lookup for a record fails, the school-authority check is also
bypassed (it lives inside the found-only block): that record is listed with a blank
name and IS counted in the total. The running grand total is displayed on the footer
line in currency format. (Feature added 02/10/2024: "Add grand total for entitled token
incentive".)

Source: STC887.RPG lines 330-355 (authority check inside the N90 found-block), line
371 (ADD STPETA GTPETA, after the block), line 287 (GTPETA zeroed per reload); DSPF
line 119 (GTPETA $-edited on SCRN3 row 20); modification log line 10.

### BR-011: Sel Column Actions -- I, H, C, P

**Rule:** Typing a selection letter and pressing Enter opens the matching program for
that row (teacher number, month, start month, end month are passed); afterwards the
selection marker is cleared:

- **I -- View Details:** calls STC892.
- **H -- View Teaching Hrs:** calls STC567 with flag 'I'.
- **C -- View Token Comm:** calls STC895.
- **P -- Print Token Comm List:** if the user's email address (from start-up) is blank,
  the error "Your email not found, not able to print PDF file." is shown and no call is
  made; otherwise the row's keys and the email address are passed to STC891CL.

Any other character in Sel is silently cleared.

Source: STC887.RPG lines 202-258 (SEL 'I'/'H'/'C'/'P' handlers; STC891CL call with
SMAIL); DSPF lines 112-118 (footer hints).

### BR-012: Teacher Search (Cmd02) Resets the Eligibility Filter

**Rule:** Cmd02 opens the common teacher search (STC501). If the search returns a
teacher number different from the one on screen, the eligibility flag is reset to blank
("all") and the list is reloaded for the new teacher. If the search is cancelled
(teacher number unchanged), nothing happens.

Source: STC887.RPG lines 103-114 (KB handler: XTCNUM snapshot; CALL STC501; WTCNUM NE
XTCNUM -> WTPETS blank, SETON 02, NEWOPT).

### BR-013: The Module Is Strictly Read-Only

**Rule:** All database files are opened for input only. STC887 never writes; the only
external effect of a selection is the call to another program (viewers or STC891CL for
the email PDF -- whose own behaviour is Unable to determine from source code, STC891CL
not staged).

Source: STC887.RPG lines 12-24 (all F-specs IF); no WRITE/UPDATE/DELT operations.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls STC887 directly, no CLP] --> B[Resolve user: MENUPRF user number, SCHUALL1 default school, GLCNTL company, SYSEMP email]
    B --> C[Default Process Yr Mth = latest month in STCTPH, Eligible flag = Y]
    C --> D[SCRN1 opens]
    D --> E{User action}
    E -- Cmd01 Return --> F[Program ends]
    E -- Cmd02 Search Teacher --> G[STC501 teacher search] --> H{New teacher picked?}
    H -- yes --> I[Reset eligible flag to blank, reload list] --> D
    H -- no --> D
    E -- Enter --> J{Teacher blank and month zero?}
    J -- yes --> K[Error: Process Yr Mth must be input if teacher blank] --> D
    J -- no --> L{Month valid calendar and year range?}
    L -- no --> M[Error messages 01 or DAT506] --> D
    L -- yes --> N{Eligible flag blank, Y or N?}
    N -- no --> O[Error: enter Y, N or Blank] --> D
    N -- yes --> P[Load list: STCTPHL1 by teacher+month or STCTPH by month]
    P --> Q{Per record: eligibility filter, then school authority via SGM527}
    Q -- skipped --> R[Record not shown]
    Q -- shown --> S[Assemble name via ARR004, sum paid amount from STCTPDL1 + STCPRD code M, accumulate entitled grand total] --> D
    E -- Sel I/H/C --> T[Call STC892 / STC567 / STC895 viewers] --> D
    E -- Sel P --> U{Email address on file?}
    U -- no --> V[Error: Your email not found, not able to print PDF file] --> D
    U -- yes --> W[Call STC891CL with row keys and email] --> D
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher# blank AND Process Yr/Mth zero | At least one search key | "Process Yr/Mth must be input if teacher # is blank." (row 21) |
| V-002 | SCRN1 | Process Yr/Mth (non-zero) | Valid first-of-month calendar date (SGM525) | "Process Yr/Mth must be in YYYYMM format." |
| V-003 | SCRN1 | Process Yr/Mth (non-zero) | Year range (DAT506) | DAT506's own message |
| V-004 | SCRN1 | Sel Eligible records flag | Must be blank, Y, or N | "Pls enter Y (YES) or N (No) or Blank for all." |
| V-005 | Row level | Sel 'P' | User email address must exist (SYSEMP) | "Your email not found, not able to print PDF file." |
| V-006 | Record level | School access (SGM527) | User must be authorised for the record's school | Record silently skipped from the list |

---

## 7. Data Entities

### Token Payment Header (STCTPH / views STCTPHL1)

**Purpose:** The central data store: one record per teacher per process month, holding
entitled token amount, token %, average hours, commission amount, start/end months, and
update audit fields. Fields confirmed from this module's source by name only (file
definitions not staged): full layout: Unable to determine from source code.

### Token Payment Detail (STCTPDL1 view + STCPRD)

**Purpose:** Payment detail records per teacher/month; each detail chains to a payment
record (STCPRD, staged copy in _SUBPROGRAMS) carrying a payment code and amount. Only
code 'M' details contribute to the displayed paid amount. STCPRD is staged; the STCTPDL1
logical definition is not.

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only; provides the three name parts (assembled
by ARR004) and the teacher's school number for the authority check.

### User Profile (MENUPRF), School User All-List (SCHUALL1), General Control (GLCNTL), Employee Master (SYSEMP)

**Purpose:** Start-up context: internal user number, default school, company number,
and the user's email address (for the PDF print selection). MENUPRF, GLCNTL, and
SCHUALL1 have staged copies in _SUBPROGRAMS; SYSEMP is not staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC501 | Common teacher search (Cmd02) | Available (SCSRC, staged in _SUBPROGRAMS) |
| SGM527 | School access authority check per record | Available (staged in _SUBPROGRAMS) |
| ARR004 | Assemble 40-char teacher name from 3 parts | Available (staged in _SUBPROGRAMS\ARR004.rpg) |
| STC892 | Row detail viewer (Sel 'I') | Not found |
| STC567 | Teaching hours enquiry (Sel 'H', flag 'I') | Available (staged folder STC567_Teacher_Teaching_Hours_Enquiry) |
| STC895 | Token commission viewer (Sel 'C') | Not found |
| STC891CL | Email the token commission PDF (Sel 'P') | Not found |
| DAT508 | System date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| SGM525 | Calendar date check | Available (staged in _SUBPROGRAMS\SGM525.rpg) |
| DAT506 | Year-range check | Available (staged in _SUBPROGRAMS\DAT506.rpg) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCTPH | Read (sequential from month; READP at start-up for latest month) | Primary entity (base) |
| STCTPHL1 | Read (keyed by teacher+month) | Teacher-keyed logical over the header |
| STCTPDL1 | Read (keyed by teacher+month) | Detail-keyed logical |
| STCPRD | Read (keyed chain per detail) | Payment records (code + amount) |
| STCMST | Read (chain by teacher) | Name parts, school number |
| MENUPRF | Read (chain by user profile name) | Internal user number |
| SCHUALL1 | Read (chain by user number) | Default school |
| GLCNTL | Read (first record) | Company number |
| SYSEMP | Read (chain by company + staff) | User email address |
| MENUCTL | Read (chain key 1) | Screen header/footer text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in-module. No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling menu and IBM i object authority. |
| Record-level access | SGM527 school authority check per record (special case: school 150 allowed when the user's default school is also 150); unauthorised records are silently skipped |
| Write authority | None -- the module opens every file for input only |
| Email PDF | The 'P' selection passes the user's registered email to STC891CL; a missing email blocks the action with an error |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 4 messages, 60 characters
each); all four are assigned.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Process Yr/Mth must be in YYYYMM format." | SGM525 flags the constructed month date as invalid | SCRN3 row 21 (red) |
| ERR,2 | "Pls enter Y (YES) or N (No) or Blank for all." | Eligibility flag is not blank/Y/N | SCRN3 row 21 |
| ERR,3 | "Process Yr/Mth must be input if teacher # is blank." | Both search keys are blank | SCRN3 row 21 |
| ERR,4 | "Your email not found, not able to print PDF file." | Sel 'P' with no email on file | SCRN3 row 21; selection cleared |

> **Note:** the DAT506 year-range failure writes its own message into the same error
> field.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Core file definitions missing | STCTPH, STCTPHL1, STCTPDL1 and SYSEMP are not staged; field meanings are inferred from names and screen labels. | BR-009 |
| Viewer/print programs missing | STC892 (details), STC895 (token commission) and STC891CL (email PDF) are not staged; their behaviour cannot be documented. | BR-011, BR-013 |
| Unauthorised records are silently skipped | Users see no indication that records were withheld; a short list may look like "no data" rather than "no authority". | BR-007 |
| Paid amount depends on code 'M' only | Any payment code other than 'M' does not contribute to the displayed paid amount; whether this is complete business logic cannot be verified (detail/record files not fully staged). | BR-009 |
| Grand total accumulation point | GTPETA accumulates only after the school-authority check, but a failed Teacher Master lookup bypasses BOTH the authority check and the name assembly -- such records are listed with a blank name and counted in the total. | BR-008, BR-010 |
| No page-limit test in list load | LDSFLE increments a row counter but never tests it against the 12-row page size; rows beyond the page wrap within the subfile. Exact paging behaviour: Unable to determine from source code. | BR-005 |
| No entry authority check | No SGM580 gate; record-level checks are the only protection. | BR-001 |

---

## 12. Considerations for Modernisation

1. **Surface withheld records.** Show a count (or a "no authority" marker) instead of
   silently skipping unauthorised records.
2. **Fix the grand-total scope.** Accumulate GTPETA only for records the user is
   authorised to view, or label the total clearly.
3. **Add an entry authority gate** (SGM580) as in sibling modules.
4. **Stage or rebuild STC892, STC895 and STC891CL** before migration.
5. **Use native date handling** instead of DAT506/DAT507/DAT508/SGM525.

---

*End of STC887 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC887_Teacher_Token_Payment_Enquiry\STC887FM.DSPF*
*Business rules traced to local staged source: STC887.RPG, STC887FM.DSPF*
*Document standard: Business View v2 | December 2026*