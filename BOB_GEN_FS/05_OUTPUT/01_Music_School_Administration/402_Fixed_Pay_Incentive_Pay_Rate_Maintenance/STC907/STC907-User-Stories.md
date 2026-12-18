# Fixed Pay Incentive Pay Rate Mtd
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Fixed Pay Incentive
Pay Rate Maintenance module (STC907) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Fixed Pay Incentive Pay Rate Mtd |
| Primary Program | STC907 |
| Controller | None staged (called directly from the menu/job) |
| Menu | Music School Administration -- Fixed Pay / Teacher Incentive (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Payroll (Fixed Pay) |
| Primary Users | Payroll administrators, fixed-pay rate controllers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC907.RPG, STC907FM.DSPF (staged; no CLP staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the module and resolving user identity |
| Epic 2: Finding Rate Records | US-002 | Searching, keying and paging the rate table |
| Epic 3: Maintaining Rate Records | US-003, US-004, US-005 | Adding, amending and deleting rate records |
| Epic 4: Reporting | US-006 | Producing the printed rate listing |
| Epic 5: Data Protection | (covered in US-004) | Month-driven read-only protection and audit stamps |

---

## How to Access This Module

This module is accessed from the Fixed Pay / Teacher Incentive area of the Music School
Administration menu. There is NO CL wrapper: the menu job calls the program directly, so
protection depends on menu visibility and IBM i object authority.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Fixed Pay / Teacher Incentive | (option number not confirmed from source) | STC907 (directly) |

---

## Epic 1: Access

### US-001 | Access the Rate Maintenance Module

**As a** payroll administrator,
**I want to** open the incentive rate maintenance module from the menu,
**so that** I can keep the fixed-pay teacher incentive rate table up to date.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the program starts directly (no CL
  controller, no application-level authentication check) and my IBM i user profile is
  resolved to an internal user number through the Menu/User Profile file. This number is
  used only for the audit stamps on saved records.
- Given my profile has no Menu/User Profile record, then my internal user number stays 0
  and audit stamps carry 0 -- no error is raised.
- Given the program starts, then the search screen (SCRN1) opens with Effective Month and
  LA Hours From empty.

**Business Rules Covered:** BR-001

#### User Interface

**Screen:** Fixed Pay Teacher Incentive Pay Rate Mtd (SCRN1, green-screen title 'STC907-1').
No screen is shown during startup other than SCRN1 itself.

---

## Epic 2: Finding Rate Records

### US-002 | Search and Page Through Incentive Rate Records

**As a** payroll administrator,
**I want to** find rate records by effective month and hours band, or page through the
table,
**so that** I can review or amend the right rate without memorising keys.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an Effective Month (YYYY/MM) and LA Hours From and press Cmd07 (Accept),
  then the system validates the month (non-zero, valid date, within the allowed year
  range) and looks the record up. Found: the maintenance screen (SCRN2) opens with the
  record's description, months, hours band, rate, and last-updated audit. Not found:
  "Teacher incentive rate does not exist." is shown.
- Given I press Cmd03 (Search Incentive Rate), then the rate enquiry program (STC906)
  opens in selection mode, pre-pointed at my typed key; picking a record loads it into
  SCRN2, cancelling leaves me on SCRN1.
- Given I press the roll-up or roll-down key on SCRN1, then the next or previous record in
  file order loads; at the ends of the file the key fields clear and SCRN1 redisplays.
- Given the loaded record's Effective Month is at or before the current system month, then
  the key fields (Effective Month, LA Hours From/To) and Description are shown protected
  (read-only).

**Business Rules Covered:** BR-002, BR-004 (lookup part), BR-009, BR-012, BR-013

#### User Interface

**Screen:** SCRN1. Fields: Effective Month (row 7, 'YYYY/MM'), LA Hours From (row 10).
Error message (row 20, red). Keys: Cmd 01 = Return, Cmd 03 = Search Incentive Rate,
Cmd 05 = Print, Cmd 07 = Accept, Cmd 09 = Add Rec. Roll keys page records.

---

## Epic 3: Maintaining Rate Records

### US-003 | Add a New Incentive Rate Record

**As a** payroll administrator,
**I want to** add a new rate band,
**so that** teachers in that hours band get the correct incentive percentage from the
effective month.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 (Add Rec) on SCRN1, then all fields clear and the maintenance screen
  opens in create mode (audit section hidden).
- Given I fill in Effective Month, End Month (optional; zero = open-ended), LA Hours From,
  LA Hours To, Allowance % and Description and press Cmd07 (Accept), then:
  - Effective Month must be non-zero, a valid date, and within the year range.
  - End Month, if entered, must be valid, greater than the Effective Month, and later than
    the current system month.
  - LA Hours From and LA Hours To must be non-zero, with To >= From.
  - Description must not be blank.
  - The key (Effective Month + Hours From) must not already exist.
  - No existing record may overlap both my month window and my hours band (the clash scan
    treats open-ended records as running to 999999).
- Given all checks pass, then the record is written with created-by/time/date and
  last-updated-by/time/date audit stamps, the screen clears, and I return to SCRN1.
- Given the Allowance % is zero or empty, then the record still saves -- the rate
  validation is commented out in the source (known gap).

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-015

#### User Interface

**Screen:** SCRN2 (create mode). Fields: Effective Month (row 4), End Month (row 6),
LA Hours From (row 10), LA Hours To (row 12), Allowance % (row 14, '  0.  %' edit),
Description (row 8, 40 chars). Keys: Cmd 01 = Return, Cmd 07 = Accept (shown only when
the End Month is not past). Last Updated section hidden in create mode.

---

### US-004 | Amend an Existing Rate Record

**As a** payroll administrator,
**I want to** amend a rate band's end month, upper hours limit or percentage,
**so that** rate changes take effect without re-creating the record.

**Priority:** P0 -- Must Have | **Confidence:** High (with the flagged gaps in BR-005/BR-011)

#### Acceptance Criteria

- Given a record is loaded (search, key entry, or roll), then the maintenance screen shows
  it with protection driven by its months: Effective Month at/before the system month
  protects the key fields; End Month at/before the system month protects the End Month
  field and withdraws the Accept key.
- Given I change the allowed fields (Description, End Month, LA Hours To, Allowance %) and
  press Cmd07, then the same month/hours/description validations run, plus the clash scan
  (the record is exempt from clashing with itself when it is not past-effective).
- Given the checks pass, then the record is updated (End Month, Hours To, Rate %,
  Description) and only the last-updated audit trio is refreshed; I return to SCRN1.
- Given the record is locked by another user at the lookup point, then the shared lock
  check shows "Determine who is using rate rec before pressing Cmd 05." and offers to
  continue or abort. NOTE: the lock check passes program name 'STC904' -- a known quirk.

**Business Rules Covered:** BR-002 to BR-009, BR-011, BR-015

#### User Interface

**Screen:** SCRN2 (amend mode). Last Updated By (name), Date and Time shown at rows 17-18.

---

### US-005 | Delete a Rate Record

**As a** payroll administrator,
**I want to** delete a rate record that was set up in error,
**so that** it no longer influences incentive calculations.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a loaded record whose Effective Month is still in the future and whose End Month
  is not past (or open-ended), then 'Cmd 24 = Delete' is offered on the maintenance
  screen.
- Given I press Cmd24 and the record still exists, then it is deleted from the file and
  "Incentive rate record deleted successfully." is shown; I return to SCRN1.
- Given the record has already been removed by someone else, then nothing happens and no
  message is shown (silent no-op).
- Given the record is already effective (Effective Month at/before the system month) or is
  a new unsaved record, then the Delete key is not offered.

**Business Rules Covered:** BR-010

#### User Interface

**Screen:** SCRN2. 'Cmd 24 = Delete' label (row 22, column 65, red), shown only when
indicators 61 and 51 are off.

---

## Epic 4: Reporting

### US-006 | Print the Rate Listing

**As a** payroll administrator or Manager,
**I want to** produce a printed listing of the incentive rate table,
**so that** management can review the rates on paper.

**Priority:** P2 -- Nice to Have | **Confidence:** Low (the listing program STC902 is NOT
staged; Unable to determine from source code what the listing contains)

#### Acceptance Criteria

- Given I press Cmd05 (Print) on SCRN1, then the shared batch-job submission program
  SBMPGM is called with program name 'STC902', and the listing runs as a separate batch
  job; I stay on SCRN1.
- Given the listing runs: its contents and layout cannot be documented -- the STC902
  source is not staged (Not found).

**Business Rules Covered:** BR-014

#### User Interface

**Screen:** SCRN1. 'Cmd 05 = Print' label at row 22, column 38.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No authentication gate | No CL wrapper and no school-user check; protection is menu visibility plus IBM i object authority only. | US-001 |
| Rate % unvalidated | Zero or any percentage saves without complaint; the validation is commented out. | US-003, US-004 |
| Lock check names the wrong program | The record-in-use check passes 'STC904' instead of 'STC907'; lock attribution may be wrong. | US-004 |
| Print program not staged | STC902 (the listing) is missing from staging; its behaviour is undocumented. | US-006 |
| Physical file not staged | STCFIA/STCFIAL1 layouts are inferred from RPG usage; migration must recover them. | All |

---

## Considerations for Modernisation

1. **Add an authentication gate** (CL wrapper with the standard school-user check) so the
   rate table is not protected by object authority alone.
2. **Restore rate validation** with a defined acceptable domain.
3. **Fix the DEV500 program name** and review the lock-check placement.
4. **Recover STC902 and the STCFIA definition** before migration.
5. **Replace the full-file clash scan** with bounded keyed queries.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC907_Fixed_Pay_Incentive_Pay_Rate_Mtd\STC907FM.DSPF*