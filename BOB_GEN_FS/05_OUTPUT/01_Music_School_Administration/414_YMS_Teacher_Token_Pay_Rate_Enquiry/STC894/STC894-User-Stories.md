# YMS Teacher Token Pay Rate Enq
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories for the YMS Teacher Token Pay Rate Enquiry
module (STC894, controller STC894CL). Each story is traced to the staged source code
(01_SOURCE_FILE\STC894_YMS_Teacher_Token_Pay_Rate_Enq\STC894.RPG, STC894CL.CLP,
STC894FM.DSPF). Roles are expressed in plain business terms: "school administration
user" (payroll or teacher-administration staff reviewing the rate table), and "the
maintenance module" (STC904, which embeds this enquiry as its Cmd03 search).

---

## Metadata

| Property | Value |
|---|---|
| Module | YMS Teacher Token Pay Rate Enq |
| Primary Program | STC894 |
| Controller | STC894CL (pass-through CLP, no authorisation) |
| Menu | YMS Teacher Token Pay Rate Enq (YMS Teacher Payroll / Token area) |
| Embedded Use | STC904 Cmd03 search, mode 'M' (module S411) |
| Access Level | No application-level check; menu access + IBM i object authority |
| Source Files | STC894.RPG (283 lines), STC894CL.CLP (12 lines), STC894FM.DSPF (156 lines) |

---

## Story Map Overview

| Epic | Theme | Stories |
|---|---|---|
| Epic 1 | Browse and locate rate bands | US-001, US-002 |
| Epic 2 | Inspect a band | US-003 |
| Epic 3 | Pick a band for maintenance | US-004 |
| Epic 4 | Session control | US-005 |

---

## How to Access This Module

From the Music School Administration menu via STC894CL (direct enquiry, mode 'I'), or
embedded inside STC904 via Cmd03 (mode 'M'). There is no SGM580 check in either path.

---

## Epic 1: Browse and Locate Rate Bands

### US-001 | Browse rate bands from a default start date

**As a** school administration user
**I want to** open the rate enquiry and immediately see the relevant rate bands
**So that** I can review the current incentive structure without typing a date.

**Acceptance Criteria:**
- [ ] When no start date is passed, the program scans the rate table from the first
      record and defaults to the first band that is open (zero End Date) or whose End
      Date is on/after the system date.
- [ ] If no open/future band exists, the last record's start date is used.
- [ ] The subfile loads up to 15 rows forward from the start date, showing Sel,
      Effective Date, End Date, Description, Hours From, Hours To, Token %.
- [ ] Dates display as DD/MM/YYYY; the Token % column shows the percentage suffix.

Source: STC894.RPG lines 56-72 (default scan), 191-233 (LDSFLE row load);
STC894FM.DSPF lines 66-83 (headers), 11-30 (subfile row).

---

### US-002 | Change the start date to reposition the listing

**As a** school administration user
**I want to** enter a different "Start at Effective Date"
**So that** I can list bands from another point in time.

**Acceptance Criteria:**
- [ ] The entered date is validated: invalid DDMMYYYY shows "Invalid date entered.";
      out-of-year-range shows the year-range utility's message.
- [ ] A valid date reloads the subfile from the new position.
- [ ] Only the first 15 records load (no paging keys exist).

Source: STC894.RPG lines 94-132; STC894FM.DSPF lines 38, 62-67.

---

## Epic 2: Inspect a Band

### US-003 | Display the full detail of a band (Sel 'I')

**As a** school administration user
**I want to** mark a row 'I' to see the complete band record
**So that** I can read the description, rates, and who last updated it.

**Acceptance Criteria:**
- [ ] Marking Sel 'I' opens the display-only detail screen (SCRN4, "Teacher Token
      Incentive Pay Rate- Enq").
- [ ] The detail shows Description, Effective Date, End Date, Working Hrs From,
      Working Hrs To, Token %, Last Updated By (number + name), Last Updated Date,
      Last Updated Time.
- [ ] The updater name is resolved from the School User Master; if unresolved, only
      the number shows.
- [ ] CF01 returns to the list; the Sel field is cleared.
- [ ] If the detail key no longer matches the file, nothing opens and no message is
      shown (flagged as a gap).
- [ ] The footer legend shows "Sel: I-Enq" in enquiry mode.

Source: STC894.RPG lines 151-157, 237-280 (DSPDTL); STC894FM.DSPF lines 95, 99-156.

---

## Epic 3: Pick a Band for Maintenance

### US-004 | Pick a band from the maintenance module (Sel 'X')

**As a** school administration user working in STC904 (Cmd03)
**I want to** search and mark a band 'X' so it is loaded back into the maintenance
screen
**So that** I do not have to type the band's key values.

**Acceptance Criteria:**
- [ ] STC904 calls STC894 with mode 'M'; the footer legend then reads
      "Sel: X-Sel Rec   I-Enq".
- [ ] Marking a row 'X' returns the band's raw effective date and working hours from
      to STC904 and ends the programme.
- [ ] In direct enquiry mode ('I'), an 'X' is silently cleared -- no selection occurs.
- [ ] Any other Sel value is silently cleared in both modes.

Source: STC894.RPG lines 51-54, 144-162; STC894FM.DSPF lines 14-17 (CHECK(ER)),
95-96 (legends).

---

## Epic 4: Session Control

### US-005 | Exit the enquiry

**As a** school administration user
**I want to** leave with one key
**So that** I can return to the menu or back to the maintenance module.

**Acceptance Criteria:**
- [ ] Cmd01 ends the program; the footer shows "Cmd 01 = Return".
- [ ] In embedded mode, ending without an 'X' returns nothing (STC904 redisplays its
      screen unchanged).
- [ ] No data is written by the program at any point (read-only).

Source: STC894.RPG lines 90, 169-171; STC894FM.DSPF lines 37, 93.

---

## Known Gaps and Business Risks

- **Silent invalid Sel / failed detail lookup** -- no user feedback (G3/G4).
- **No paging** -- 15-row cap only (G5).
- **CLP parameters have no explicit initial value** (G2) -- direct menu invocation
  relies on CL variable initialisation semantics.
- **No application-level authorisation** (informational exposure only).

---

## Considerations for Modernisation

- Separate the picker contract from the enquiry UI.
- Add feedback for invalid inputs and failed lookups.
- Recover the STCTPX definition before re-hosting (three-part detail key implied).

---

*End of STC894 User Stories -- Business View v2.0*