# Teacher Fee Code Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki captures the business rules enforced by the Teacher Fee Code Enquiry module
(program STC566, launched by controller STC566CL). It is written in plain business
language for business analysts, testers and future developers. RPG technical names appear
only in the source-evidence lines.

The module lists the fee codes (commission arrangements) that apply to a given teacher:
for each fee code the list shows the course, the fee type, the commission code with the
commission rate, the special allowance, the surcharge, and the effective and end dates.
Selecting a row opens a detail panel with the course description, the fee type
description, the created/updated user names and dates, and a commission search command
key. The module can be launched from the menu or internally from the teacher detail
program (STC565), in which case the teacher number is locked.

Primary program: STC566 (STC566CL controller, STC566FM screen).

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

Teacher Fee Code Enquiry searches the teacher fee code file by teacher number. Every
fee-code record for that teacher is listed (in key order: teacher, course, fee type,
effective date). Each row shows the course name, the fee type, the commission code, the
commission rate, the special allowance, the surcharge, the effective date and the end
date (all dates in day-month-year display format).

Active/Inactive status is derived from the record dates: a fee code is Active when its
end date is zero or later than today, and its effective date is not in the future; a fee
code is Inactive when its end date is on or before today (records with no end date are
never Inactive). A 2005 change specifically hides fee codes whose effective date is in
the future from the Active list, to prevent users from applying a not-yet-effective fee
code.

Selecting a row (X) opens the fee code detail panel: the course description, the fee
type description (from the fee type business table), the commission code, the created
date and created-by user name, and the updated date and updated-by user name. The detail
panel offers a command key to open the commission search (STC506).

In caller mode (launched by the teacher detail program STC565), the teacher number is
locked: the teacher search command key does not change it, and the program ends when
control returns from the detail handling, returning to the caller.

## 2. How to Access This Module

- Menu: Music School Administration -- Teacher enquiry area (menu definition not
  staged). The controller authenticates the user through the school authority check
  (SGM580) with minimum level 1 for program STC566, then calls the module with a zeroed
  teacher number and a blank mode flag.
- Internal call: the teacher detail program STC565 (source Not found in staging) calls
  the module with a teacher number and the mode flag 'I'; in that mode the teacher
  number is locked.

## 3. User Stories

Full user stories with acceptance criteria are in `STC566-User-Stories.md`.

1. US-001 -- Access the enquiry as an authorised school user
2. US-002 -- List the fee codes for a teacher
3. US-003 -- Choose the teacher via the search aid or by typing
4. US-004 -- Filter the list to Active or Inactive fee codes
5. US-005 -- Review a fee code in detail
6. US-006 -- Search the commission from the detail panel
7. US-007 -- Work from the teacher detail program with a locked teacher

## 4. Business Rules

### BR-001: Access requires school-user authorisation at minimum level 1
Before the enquiry screen is shown, the controller retrieves the signed-on user ID and
passes it, with minimum level 1 and program name STC566, to the school authority check.
If the check does not return an OK cancel code, the module ends without displaying any
screen.
Source: STC566CL.CLP (RTVUSRPRF + CALL SGM580 'SCH', &MINLVL=1, &PRGNM='STC566', then
CALL STC566 with &TCHR#=0 and &FLAG=' ').

### BR-002: The list is scoped to one teacher
The search always runs for a single teacher number; there is no multi-teacher or
wildcard teacher search. The teacher number must exist in the teacher master.
Source: STC566.RPG SETLL/READE by teacher number; teacher chain to the teacher master
with error 2.

### BR-003: Two operating modes -- menu and caller
The menu controller calls the module with a blank mode flag and a zeroed teacher number.
The teacher detail program calls it with the mode flag 'I' and a teacher number. In
caller mode the teacher number is locked (the teacher search aid does not change it) and
the program ends when the detail-handling cycle completes, returning control to the
caller.
Source: STC566.RPG *ENTRY mode flag handling and Cmd 02 N60/60 branches; STC566CL.CLP
parameter declarations.

### BR-004: Active fee codes exclude future effective dates
A fee code appears in the Active list only when it is not ended (end date zero or after
today) and its effective date is not after today. A 2005 change explicitly hid fee codes
with a future effective date from the Active list to prevent users applying a
not-yet-effective fee code.
Source: STC566.RPG change history (050914) and the Active filter in LDSFLE (end date
greater than zero and before today, OR effective date after today, skips the row; the
former end-date-only test is commented out).

### BR-005: Inactive fee codes must be ended
A fee code appears in the Inactive list only when it has an end date on or before
today. Records with no end date are never shown as Inactive.
Source: STC566.RPG LDSFLE Inactive filter (end date zero or after today skips the row).

### BR-006: The list shows the commercial terms of each fee code
Each list row shows the course name, the fee type, the commission code, the commission
rate, the special allowance, the surcharge, the effective date and the end date. The
commission figures come from the commission table keyed by the commission code; when the
commission code is not found, the rate, special allowance and surcharge are shown as
zero.
Source: STC566.RPG LDSFLE row build (course chain, commission chain with zeroed rates on
miss, date conversions).

### BR-007: The detail panel shows descriptions and audit information
Selecting a row (X) opens the fee code detail panel, which shows the course description,
the fee type description (from the fee type business table), the commission code, the
created date and the created-by user name, and the updated date and the updated-by user
name. User names are resolved from the school user file; when a user number is not
found, the name is left blank.
Source: STC566.RPG selection block (course chain, fee type table lookup, two user
chains, date conversions) and the SCRN4 screen.

### BR-008: Commission search from the detail panel
On the detail panel, command key 02 opens the commission search seeded with the fee
code's commission code; the screen redisplayed afterwards is the detail panel.
Source: STC566.RPG SCRN4 Cmd 02 block (CALL STC506, GOTO detail tag).

### BR-009: Selecting a different row replaces the detail selection
While the subfile is being processed, if a select mark is placed on a row other than X,
the mark is cleared and the module returns to the main search screen without opening a
detail. Only an X mark opens the detail panel.
Source: STC566.RPG subfile read-back block (non-X mark cleared, GOTO START).

### BR-010: Record status defaults from the system setting
The Active/Inactive/All filter defaults to the value configured in the system business
table (partition SZSTSF). If the user leaves the field as the default marker, that
setting is applied before validation.
Source: STC566.RPG initial chain of the business table (SZSTSF) and the status default
block.

### BR-011: The list is fully loaded per search
All fee code records of the teacher matching the status filter are loaded to the subfile
on each search (12 rows displayed per page, 13-row buffer). The roll key re-invokes the
loader, which resumes from the load position.
Source: STC566.RPG NEWOPT/LDSFLE; STC566FM SFLSIZ/SFLPAG.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP or teacher detail program launches with teacher and mode flag] --> B[Initialise: system date, default status, teacher locked in caller mode]
    B --> C[Validate teacher number and status, load list of fee codes]
    C --> D[Display list: course, fee type, commission, rate, allowance, surcharge, dates]
    D --> E{User action}
    E -->|Cmd 01 Return| Z[End module]
    E -->|Cmd 02| F[Teacher search aid, locked in caller mode] --> C
    E -->|Roll key| G[Re-run list loader] --> D
    E -->|Mark row with X| H[Open detail: course description, fee type, created/updated by and date]
    H --> I{Detail action}
    I -->|Cmd 01| D
    I -->|Cmd 02| J[Commission search] --> H
    E -->|Mark row with other key| K[Clear mark, return to list] --> D
```

## 6. Validation Rules

| Rule | Condition | Error shown |
|---|---|---|
| V-01 | Record status entered (other than the default marker or blank) but not a valid status value in the system table | ERR 1 -- "Please enter valid status code." |
| V-02 | Teacher number not found in the teacher master | ERR 2 -- "Please enter valid teacher number." |

Notes:

- The status default marker is replaced with the system default before V-01 applies.
- The teacher number is always required (the list is scoped to one teacher); a zero
  teacher number simply yields an empty list.
- Errors are shown in the message line and the search screen redisplayed.

## 7. Data Entities

- **Teacher fee code** (STCTFE) -- the fee code arrangements per teacher: course, fee
  type, commission code, effective and end dates, created/updated user and dates. The
  searched entity.
- **Teacher master** (STCMST) -- validates the teacher number and supplies the name.
- **Course master** (SGMCCT) -- course name on the list and description on the detail.
- **Commission table** (STCCOM) -- commission rate, special allowance and surcharge by
  commission code.
- **School user** (SCHUSR) -- user numbers to user names for the created/updated-by
  audit fields.
- **Business table** (TBLFLD / TBLFLDL1) -- status default and valid values (SZSTSF),
  and fee type descriptions (partition SGUTYP).
- **Menu control** (MENUCTL) -- screen control values read once at start-up.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check (called by the CLP) | Available (CTLSRC) |
| DAT508 | Current date with century (replaced DATE10; the DATE10 call is commented out) | Available |
| DAT507 | Date format conversion | Available (CTLSRC) |
| STC501 | Teacher number search aid (Cmd 02; suppressed in caller mode) | Available |
| SST508 | Teacher name formatting | Available (SCSRC, staged as placeholder) |
| TBLF03 | Business-table default lookup | Available (MMSRC) |
| TBLF04 | Business-table value validation | Available (MMSRC) |
| STC506 | Commission search (detail panel Cmd 02) | Not found |

### Database Files Used

| File | Business entity | Role |
|---|---|---|
| STCTFE | Teacher fee code | Searched and listed |
| STCMST | Teacher master | Teacher validation and name |
| SGMCCT | Course master | Course name and description |
| STCCOM | Commission table | Rate, special allowance, surcharge |
| SCHUSR | School user | Created/updated user names |
| TBLFLD (logical TBLFLDL1) | Business table | Status and fee type values |
| MENUCTL | Menu control | Start-up control values |

## 9. Security and Authorization

- Authentication: SGM580 school-user check (type SCH, minimum level 1, program STC566)
  in the CLP, before the RPG runs.
- No per-record security check; all fee codes of a valid teacher are visible to an
  authorised user.
- No data is written by this module.

## 10. Error Messages

| # | Message (as in source) | Trigger |
|---|---|---|
| 1 | Please enter valid status code. | Status value not in the business table |
| 2 | Please enter valid teacher number. | Teacher number not found in the teacher master |

## 11. Known Gaps and Business Risks

1. **Commission search program missing.** STC506 (commission search, detail panel Cmd
   02) is not found in staging; its behaviour is documented from the call interface
   only.
2. **Caller program missing.** The teacher detail program STC565, which launches this
   module in caller mode, is not found in staging; the caller-mode contract is
   documented from this module's source comments and parameter handling.
3. **Commission table file missing.** The commission physical file (STCCOM) is not found
   in staging; the commission fields on the list depend on it, and rows with an
   unresolved commission code display zero figures.
4. **Date utility substitution.** The current-date call was changed from DATE10 to
   DAT508 in a 2005 change (the DATE10 call is commented out); DAT508 is staged, so this
   is informational only.
5. **Exit sequence in caller mode.** The trailing statement that would have returned to
   the list after the selection loop (marked 14067) is commented out, implementing the
   2017 change "Exit by enter if call by Enq program"; the exact exit sequence when
   called from STC565 is Unable to determine from source code beyond this.
6. **Logical file definition not staged.** TBLFLDL1 is not staged as DDS; its key
   composition is inferred from the RPG.

## 12. Considerations for Modernisation

- Make the commission table lookup defensive in the UI (show a "not found" state rather
  than zero figures) or validate the commission code at fee code creation.
- Restore or formally document the STC506 commission search interface.
- Replace the single-teacher lock pattern with a drill-down (teacher detail -> fee
  codes) so the mode flag is unnecessary.
- Consolidate the DATE10/DAT508/DAT507 date handling into platform date facilities.
- Move the status default into an explicit dropdown (All / Active / Inactive).
