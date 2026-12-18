# Lic/SAT Teacher Token Rate Mtd
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories for the Lic/SAT Teacher Token Rate Mtd module
(SFC818). Each story is traced to the staged source code
(01_SOURCE_FILE\SFC818_LIC_SAT_Teacher_Token_Rate_Mtd\SFC818.RPG and SFC818FM.DSPF).
Roles are expressed in plain business terms: "school administration user" (payroll or
teacher-administration staff maintaining the Licensee/SAT teacher rate table).

SFC818 is a structural clone of STC904 (S411) for Licensee/SAT teachers; the stories
mirror the STC904 set with the licensee-specific programs (SFC815 search, SFC819 print).

---

## Metadata

| Property | Value |
|---|---|
| Module | Lic/SAT Teacher Token Rate Mtd |
| Primary Program | SFC818 |
| Controller | None -- no CLP wrapper (direct call from menu/job) |
| Menu | Lic/SAT Teacher Token Rate Mtd (Licensee/SAT teacher area) |
| Access Level | No application-level check; menu access + IBM i object authority |
| Source Files | SFC818.RPG (515 lines), SFC818FM.DSPF (162 lines) |

---

## Story Map Overview

| Epic | Theme | Stories |
|---|---|---|
| Epic 1 | Browse and locate rate bands | US-001, US-002 |
| Epic 2 | Maintain rate bands | US-003, US-004, US-005 |
| Epic 3 | Reporting | US-006 |

---

## How to Access This Module

From the Music School Administration menu, select the Lic/SAT Teacher Token Rate Mtd
option. There is no CLP wrapper and no SGM580 check; the program opens the browse screen
(SCRN1) directly. Note: the SCRN1 date label reads "Start Month" but the field accepts
the full effective date (see Known Gaps).

---

## Epic 1: Browse and Locate Rate Bands

### US-001 | Browse licensee teacher token rate bands with the roll keys

**As a** school administration user
**I want to** roll through the existing licensee teacher token rate bands
**So that** I can review the current Licensee/SAT incentive rate structure.

**Acceptance Criteria:**
- [ ] SCRN1 opens showing a band's Effective Date (labelled "Start Month") and Working
      Hrs From.
- [ ] The roll-up key reads forward from the first record; at EOF the key fields blank.
- [ ] The roll-down key wraps to the last record (highest key) and blanks past the top.
- [ ] Dates are displayed in DD/MM/YYYY.

Source: SFC818.RPG lines 99-140.

---

### US-002 | Search and pick an existing band (Cmd03)

**As a** school administration user
**I want to** search the rate table and pick a record
**So that** I can load a known band without typing its key values.

**Acceptance Criteria:**
- [ ] Cmd03 on SCRN1 calls the shared enquiry program SFC815 in maintenance mode ('M').
- [ ] A pick copies the effective date and working hours from onto SCRN1 (DD/MM/YYYY).
- [ ] No selection (zero date) redisplays SCRN1 unchanged.
- [ ] Cmd07 is still required to load the band (existence + lock checks apply).

Source: SFC818.RPG lines 63-81.

---

## Epic 2: Maintain Rate Bands

### US-003 | Add a new licensee teacher token rate band (Cmd09)

**As a** school administration user
**I want to** define a new token incentive band for Licensee/SAT teachers
**So that** payroll can apply the correct incentive rate to their teaching hours.

**Acceptance Criteria:**
- [ ] Cmd09 clears all fields and opens SCRN2 in create-new mode.
- [ ] Full validation on Cmd07: effective date (not zero, valid, year range), end date
      (optional, valid, after start, not past), hours from (not zero), description (not
      blank), hours to (not zero, >= hours from), token % (not zero).
- [ ] Duplicate key and date x hours overlap checks reject clashing bands.
- [ ] Audit fields stamped from the user number (MENUPRF) and system date/time.
- [ ] Returns to SCRN1 after a successful write.

Source: SFC818.RPG lines 89-97, 273-434, 438-457.

---

### US-004 | Update a future-dated band (Cmd07)

**As a** school administration user
**I want to** amend a licensee band whose effective date has not arrived
**So that** I can correct its end date, hours-to, description, or percentage.

**Acceptance Criteria:**
- [ ] Cmd07 on SCRN1 loads the band by effective date + hours from; locked records go
      through DEV500; missing bands show "does not exist".
- [ ] Only bands not yet in effect are editable.
- [ ] Update changes description, hours to, end date, rate + update audit only; key
      parts and created audit are preserved.

Source: SFC818.RPG lines 190-258, 458-472.

---

### US-005 | View an in-effect band (display-only)

**As a** school administration user
**I want to** inspect a licensee band already in effect
**So that** I can verify the rates currently applying.

**Acceptance Criteria:**
- [ ] Fields are protected/output-only for in-effect bands.
- [ ] Cmd07 help line suppressed; Cmd24 offered but unhandled (gap).
- [ ] Last Updated By/Date/Time shown; updater name resolved from SCHUSR when possible.

Source: SFC818.RPG lines 220-225, 250-257; SFC818FM.DSPF field attributes.

---

## Epic 3: Reporting

### US-006 | Print the Licensee Teacher Token Incentive Rate List (Cmd05)

**As a** school administration user
**I want to** produce a printed listing of the licensee rate table
**So that** I have an archival copy.

**Acceptance Criteria:**
- [ ] Cmd05 calls SBMPGM with program name SFC819; no interactive printing occurs.
- [ ] The batch program prints every record of the licensee rate table.

Source: SFC818.RPG lines 83-87, 479-482.

---

## Known Gaps and Business Risks

- **Cmd24 dead key** on SCRN2 (in-effect bands): no handling in the program.
- **SCRN1 label mismatch:** "Start Month.....:" labels an 8-digit date field.
- **Inherited lock message** (ERR,4, LMS course id text).
- **No application-level authorisation** (no SGM580).
- **No delete/re-key function** for in-effect bands.

---

## Considerations for Modernisation

- Consider merging SFC818 with STC904 behind a teacher-category parameter; the two
  programs are line-for-line clones.
- Replace the full-scan clash check with database constraints.
- Re-implement or retire DAT508 / DAT507 / SGM525 / DAT506.
- Resolve Cmd24 and the lock message with business owners before re-hosting.

---

*End of SFC818 User Stories -- Business View v2.0*