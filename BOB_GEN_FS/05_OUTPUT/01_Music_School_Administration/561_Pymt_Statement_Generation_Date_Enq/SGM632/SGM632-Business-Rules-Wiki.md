# Pymt Statement Generation Date Enq
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes, in business language, the rules that govern the
**Pymt Statement Generation Date Enquiry** module (S561). The module lists the monthly
payment-statement generation dates maintained for the payment statement generation
program, and lets the user select a generate month and day.

The underlying program (SGM632) is shared by three menu entries:

| Menu entry | Caller CLP | Program ID passed as record key | Title shown |
|---|---|---|---|
| Pymt Statement Generation Date Enq (S561, THIS module) | SGM632CL | SPM649 | Statement Generation Date Enquiry |
| Enrolment Generate Date Enquiry (S537) | SGM632C2 | SEN500 | Enrolment Generation Date Enquiry |
| Payment Due Dt SMS Reminder Send Dt Enq (other) | SGM632C3 | SST979 | (title branch commented out -- blank) |

This document covers the SGM632CL (SPM649) entry. The SGM632C2 (SEN500) controller
behaviour is documented in the S537 package (`537_Enrolment_Generate_Date_Enquiry`)
and is cross-referenced here rather than duplicated.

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

The system keeps, for each batch/report program, a list of per-month "generation
date" records (a month, a day, a remark, and audit fields). These records drive
when the related batch processing (payment statement generation, enrolment
generation, SMS reminders) is run for a given month.

This module is a read-only subfile enquiry into those generation-date records,
filtered to the payment statement program (record key program ID SPM649). The user
can:

- change the "Start at Generate Month" search field (YYYYMM) and re-display the list;
- roll to the next page (14 lines per page);
- mark a line with "X" to select its generate month and day, which the program
  returns to its caller.

The screen header shows the system name (fetched from the system control table),
the system date and time, and a title that identifies which of the three shared
entries is in use.

## 2. How to Access This Module

- From the menu: select **Pymt Statement Generation Date Enq** (S561). The menu
  runs SGM632CL, which in turn runs SGM632 in enquiry mode (month key 999999).
- The same screen can be reached from the S537 menu (Enrolment Generate Date
  Enquiry) -- see the S537 package for that entry point.
- The calling CLP does NOT perform a program-level user-authority check; access
  is controlled by the calling menu and by IBM i object authority.

## 3. User Stories

Short list -- full stories in `SGM632-User-Stories.md`:

1. US-001 View payment statement generation dates
2. US-002 Search from a specific generate month
3. US-003 Page through the generation date list
4. US-004 Select a generate month and day
5. US-005 View generation dates in read-only mode (caller-specified month)

## 4. Business Rules

### BR-001: No program-level authority check
The entry CLP (SGM632CL) contains no call to an authority program (no SGM580, no
GETUSR). Access to the module is enforced by the calling menu and by IBM i object
authority.
Source: SGM632CL (no CALL to SGM580/GETUSR; only CALL PGM(SGM632)).

### BR-002: Menu entry always runs in enquiry (selectable) mode
SGM632CL always passes the month key 999999 to SGM632 (the day parameter is passed
as zero). A month key of 999999 tells the program it was started from a menu: the
search starts at the beginning of the list and the "X" select function is enabled.
The older CLP logic that computed the current system month from the date utility
chain (GETDAT/DATCHG/DAT505/DAT507) is present but fully commented out, replaced
by the fixed 999999 value (change dated 02/05/2017, "for Enq only").
Source: SGM632CL lines 11-13 and 23-30; SGM632.RPG lines 47-53 (month key 999999 test).

### BR-003: The list is scoped to the payment statement program
The search key is the two-part key of the generation-date table: the program ID
(passed by the caller, SPM649 for this entry) and the generate month. Only
generation-date records belonging to that program are ever displayed; the S537
entry (SEN500) and the SMS entry (SST979) see their own records.
Source: SGM632.RPG NEWOPT (KLIST of program ID + month; SETLL on SGMPTB).

### BR-004: Default search month is the beginning of the list
When started from the menu (month key 999999), the "Start at Generate Month"
search field is defaulted to 0 (i.e. the first month for the program), not to the
current system month. A change dated 12/04/2024 replaced the previous logic that
derived the default month from the system date; the screen date (with century)
is still fetched and displayed in the header.
Source: SGM632.RPG lines 36-50 (dated 12/04/2024 changes; system-date conversion block superseded).

### BR-005: Selection returns the generate month and day to the caller
When the user marks a subfile line with "X" and confirms (in menu mode only), the
program copies the selected line's generate month and day into its output
parameters and ends. The calling program can therefore use the user's choice as
the generation month/day for its run.
Source: SGM632.RPG lines 110-115 (SEL = 'X' test with the menu-mode indicator; Z-ADD of month and day to the output parameters).

### BR-006: Selection is disabled when a specific month was passed in
If SGM632 is called with a month key other than 0 or 999999 (i.e. a calling
program positions the enquiry at a particular month), the menu-mode indicator is
off and the "X" selection is ignored -- the screen behaves as view-only and the
search starts at the passed-in month.
Source: SGM632.RPG lines 47-53 (indicator set only for 999999); line 111 (SEL test requires the menu-mode indicator on).

### BR-007: The screen title depends on which caller started the program
The title area is blank by default, then:
- caller SPM649 (this entry) shows "Statement Generation Date Enquiry";
- caller SEN500 (S537 entry) shows "Enrolment Generation Date Enquiry";
- the branch for caller SST979 (SMS reminder entry, which would show "Payment Due Dt SMS Reminder Send Dt Enq") is commented out in the current source, so that entry displays a blank title.
Source: SGM632.RPG lines 61-71 and the 3-line title table at the end of the file.

### BR-008: Dates are stored year-month-day and shown day-month-year
The generate-date field on the subfile is stored as a numeric year-month-day value
and is converted to day-month-year display format for the screen by the date
conversion utility (DAT507).
Source: SGM632.RPG LDSFLE subroutine (DAT507 call, YMD to DMY).

### BR-009: Screen page size is 14 lines
The subfile holds 15 records but displays 14 per page; the roll key reads the next
page from the file, the CHG key re-runs the search with the new "Start at
Generate Month" value, and Cmd 01 (Enter/Clear on the command line) ends the
program.
Source: SGM632FM.DSPF (SFLSIZ(0015) / SFLPAG(0014)); SGM632.RPG main loop (02 = change, 03 = rollup, KA = end).

### BR-010: The three caller entries share one program and one screen definition
SGM632, SGM632CL, SGM632C2, SGM632C3 and the display file are one shared set. Any
change to the program affects all three menu entries. This entry (S561) is the
SPM649 payment-statement caller; S537 is the SEN500 enrolment caller.
Source: SGM632CL / SGM632C2 / SGM632C3 (each passes a different 8-character program ID).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Pymt Statement Generation Date Enq S561] --> B[SGM632CL: build parameters, program ID SPM649, month key 999999, day 0]
    B --> C[SGM632 entry: fetch system date with century]
    C --> D[Menu mode detected: default month 0, select enabled]
    D --> E[Fetch system title from MENUCTL]
    E --> F[Set screen title for caller SPM649]
    F --> G[Search generation dates for SPM649 from month 0]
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
| Payment statement generation date (shared generation-date table) | SGMPTB | Read-only subfile source; keyed by program ID and generate month |
| System control | MENUCTL | Read-only; supplies the system name shown in the header and command line |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM632 | Main subfile enquiry program (called by SGM632CL) | Available (staged in this module's folder) |
| DAT508 | Returns the current system date with century (header display) | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY for display) | Available (CTLSRC) |

Programs referenced by name only (never called by this module): SPM649 (record
key, payment statement generation), SEN500 (S537 entry), SST979 (SMS entry). The
GETDAT/DATCHG/DAT505/DAT507 chain in the CLP is commented out.

### Database Files Used

| File | Access |
|---|---|
| SGMPTB | Relative/sequential read (SETLL by program ID and month) |
| MENUCTL | CHAIN (key 1) then CLOSE |

## 9. Security and Authorization

- The CLP performs NO authority check (no SGM580, no GETUSR). See BR-001.
- The MENUCTL table is opened in update-capable mode (UC) but is only read; no
  records are written by this module.
- The module is read-only against SGMPTB: no write, update or delete operations
  exist in the staged source.
- Access control therefore relies on the calling menu and IBM i object authority.

## 10. Error Messages

No error message table is defined in the staged source for this module (the
display file has no ERR message text). If the search key does not match any
record, the subfile is simply empty (no detail lines).

## 11. Known Gaps and Business Risks

- **SGMPTB definition not staged**: the physical file definition (field list, key)
  is not in the staging area; field behaviour is inferred from the RPG and DSPF
  usage only. The file definition is marked "Not found" in Appendix A of the
  Functional Specification.
- **Blank title for the SMS entry**: the title branch for the SST979 caller is
  commented out, so that entry shows no title in the header area (see BR-007).
- **Shared program risk**: one program serves three menu entries; a bug or change
  made for one entry affects all three.
- **Commented-out CLP date chain**: the CLP still contains the superseded
  date-utility call chain (GETDAT/DATCHG/DAT505/DAT507) fully commented out --
  retained for reference only (change 02/05/2017).
- **No user authority check**: the module relies entirely on menu and object
  authority; there is no per-program usage log or minimum-level gate in source.

## 12. Considerations for Modernisation

- Replace the three near-identical CLPs with a single parameterised wrapper
  (or pass the program key via one menu call) to reduce divergence risk.
- The month-key 999999 sentinel and the indicator-based "select enabled" logic
  would become a simple mode flag in a modern UI.
- The generation-date table and its per-program scoping map directly to a
  relational table keyed by (program, generate month).
- Reintroduce (or formally remove) the SST979 title branch to keep the screen
  title consistent for all three entries.
- The fixed 14-line subfile and roll-key paging can be replaced by a paged grid
  with free-text month filtering.
