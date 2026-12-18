# STC858 -- Teacher Leave Entitlement Maintenance Day
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | To be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | To be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | To be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | To be rendered separately | Section 12.4 |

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

STC858 is the Education-department (EDU) maintenance program for day-based teacher
leave entitlements. Screen title: "Leave Entitlement Maintenance (EDU-Day)". It has no
CLP wrapper -- it is called directly from the menu/job, and authorisation is enforced by
the calling menu and IBM i object authority; the program itself applies no auth call.
Instead it reads the menu user profile (for the audit user number) and the education
user file (to scope day-based leave types to EDU users).

Functionally the module:

- Validates a teacher (exists, active) and a leave type (exists, active, unit of
  measure = Days, authorised user group = E, running user is an EDU user).
- Adds a new entitlement period (Cmd09 + Cmd07): auto-calculates the inclusive calendar
  day count, enforces non-overlap against the teacher's other non-void periods, enforces
  a same-month duplicate guard (CC and LA leave types exempt), writes the period header,
  creates the shared entitlement balance row (entitlement = balance = day count, all
  counters zero) if absent, generates one monthly detail row per calendar month of the
  period, and stamps the header approved by the saving user.
- Loads an existing period for display (Cmd07 on SCRN1 with exact keys, or Cmd04 via
  the entitlement enquiry STC770 in selection mode).
- Voids an eligible existing period (Cmd06): header and monthly details marked void with
  a void audit; the entitlement balance row is DELETED.

There is no update path for existing records -- fields are protected and corrections
require void + recreate.

Program header: "Teacher Leave Entitlement Mtd (Day) -EDU", written by Janice Tay,
30 Apr 2019. Logged amendments: "141220 TAYLH Skip check 'CC' & 'LA'" and "060821
TAYLH Do not allow multi rec for same month".

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC858.RPG | RPG OPM (fixed format) | 932 | 01_SOURCE_FILE\STC858_Teacher_Leave_Entitlement_Maintenance_Day\ |
| STC858FM.DSPF | DDS display file (SCRN1, SCRN2) | 161 | 01_SOURCE_FILE\STC858_Teacher_Leave_Entitlement_Maintenance_Day\ |
| (no CLP) | -- | -- | No controller member staged; direct call from the menu |

Reference sources read for interface/availability: STC501.rpg, STC770 (module folder),
SST508.rpg, SGM525.rpg, TBLF04.rpg, EDUUSR.pf, MENUPRF.pf, MENUCTL.pf, STCLVT.pf,
STCMST.pf, and the date utilities (DAT505/DAT506/DAT507/DAT508/DATCHG/DAT512/DATE02/
DATE06) in 01_SOURCE_FILE\_SUBPROGRAMS\. STC841 (leave type search) was NOT found in
staging.

### 1.2 Scope

In scope: the two screens of STC858FM, the entitlement period header / monthly detail /
entitlement balance data model, the save/approve/void logic, and the call interfaces of
the programs STC858 invokes. Out of scope: the internal behaviour of the callee
programs (documented only at interface level), the leave application family that
consumes these entitlements, and the physical file definitions of STCMLH / STCMLD /
STCETL / STCMLDL1 (not staged).

---

## 2. Program Overview

### 2.1 STC858.RPG (932 lines, OPM RPG, fixed format)

Single-program interactive maintenance program. Sections:

- **H-specs:** program identification (STC858, Janice Tay, 30 Apr 2019, "Teacher Leave
  Entitlement Mtd (Day) -EDU") and a two-entry change log (141220 skip CC/LA checks;
  060821 no multi-record per same month).
- **F-specs:** WORKSTN STC858FM; DISK files MENUCTL, MENUPRF (keyed), EDUUSR (keyed),
  STCMLDL1 (keyed, record format RSTCMLD with a rename keyword), STCLVT (keyed),
  STCMST (keyed), STCMLH (updated), STCETL (updated), STCMLD (updated).
- **I-specs:** job data (job name, user id), a YMD date work structure.
- **C-specs:** five key lists (detail-key, three header-key variants, active-leave-type
  key), mainline (start-up, SCRN1 exchange, command handling, validation, GETREC, SCR02
  exchange, command handling, save/void), and four subroutines: RTRNAM (teacher name),
  GETDAY (inclusive day count), CRTMLD (monthly detail generation), INTDAT (field
  initialisation).
- **Message table:** 16 error messages appended at the end of the staged member.

Note: the staged member contains NO data-definition (D-spec) section -- the ERR message
array, the command-key indicators (KA..KI) and the working fields are referenced but not
defined in the staged text, and change stamps (22097C, 26078C, 06081C, 14120C) are
embedded in the left margin. The member as staged is not the exact compile source (see
Section 23).

### 2.2 STC858FM.DSPF (161 lines, two record formats)

- **SCRN1** ('STC858-1'): key-entry screen. Teacher# (numeric, input), teacher name
  (output), Leave Type (2-char, input, highlighted/underlined), leave type description
  (output), Leave Start From (date, input, '  /  /    ' edit), error line (red, row 20),
  screen header from the system control file, date display. Function keys CF01/02/03/04/
  07/09 with the footer prompt set: Cmd01 Return, Cmd02 Leave Type, Cmd03 Search
  Teacher, Cmd04 Search Leave Entitlement, Cmd07 Accept, Cmd09 Add Rec. Highlight
  indicators: 21 (teacher), 22 (start date), 24 (leave type).
- **SCRN2** ('STC858-2'): detail/maintenance screen. Status description (output, pink,
  row 4), teacher number/name, leave type + description, Leave Start From, Until (end
  date, input), No. Of Days (3-digit numeric, input), error line. CF01 always; CF02/
  CF03/CF07 only under the new-record indicator (51); CF06 (Void) only under the
  existing-record (N51) + void-allowed (62) indicators. Existing-record mode protects
  all data fields. Highlight indicators: 21 (teacher), 22 (start date), 23 (end date),
  24 (leave type), 25 (day count).

### 2.3 Controller

None. No CLP member exists for this program; it is called directly from the menu/job
(documented per the batch instruction section 5: "No CLP wrapper -- called directly from
the menu/job; authorisation enforced by the calling menu and IBM i object authority.").

---

## 3. Functional Specification

### 3.1 Start-up

1. Chain the system control file (position 1) for the screen header text.
2. Retrieve the screen date with century (DAT508) into the date display field; derive
   the internal system date (YMD) via DAT507 (DMY -> YMD).
3. Chain the menu user profile by the job user id: the profile's user number becomes the
   audit user number (zero when no profile exists).
4. Chain the education user file by that user number: when found, the EDU flag (internal
   indicator 68) is set.
5. Initialise all working fields and record areas (INTDAT subroutine); derive the
   current date (YMD) used in audit stamps and the teacher-active test.

### 3.2 Key-Entry Screen (SCRN1)

Commands:

- **Cmd01 (Return):** end the program.
- **Cmd02 (Leave Type):** open the leave type search (STC841). When a code is returned,
  it fills the Leave Type field; the program chains the active leave type master and,
  when found, displays the description; an unknown code leaves the description blank and
  falls through to validation (which rejects it). Redisplays SCRN1.
- **Cmd03 (Search Teacher):** open the common teacher search (STC501). When a teacher
  number is returned, the program resolves the 40-character display name (SST508 over
  the three teacher-master name parts) and falls through to validation.
- **Cmd04 (Search Leave Entitlement):** call the entitlement enquiry (STC770) directly
  in selection mode (teacher number in/out, entitlement start Yr/Mth out, leave type
  in/out). When a teacher number is returned, the program scans that teacher's
  entitlement headers (SETLL/READE by teacher + leave type) and picks the record whose
  period (start Yr/Mth to end Yr/Mth) contains the returned start Yr/Mth; that record's
  start date is converted for display and loaded, then validation continues. When no
  record matches, the start date stays zero and validation reports the missing keys.
- **Cmd09 (Add Rec):** clear the day count and stored-entitlement working values, set
  new-record mode (internal indicator 51) and the void-allowed flag (62), clear the
  record area (INTDAT), and go directly to the detail screen (SCR02).
- **Cmd07 (Accept) / Enter:** run the key validation block (Section 6). When the keys
  are valid and Cmd07 was pressed, the program chains the entitlement period header by
  the exact teacher + leave type + start date: when no record exists, "Leave entitlement
  record does not exist." (error 8); when one exists, the GETREC block loads it
  (Section 3.4). When Cmd07 was NOT pressed (plain Enter), the screen redisplays with
  any validation messages.

### 3.3 Key Validation Block (runs on every SCRN1/SCRN2 return)

1. **Leave type:** blank -> error 11. Chain the active leave type master (type + status
   'A'): not found -> error 12. Found but status not 'A' (SCRN1 path) -> error 12. Unit
   of measure must be 'D' AND authorised user group must be 'E' AND the running user must
   carry the EDU flag -> otherwise error 13 ("You are not authorised to access/approve
   this leave type."). The description fills from the master.
2. **Teacher:** zero -> error 3. Chain the teacher master: not found -> error 1. Quit
   date non-zero and on or before today -> error 2 ("Teacher is no longer ACTIVE.").
   Resolve the display name (RTRNAM subroutine).
3. **Start date:** zero -> error 5. Date-format check (SGM525): fail -> error 6.
   Year-range check (DAT506): its own error text. Convert DMY -> YMD (DAT507); derive
   the start year/month (divide by 100).

### 3.4 Load Existing Record (GETREC)

Chain the header by teacher + leave type + start date. When found:

- Resolve the status code to a description via the code table ('SMLSTS') and display it
  at the top of SCRN2.
- Load the record's start date, end date (converted for display), start/end year/months,
  unit of measure, day count (entitled days) and stored entitlement into the screen and
  working fields.
- Set the void-allowed flag (internal 62) when: (start date >= today AND status not
  'V') OR status = 'W'; AND the entitlement balance row exists for the
  teacher/leave-type/start-month; AND its entitlement equals its balance.
- Display SCRN2 in existing-record mode (fields protected).

### 3.5 Detail Screen (SCRN2)

- **Cmd01:** re-initialise (INTDAT + current date + user resolution) and return to
  SCRN1.
- **Cmd02 / Cmd03 (new-record mode only):** leave type search / teacher search as on
  SCRN1, then redisplay SCRN2.
- **Cmd06 (Void, existing + void-allowed only):** re-check the void condition (start
  date >= today and not void, or status 'W'); set the header status 'V' with the void
  audit (user/date/time); read the monthly detail records under the same teacher +
  leave type + start date key and mark each 'V' with the void audit; DELETE the
  entitlement balance row for teacher/leave-type/start-month; return to SCRN1.
- **Cmd07 (Accept):** run the SCRN2 validation block (Section 6), then:
  - **New record:** write the header (status 'W', full creation/update audit = running
    user; write error 86 -> indefinite RETRY loop); set the internal save flag (61).
    When the save flag is set: chain the entitlement balance row -- when absent, create
    it (teacher, type, start/end Yr/Mth, unit D, entitlement = balance = day count,
    pending/utilised/carried/adjustment/pre-allocated/from/to/threshold all zero,
    creation + update audit); run the monthly-detail generator (CRTMLD); re-chain the
    header and update it to status 'A' with the approval audit (approver = running
    user); return to SCRN1.
  - **Existing record:** the validation block re-runs (dates, same-month guard,
    overlap); there is no write path -- the program reaches its end tag and terminates.
    For non-CC/LA types the same-month guard is expected to reject the record by its
    own existing monthly detail (based on code analysis; the unstaged logical's key
    ordering is Unable to determine from source code).

### 3.6 SCRN2 Validation Block (new or loaded record)

1. Leave type re-validation (as SCRN1, minus the explicit status 'A' test on the
   new-record path): blank -> 11, not found -> 12, not day/E/EDU -> 13.
2. Teacher re-validation: zero -> 3, not found -> 1, quit date passed -> 2.
3. Start date: zero -> 5; format -> 6; year range -> DAT506 text; convert; derive
   year/month.
4. End date: zero -> 7; format -> 6 (reused message); year range -> DAT506 text;
   convert; derive year/month. Start date after end date -> error 9 (both date fields
   highlighted).
5. Same-month detail guard (060821 change): chain the monthly detail (via STCMLDL1) by
   teacher + leave type + start date. When a record is found and the leave type is
   neither 'CC' nor 'LA' -> error 16 ("Leave entitlement for the same month exist.").
6. Overlap scan: read forward through the teacher's headers (SETLL/READE by teacher
   number). Skip CC/LA records (141220 change); skip the record being edited (same
   start and end year/month, edit mode); skip void records. If the new start date lies
   inside an existing record's period OR the new end date lies inside one -> error 10
   ("Leave entitlement created overlapping with other rec.").
7. Day count: when the day count is zero OR the stored entitlement is zero (new-record
   path), recalculate the inclusive calendar day count between start and end (GETDAY
   subroutine: format conversions + DATE02 difference + 1) and set the working
   entitlement to it. Then: day count zero -> error 14; day count greater than the
   stored entitlement -> error 15.
8. Loaded-record existence (edit path): the header must still exist for the loaded keys
   -> otherwise error 8. New-record existence (add path): no header may exist for the
   exact keys -> otherwise error 4.

### 3.7 Monthly Detail Generator (CRTMLD subroutine)

Loops month by month from the period's start month to its end month:

- First month: detail start = the actual period start date, detail days = the full day
  count; later months: detail start = first of the month, detail days = 0.
- Detail end = the first day of the next month, capped at the period end date on the
  final month.
- Year/month derived from the month counter (month > 12 rolls the year).
- Pay attributes (pay-class commission, deduct teacher pay, paid reliever) copied from
  the leave type master record; status 'A'; update audit = running user.
- One detail record written per month.

Note: within this subroutine two date-utility call blocks (DAT512/DATE06) compute values
into working fields that are never referenced afterwards; the detail end-date logic uses
the month counter directly (see Section 23.4).

### 3.8 Day Count Subroutine (GETDAY)

Converts the start and end dates to month-day-year 6-digit form (DAT507, DAT505,
DATCHG), calls the date-arithmetic utility (DATE02) for the difference, and adds 1 --
an inclusive calendar-day count between the two dates.

### 3.9 Teacher Name Subroutine (RTRNAM)

Calls SST508 with the three teacher-master name parts; the returned 40-character string
becomes the display name.

### 3.10 Initialise Subroutine (INTDAT)

Zeroes/blanks all working fields, screen record areas and audit fields for a fresh
record cycle.

---

## 4. Logical Application Structure

```
STC858 (single OPM RPG program, direct call from menu -- no CLP)
 |
 +-- Start-up: header text, dates, user number (MENUPRF), EDU flag (EDUUSR)
 +-- SCRN1 loop: command dispatch -> validation -> GETREC -> SCRN2 loop
 +-- SCRN2 loop: new-record save (header W -> balance row -> monthly details
 |               -> header A) | void (header V + details V + balance DELETE)
 +-- Subroutines: RTRNAM (name), GETDAY (day count), CRTMLD (monthly details),
                 INTDAT (initialisation)
```

The program is fully self-contained: one display file, nine database files (three
updated), and fourteen callee programs/utilities, all invoked by CALL with parameters.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Start-up resolves the header text, the screen/system dates, the audit user number
   and the EDU flag.
2. SCRN1 collects the keys (teacher, leave type, start date) through typed entry or the
   Cmd02/Cmd03/Cmd04 searches.
3. Every screen return runs the key validation; Cmd07 with valid keys loads an existing
   header (GETREC) or, via Cmd09, starts a new-record cycle on SCRN2.
4. SCRN2 Cmd07 on a new record validates dates/day count/overlap/same-month, then
   writes the header (W), creates the balance row if absent, generates the monthly
   details, and approves the header (A).
5. SCRN2 Cmd06 on an eligible existing record voids the header and monthly details and
   deletes the balance row.
6. SCRN2 Cmd07 on an existing record re-validates only and ends the program (no update
   path).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start - called directly from the menu] --> B[Read system control header and screen date]
    B --> C[Resolve user number from menu user profile and set EDU flag from education user file]
    C --> D[Display key entry screen SCRN1]
    D --> E{User action}
    E -->|Cmd02 Leave Type| F[Open leave type search STC841 and fill description]
    E -->|Cmd03 Search Teacher| G[Open common teacher search STC501 and fill name]
    E -->|Cmd04 Search Leave Entitlement| H[Open entitlement enquiry STC770 and load matching period start date]
    E -->|Cmd09 Add Rec| I[Clear fields, set new-record mode, go to detail screen SCRN2]
    E -->|Cmd07 Accept| J[Validate teacher, leave type, start date]
    F --> D
    G --> D
    H --> J
    J -->|Keys complete and valid| K[Load existing entitlement header if one matches exactly]
    K --> L[Display detail screen SCRN2]
    I --> L
    L --> M{User action on SCRN2}
    M -->|Cmd01| N[Re-initialise and return to key entry screen]
    M -->|Cmd07 on new record| O[Validate dates and day count]
    O --> P[Write header status W, create entitlement balance row, generate monthly details, approve header status A]
    P --> D
    M -->|Cmd06 Void on eligible existing record| Q[Set header and monthly details void, delete entitlement balance row]
    Q --> D
    M -->|Cmd07 on existing record| R[Re-validation only - no update path in source, program ends]
```

**Figure 1:** STC858 Teacher Leave Entitlement Maintenance Day -- main process flow.

---

## 6. Decision Logic

| Decision Point | Condition | True Path | False Path |
|---|---|---|---|
| Leave type accepted | Unit = D AND authorised group = E AND EDU flag | Continue | Error 13, redisplay |
| Leave type active | Found in master with status 'A' | Continue | Error 12, redisplay |
| Teacher active | Found in master AND (quit date = 0 OR quit date > today) | Continue | Error 1 / Error 2, redisplay |
| Start date valid | Not zero AND SGM525 format OK AND DAT506 year range OK | Convert, derive YM | Error 5 / 6 / DAT506 text |
| End date valid (validation path) | Not zero AND format OK AND year range OK AND start <= end | Continue | Error 7 / 6 / 9 |
| Same-month guard | Monthly detail found for teacher + type + start date AND type not CC/LA | Error 16 | Continue |
| Overlap scan | New start or new end inside an existing non-void, non-self, non-CC/LA period | Error 10 | Continue |
| Day count | Calculated count zero -> error 14; count > stored entitlement -> error 15 | Continue | Errors, redisplay |
| Void eligibility | (start >= today AND status not V) OR status = W; plus (GETREC path) balance entitlement = balance | Cmd06 offered and void proceeds | Cmd06 hidden; internal re-check blocks |
| New-record save | Validation passed | Header W -> balance row -> details -> header A -> SCRN1 | Errors, redisplay SCRN2 |
| Existing-record Cmd07 | No write path | Re-validate, reach end, terminate | -- |

---

## 7. State Transitions

The entitlement period header (STCMLH) status field:

| From | To | Trigger | Audit |
|---|---|---|---|
| (none) | W (waiting) | Cmd07 accept on a new record (immediate write) | Creation + update stamps |
| W | A (approved) | Same save step, immediately after detail generation | Approval stamp (approver = saving user) |
| A or W | V (void) | Cmd06 on an eligible record (start >= today and not void, or status W) | Void stamp |

Monthly details (STCMLD): created with status A on save; updated to V on void.
Entitlement balance (STCETL): created on save (entitlement = balance = day count, all
counters zero); DELETED on void.

There is no transition back from V, and no in-place edit of A records.

---

## 8. Business Rules

(Embedded in full from the Business Rules Wiki -- `STC858-Business-Rules-Wiki.md`.)

### BR-001: No CLP Wrapper -- Direct Call, No In-Program Authorisation Gate

The module has no CLP controller. It is called directly from the menu/job and performs
no authorisation-program call of its own. Entry is governed by the calling menu and IBM
i object authority. The program reads the menu user profile for the running job user
(user number defaults to zero when no profile exists) and uses it for all audit stamps.
*Source: STC858.RPG lines 78-84, 99-101.*

### BR-002: Day-Based Leave Types Are Restricted to EDU-Authorised Users

A leave type is accepted only when its unit of measure is "D" (Days), its authorised
user group is "E", and the running user exists in the education-user file (EDU flag set
at start-up). Otherwise: "You are not authorised to access/approve this leave type."
*Source: STC858.RPG lines 82-84, 210-218, 430-438; STCLVT.pf.*

### BR-003: Leave Type Must Exist and Be Active

Blank -> error 11; not found or not active (status "A") -> error 12. Cmd02 search fills
the description; an unknown code leaves it blank and is rejected by validation.
*Source: STC858.RPG lines 114-127, 190-220, 416-440.*

### BR-004: Teacher Must Exist and Be Active

Zero -> error 3; not in master -> error 1; quit date non-zero and on or before today ->
error 2. Display name resolved by SST508 concatenation of the three name parts.
*Source: STC858.RPG lines 224-245, 442-465, 727-735.*

### BR-005: Start Date Is Mandatory and Must Be a Valid Date

Blank -> error 5; format check (SGM525) -> error 6; year-range check (DAT506); converted
to internal form and year/month derived.
*Source: STC858.RPG lines 247-282, 473-508.*

### BR-006: End Date Is Mandatory (Validation Path) and Must Not Precede the Start Date

Blank -> error 7; format -> error 6; year range -> DAT506 text; start after end ->
error 9 (both fields highlighted). The SCRN1 pre-validation block checks only the start
date.
*Source: STC858.RPG lines 468-550.*

### BR-007: New Periods Must Not Overlap an Existing Non-Void Entitlement

The program scans the teacher's headers: skips CC/LA, skips the record being edited
(same start/end YM, edit mode), skips void. If the new start or new end falls inside an
existing record's period -> error 10. A new period that completely contains an existing
record is NOT detected (based on code analysis).
*Source: STC858.RPG lines 565-599.*

### BR-008: Only One Entitlement Per Teacher, Leave Type and Month (Except CC/LA)

Per the 060821 amendment: if a monthly detail exists for the same teacher + leave type +
start date -> error 16; CC and LA exempt per the 141220 amendment. The logical's exact
key ordering is Unable to determine from source code (not staged).
*Source: STC858.RPG lines 552-563, 15-16, header change log lines 8-9.*

### BR-009: Number of Days Is Auto-Calculated; It Cannot Be Zero or Exceed the Entitlement

On add the day count is always recalculated as the inclusive calendar-day count
(GETDAY: conversions + DATE02 + 1), overwriting typed input. Zero -> error 14; greater
than the stored entitlement -> error 15. The field is protected on existing records.
*Source: STC858.RPG lines 601-622, 739-797; STC858FM.DSPF SCRN2 lines 146-150.*

### BR-010: New Records Are Saved Immediately with an Approve Stamp

Cmd07 on a new record: write header (status 'W', creation/update audit; write error 86
-> indefinite RETRY); create the entitlement balance row if absent (entitlement =
balance = day count, counters zero, full audit); generate one monthly detail per
calendar month (first month carries the actual start date and full day count; later
months start on the first with zero days; capped at the period end; pay attributes from
the leave type; status 'A'); re-chain the header and update to status 'A' with the
approval stamp (approver = running user); return to SCRN1.
*Source: STC858.RPG lines 649-720, 801-875.*

### BR-011: Void Is Limited to Records Starting Today or Later, or Waiting for Approval

Cmd06 offered only when (start >= today AND status not 'V') OR status = 'W' (plus, on
the GETREC path, the balance row's entitlement equals its balance). Void sets header and
monthly details to 'V' with the void audit and DELETES the entitlement balance row,
then returns to SCRN1. The detail selection extent is Unable to determine from source
code (files not staged).
*Source: STC858.RPG lines 378-409, 324-335.*

### BR-012: Existing Records Cannot Be Edited In Place

Existing-record mode protects all data fields; only Cmd01 and (when eligible) Cmd06 are
active. Cmd07 on an existing record re-validates then ends the program -- no update path
exists in the source. For non-CC/LA types the same-month guard is expected to reject
the loaded record by its own detail (based on code analysis).
*Source: STC858FM.DSPF SCRN2 lines 111-161; STC858.RPG lines 470-471, 650, 680, 722-723.*

### BR-013: Cmd04 Locates an Entitlement Through the Entitlement Enquiry

Cmd04 calls STC770 directly (zero teacher number puts it in selection mode). The
returned teacher number, start YM and leave type drive a header scan for the teacher +
type whose period contains the start YM; that record's start date loads and validation
continues. No match -> start date stays zero -> validation reports missing keys.
*Source: STC858.RPG lines 143-176.*

### BR-014: The Loaded Record's Status Is Shown as a Description

The status code is converted via the code table ('SMLSTS') and displayed at the top of
SCRN2; the record's dates, year/months, day count and stored entitlement load into the
screen fields.
*Source: STC858.RPG lines 293-336.*

### BR-015: All Writes Carry a Full Audit Trail

Every write stamps the running user's number (from the menu user profile; 0 when no
profile), the current date and time: creation on insert, update on every update,
approval and void stamps on the header; update and void stamps on the monthly details;
creation/update stamps on the balance row.
*Source: STC858.RPG lines 648-671, 707-716, 386-399, 695-700, 864-867.*

---

## 9. User Stories

(Embedded in full from the User Stories document -- `STC858-User-Stories.md`.)

### US-001 | Add a New Day-Based Leave Entitlement for a Teacher

**As an** education department administration user, **I want to** start a new
entitlement from the key-entry screen with Cmd09, **so that** a teacher receives a new
day-based leave entitlement for a date period.

Acceptance criteria: Cmd09 clears fields, sets new-record mode and shows SCRN2 with
editable keys; Cmd07 validates, writes the header, creates the balance row (entitlement
= balance = day count, counters zero), generates monthly details and stamps approval;
success returns to SCRN1; duplicate exact keys -> "Leave entitlement record exist,
please check."; duplicate same-month detail (non-CC/LA) -> "Leave entitlement for the
same month exist."

### US-002 | Find the Teacher and Leave Type Through the Shared Searches

**As an** education department administration user, **I want to** pick the teacher
(Cmd03, STC501) and the leave type (Cmd02, STC841), **so that** I do not memorise
numbers or codes.

Acceptance criteria: Cmd03 returns number + 40-char concatenated name; Cmd02 returns a
code and fills its description (blank + rejection for unknown/inactive codes); the same
searches work on SCRN2 while adding; STC841 internals are Unable to determine from
source code (not staged).

### US-003 | Rely on Automatic Day-Count Calculation and Period Validation

**As an** education department administration user, **I want** the system to calculate
the day count and reject invalid periods, **so that** records stay consistent.

Acceptance criteria: day count always recalculated inclusively on add (typed input
overwritten); zero -> error 14; blank/invalid start -> errors 5/6; blank end -> error 7;
start > end -> error 9; overlap (start or end inside an existing non-void period) ->
error 10; containment case not detected (known gap).

### US-004 | Locate an Existing Entitlement Through the Entitlement Enquiry

**As an** education department administration user, **I want to** press Cmd04 and pick
an entitlement in the enquiry, **so that** I jump straight to the matching period.

Acceptance criteria: STC770 opens in selection mode (called with zero teacher number);
the returned teacher/start YM/type load the containing header's start date; no match ->
start date blank -> validation reports missing keys.

### US-005 | Load an Existing Entitlement Record for Display and Audit Viewing

**As an** education department administration user, **I want to** enter exact keys and
press Cmd07 on SCRN1, **so that** I can view the full existing record.

Acceptance criteria: exact-key match loads SCRN2 with protected fields and the status
description at row 4; no match -> error 8; Cmd07 on a loaded record re-validates only
and ends the program (no update path); Cmd06 appears only for eligible records.

### US-006 | Void an Entitlement Record

**As an** education department administration user, **I want to** void an entitlement
period, **so that** it no longer counts while the audit history remains.

Acceptance criteria: Cmd06 shown only for eligible records; void stamps header and
monthly details 'V' and deletes the balance row; then returns to SCRN1; the exact
detail selection extent is Unable to determine from source code.

### US-007 | Keep a Full Audit Trail and Respect the EDU Scope

**As an** operations auditor, **I want** every write stamped with the acting user and
non-EDU users refused day-based leave types, **so that** data is traceable and access
scoped.

Acceptance criteria: writes without a user profile stamp user number 0; creation/update/
approval/void stamps on the header, update/void on details, creation/update on the
balance row; non-EDU user or non-day/non-E leave type -> error 13.

---

## 9A. Embedded ERD (Business View)

Full ERD content embedded from `STC858-ERD.md`.

> **Module:** Teacher Leave Entitlement Maintenance Day (no CLP / STC858)
> **Physical Files:** STCMLH, STCMLD (via logical STCMLDL1), STCETL, STCMST, STCLVT, EDUUSR, MENUPRF, MENUCTL

### Entity Overview

The STC858 module maintains one **Entitlement Period Header** per teacher leave period
and generates two dependent structures for it: one **Monthly Entitlement Detail** row
per calendar month of the period, and one **Entitlement Balance Summary** row per
teacher/leave-type/start-month. Reference data comes from the teacher master, the leave
type master, the education user file and the menu user profile.

| Entity (Business Name) | Physical File | Key (as far as determined) | Role in this module |
|---|---|---|---|
| Entitlement Period Header | STCMLH | Teacher Number + Leave Type + Start Date (as used by the program's chains) | Central entity: write, approve, scan for overlaps, void |
| Monthly Entitlement Detail | STCMLD (accessed via logical STCMLDL1) | Not staged; chained on Teacher + Leave Type + Start Date as used | Generated per calendar month on save; voided with the header |
| Entitlement Balance Summary | STCETL | Teacher Number + Leave Type + Start Yr/Mth (as used) | Created on save (entitlement = balance = day count); DELETED on void |
| Teacher Master | STCMST | Teacher Number (unique) | Validation (exists/active) and display name |
| Leave Type Master | STCLVT | Leave Type + Status | Validation (day unit, EDU-authorised group), description, pay attributes copied to details |
| Education User | EDUUSR | User Number (unique) | EDU flag for the running user (authorisation scope check) |
| Menu User Profile | MENUPRF | User Profile (unique) | Staff/user number for all audit stamps (0 when no profile) |
| System Control | MENUCTL | Positional (chain on 1) | Screen header text; read-only |

> **Scope note:** The leave applications that consume these entitlements are worked on
> by other modules (teacher leave application family) and are not accessed by STC858.
> The Entitlement Balance Summary is shared with the Teacher Leave Entitlement Enquiry
> module (STC770).

---

### ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names only. The
> physical file names appear in the Entity Overview table and the Entity Definitions
> headings, not in the diagram.

---

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ ENTITLEMENT_PERIOD_HEADER : "each teacher holds entitlement periods per leave type"
    LEAVE_TYPE_MASTER ||--o{ ENTITLEMENT_PERIOD_HEADER : "each period carries a leave type code"
    ENTITLEMENT_PERIOD_HEADER ||--o{ MONTHLY_ENTITLEMENT_DETAIL : "one detail row per calendar month of the period"
    LEAVE_TYPE_MASTER ||--o{ MONTHLY_ENTITLEMENT_DETAIL : "pay attributes copied from the leave type"
    ENTITLEMENT_PERIOD_HEADER ||--o| ENTITLEMENT_BALANCE_SUMMARY : "one balance row per teacher leave type and start month"
    EDUCATION_USER }o--o| ENTITLEMENT_PERIOD_HEADER : "EDU users may process day based entitlements"
    MENU_USER_PROFILE ||--o{ ENTITLEMENT_PERIOD_HEADER : "user number stamped on creation update approval and void"
    ENTITLEMENT_PERIOD_HEADER {
        numeric TeacherNumber FK
        string LeaveType FK
        numeric StartDate
        numeric EndDate
        string UnitOfMeasure
        numeric NoOfDaysEntitled
        string Status
        numeric CreatedBy
        numeric UpdatedBy
        numeric ApprovedBy
        numeric VoidedBy
    }
    MONTHLY_ENTITLEMENT_DETAIL {
        numeric StartDate
        numeric EndDate
        numeric YearMonth
        numeric NoOfDays
        string PayClassCommission
        string DeductTeacherPay
        string PaidReliever
        string Status
        numeric UpdatedBy
    }
    ENTITLEMENT_BALANCE_SUMMARY {
        numeric TeacherNumber FK
        string LeaveType FK
        numeric StartYrMth
        numeric EndYrMth
        string UnitOfMeasure
        numeric Entitlement
        numeric Balance
        numeric Utilised
        numeric Pending
        numeric CarriedForward
        numeric Adjustment
        numeric PreAllocated
        numeric CreatedBy
        numeric UpdatedBy
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleOrLastName
        string LastOrMaidenName
        numeric QuitDate
    }
    LEAVE_TYPE_MASTER {
        string LeaveType PK
        string Status PK
        string Description
        string UnitOfMeasure
        string AuthorisedUserGroup
        string PayClassCommission
        string DeductTeacherPay
        string PaidReliever
    }
    EDUCATION_USER {
        numeric UserNumber PK
        string UserName
    }
    MENU_USER_PROFILE {
        string UserProfile PK
        numeric UserNumber
    }
```

**Figure 4:** STC858 -- Entity Relationship Diagram (business-term entity names).

> **Rendering note:** System Control (MENUCTL) is a start-up/header lookup with no
> meaningful business relationship to the entities above; it is documented in the
> Entity Overview and Definitions but is not drawn.

---

### Entity Definitions

Field tables below are based on the fields referenced by STC858 (RPG and DSPF) and the
staged physical file sources where available. STCMLH, STCMLD, STCETL and STCMLDL1 are
NOT staged; their fields are documented from program usage only.

---

### 9A.1 Entitlement Period Header (STCMLH)

**Purpose:** One record per teacher day-based leave entitlement period, with status and
full audit. Central entity of this module.
Source: NOT staged (physical file source not found); fields documented from usage in
STC858.RPG (SMLTC#, SMLLVT, SMLSDT, SMLEDT, SMLUOM, SMLENT, SMLSTS, SMLCID/SMLCDT/
SMLCTI, SMLUID/SMLUDT/SMLUTI, SMLAID/SMLADT/SMLATI, SMLVID/SMLVDT/SMLVTI).

| Business Field Name | Physical Field (as used) | Type (as used) | Key | Notes |
|---|---|---|---|---|
| Teacher Number | SMLTC# | Numeric 5,0 | Access path 1 (chain/scan) | The teacher |
| Leave Type | SMLLVT | Character 2 | Access path 2 | CC and LA exempt from same-month and overlap-related checks |
| Start Date | SMLSDT | Numeric 8,0 | Access path 3 (exact chain); year/month derived /100 | Period start |
| End Date | SMLEDT | Numeric 8,0 | -- | Period end |
| Unit of Measure | SMLUOM | Character | -- | D (days) copied from the leave type |
| No. Of Days Entitled | SMLENT | Numeric | -- | Day count (auto-calculated on add) |
| Status | SMLSTS | Character 1 | -- | W = waiting, A = approved, V = void |
| Created Date/Time/By | SMLCDT/SMLCTI/SMLCID | 8,0 / 6,0 / 5,0 | -- | Creation audit |
| Updated Date/Time/By | SMLUDT/SMLUTI/SMLUID | 8,0 / 6,0 / 5,0 | -- | Update audit |
| Approved Date/Time/By | SMLADT/SMLATI/SMLAID | 8,0 / 6,0 / 5,0 | -- | Approval audit (set to the saving user on save) |
| Void Date/Time/By | SMLVDT/SMLVTI/SMLVID | 8,0 / 6,0 / 5,0 | -- | Void audit |

---

### 9A.2 Monthly Entitlement Detail (STCMLD, via logical STCMLDL1)

**Purpose:** One row per calendar month an entitlement period spans. Generated on save;
voided (status V) when the period is voided.
Source: NOT staged (physical and logical sources not found; the F-spec applies a rename
keyword); fields documented from usage in the CRTMLD subroutine and the void loop of
STC858.RPG (SMDSDT, SMDEDT, SMDYMN, SMDDAY, SMDCPY, SMDDPY, SMDPAY, SMDSTS, SMDUID,
SMDUDT, SMDUTI).

| Business Field Name | Physical Field (as used) | Type (as used) | Key | Notes |
|---|---|---|---|---|
| Start Date | SMDSDT | Numeric 8,0 | Chained on Teacher + Leave Type + Start Date (as used) | First month: actual period start; later months: first of the month |
| End Date | SMDEDT | Numeric 8,0 | -- | Capped at the period end date |
| Year/Month | SMDYMN | Numeric 6,0 | -- | Derived from the detail end date |
| No. Of Days | SMDDAY | Numeric | -- | Full entitlement on the first month, zero thereafter |
| Pay-Class Commission | SMDCPY | Character 1 | -- | Copied from the leave type master |
| Deduct Teacher Pay | SMDDPY | Character 1 | -- | Copied from the leave type master |
| Paid Reliever | SMDPAY | Character 1 | -- | Copied from the leave type master |
| Status | SMDSTS | Character 1 | -- | A on creation, V when voided |
| Updated Date/Time/By | SMDUDT/SMDUTI/SMDUID | 8,0 / 6,0 / 5,0 | -- | Update and void audit |

---

### 9A.3 Entitlement Balance Summary (STCETL)

**Purpose:** One balance row per teacher / leave type / entitlement start month, shared
with the Teacher Leave Entitlement Enquiry (STC770). Created on save with entitlement =
balance = the day count and all counters zero; DELETED when the period is voided.
Source: NOT staged; fields documented from usage in the WRTETL block of STC858.RPG
(see also the STC770 module documentation for the same file).

| Business Field Name | Physical Field (as used) | Type (as used) | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STENUM | Numeric 5,0 | Access path (chain with type + YM) | The teacher |
| Leave Type | STELTY | Character 2 | Access path | Exact-match key |
| Entitlement Start Yr/Mth | STESYM | Numeric 6,0 | Access path | From the period start date |
| Entitlement End Yr/Mth | STEEYM | Numeric 6,0 | -- | From the period end date |
| Unit of Measure | STEUOM | Character | -- | D |
| Entitlement | STEENT | Numeric | -- | Set to the day count at creation |
| Balance | STEBAL | Numeric | -- | Set to the day count at creation |
| Pending | STEPST | Numeric | -- | Zeroed at creation |
| Utilised | STEUTL | Numeric | -- | Zeroed at creation |
| Carried Forward | STECFD | Numeric | -- | Zeroed at creation |
| Adjustment | STEADJ | Numeric | -- | Zeroed at creation |
| Pre-allocated | STEADD | Numeric | -- | Zeroed at creation |
| Start From / To / Threshold | STESFR/STEETO/STETHR | Numeric | -- | Zeroed at creation |
| Created Date/Time/By | STECDT/STECTI/STECBY | 8,0 / 6,0 / 5,0 | -- | Creation audit |
| Updated Date/Time/By | STELUD/STELUT/STELUB | 8,0 / 6,0 / 5,0 | -- | Update audit |

---

### 9A.4 Teacher Master (STCMST)

**Purpose:** The teacher register. Chained for existence/activity validation and name
resolution.
Source: staged physical file `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`
(record text "Teacher Master File", key STCNUM, UNIQUE).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK (UNIQUE) | Chain key |
| First Name (Surname) | STFNAM | Character 12 | -- | Name part 1 (SST508) |
| Middle or Last Name | STLNAM | Character 16 | -- | Name part 2 (SST508) |
| Last or Maiden Name | STONAM | Character 16 | -- | Name part 3 (SST508) |
| Quit Date | STQDAT | Numeric 8,0 | -- | Zero or after today = active |

---

### 9A.5 Leave Type Master (STCLVT)

**Purpose:** Leave types with description, unit of measure, authorised user group and
payroll attributes. Read for validation and to copy pay attributes onto the monthly
details.
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf` (record text
"Teacher Leave Type Master", key SLVLTY + SLVSTS).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Leave Type | SLVLTY | Character 2 | PK (1st) | The leave type code |
| Status | SLVSTS | Character 1 | PK (2nd) | "A" = active (required) |
| Description | SLVDSC | Character 35 | -- | Shown next to the code |
| Unit of Measure | SLVUOM | Character 1 | -- | D = Days (required here), H = Hours |
| Pay-Class Commission | SLVCPY | Character 1 | -- | Copied to monthly details |
| Deduct Teacher Pay | SLVDPY | Character 1 | -- | Copied to monthly details |
| Paid Reliever | SLVRPY | Character 1 | -- | Copied to monthly details |
| Authorised User Group | SLVAUG | Character 1 | -- | "E" required for this EDU module |

---

### 9A.6 Education User (EDUUSR)

**Purpose:** Flags whether the running job user is an education user (sets the EDU flag
used by the day-based leave type authorisation check).
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\EDUUSR.pf` (record text
"Education Users", key EDUNUM, UNIQUE).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | EDUNUM | Numeric 5,0 | PK (UNIQUE) | Chained by the staff number from the menu user profile |
| User Name | EDUNAM | Character 30 | -- | Not displayed by this module |

---

### 9A.7 Menu User Profile (MENUPRF)

**Purpose:** Resolves the running job user's staff/user number for all audit stamps
(zero when no profile exists).
Source: staged physical file `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (key MENPRF,
UNIQUE).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK (UNIQUE) | Chained by the job user id |
| User Number | MENUSR | Numeric 5,0 | -- | The audit user number used on all writes |

---

### 9A.8 System Control (MENUCTL)

**Purpose:** Provides the screen header text (centred system name and footer title).
Read-only; accessed positionally (chain on 1 -- no key field defined).
Source: staged physical file (CTLSRC).

| Business Field Name | Description |
|---|---|
| System Name (Centred) | Centred system name shown at row 1 of the screens |
| Screen Title (Footer) | Footer title line shown at row 21 of the screens |

---

### Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Entitlement Period Header | Teacher Master | STCMLH -> STCMST | Many-to-one | Confirmed from usage | Each period belongs to one teacher; the teacher number is chained for validation and name resolution. |
| R-002 | Entitlement Period Header | Leave Type Master | STCMLH -> STCLVT | Many-to-one | Confirmed from usage | Each period carries a leave type code; the type must be active, day-based and EDU-authorised. |
| R-003 | Entitlement Period Header | Monthly Entitlement Detail | STCMLH -> STCMLD | One-to-many | Confirmed from usage | Saving a period generates one detail row per calendar month it spans; voiding marks the details void. |
| R-004 | Leave Type Master | Monthly Entitlement Detail | STCLVT -> STCMLD | One-to-many, copied attributes | Confirmed from usage | The detail rows carry the leave type's pay attributes (commission, deduct pay, paid reliever). |
| R-005 | Entitlement Period Header | Entitlement Balance Summary | STCMLH -> STCETL | One-to-zero-or-one (as used) | Confirmed from usage | One balance row per teacher/leave type/start month, keyed independently of the header period; created on save, deleted on void. |
| R-006 | Menu User Profile | Entitlement Period Header | MENUPRF -> STCMLH | One-to-many, audit | Confirmed from usage | The profile's user number is stamped on creation, update, approval and void. |
| R-007 | Education User | (access scope) | EDUUSR -> (screen logic) | Scope check, no data link | Confirmed from usage | Presence of the job user's staff number in EDUUSR gates day-based EDU-authorised leave types; no record is written. |
| R-008 | System Control | (screen) | MENUCTL -> (screen) | Many-to-one, read-only | Confirmed from usage | The screens display the centred system name and footer title. No writes are performed. |

---

### Key Design Notes

| Note | Detail |
|---|---|
| Three-file write on save | One save touches three files: header write (status W), balance-row creation (if absent), monthly-detail generation, then a header update to status A with the approval stamp. |
| Balance row is period-independent | STCETL is keyed by teacher/leave type/start YEAR-MONTH, while the header is keyed by full start DATE; multiple header periods within one month would share/compete for one balance row (the same-month guard, BR-008, is what normally prevents this). |
| Void deletes the balance row | Voiding does not flag the balance row -- it DELETES it, discarding any utilisation recorded against that entitlement. |
| Names resolved at display time | The teacher display name is built at runtime by the shared name-concatenation utility; no denormalised name is stored. |
| Dates are plain numerics | 8-digit year-month-day values internally; converted to day-month-year for display by the shared date utility. |
| Status descriptions via code table | The loaded record's status code is described through the shared code-table lookup (table "SMLSTS"). |
| CC and LA exemptions | Leave types CC and LA bypass the same-month detail guard and the overlap-scan record skip -- per the 141220 amendment "Skip check 'CC' & 'LA'". |

---


## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | Failure Behaviour |
|---|---|---|---|---|
| V-001 | SCRN1 | Leave Type | Not blank; active in master; unit D; authorised group E; EDU user | Errors 11 / 12 / 13; redisplay |
| V-002 | SCRN1/SCRN2 | Teacher Number | Not zero; in master; quit date zero or future | Errors 3 / 1 / 2; redisplay |
| V-003 | SCRN1/SCRN2 | Leave Start From | Not blank; format; year range | Errors 5 / 6 / DAT506 text |
| V-004 | SCRN2 | Until (End Date) | Not blank; format; year range; start <= end | Errors 7 / 6 / 9 (9 highlights both dates) |
| V-005 | SCRN2 | Same-month detail | No detail for same teacher/type/start date (CC/LA exempt) | Error 16 |
| V-006 | SCRN2 | Overlap | New start/end not inside an existing non-void period (self skipped) | Error 10 |
| V-007 | SCRN2 | No. Of Days | Not zero; not > stored entitlement (auto-calculated on add) | Errors 14 / 15 |
| V-008 | SCRN2 | New-record existence | No header for the exact keys on add | Error 4 |
| V-009 | SCRN2 | Loaded-record existence | Header still exists for loaded keys | Error 8 |

---

## 11. Business Objects

| Business Object | Physical Backing | Created/Maintained By |
|---|---|---|
| Entitlement period (teacher, leave type, start-end dates, days, status) | STCMLH | STC858 (this module) |
| Monthly entitlement slice (per calendar month, with pay attributes) | STCMLD via STCMLDL1 | STC858 (generated on save) |
| Entitlement balance (shared with the entitlement enquiry) | STCETL | STC858 creates/deletes; leave application family updates counters |
| Teacher identity and activity | STCMST | Teacher master maintenance (other modules) |
| Leave type definition and payroll attributes | STCLVT | Entitlement type maintenance (STC707 family) |
| User identity for audit | MENUPRF (+ EDUUSR scope) | System/user administration |

---

## 12. Database Analysis

### 12.1 Entitlement Period Header (STCMLH)

Keyed/accessed by teacher + leave type + start date (chains), teacher-only (scan).
Fields used: SMLTC#, SMLLVT, SMLSDT, SMLEDT, SMLUOM, SMLENT, SMLSTS, and the four audit
triples (created/updated/approved/void). Not staged -- fields documented from usage.
Operations: CHAIN (load, exact-key checks), SETLL/READE (teacher scan for overlap),
WRITE (new record, status W), UPDATE (approve to A; void to V).

### 12.2 Monthly Entitlement Detail (STCMLD, via logical STCMLDL1)

Chained by teacher + leave type + start date (same-month guard and void loop); written
in a loop during detail generation. Fields used: SMDSDT, SMDEDT, SMDYMN, SMDDAY, SMDCPY,
SMDDPY, SMDPAY, SMDSTS, SMDUID/SMDUDT/SMDUTI. Not staged; the logical applies a rename
keyword and its key ordering is Unable to determine from source code.

### 12.3 Entitlement Balance Summary (STCETL)

Chained by teacher + leave type + start YM. Fields used: STENUM, STELTY, STESYM, STEEYM,
STEUOM, STEENT, STEBAL, STEPST, STEUTL, STECFD, STEADJ, STEADD, STESFR, STEETO, STETHR,
creation/update audit. Operations: CHAIN (existence), WRITE (creation on save), DELETE
(void). Shared with STC770 (enquiry) and the leave application family.

### 12.4 Reference and Support Files

STCLVT (read: validation, description, pay attributes), STCMST (read: validation,
name), EDUUSR (read: EDU flag), MENUPRF (read: audit user number), MENUCTL (read:
header text, chain on 1). All staged except the three entitlement files.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER ||--o{ ENTITLEMENT_PERIOD_HEADER : "each teacher holds entitlement periods per leave type"
    LEAVE_TYPE_MASTER ||--o{ ENTITLEMENT_PERIOD_HEADER : "each period carries a leave type code"
    ENTITLEMENT_PERIOD_HEADER ||--o{ MONTHLY_ENTITLEMENT_DETAIL : "one detail row per calendar month of the period"
    LEAVE_TYPE_MASTER ||--o{ MONTHLY_ENTITLEMENT_DETAIL : "pay attributes copied from the leave type"
    ENTITLEMENT_PERIOD_HEADER ||--o| ENTITLEMENT_BALANCE_SUMMARY : "one balance row per teacher leave type and start month"
    EDUCATION_USER }o--o| ENTITLEMENT_PERIOD_HEADER : "EDU users may process day based entitlements"
    MENU_USER_PROFILE ||--o{ ENTITLEMENT_PERIOD_HEADER : "user number stamped on creation update approval and void"
```

(Full entity attribute definitions are in `STC858-ERD.md`, Section 3.)

---

## 13. Data Flow

1. **Input:** typed keys and search selections on SCRN1/SCRN2; job user id (system).
2. **Validation reads:** STCLVT (type), STCMST (teacher), EDUUSR (scope), code table
   'SMLSTS' via TBLF04 (status description).
3. **Duplicate/overlap reads:** STCMLDL1 (same-month), STCMLH (overlap scan), STCETL
   (balance existence + entitlement/balance comparison for void eligibility).
4. **Writes:** STCMLH (W then A, or V), STCMLD (generated A rows, or V), STCETL
   (created, or deleted).
5. **Audit inputs:** MENUPRF (user number), system date (DAT507/DATE06-derived CURDTE),
   system time (TIME op).
6. **Outputs:** screen fields (names, descriptions, dates in display form), error line.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Key Entry ('STC858-1')

| Field | Position | Type | Behaviour |
|---|---|---|---|
| Screen header (system name, screen title) | rows 1-2 | Output | From the system control file |
| Date | row 1 col 71 | Output | Screen date with century (DAT508) |
| Teacher# | row 8 col 30 | Input (numeric, zero-edit) | Validated on Enter/Cmd07; highlight under indicator 21 |
| Teacher name | row 8 col 36 | Output | 40-char concatenation via SST508 |
| Leave Type | row 6 col 30 | Input (2-char, highlighted, underlined) | Highlight under indicator 24 |
| Leave type description | row 6 col 36 | Output | From STCLVT via Cmd02/validation |
| Leave Start From | row 10 col 30 | Input (date '  /  /    ') | Highlight under indicator 22 |
| Error line | row 20 col 12 | Output (red, highlighted) | One of the 16 messages |
| Footer | rows 22-23 | Output | Cmd01/02/03/04/07/09 prompts |

### 14.2 SCRN2 -- Detail / Maintenance ('STC858-2')

| Field | Position | Type | Behaviour |
|---|---|---|---|
| Status description | row 4 col 2 | Output (pink) | Code-table description of the loaded record's status |
| Teacher# / name | row 8 | Input when new / protected when existing | Highlight under 21 |
| Leave Type / description | row 6 | Input when new / protected when existing | Highlight under 24 |
| Leave Start From | row 10 col 30 | Input when new / protected when existing | Highlight under 22 |
| Until (end date) | row 10 col 52 | Input when new / protected when existing | Highlight under 23 |
| No. Of Days | row 12 col 30 | Input (3-digit) when new / protected when existing | Underlined when new; highlight under 25 |
| Error line | row 20 col 12 | Output (red) | Message line |
| Footer | rows 22-23 | Output | Cmd01 always; Cmd02/03/07 under new-record indicator; Cmd06=Void under existing + void-allowed indicators |

Colour/state logic: new-record mode colours the editable fields turquoise; existing
mode protects and recolours them; the Cmd06 prompt appears only for eligible records.

---

## 15. Reports

None. STC858 produces no printed or spooled output; it is a fully interactive
maintenance program.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Call Site | Parameters | Purpose | Availability |
|---|---|---|---|---|
| STC841 | SCRN1 Cmd02, SCRN2 Cmd02 (new) | Leave type (out, 2-char) | Leave type search popup | **Not found** in staging |
| STC501 | SCRN1 Cmd03, SCRN2 Cmd03 (new) | Teacher number (in/out) | Common teacher search | Available (staged) |
| STC770 | SCRN1 Cmd04 | Teacher number (in/out, 5,0), start YM (out, 6,0), leave type (in/out, 2) | Entitlement enquiry in selection mode | Available (staged module folder) |
| SST508 | RTRNAM subroutine | First name (12), middle/last (16), last/maiden (16), result (44) | 40-char name concatenation | Available (staged) |
| SGM525 | Validation blocks | Date, Y/N flag | Date format validity (DDMMYYYY) | Available (staged) |
| DAT506 | Validation blocks | Date, flag, error text | Year-range validation | Available (staged) |
| DAT507 | Start-up, INIT, validation, GETREC, GETDAY | Date in/out, in-form, out-form | Date format conversion | Available (CTLSRC) |
| DAT508 | Start-up | Screen date (out, 8,0) | Current date with century | Available (staged) |
| DAT505 | GETDAY | Century, 6-digit date in/out, 8-digit date | Century + 6-digit conversion | Available (CTLSRC) |
| DATCHG | GETDAY | 6-digit date in/out, in/out forms, century | Date format conversion | Available (CTLSRC) |
| DATE02 | GETDAY | Start MDY6, end MDY6, diff date, diff months, diff days | Date arithmetic | Available (CTLSRC) |
| DATE06 | CRTMLD | Out date, in date, months, days, form | Date subtraction | Available (CTLSRC) |
| DAT512 | CRTMLD | Century, 6-digit, 8-digit | Date conversion | Available (CTLSRC) |
| TBLF04 | GETREC | Table name 'SMLSTS', value, description, error flag | Code/description lookup | Available (MMSRC) |

### 16.2 Display Files

STC858FM (WORKSTN) -- record formats SCRN1 and SCRN2 (see Section 14). The header
fields CTLCTR/CTLSCR are referenced from the system control file (REFFLD on SCRN2).

---

## 17. Error Handling

- Sixteen compile-time messages (ERR array) displayed in the red ERROR line (row 20 of
  both screens); field highlight indicators (21-25) mark the offending field(s). Error
  indicators are cleared at each screen exchange.
- The year-range utility (DAT506) writes its own message text into the error field.
- Header WRITE failure (indicator 86) loops back to RETRY indefinitely -- a persistently
  failing write would hang the session (known gap).
- No record-lock handler is called; file-lock conflicts surface through the standard
  file-error path (not explicitly handled beyond the 86 retry).
- Search cancellations (STC501 returning zero, STC841 returning blank) simply redisplay
  the screen with no message.

---

## 18. Security

- **No in-program authorisation gate:** no CLP, no SGM580/GETUSR call. Authorisation is
  the calling menu's plus IBM i object authority.
- **Functional scope:** day-based leave types with authorised user group "E" require the
  running job user to exist in the education user file (error 13 otherwise).
- **Audit identity:** the menu user profile's user number (0 when absent) is stamped on
  every write -- a user without a profile still gets writes stamped 0.
- **Screen protection:** existing-record mode protects all data fields; the void command
  is indicator-gated.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu - direct call, no CLP] --> STC858[STC858 Teacher Leave Entitlement Maintenance Day]
    STC858 --> STC841[STC841 Leave Type Search - NOT FOUND in staging]
    STC858 --> STC501[STC501 Common Teacher Search]
    STC858 --> STC770[STC770 Teacher Leave Entitlement Enquiry - selection mode]
    STC858 --> SST508[SST508 Name Concatenation]
    STC858 --> SGM525[SGM525 Date Format Check]
    STC858 --> DAT506[DAT506 Year Range Check]
    STC858 --> TBLF04[TBLF04 Code Description Lookup]
    STC858 --> DATES[Date Utilities: DAT508 DAT507 DAT505 DATCHG DATE02 DATE06 DAT512]
    STC770 -.->|reads| STCETL2[(Entitlement Balance Summary)]
    STC858 -->|reads and writes| FILES[(STCMLH STCMLD STCETL STCLVT STCMST EDUUSR MENUPRF MENUCTL)]
```

**Hierarchy table:**

| Level | Program | Role |
|---|---|---|
| 0 | STC858 | Main program (no CLP) |
| 1 | STC841, STC501, STC770, SST508, SGM525, DAT506, DAT508, DAT507, DAT505, DATCHG, DATE02, DATE06, DAT512, TBLF04 | Callee programs/utilities |
| 2 | (none traced -- callee internals out of scope) | -- |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[STC858FM SCRN1 SCRN2] --> RPG[STC858 RPG]
    RPG --> MLH[(STCMLH Entitlement Period Header)]
    RPG --> MLD[(STCMLD Monthly Detail via STCMLDL1)]
    RPG --> ETL[(STCETL Entitlement Balance)]
    RPG --> LVT[(STCLVT Leave Type Master)]
    RPG --> MST[(STCMST Teacher Master)]
    RPG --> EDU[(EDUUSR Education Users)]
    RPG --> PRF[(MENUPRF Menu User Profile)]
    RPG --> CTL[(MENUCTL System Control)]
    RPG --> C1[STC841 - NOT FOUND]
    RPG --> C2[STC501]
    RPG --> C3[STC770]
    RPG --> C4[SST508]
    RPG --> C5[SGM525 DAT506 DAT507 DAT508 DAT505 DATCHG DATE02 DATE06 DAT512 TBLF04]
```

---

## 21. Logical Architecture

- **Presentation:** two DDS record formats over one WORKSTN file; indicator-driven
  field protection/colouring; command keys mapped to letter indicators (KA..KI).
- **Application:** single OPM RPG program; tag-driven mainline (START/INIT/GETREC/
  SCR02/VALDAT/RETRY/WRTETL/END) with four subroutines; no separate service program.
- **Data:** nine database files; three updated (STCMLH, STCMLD, STCETL); no journaling
  or lock handling visible in the source.
- **Integration:** four interactive callee programs (searches/enquiry) and ten date/
  code utilities; no batch, no printer files, no message queues.

---

## 22. Diagram Index

| Figure | File | Document Section |
|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | 5.2 (also BR wiki section 5) |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | 12.5 (and STC858-ERD.md) |

---

## 23. Technical Observations

### 23.1 Code Complexity

- 932-line single program; the validation block is written out twice (SCRN1 path lines
  188-291 and SCRN2 new-record path lines 412-466) with small differences -- the SCRN2
  path omits the explicit leave-type status 'A' test.
- The mainline is tag-driven with GOTO flow (START/INIT/GETREC/SCR02/VALDAT/RETRY/
  WRTETL/END); control fields use letter command-key indicators (KA=Cmd01 ... KI=Cmd09)
  whose definitions are not present in the staged member.
- The CRTMLD month-rollover logic adds 88 to the year-month counter when the month
  exceeds 12 (20YY13 -> 20(Y+1)01 style arithmetic).

### 23.2 Notable Patterns

- Write-then-approve in one step: the new header is written 'W' and immediately updated
  to 'A' with the saving user as approver -- no separate approval workflow in this
  module.
- Three-file consistency on save (header + balance + details) without transaction
  boundaries; a failure between steps could leave partial data (e.g. header written,
  details not).
- Indefinite RETRY on header write error (indicator 86).
- Balance row keyed by start YEAR-MONTH while the header is keyed by full start DATE --
  the same-month guard is what normally keeps them 1:1.

### 23.3 Missing Documentation

- No CLP member exists for this program (direct menu call).
- STC841 (leave type search) is not staged anywhere; only its CALL interface is known.
- STCMLH, STCMLD, STCETL and STCMLDL1 physical/logical definitions are not staged; key
  structures and full field lists are documented from usage only.
- The menu option number for this module is Unable to determine from source code.

### 23.4 Commented-out / Removed Code and Staging Artefacts

- The staged RPG carries NO data-definition section: the ERR array (16 x 60), the
  command-key indicators (KA..KI), the EDU/save/void indicators and all working fields
  are referenced but not defined; the 16 message texts are appended as a bare table at
  the end of the member. The member as staged cannot be the exact compile source.
- Change stamps are embedded in the left margin of the staged copy: "22097C" (several
  Cmd02/Cmd03 blocks and the SCRN2 validation), "26078C" (INTDAT lines -- looks like a
  transposed date stamp), "06081C" (the same-month detail guard), "14120C" (the CC/LA
  skip in the overlap scan), plus the header change log "141220" and "060821".
- Inside CRTMLD, two date-utility call blocks (DAT512 at lines 822-825 and the
  DATE06+DAT512 pair at lines 827-840) compute values into working fields (WDATE6/
  WDATE8) that are never referenced afterwards; the detail end-date logic uses the
  month counter directly. Treated as vestigial.
- The overlap test (lines 589-592) checks only whether the new start or new end lies
  inside an existing period; the containment case (new period fully surrounding an
  existing record) passes -- based on code analysis.
- Line 720's ENDDO carries the comment "Do KH" where the enclosing DO is "KG 61" -- a
  comment/label mismatch in the source.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Access | Availability | Notes |
|---|---|---|---|---|
| STCMLH | PF | Read/Write/Update | Not found | Entitlement period header; not staged |
| STCMLD | PF | Read/Write/Update | Not found | Monthly detail; not staged |
| STCMLDL1 | LF | Read | Not found | Logical over STCMLD (rename keyword); not staged |
| STCETL | PF | Read/Write/Delete | Not found | Entitlement balance summary; not staged |
| STCLVT | PF | Read | Available | Staged _SUBPROGRAMS\STCLVT.pf |
| STCMST | PF | Read | Available | Staged SST930 folder |
| EDUUSR | PF | Read | Available | Staged _SUBPROGRAMS\EDUUSR.pf |
| MENUPRF | PF | Read | Available | Staged _SUBPROGRAMS\MENUPRF.pf |
| MENUCTL | PF | Read | Available (CTLSRC) | Staged _SUBPROGRAMS\MENUCTL.pf |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| STC841 | Leave type search (Cmd02) | **Not found** -- not in staging; listed under Known Gaps |
| STC501 | Common teacher search (Cmd03) | Available |
| STC770 | Entitlement enquiry, selection mode (Cmd04) | Available |
| SST508 | Name concatenation | Available |
| SGM525 | Date format check | Available |
| DAT505 | Century + 6-digit conversion | Available (CTLSRC) |
| DAT506 | Year-range check | Available |
| DAT507 | Date format conversion | Available (CTLSRC) |
| DAT508 | Screen date with century | Available |
| DAT512 | Date conversion | Available (CTLSRC) |
| DATCHG | Date format conversion | Available (CTLSRC) |
| DATE02 | Date arithmetic | Available (CTLSRC) |
| DATE06 | Date subtraction | Available (CTLSRC) |
| TBLF04 | Code/description lookup | Available (MMSRC) |

### A.3 Display Files

| File | Type | Availability |
|---|---|---|
| STC858FM | DSPF (SCRN1, SCRN2) | Available (staged with the module) |

### A.4 Printer Files

None.

### A.5 Summary

- 9 database files (4 not staged, 5 available) + 1 display file + 14 callee programs
  (13 available, 1 Not found: STC841).
- Missing sources to recover before migration: STC841 source; STCMLH/STCMLD/STCETL/
  STCMLDL1 definitions; the D-spec section of STC858.RPG.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC858.RPG | 932 | 01_SOURCE_FILE\STC858_Teacher_Leave_Entitlement_Maintenance_Day\STC858.RPG |
| STC858FM.DSPF | 161 | 01_SOURCE_FILE\STC858_Teacher_Leave_Entitlement_Maintenance_Day\STC858FM.DSPF |

Full text is in the staged source folder; it is not reproduced here.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| v2 (Business View) | December 2026 | Batch S301-S350 build per S301_S350_DOC_BUILD_INSTRUCTIONS.md; menu-name titles, business-term ERD entities, mermaid placeholders (no rendered images), md-only deliverables |
| v2.1 | December 2026 | Copy+adapted from S315 into the S401-S450 batch as S424 per S401_S450_DOC_BUILD_INSTRUCTIONS.md section 10.1; added section 9A Embedded ERD |

---

## Appendix D: Program Call Matrix

### D.1 STC858.RPG (only calling file)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| STC841 | Leave type search popup (line 116, 351) | Not found |
| STC501 | Common teacher search (lines 132, 366) | _SUBPROGRAMS\STC501.rpg |
| STC770 | Entitlement enquiry, selection mode (line 147) | 01_SOURCE_FILE\STC770_Teacher_Leave_Entitlement_Enquiry\ |
| SST508 | Name concatenation (line 728) | _SUBPROGRAMS\SST508.rpg |
| SGM525 | Date format check (lines 255, 481, 516) | _SUBPROGRAMS\SGM525.rpg |
| DAT506 | Year-range check (lines 264, 490, 525) | _SUBPROGRAMS\DAT506.rpg |
| DAT507 | Date conversion (lines 70, 92, 165, 276, 314, 502, 537, 743, 766) | _SUBPROGRAMS\DAT507.rpg |
| DAT508 | Screen date with century (line 66) | _SUBPROGRAMS\DAT508.rpg |
| DAT505 | Century + 6-digit conversion (lines 751, 774) | _SUBPROGRAMS\DAT505.rpg |
| DATCHG | Date format conversion (lines 757, 780) | _SUBPROGRAMS\DATCHG.rpg |
| DATE02 | Date arithmetic (line 790) | _SUBPROGRAMS\DATE02.rpg |
| DATE06 | Date subtraction (line 828) | _SUBPROGRAMS\DATE06.rpg |
| DAT512 | Date conversion (lines 822, 837) | _SUBPROGRAMS\DAT512.rpg |
| TBLF04 | Status description lookup, table 'SMLSTS' (line 300) | _SUBPROGRAMS\TBLF04.rpg |

---

*End of STC858 Complete Functional Specification -- Business View v2.0*
*Sources: 01_SOURCE_FILE\STC858_Teacher_Leave_Entitlement_Maintenance_Day\STC858.RPG
(932 lines) and STC858FM.DSPF (161 lines); reference sources in 01_SOURCE_FILE\
_SUBPROGRAMS\ and 01_SOURCE_FILE\STC770_Teacher_Leave_Entitlement_Enquiry\.*
*Companion documents: STC858-Business-Rules-Wiki.md, STC858-User-Stories.md,
STC858-ERD.md (same folder).*
