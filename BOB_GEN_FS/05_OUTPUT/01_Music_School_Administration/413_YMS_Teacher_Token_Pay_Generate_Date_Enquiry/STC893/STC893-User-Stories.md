# YMS Tchr Token Pay Generate Dt Enq
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories for the YMS Teacher Token Pay Generate Date
Enquiry module (STC893). Each story is traced to the staged source code
(01_SOURCE_FILE\STC893_YMS_Teacher_Token_Pay_Generate_Dt_Enq\STC893.RPG and
STC893FM.DSPF). Roles are expressed in plain business terms: "school administration
user" (payroll or teacher-administration staff reviewing the incentive generate dates).

---

## Metadata

| Property | Value |
|---|---|
| Module | YMS Tchr Token Pay Generate Dt Enq |
| Primary Program | STC893 |
| Controller | None -- no CLP wrapper (direct call from menu/job) |
| Menu | YMS Tchr Token Pay Generate Dt Enq (YMS Teacher Payroll / Token area) |
| Access Level | No application-level check; menu access + IBM i object authority |
| Source Files | STC893.RPG (124 lines), STC893FM.DSPF (83 lines) |

---

## Story Map Overview

| Epic | Theme | Stories |
|---|---|---|
| Epic 1 | Review generate-date records | US-001, US-002, US-003 |
| Epic 2 | Session control | US-004 |

---

## How to Access This Module

From the Music School Administration menu, select the YMS Tchr Token Pay Generate Dt
Enq option. There is no CLP wrapper and no SGM580 check; the program opens the
subfile enquiry screen directly, pre-loaded from the current year-month.

---

## Epic 1: Review Generate-Date Records

### US-001 | View generate-date records from the current month

**As a** school administration user
**I want to** see the token incentive generate-date records starting from the current
month when I open the enquiry
**So that** I can quickly check the upcoming/current processing months without typing
anything.

**Acceptance Criteria:**
- [ ] On open, "Start at Process Month" defaults to the current system year-month
      (system date divided by 100).
- [ ] The program positions in the generate-date table at that month and reads forward,
      loading up to 15 rows onto the subfile.
- [ ] Each row shows: Process Month, Process Item Day, Item Start Month, End Month,
      Number of Months, Process (update) Date (DD/MM/YYYY), Updated Time, Updated By.
- [ ] The first row of the page is highlighted as the current record.

Source: STC893.RPG lines 29-46 (default month + initial NEWOPT), 90-123 (LDSFLE row
load); STC893FM.DSPF lines 59-74 (field labels and subfile definition).

---

### US-002 | Start the listing at a chosen process month

**As a** school administration user
**I want to** change the "Start at Process Month" value
**So that** I can view generate-date records from an earlier or later month.

**Acceptance Criteria:**
- [ ] The start-month field is the screen's CHANGE field; changing it reloads the
      subfile from the new month.
- [ ] No format or range validation is performed; an out-of-range month simply yields
      no rows (flagged as a gap -- see Known Gaps).
- [ ] Only the first 15 records from the new position load; there is no page-down key.

Source: STC893FM.DSPF line 33 (CHANGE(02)); STC893.RPG lines 58-61 (reload on 02).

---

### US-003 | See who last updated each record and when

**As a** school administration user
**I want to** see the updater's name and the update date/time on each row
**So that** I can trace when each generate-date record was last maintained.

**Acceptance Criteria:**
- [ ] The stored update date (YYYYMMDD) is converted to DD/MM/YYYY for display.
- [ ] The stored update time is displayed as stored.
- [ ] The updater's user name is resolved from the School User Master by the record's
      update-user number; if the lookup fails the column is blank.

Source: STC893.RPG lines 102-112.

---

## Epic 2: Session Control

### US-004 | Exit the enquiry

**As a** school administration user
**I want to** leave the enquiry with one key
**So that** I can return to the menu.

**Acceptance Criteria:**
- [ ] Cmd01 (Return) ends the program; the footer line shows "Cmd 01 = Return".
- [ ] No data is written by the program at any point (read-only enquiry).

Source: STC893.RPG line 51 (KA -> END); STC893FM.DSPF lines 32, 82.

---

## Known Gaps and Business Risks

- **Dead selection code:** the "subfile not empty" test branches both lead back to the
  screen loop; any intended row-selection/detail behaviour cannot be determined from
  source code.
- **No paging:** only 15 rows load; no scroll/page keys exist in the program.
- **No start-month validation:** arbitrary input is accepted.
- **No application-level authorisation** (no SGM580); read-only exposure only.

---

## Considerations for Modernisation

- Add paging and month-range filtering.
- Re-implement or retire DAT508 / DAT507.
- Confirm the intended selection behaviour (if any) with business owners.

---

*End of STC893 User Stories -- Business View v2.0*