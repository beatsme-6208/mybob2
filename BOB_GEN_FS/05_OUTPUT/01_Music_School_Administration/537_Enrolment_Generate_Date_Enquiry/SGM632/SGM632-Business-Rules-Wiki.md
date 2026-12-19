# Enrolment Generate Date Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes, in business language, the rules that govern the
**Enrolment Generate Date Enquiry** module (S537). The module lists the monthly
enrolment generation dates maintained for the enrolment generation program, and lets
the user select a generate month and day that the calling program can then use for its
run.

The underlying program (SGM632) is shared by three menu entries:

| Menu entry | Caller CLP | Program ID passed as record key | Title shown |
|---|---|---|---|
| Enrolment Generate Date Enquiry (S537, THIS module) | SGM632C2 | SEN500 | Enrolment Generation Date Enquiry |
| Pymt Statement Generation Date Enq (S561) | SGM632CL | SPM649 | Statement Generation Date Enquiry |
| Payment Due Dt SMS Reminder Send Dt Enq (other entry) | SGM632C3 | SST979 | (title branch commented out -- blank) |

This document covers the SGM632C2 (SEN500) controller entry. The shared program
behaviour (SGM632 subfile logic, screen layout, date conversion, paging) is documented
once for this family and cross-referenced to the S561 package
(`561_Pymt_Statement_Generation_Date_Enq\SGM632`) rather than duplicated; the S561
wiki documents the SGM632CL (SPM649) controller entry in the same way.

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

The system keeps, for each batch/report program, a list of per-month "generation date"
records (a month, a day, a remark, and audit fields) in a shared generation-date table.
These records drive when the related batch processing (enrolment generation, payment
statement generation, SMS payment-due reminders) is run for a given month.

This module is a read-only subfile enquiry into those generation-date records, filtered
to the enrolment generation program (record key program ID SEN500). The user can:

- change the "Start at Generate Month" search field (YYYYMM) and re-display the list;
- roll to the next page (14 lines per page);
- mark a line with "X" to select its generate month and day, which the program returns
  to its caller (the enrolment generation caller passes the choice through to its run).

The screen header shows the system name (fetched from the system control table), the
system date and time, and the title "Enrolment Generation Date Enquiry".

## 2. How to Access This Module

- From the menu: select **Enrolment Generate Date Enquiry** (S537). The menu runs the
  controller SGM632C2, which in turn runs SGM632 in enquiry mode (month key 999999,
  day 0, program key SEN500).
- The same screen can be reached from the S561 menu (Pymt Statement Generation Date
  Enquiry) -- see the S561 package for that entry point.
- The calling controller does NOT perform a program-level user-authority check; access
  is controlled by the calling menu and by IBM i object authority.

## 3. User Stories

Short list -- full stories in `SGM632-User-Stories.md`:

1. US-001 View enrolment generation dates
2. US-002 Search from a specific generate month
3. US-003 Page through the generation date list
4. US-004 Select a generate month and day
5. US-005 View generation dates in read-only mode (caller-specified month)

## 4. Business Rules

### BR-001: No program-level authority check in the controller
The entry controller (SGM632C2) contains no call to an authority program (no SGM580, no
GETUSR). It only declares its parameters and calls SGM632. Access to the module is
enforced by the calling menu and by IBM i object authority.
Source: SGM632C2.CLP (no CALL to SGM580/GETUSR; only CALL PGM(SGM632) with SEN500/999999/0).

### BR-002: The menu entry always runs in enquiry (selectable) mode
SGM632C2 always passes the month key 999999 to SGM632 (the day parameter is passed as
zero) together with the program key SEN500. A month key of 999999 tells the program it
was started from a menu: the search starts at the beginning of the list and the "X"
select function is enabled. The older controller logic that computed the current system
month from the date utility chain (GETDAT/DATCHG/DAT505/DAT507) is present but fully
commented out, replaced by the fixed 999999 value (change dated 02/05/2017, "Change
item YM to 999999 - for Enq only").
Source: SGM632C2.CLP lines 11-13 and 23-30; SGM632.RPG lines 47-53 (month key 999999 test).

### BR-003: The list is scoped to the enrolment generation program
The search key is the two-part key of the generation-date table: the program ID (passed
by the controller, SEN500 for this entry) and the generate month. Only
generation-date records belonging to SEN500 are ever displayed; the S561 entry
(SPM649) and the SMS entry (SST979) see their own records.
Source: SGM632.RPG NEWOPT subroutine (KLIST of program ID + month; SETLL on SGMPTB).

### BR-004: Default search month is the beginning of the list
When started from the menu (month key 999999), the "Start at Generate Month" search
field is defaulted to 0 (i.e. the first month for SEN500), not to the current system
month. A change dated 12/04/2024 ("Default sys month for month") replaced the previous
logic that derived the default month from the system date; the screen date (with
century) is still fetched via the date utility and displayed in the header.
Source: SGM632.RPG lines 32-50 (dated 12/04/2024 changes; superseded system-month derivation marked 14044).

### BR-005: The screen title identifies the enrolment entry
The title area is blank by default; for this entry (caller program key SEN500) the
program sets the title to "Enrolment Generation Date Enquiry" from the 3-line title
table at the end of the program. (Caller SPM649 shows "Statement Generation Date
Enquiry"; the branch for caller SST979, which would show "Payment Due Dt SMS Reminder
Send Dt Enq", is commented out in the current source.)
Source: SGM632.RPG lines 61-71 and the 3-line title table at the end of the file.

### BR-006: Selection returns the generate month and day to the caller
When the user marks a subfile line with "X" and confirms (in menu mode only), the
program copies the selected line's generate month and day into its output parameters
and ends. The enrolment generation caller can therefore use the user's choice as the
generation month/day for its run.
Source: SGM632.RPG lines 110-115 (SEL = 'X' test with the menu-mode indicator; Z-ADD of month and day to the output parameters).

### BR-007: Selection is disabled when a specific month was passed in
If SGM632 is called with a month key other than 0 or 999999 (i.e. a calling program
positions the enquiry at a particular month), the menu-mode indicator is off and the
"X" selection is ignored -- the screen behaves as view-only and the search starts at
the passed-in month.
Source: SGM632.RPG lines 47-53 (indicator set only for 999999); line 111 (SEL test requires the menu-mode indicator on).

### BR-008: Dates are stored year-month-day and shown day-month-year
The generate-date field on the subfile is stored as a numeric year-month-day value and
is converted to day-month-year display format for the screen by the date conversion
utility (DAT507).
Source: SGM632.RPG LDSFLE subroutine (DAT507 call, YMD to DMY).

### BR-009: Screen page size is 14 lines
The subfile holds 15 records but displays 14 per page; the roll key reads the next page
from the table, the CHG key re-runs the search with the new "Start at Generate Month"
value, and Cmd 01 ends the program without returning a selection.
Source: SGM632FM.DSPF (SFLSIZ(0015) / SFLPAG(0014)); SGM632.RPG main loop (02 = change, 03 = rollup, KA = end).

### BR-010: The three caller entries share one program and one screen definition
SGM632, SGM632CL, SGM632C2, SGM632C3 and the display file SGM632FM are one shared set
staged in a single folder. Any change to the program affects all three menu entries.
This entry (S537) is the SEN500 enrolment caller; S561 is the SPM649
payment-statement caller; the S561 wiki documents the shared program and controller
detail in full and cross-references this package.
Source: SGM632CL / SGM632C2 / SGM632C3 (each passes a different 8-character program key).

### BR-011: A sibling controller (SGM632C3) reaches the same screen for SMS reminders
The staged shared folder also contains SGM632C3 ("CL for SPM632-SMS Payment Due Date
Reminder"), written 2 May 2017. It passes program key SST979, month key 999999 and day
0 to the same SGM632, so the SMS reminder send-date enquiry shows the same subfile
screen scoped to SST979 records. Its title branch in SGM632 is commented out, so that
entry displays a blank title. No separate module documents SGM632C3; it is noted here
for completeness of the shared folder.
Source: SGM632C3.CLP lines 8-20; SGM632.RPG lines 69-71 (commented-out SST979 title branch).

### BR-012: The generation-date table is read-only for this module
The module performs no write, update or delete operation against the generation-date
table (SGMPTB); it only positions and reads pages of records.
Source: SGM632.RPG file specifications (SGMPTB open-for-input) and the NEWOPT/LDSFLE subroutines.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Enrolment Generate Date Enquiry S537] --> B[SGM632C2: build parameters, program key SEN500, month key 999999, day 0]
    B --> C[SGM632 entry: fetch system date with century]
    C --> D[Menu mode detected: default month 0, select enabled]
    D --> E[Fetch system name from system control table]
    E --> F[Set screen title Enrolment Generation Date Enquiry]
    F --> G[Search generation dates for SEN500 from month 0]
    G --> H[Load one page of subfile, convert dates to day-month-year]
    H --> I{User action}
    I -- CHG key: new month --> G
    I -- Roll key --> J[Load next page]
    J --> I
    I -- X on a line then confirm --> K[Return selected generate month and day to caller]
    K --> L[End]
    I -- Cmd 01 --> L
```

## 6. Validation Rules

| # | Rule | Source |
|---|---|---|
| V-1 | The month key 999999 is a reserved value meaning "menu enquiry mode"; any other non-zero value is treated as a literal start month and disables selection. | SGM632.RPG lines 47-53 |
| V-2 | The "Start at Generate Month" field is a 6-digit YYYYMM numeric entry; no format validation beyond the field type is performed in the staged source. | SGM632FM.DSPF (WPBIYM 6 numeric) |
| V-3 | Only the characters allowed by the select field (X/E) are accepted in the select column; any other character is silently cleared when the screen is confirmed. | SGM632FM.DSPF (SEL CHECK(ER)); SGM632.RPG selection loop |

## 7. Data Entities

| Business entity | Physical file | Role |
|---|---|---|
| Generation date record (shared generation-date table, all batch programs) | SGMPTB | Read-only subfile source; keyed by program ID and generate month |
| System control | MENUCTL | Read-only; supplies the system name shown in the header and command line |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM632C2 | Menu entry controller for this module (SEN500 caller) | Available (staged in the shared SGM632 folder) |
| SGM632 | Main subfile enquiry program (called by SGM632C2) | Available (staged in the shared SGM632 folder) |
| DAT508 | Returns the current system date with century (header display) | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY for display) | Available (CTLSRC) |
| MENUCTL | System control table access (system name / command line) | Available (CTLSRC) |

Programs referenced by name only (record keys, never called): SEN500 (this entry's
record key, enrolment generation), SPM649 (S561 entry), SST979 (SMS reminder entry).
The GETDAT/DATCHG/DAT505/DAT507 chain in the controllers is commented out.

### Database Files Used

| File | Access |
|---|---|
| SGMPTB | Relative/sequential read (SETLL by program ID and month) |
| MENUCTL | CHAIN (key 1) then CLOSE |

## 9. Security and Authorization

- The controller performs NO authority check (no SGM580, no GETUSR). See BR-001.
- The MENUCTL table is opened in update-capable mode but is only read; no records are
  written by this module.
- The module is read-only against SGMPTB: no write, update or delete operations exist
  in the staged source.
- Access control therefore relies on the calling menu and IBM i object authority.

## 10. Error Messages

No error message table is defined in the staged source for this module (the display
file has no ERR message text). If the search key does not match any record, the
subfile is simply empty (no detail lines).

## 11. Known Gaps and Business Risks

- **SGMPTB definition not staged**: the physical file definition (field list, key) is
  not in the staging area; field behaviour is inferred from the RPG and DSPF usage
  only. The file definition is marked "Not found" in Appendix A of the Functional
  Specification.
- **Blank title for the SMS entry**: the title branch for the SST979 caller (SGM632C3)
  is commented out, so that entry shows no title in the header area (see BR-007 of the
  S561 wiki / BR-011 here).
- **Shared program risk**: one program serves three menu entries; a bug or change made
  for one entry affects all three.
- **Commented-out controller date chain**: the controllers still contain the
  superseded date-utility call chain (GETDAT/DATCHG/DAT505/DAT507) fully commented
  out -- retained for reference only (change 02/05/2017).
- **No user authority check**: the module relies entirely on menu and object
  authority; there is no per-program usage log or minimum-level gate in source.

## 12. Considerations for Modernisation

- Replace the three near-identical controllers with a single parameterised wrapper
  (or pass the program key via one menu call) to reduce divergence risk.
- The month-key 999999 sentinel and the indicator-based "select enabled" logic would
  become a simple mode flag in a modern UI.
- The generation-date table and its per-program scoping map directly to a relational
  table keyed by (program, generate month).
- Reintroduce (or formally remove) the SST979 title branch to keep the screen title
  consistent for all three entries.
- The fixed 14-line subfile and roll-key paging can be replaced by a paged grid with
  free-text month filtering.
