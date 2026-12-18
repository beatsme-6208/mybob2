# Teacher Leave Entitlement Maintenance Day
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Leave
Entitlement Maintenance Day module (STC858 -- no CLP wrapper, called directly from the
menu) from the perspective of the people who use it. Stories are written in plain
business language, grouped by theme, so that business stakeholders, product owners, and
testers can review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story
to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Leave Entitlement Maintenance Day (S424) |
| Primary Program | STC858 |
| Controller | None -- no CLP wrapper; called directly from the menu/job |
| Menu | Music School Administration -- Teacher Leave area (exact menu option Unable to determine from source code) |
| Access Level | No in-program authorisation gate; entry governed by the menu and IBM i object authority; day-based leave types restricted to EDU-authorised users |
| Source Files | STC858.RPG, STC858FM.DSPF (no CLP staged) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Creating a Day-Based Entitlement | US-001, US-002, US-003 | Adding a new entitlement period for a teacher |
| Epic 2: Locating and Reviewing Entitlements | US-004, US-005 | Finding and loading existing entitlement records |
| Epic 3: Voiding an Entitlement | US-006 | Cancelling an entitlement period |
| Epic 4: Audit and Access Scope | US-007 | Audit trail and EDU authorisation scope |

---

## How to Access This Module

This module is accessed from the teacher leave area of the Music School Administration
menu. There is no CLP wrapper and no in-program access check; the screen opens directly.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave area | (exact option Unable to determine from source code) | STC858 (direct call) |

---

## Epic 1: Creating a Day-Based Entitlement

This epic covers adding a new day-based leave entitlement for a teacher.

---

### US-001 | Add a New Day-Based Leave Entitlement for a Teacher

**As an** education department administration user,
**I want to** start a new entitlement from the key-entry screen with Cmd09,
**so that** a teacher receives a new day-based leave entitlement for a date period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 (Add Rec) on the key-entry screen: the program clears the working
  fields, switches to new-record mode, and displays the detail screen (SCRN2) with the
  teacher number, leave type, start date, end date ("Until") and day-count fields
  open for entry (underlined, editable).
- Given I complete the keys and press Cmd07 (Accept): the program validates the keys
  (see US-003), writes the entitlement period header, creates the entitlement balance
  row (entitlement = balance = the day count, all counters zero) if one does not already
  exist for the teacher/leave type/start month, generates one monthly detail row per
  calendar month of the period, and stamps the header as approved with my user number.
- Given the save succeeds: the program returns to the key-entry screen.
- Given a header already exists for the exact teacher + leave type + start date: the
  program rejects with "Leave entitlement record exist, please check."
- Given a monthly detail already exists for the same teacher + leave type + start date
  and the leave type is not CC or LA: the program rejects with "Leave entitlement for
  the same month exist."

**Business Rules Covered:** BR-008 (same-month guard), BR-010 (save flow), BR-004
(teacher), BR-002/BR-003 (leave type).

**Key Dependency:** Teacher master, leave type master, education user file.

#### User Interface

**Screen:** Key entry (SCRN1, id 'STC858-1') -> Detail screen (SCRN2, id 'STC858-2'),
title 'Leave Entitlement Maintenance (EDU-Day)'. SCRN2 new-record fields: Teacher#
(row 8), Leave Type (row 6), Leave Start From (row 10), Until (row 10), No. Of Days
(row 12, underlined when new).

---

### US-002 | Find the Teacher and Leave Type Through the Shared Searches

**As an** education department administration user,
**I want to** pick the teacher through the common teacher search (Cmd03) and the leave
type through the leave type search (Cmd02),
**so that** I do not have to memorise numbers or codes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd03 (Search Teacher) on the key-entry screen: the common teacher
  search opens; if I select a teacher, the teacher number and the concatenated 40-character
  name are displayed; if I cancel, the screen redisplays unchanged.
- Given I press Cmd02 (Leave Type) on the key-entry screen: the leave type search opens;
  if it returns a code, the code is placed in the Leave Type field and its description is
  shown next to it; an unknown or inactive code leaves the description blank and is
  rejected by the validation with "Leave type is not valid."
- The same searches are available on the detail screen while adding a new record (they
  are hidden once an existing record is loaded).
- The leave type search program (STC841) is not staged; its internal behaviour is
  Unable to determine from source code -- only the call interface is documented.

**Business Rules Covered:** BR-003 (leave type), BR-004 (teacher), BR-014 (name).

**Key Dependency:** STC501 (teacher search, staged), STC841 (leave type search, NOT
found in staging), SST508 (name concatenation).

#### User Interface

**Screen:** Key entry (SCRN1): 'Teacher#........:' label row 8 with the number field at
column 30 and the name output at column 36; 'Leave Type......:' label row 6 with the
code field at column 30 (highlighted, underlined) and the description output at column
36. Footer prompts: 'Cmd 01 = Return', 'Cmd 02 = Leave Type', 'Cmd 03 = Search Teacher',
'Cmd 04 = Search Leave Entitlement', 'Cmd 07 = Accept', 'Cmd 09 = Add Rec'.

---

### US-003 | Rely on Automatic Day-Count Calculation and Period Validation

**As an** education department administration user,
**I want** the system to calculate the number of days and reject invalid periods,
**so that** entitlement records are always internally consistent.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a new record: the day count is always recalculated as the inclusive number of
  calendar days between the start date and the end date; anything typed is overwritten.
- Given the calculated day count is zero: the program rejects with "No. Of Days cannot
  be zero."
- Given the start date is blank, badly formatted, or out of the acceptable year range:
  the program rejects with the start-date / date-format messages and highlights the
  start-date field.
- Given the end date is blank: "End date must not be blank." is shown.
- Given the start date is after the end date: "Start date must be <= end date." is shown
  and both date fields are highlighted.
- Given the new period starts or ends inside an existing non-void entitlement of the
  same teacher: "Leave entitlement created overlapping with other rec." is shown (note:
  a period that completely contains an existing record is not detected -- known gap).

**Business Rules Covered:** BR-005 (start date), BR-006 (end date), BR-007 (overlap),
BR-009 (day count).

**Key Dependency:** Shared date utilities (format check, year-range check, date
arithmetic).

#### User Interface

**Screen:** Detail screen (SCRN2): validation messages appear in the red ERROR field at
row 20; the offending field is highlighted (teacher row 8, leave type row 6, start date
row 10, end date row 10, day count row 12).

---

## Epic 2: Locating and Reviewing Entitlements

This epic covers finding and loading existing entitlement records.

---

### US-004 | Locate an Existing Entitlement Through the Entitlement Enquiry

**As an** education department administration user,
**I want to** use Cmd04 (Search Leave Entitlement) to find an entitlement through the
entitlement enquiry,
**so that** I can jump straight to the matching period without typing dates.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd04 on the key-entry screen: the Teacher Leave Entitlement Enquiry
  opens in selection mode (it was called with a zero teacher number, which puts it in
  selection mode).
- Given I mark a row in the enquiry and it returns a teacher number, entitlement start
  year/month and leave type: the program reads the teacher's entitlement headers and
  loads the record whose period contains the returned start year/month; the start date
  is placed in the Leave Start From field (converted for display) and the validation
  flow continues.
- Given no header of the returned teacher/leave type contains the returned start
  year/month: the start date stays blank and the validation reports the missing keys.

**Business Rules Covered:** BR-013 (Cmd04 search).

**Key Dependency:** STC770 (Teacher Leave Entitlement Enquiry, staged module folder).

#### User Interface

**Screen:** Key entry (SCRN1) footer prompt 'Cmd 04 = Search Leave Entitlement' (white,
row 23 column 27). The enquiry runs in a separate popup program.

---

### US-005 | Load an Existing Entitlement Record for Display and Audit Viewing

**As an** education department administration user,
**I want to** enter the exact keys and press Cmd07 (Accept) on the key-entry screen,
**so that** I can view the full existing entitlement record (period, day count, status
description) in one place.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a teacher number, an active day-based leave type, and a start date that
  exactly matches an existing header, and press Cmd07: the program loads the record and
  displays the detail screen with the fields PROTECTED (read-only): teacher number and
  name, leave type and description, start date, end date, day count, and the status
  description (converted through the code table) at the top of the screen.
- Given no header matches the exact keys: "Leave entitlement record does not exist." is
  shown.
- Given I press Cmd07 on a loaded record: the program re-runs the validation only --
  there is no update path for existing records in the source; for non-CC/LA leave types
  the same-month guard is expected to reject with "Leave entitlement for the same month
  exist." because the record's own monthly detail matches (based on code analysis).
- The void command (Cmd06) appears on the detail screen only when the loaded record is
  eligible (starts today or later and not void, or status W, and its entitlement equals
  its balance).

**Business Rules Covered:** BR-012 (no in-place edit), BR-014 (status description),
BR-011 (void eligibility flag).

**Key Dependency:** Entitlement period header file.

#### User Interface

**Screen:** Detail screen (SCRN2, id 'STC858-2') in existing-record mode: all data
fields protected (no underline, protected colour); status description output at row 4
column 2 (pink); footer shows 'Cmd 01 = Return' and, when eligible, 'Cmd 06=Void' (row
22 column 34).

---

## Epic 3: Voiding an Entitlement

This epic covers cancelling an entitlement period.

---

### US-006 | Void an Entitlement Record

**As an** education department administration user,
**I want to** void an entitlement period I created (or an approved future one),
**so that** it no longer counts while the audit history remains.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I loaded an existing record that starts today or later and is not already void,
  or whose status is waiting: the footer shows 'Cmd 06=Void'.
- Given I press Cmd06: the program sets the header status to void with my user number,
  the current date and time as the void stamp; reads and marks the monthly detail
  records under the same key as void with the same stamp; and DELETES the entitlement
  balance row for the teacher/leave type/start month. The program then returns to the
  key-entry screen.
- Given the record does not meet the void condition: the command is not offered and the
  program's internal condition re-check blocks the void.
- The exact selection extent of the monthly detail records (the detail file's logical
  key definition is not staged) is Unable to determine from source code.

**Business Rules Covered:** BR-011 (void).

**Key Dependency:** Entitlement period header, monthly detail, entitlement balance files.

#### User Interface

**Screen:** Detail screen (SCRN2) footer 'Cmd 06=Void' (green, row 22 column 34), shown
only under the existing-record + void-allowed indicators.

---

## Epic 4: Audit and Access Scope

This epic covers who may use the module and what is recorded.

---

### US-007 | Keep a Full Audit Trail and Respect the EDU Scope

**As an** operations auditor,
**I want** every write to carry the acting user's number, date and time, and the module
to refuse day-based leave types to non-EDU users,
**so that** entitlement data is traceable and access is scoped.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a user without a menu user profile: the audit user number on all writes is zero
  (the program still proceeds).
- Given any save, approve or void: the header carries creation, update, approval and
  void stamps (user number, date, time); monthly details carry update and void stamps;
  the entitlement balance row carries creation and update stamps.
- Given the running job user is not found in the education user file: any day-based
  leave type with authorised user group "E" is rejected with "You are not authorised to
  access/approve this leave type."
- Given a leave type whose unit of measure is not Days or whose authorised user group is
  not "E": the same rejection applies.

**Business Rules Covered:** BR-001 (no gate, audit identity), BR-002 (EDU scope),
BR-015 (audit stamps).

**Key Dependency:** Education user file, menu user profile file.

#### User Interface

**Screen:** No dedicated screen; the audit is invisible on screen and the rejection
appears in the red ERROR field at row 20 of either screen.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these
when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Leave type search not staged | STC841 was not found in the staged sources; only its call interface is known. | US-002 |
| No edit capability | Existing entitlement periods cannot be amended; corrections require void + recreate. | US-005, US-006 |
| Void deletes the balance row | Voiding removes the entitlement balance row entirely; utilisation history for that period is lost from the balance file. | US-006 |
| Overlap test is one-sided | A new period that completely contains an existing entitlement is not detected by the overlap check. | US-003 |
| Auto-approval on save | New entitlements are stamped approved by the saving user in the same step; there is no separate approval workflow in this module. | US-001 |
| Staged source incomplete | The staged RPG has no data-definition section and carries embedded change stamps; it is not the exact compile source. | All |
| Physical files not staged | STCMLH, STCMLD, STCETL and STCMLDL1 definitions are missing; keys are documented from usage only. | All |

---

## Considerations for Modernisation

1. **Recover STC841** (leave type search) before migration, or reimplement it against
   the leave type master.

2. **Add a controlled edit path** (or formalise void-and-recreate) for existing
   entitlement periods.

3. **Review void semantics** -- deleting the balance row discards utilisation history;
   consider a status flag instead.

4. **Extend the overlap test** to the containment case.

5. **Confirm the auto-approval behaviour** with the business: the save step stamps the
   record approved by the saving user.

6. **Repair and re-baseline the staged source** (restore data definitions, strip change
   stamps) and verify the live compiled program against it.

7. **Recover the physical file definitions** for STCMLH / STCMLD / STCETL / STCMLDL1.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC858_Teacher_Leave_Entitlement_Maintenance_Day\*
