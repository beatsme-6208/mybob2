# Exam Grade Incentive Generate Enq
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the Exam Grade Incentive Generate Enq module (S499, SXM716), written in
plain business language. Acceptance criteria are traceable to the staged source (SXM716.RPG,
SXM716FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S499 -- Exam Grade Incentive Generate Enq |
| Primary Program | SXM716 |
| Controller | None (no CLP staged -- direct menu call) |
| Menu | Exam / Teacher Payroll area -- exact menu option number not confirmed from source code |
| Access Level | Menu-level; no in-program SGM580 gate |
| Source Files | 01_SOURCE_FILE\SXM716_Exam_Grade_Incentive_Generate_Enq\ (SXM716.RPG, SXM716FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Browsing the rate master | US-001, US-002, US-003, US-004 |
| Epic 2: Exit | US-005 |

## How to Access This Module

From the Music School Administration menu, select the option for Exam Grade Incentive
Generate Enq. No CLP wrapper -- authorisation is enforced by the calling menu and IBM i
object authority.

---

## Epic 1: Browsing the rate master

### US-001 | Browse the incentive rate master

**As a** school administration user,
**I want** to see every exam grade incentive rate with its validity window, per-student
percentage and amount, and last-update date,
**so that** I can review how incentives are configured.

#### Acceptance Criteria

- The result list shows exam code, exam name, start month, end month, per-student percent,
  per-student amount, and update date (converted to DDMMYYYY).
- With no filters the full rate master is listed.
- Source: SXM716.RPG LDSFLE row build (lines 184-207); SXM716FM.DSPF SCRN2.

### US-002 | Filter by exam code

**As a** school administration user,
**I want** to narrow the list to one exam code,
**so that** I can review a single exam's rate.

#### Acceptance Criteria

- Blank code = all exams; the name display reads "(Blank for all)".
- A non-blank code is validated against the exam master; a miss shows an error and reloads.
- With a code entered the file is positioned on that code and only its records are read.
- Source: SXM716.RPG lines 80-91, 162-165.

### US-003 | Filter by record status (active / inactive)

**As a** school administration user,
**I want** to switch between Active ('A', the default) and Inactive ('I') status views,
**so that** I can see current rates separately from lapsed ones.

#### Acceptance Criteria

- 'A' lists rates whose window covers the current system month.
- 'I' lists the remaining records per the coded inactive rule (not-yet-started open-ended
  rates hidden; records with an end month listed).
- Typing '?' prompts the status value table (SZSTSF) via TBLF03 and shows the description.
- Source: SXM716.RPG lines 94-115, 167-182.

### US-004 | Page through long result lists

**As a** school administration user,
**I want** the roll keys to page the 12-row list,
**so that** I can review more than one page of rates.

#### Acceptance Criteria

- The subfile shows 12 data rows per page; roll-up/roll-down keys page the list.
- Source: SXM716FM.DSPF (SFLSIZ 14, SFLPAG 13, ROLLUP(03) on N55); SCRN3 "Roll Keys to Page".

---

## Epic 2: Exit

### US-005 | Return to the menu without changing anything

**As a** school administration user,
**I want** Cmd01 to leave immediately,
**so that** I can back out of the enquiry.

#### Acceptance Criteria

- Cmd01 exits the program; the module performs no writes at all.
- Source: SXM716.RPG line 75 (KA GOTO END); no output file operations in the source.

---

## Known Gaps and Business Risks

- An invalid exam code shows the misleading text "Status input is not VALID." (ERR,1).
- ERR,2 ("From Exam Month must be in YYYYMM format.") is declared but never used.
- The 'I' status compound condition is documented exactly as coded; intent needs business
  confirmation.

## Considerations for Modernisation

- Fix error mapping, confirm 'I' semantics, and replace the sequential scan with keyed
  paging.

---

*End of SXM716 User Stories (Business View v2.0)*