# Medical Reimbursement Gen Date Enq
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Medical Reimbursement
Generation Date Enquiry module (STC827CL/STC827) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Medical Reimbursement Gen Date Enq |
| Primary Program | STC827 |
| Controller | STC827CL |
| Menu | Music School Administration -- Teacher |
| Business Area | Music School Administration |
| Primary Users | Teacher/HR administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 4 user stories in this document are grouped into 2 epics. Each epic covers a distinct
business theme within the Medical Reimbursement Generation Date Enquiry module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Browsing the Generation Rounds | US-001, US-002 | Seeing the rounds and positioning the list |
| Epic 2: Inspecting a Single Round | US-003, US-004 | Detail view, and program-to-program round selection |

---

## How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu. The
module does not perform an in-module school-user authority check; access is enforced by the
calling menu and IBM i object authority. The module is read-only; it cannot change any
generation round data.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher | (option not confirmed from source) | STC827CL |

---

## Epic 1: Browsing the Generation Rounds

This epic covers seeing all teacher medical reimbursement generation rounds and choosing
where the list starts.

---

### US-001 | List the Generation Rounds

**As a** Teacher/HR administration user,
**I want to** see a list of all teacher medical reimbursement generation rounds,
**so that** I can check when each round was generated and what periods it covers.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module: the list screen shows one row per generation round, with the
  generation year/month, generation day, entitlement from/to dates, teaching-hours from/to
  months, quit-date cutoff, and the number of the user who last updated the record.
- Given the list is longer than one page: I can page forward and backward with the roll
  keys (14 lines per page).
- Given I press the End key: the module closes and I return to the menu. No data is
  changed.

**Business Rules Covered:** BR-001 (read-only), BR-004 (list content), BR-005 (date
display format)

#### User Interface

**Screen:** Medical Reimbursement Generation Dt Enq (green-screen title at row 2, DDS
record format: SCRN1 with subfile SCRN2). The column header row reads "Sel / Month / Day /
Start Date / End Date / Start/End Month / Cutoff Dt / By". The footer prompts are "Cmd 01 =
End" and "Roll Keys to Page" plus "I - View Detail". (green-screen program id 'STC827-1'.)

---

### US-002 | Position the List at a Month

**As a** Teacher/HR administration user,
**I want to** choose a start generation month,
**so that** the list begins at the round I am interested in instead of the earliest one.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a start generation month (YYYYMM) and resubmit: the list is re-displayed
  starting at the first round on or after that month.
- Given I enter a month for which no round exists: the list is shown empty. No error
  message is displayed (the module performs no format validation of this field).
- Given I use the Change key: the start month field is re-editable so I can re-position the
  list.

**Business Rules Covered:** BR-002 (positioning), BR-003 (no format validation)

#### User Interface

**Screen:** same SCRN1. The "Start at Generate Month:" field (row 4, edit-coded YYYY/MM)
is the positioning input. The Change key (Cmd02) re-displays the subfile so the field can
be edited.

---

## Epic 2: Inspecting a Single Round

This epic covers opening the detail of a single generation round.

---

### US-003 | View the Detail of a Round

**As a** Teacher/HR administration user,
**I want to** open the full detail of any generation round,
**so that** I can see exactly what periods the round covers and when and by whom it was
last updated.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a list row with "I" and resubmit: the detail screen opens showing the
  generation year/month, generation day, entitlement from and to dates, teaching-hours from
  and to months, the quit-date cutoff, the last updated user (number and name), the last
  updated date and time.
- Given the last-updated user number has no matching school user record: the user name is
  shown blank, but the number, date and time are still shown.
- Given I press Return on the detail screen: I go back to the list, and my "I" marker is
  cleared from the list row.

**Business Rules Covered:** BR-006 (detail display and marker clearing), BR-007 (name
lookup)

#### User Interface

**Screen:** detail screen (green-screen id 'STC827-2', DDS record format SCRN4). Labels:
"Generation Yr/Mth.", "Generation Day", "Entitlement From..: To", "Teaching Hrs From.: To",
"Quit Date Cutoff..:", "Last Updated By..:" (number and name), "Last Updated Date:".
Cmd 01 = Return brings the user back to the list.

---

### US-004 | Let Another Program Pick a Round

**As a** program that needs a medical reimbursement generation round
(internal use -- not part of the normal menu path),
**I want to** present the round list with a "Select Rec" option and receive the selected
round's generation month back,
**so that** dependent processing can be pointed at a specific round.

**Priority:** P2 -- Could Have | **Confidence:** Medium (behaviour is evidenced from
source but the calling program is not staged in this batch)

#### Acceptance Criteria

- Given this program is called with a specific (non-sentinel) month value: the list screen
  also shows the "X - Select Rec" prompt.
- Given I mark a row with "X" and resubmit: that row's generation month is returned to the
  calling program and the session ends.
- Given this program is reached from the normal menu (sentinel month): the "X - Select Rec"
  prompt is hidden and "X" has no effect (the marker is simply cleared).

**Business Rules Covered:** BR-008 (dual-mode selection)

#### User Interface

**Screen:** same SCRN1; the additional prompt "X - Select Rec" (row 24, green) appears only
in the program-called mode.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No start-month validation | A mistyped start month silently shows an empty list, which may be misread as "no rounds exist". | US-002 |
| No in-module authority check | The module does not call a school-user authority gate; access is enforced by the menu and object authority only. | US-001 |
| Table definition not staged | The formal definition of the Teacher Medical Reimbursement Table (STCMRT) was not staged; field evidence comes from the program and screen sources. | US-001, US-003 |
| Subfile size vs table size | The subfile holds 15 lines; the load loop has no explicit per-page record limit. The table is expected to be small (one row per generation month); growth beyond that is an untested path. | US-001 |
| Caller of selection mode unknown | The program that calls this module in "select a round" mode is not staged in this batch. | US-004 |

---

## Considerations for Modernisation

1. **Validate the start month** and show a clear message when no round matches.

2. **Add an explicit access check.** Enforce a role/permission at the module level rather
   than relying solely on the menu.

3. **Use native date types** for the table's date fields to remove manual conversions.

4. **Document the dual mode.** The "sentinel month" mechanism for enquiry vs selection
   should be replaced by two explicit functions or a documented parameter.

5. **Stage the table definition** (STCMRT) and identify which program uses the selection
   mode, so the full dependency chain is known.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC827_Medical_Reimbursement_Gen_Date_Enquiry\STC827FM.dspf*
