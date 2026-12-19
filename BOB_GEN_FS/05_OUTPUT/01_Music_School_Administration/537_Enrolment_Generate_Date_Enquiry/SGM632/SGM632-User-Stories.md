# Enrolment Generate Date Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This document lists the user stories for the **Enrolment Generate Date Enquiry** module
(S537). The module is the SGM632C2 (SEN500) entry of a shared subfile enquiry program
that lets the user view and select the monthly enrolment generation date. The full
business rules are in `SGM632-Business-Rules-Wiki.md`; the complete functional design is
in `SGM632-Complete-Functional-Specification.md`. The shared program behaviour is also
documented for the sibling entry S561
(`561_Pymt_Statement_Generation_Date_Enq\SGM632`).

## Metadata

| Item | Value |
|---|---|
| Module | S537 -- Enrolment Generate Date Enquiry |
| Primary Program | SGM632 (shared subfile enquiry RPG) |
| Controller | SGM632C2 (menu entry CLP, program key SEN500) |
| Menu | Enrolment Generate Date Enquiry (S537) |
| Access Level | None in source -- no SGM580/GETUSR call in the staged controller; access enforced by the calling menu and IBM i object authority |
| Source Files | SGM632C2.CLP, SGM632CL.clp, SGM632C3.CLP, SGM632.RPG, SGM632FM.DSPF (staged folder 01_SOURCE_FILE\SGM632_Pymt_Statement_Generation_Date_Enq) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and View Generation Dates | US-001, US-002, US-003 |
| Epic 2: Choose the Generation Date | US-004, US-005 |

## How to Access This Module

From the menu: select **Enrolment Generate Date Enquiry** (S537). The menu runs the
controller SGM632C2, which starts the shared enquiry program SGM632 scoped to the
enrolment generation program (record key SEN500) in menu (selectable) mode. No
program-level user authority check exists in the staged controller.

## Epic 1: Access and View Generation Dates

### US-001 | View enrolment generation dates

As a **school administration user** responsible for enrolment processing, I want to
**see the list of enrolment generation dates (month, day, remark, updated date and
updated by)** so that **I can check which generation date is planned for each month**.

Acceptance Criteria:
- The screen shows the title "Enrolment Generation Date Enquiry" and the system name,
  date and time in the header.
- The subfile lists the generate month (YYYYMM), day, remark, updated date
  (DD/MM/YYYY) and updated-by user ID for enrolment (SEN500) records only.
- The list starts at the first month for the program (default search month 0).
- No records for other programs (SPM649, SST979) are shown.

### US-002 | Search from a specific generate month

As a **school administration user**, I want to **enter a "Start at Generate Month"
(YYYYMM) and re-run the search** so that **I can jump directly to the month I am
interested in instead of paging from the top**.

Acceptance Criteria:
- Changing the month field and pressing the CHG command re-displays the list starting
  at that month.
- The entered month is a 6-digit YYYYMM value.
- If no record matches, the subfile is shown empty (no error text).

### US-003 | Page through the generation date list

As a **school administration user**, I want to **roll to the next page of the list**
so that **I can review all months when there are more than 14 records**.

Acceptance Criteria:
- Each page shows up to 14 subfile lines (the subfile buffer holds 15).
- The roll key loads the next page from the table.
- Cmd 01 ends the program without returning a selection.

## Epic 2: Choose the Generation Date

### US-004 | Select a generate month and day

As a **school administration user** running enrolment generation, I want to **mark a
line with "X" and confirm** so that **the selected generate month and day are returned
to my calling program for the run**.

Acceptance Criteria:
- Marking "X" in the select column of a subfile line and confirming copies that line's
  generate month and day into the program's output and ends the program.
- Selection is only possible in menu mode (the entry this module uses).
- The select column only accepts X or E (clear) characters.

### US-005 | View generation dates in read-only mode (caller-specified month)

As a **calling batch program** that positions the enquiry at a particular month, I want
**the screen to show records from that month and ignore any selection** so that **the
enquiry acts as a display only when embedded in another run**.

Acceptance Criteria:
- When a month key other than 0 or 999999 is passed, the search starts at that month.
- The "X" select function is not available in this mode (selection is ignored).
- The screen title is blank in this mode unless the caller matches one of the known
  menu program keys.

## Known Gaps and Business Risks

- No user authority check exists in the staged controller; only menu and object
  authority gate the module.
- The physical file definition of the generation-date table (SGMPTB) is not staged, so
  its full field list and key definition are not provable from source.
- One shared program serves three menu entries; changes for one entry affect all three.
- The SMS reminder entry (SGM632C3 / SST979) shows a blank screen title because its
  title branch is commented out in the shared program.

## Considerations for Modernisation

- A single parameterised controller (program key as parameter) would replace the three
  near-identical CLPs and remove the shared-program divergence risk.
- The 999999 month-key sentinel would become an explicit "menu mode" flag.
- The fixed 14-line subfile with roll-key paging would become a paged grid with month
  filtering.
- The generation-date table keyed by (program, generate month) maps directly to a
  relational table.
