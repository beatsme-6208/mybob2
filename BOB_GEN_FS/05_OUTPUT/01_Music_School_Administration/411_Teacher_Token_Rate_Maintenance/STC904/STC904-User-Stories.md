# Teacher Token Rate Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories for the Teacher Token Rate Maintenance module
(STC904). Each story is traced to the staged source code
(01_SOURCE_FILE\STC904_Teacher_Token_Rate_Maintenance\STC904.RPG and STC904FM.DSPF).
Roles are expressed in plain business terms: "school administration user" (the payroll
or teacher-administration staff who maintain the rate table).

---

## Metadata

| Property | Value |
|---|---|
| Module | Teacher Token Rate Maintenance |
| Primary Program | STC904 |
| Controller | None -- no CLP wrapper (direct call from menu/job) |
| Menu | Teacher Token Rate Maintenance (Teacher Payroll / Token area) |
| Access Level | No application-level check; menu access + IBM i object authority |
| Source Files | STC904.RPG (515 lines), STC904FM.DSPF (162 lines) |

---

## Story Map Overview

| Epic | Theme | Stories |
|---|---|---|
| Epic 1 | Browse and locate rate bands | US-001, US-002 |
| Epic 2 | Maintain rate bands | US-003, US-004, US-005 |
| Epic 3 | Reporting | US-006 |

---

## How to Access This Module

From the Music School Administration menu, select the Teacher Token Rate Maintenance
option. There is no CLP wrapper and no SGM580 check; the program opens the browse screen
(SCRN1) directly. The screen header shows the system name from System Control, and the
user's user number is resolved from the User Profile Access file for audit stamping.

---

## Epic 1: Browse and Locate Rate Bands

### US-001 | Browse token rate bands with the roll keys

**As a** school administration user
**I want to** roll through the existing teacher token rate bands on the browse screen
**So that** I can review the current incentive rate structure before adding or changing
a band.

**Acceptance Criteria:**
- [ ] SCRN1 opens showing a band's Effective Date and Working Hrs From.
- [ ] The roll-up key reads forward through the table from the first record; when the
      end of the table is reached, the key fields are blanked and the screen returns
      without a record.
- [ ] The roll-down key reads backward and wraps to the last record (highest key) when
      the top of the table is reached; past the top, the key fields are blanked.
- [ ] Dates are displayed in DD/MM/YYYY (converted from the stored YYYYMMDD form).

Source: STC904.RPG lines 99-140 (roll-up / roll-down processing).

---

### US-002 | Search and pick an existing band (Cmd03)

**As a** school administration user
**I want to** search the rate table by effective date / working hours from and pick a
record
**So that** I can load a known band without typing its key values.

**Acceptance Criteria:**
- [ ] Cmd03 on SCRN1 calls the shared enquiry program STC894 in maintenance mode ('M').
- [ ] If the user picks a record, its effective date and working hours from are copied
      onto SCRN1 (date shown as DD/MM/YYYY) and the screen redisplays.
- [ ] If the search returns nothing (zero date), SCRN1 redisplays unchanged.
- [ ] The picked band is not loaded into the maintenance screen until Cmd07 is pressed
      (which runs the existence and lock checks).

Source: STC904.RPG lines 63-81 (Cmd03 branch).

---

## Epic 2: Maintain Rate Bands

### US-003 | Add a new token rate band (Cmd09)

**As a** school administration user
**I want to** define a new token incentive band (date range, hours range, percentage,
description)
**So that** the payroll system can apply the correct incentive rate to teacher teaching
hours.

**Acceptance Criteria:**
- [ ] Cmd09 on SCRN1 clears all fields and opens SCRN2 in create-new mode.
- [ ] On Cmd07 the program validates: effective date (not zero, valid DDMMYYYY via
      SGM525, within year range via DAT506), end date (optional; if entered: valid,
      within year range, after the effective date, not before the system date), working
      hours from (not zero), description (not blank), working hours to (not zero and
      >= hours from), token % (not zero).
- [ ] The program rejects a band whose effective date + hours from duplicate an existing
      band ("Teacher Token rate already exist with same start date.").
- [ ] The program rejects a band whose date range and hours range overlap any existing
      band ("Teacher Token incentive rate clashes with existing rec."); a zero end date
      on an existing record is treated as ending 99-99-9999 during the scan.
- [ ] On success the record is written with created-by/time/date and updated-by/time/
      date audit fields stamped from the current user number and system date/time, and
      the program returns to SCRN1.

Source: STC904.RPG lines 89-97 (Cmd09), 273-434 (create-new validation + clash checks),
438-457 (write with audit fields).

---

### US-004 | Update a future-dated band (Cmd07)

**As a** school administration user
**I want to** amend a band whose effective date has not yet arrived
**So that** I can correct its end date, hours-to, description, or percentage before it
takes effect.

**Acceptance Criteria:**
- [ ] Cmd07 on SCRN1 loads the band identified by effective date + working hours from;
      a locked record triggers the shared lock handler (DEV500) with retry; a missing
      band shows "Teacher Token Incentive rate does not exist."
- [ ] A band whose start date is after the system date is editable on SCRN2.
- [ ] On Cmd07 the program validates description, working hours to (not zero, >= hours
      from), end date rules, and token % (not zero).
- [ ] The update changes only description, working hours to, end date, and token %;
      the effective date and working hours from remain unchanged (key parts).
- [ ] Updated-by user number, time, and date are restamped; created audit fields are
      preserved.

Source: STC904.RPG lines 190-258 (load), 458-472 (update branch).

---

### US-005 | View an in-effect band (display-only)

**As a** school administration user
**I want to** inspect a band that is already in effect
**So that** I can verify the rates currently applying to teaching hours.

**Acceptance Criteria:**
- [ ] When the loaded band's effective date is on or before the system date, SCRN2 shows
      all fields as protected/output-only.
- [ ] The Cmd07 (Accept) help line is suppressed for in-effect bands.
- [ ] Cmd24 is offered on the command line for in-effect bands, but the program contains
      no Cmd24 handling; pressing it has no effect (flagged as a gap -- see Known Gaps).
- [ ] The Last Updated By / Last Updated Date / Time fields show the stored audit values;
      the updater name is resolved from the School User Master when possible.

Source: STC904.RPG lines 220-225 (in-effect flag), 250-257 (updater name);
STC904FM.DSPF lines 68-69, 99-139 (field protection under the in-effect indicator).

---

## Epic 3: Reporting

### US-006 | Print the Teacher Token Incentive Rate List (Cmd05)

**As a** school administration user
**I want to** produce a printed listing of the whole rate table
**So that** I have a paper/ archival copy of the current incentive structure.

**Acceptance Criteria:**
- [ ] Cmd05 on SCRN1 calls SBMPGM with program name STC905; no interactive printing
      occurs in this module.
- [ ] The batch program prints every record of the rate table with effective date, end
      date, description, hours from, hours to, and rate %.

Source: STC904.RPG lines 83-87, 479-482 (PRINT subroutine); STC905.RPG (batch listing).

---

## Known Gaps and Business Risks

- **Cmd24 dead key:** the display file offers Cmd24 for in-effect bands, but no handling
  exists in the program. Any intended delete/void capability cannot be determined from
  source code.
- **Inherited lock message:** the record-lock warning shown via DEV500 is
  "Determine who is using LMS course id before pressing Cmd 05." -- text from a
  different module.
- **No application-level authorisation:** no SGM580 check; access control depends on
  menu configuration and IBM i object authority.
- **No delete/re-key function:** in-effect bands cannot be altered through this module.

---

## Considerations for Modernisation

- Replace the full-scan clash check with a database range constraint or indexing.
- Re-implement or retire the four date utilities (DAT508, DAT507, SGM525, DAT506).
- Decide the intended Cmd24 behaviour (delete? void?) with business owners before any
  re-host.
- Preserve the audit stamping semantics (create trio on insert, update trio on change).

---

*End of STC904 User Stories -- Business View v2.0*