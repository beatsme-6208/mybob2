# Teacher Token Payment Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Token Payment
Enquiry module (STC887) from the perspective of the people who use it. Stories are
written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Token Payment Enquiry |
| Primary Program | STC887 |
| Controller | None -- no CLP wrapper (called directly from the menu/job) |
| Menu | Music School Administration -- Teacher Token Pay (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Token Pay |
| Primary Users | Payroll administration users, School administrators, Finance users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC887.RPG, STC887FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Reviewing Payment Positions | US-001, US-002, US-003 | Browsing, filtering, and totalling token payment records |
| Epic 2: Drilling into a Row | US-004, US-005, US-006 | Detail viewers, hours, commission, and the emailed PDF |
| Epic 3: Navigation and Search | US-007 | Teacher search and exit |

---

## How to Access This Module

There is no CLP wrapper -- the menu calls STC887 directly. There is no in-module entry
authority check, but every listed record is checked against the user's school access
authority; unauthorised records are silently withheld.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Token Pay | (option number not confirmed from source) | STC887 |

---

## Epic 1: Reviewing Payment Positions

---

### US-001 | Browse Token Payment Positions by Teacher and/or Process Month

**As a** Payroll Administration user,
**I want to** list teacher token payment positions for a teacher and/or a process
year/month,
**so that** I can check each teacher's token incentive position for that month.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the Process Yr/Mth field defaults to the LATEST process
  month found in the token payment header file and the "Sel Eligible records" flag
  defaults to 'Y' (eligible records only); the list loads automatically.
- Given I enter a teacher number and/or process month and press Enter, then the list
  clears and reloads: 12 rows per page (subfile size 13).
- Given a listed record, then the row shows: process month, teacher number, teacher
  name (assembled from the Teacher Master name parts), 3-month average hours,
  commission amount, token %, entitled token amount, and paid amount.
- Given the paid amount, then it is the sum of the amounts of that teacher's payment
  detail records whose payment code is 'M' (other codes do not contribute).
- Given I enter a teacher number, then the header file is read through the
  teacher-keyed view; given only a month, then it is read sequentially from that month.
- Given I leave BOTH the teacher number and the process month blank, then the search is
  rejected with "Process Yr/Mth must be input if teacher # is blank."
- Given I use the Roll keys, then I page through the loaded rows.

**Business Rules Covered:** BR-003 (defaults), BR-004 (validation), BR-005 (search
modes), BR-009 (row content / paid amount)

#### User Interface

**Screen:** STC887-1 "Teacher Token Payment Enquiry" (row 2, centred; system name from
System Control row 1; date/time top right). Entry fields: Teacher# (row 4, col 26,
5-digit) and Process Yr/Mth (row 4, col 54, MM/YYYY format). Column headings rows 6-7:
Sel / Month / Teacher#/Name / 3-Mths Avg Hrs / Comm. Amt / Token% / Entitled Amt /
Paid Amt. Detail rows at row 8.

---

### US-002 | Filter by Eligibility

**As a** Payroll Administration user,
**I want to** restrict the list to records that have (or do not have) an entitled token
amount,
**so that** I focus only on the payment positions that matter.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the "Sel Eligible records" flag is 'Y', then only records with a NON-ZERO
  entitled token amount are listed.
- Given the flag is 'N', then only records with a ZERO entitled amount are listed.
- Given the flag is blank, then all records pass the filter.
- Given I type anything other than blank, Y, or N, then the error "Pls enter Y (YES) or
  N (No) or Blank for all." is shown in red and the list is not reloaded.

**Business Rules Covered:** BR-004, BR-006

#### User Interface

**Screen:** "Sel Eligible records." entry field at row 5, col 26 with hint
"(Y-Yes, N-No, Blank for all)" at row 5, col 30.

---

### US-003 | See the Grand Total of Entitled Token Amounts

**As a** Finance user,
**I want to** see a running grand total of entitled token amounts on the screen footer,
**so that** I can sanity-check the scale of the listed positions at a glance.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given the list loads, then the footer shows the accumulated entitled token amount of
  every record that passed the eligibility and school-authority filters, in currency
  format (row 20, col 60).
- Given I reload the list with new criteria, then the grand total is reset and
  recomputed.
- Given a record's Teacher Master lookup fails, then that record is still listed (with
  a blank name) and IS counted in the grand total (the school-authority check is also
  bypassed for such records -- documented as-written).

**Business Rules Covered:** BR-008, BR-010

#### User Interface

**Screen:** GTPETA on SCRN3, row 20, col 60, $-edited, reverse video.

---

## Epic 2: Drilling into a Row

---

### US-004 | Open the Detail, Teaching-Hours, or Token-Commission Viewer for a Row

**As a** Payroll Administration user,
**I want to** open a viewer program for a listed row,
**so that** I can examine the underlying detail without leaving my context.

**Priority:** P1 -- Should Have | **Confidence:** Medium (viewer sources not staged)

#### Acceptance Criteria

- Given I type 'I' in the Sel column and press Enter, then the detail viewer (STC892)
  opens with the row's teacher number, process month, start month, and end month;
  afterwards the marker is cleared. (Viewer behaviour: Unable to determine from source
  code -- STC892 not staged.)
- Given I type 'H', then the teaching-hours enquiry (STC567) opens with flag 'I' and
  the same month range.
- Given I type 'C', then the token-commission viewer (STC895) opens with the same keys.
- Given I type any other character, then it is silently cleared when I press Enter.

**Business Rules Covered:** BR-011

#### User Interface

**Screen:** Footer hints (SCRN3): 'Sel: I - View Details  H - View Teaching Hrs' (row
23, col 27); 'C - View Token Comm  P - Print Token Comm List' (row 24, col 33).

---

### US-005 | Email the Token Commission List as a PDF

**As a** Payroll Administration user,
**I want to** have the token commission list for a row emailed to my registered email
address as a PDF,
**so that** I can share it without a printer.

**Priority:** P1 -- Should Have | **Confidence:** Medium (STC891CL not staged)

#### Acceptance Criteria

- Given I type 'P' in the Sel column and press Enter, then the row's keys (batch number
  zero-filled '00000000', teacher number, process month, start month, end month) and my
  email address (read from the Employee master at start-up) are passed to STC891CL.
- Given my email address is blank, then the error "Your email not found, not able to
  print PDF file." is shown, the marker is cleared, and no call is made.
- Given STC891CL runs, then its own delivery behaviour is Unable to determine from
  source code (program not staged).

**Business Rules Covered:** BR-002 (email resolution), BR-011

#### User Interface

**Screen:** Same Sel column and footer hints as US-004; error line row 21, col 11.

---

### US-006 | Records I Am Not Authorised For Are Withheld

**As a** School Administrator,
**I want to** see only the records for schools I am authorised for,
**so that** other schools' token positions stay confidential.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a listed record's teacher school differs from my default school (or my default
  school is not 150), then the shared checker SGM527 decides; if the status flag is not
  'Y', the record is silently skipped -- it never appears in the list or the grand
  total.
- Given the record's school is 150 AND my default school is also 150, then the record
  is shown without an SGM527 call.
- Given I see a short or empty list, then there is no on-screen indication that records
  were withheld for authority reasons.

**Business Rules Covered:** BR-007

#### User Interface

No indicator of withheld records.

---

## Epic 3: Navigation and Search

---

### US-007 | Search a Teacher and Exit at Any Time

**As a** Payroll Administration user,
**I want to** pick a teacher from the common teacher search and to leave the enquiry
with the Return key,
**so that** I can work efficiently.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd02 (Search Teacher), then the common teacher search (STC501) opens;
  if I pick a DIFFERENT teacher, the eligibility flag is reset to blank ("all") and the
  list reloads for that teacher; if I cancel, nothing happens.
- Given I press Cmd01 (Return) on the main screen, then the program ends and I return
  to the calling menu.
- Given the module is read-only, then leaving it never changes any data.

**Business Rules Covered:** BR-012, BR-013, BR-001

#### User Interface

**Screen:** 'Cmd 01 = Return' (SCRN3 row 23, col 2); 'Cmd 02 = Search Teacher' (row 24,
col 2); function keys CF01 and CF02 declared.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Core file definitions missing | STCTPH, STCTPHL1, STCTPDL1 and SYSEMP are not staged; field meanings inferred from names and labels. | US-001, US-003 |
| Viewer/print programs missing | STC892, STC895 and STC891CL are not staged; their behaviour cannot be documented. | US-004, US-005 |
| Silent authority withholding | Users see no indication that records were withheld. | US-006 |
| Chain-failure bypass | When the Teacher Master lookup fails, the authority check is bypassed and the row lists with a blank name (counted in the total). | US-003, US-006 |
| No page-limit test in load | The load routine has no visible test against the 12-row page size; exact paging behaviour: Unable to determine from source code. | US-001 |
| No entry authority gate | No SGM580 check; record-level checks are the only protection. | US-006 |

---

## Considerations for Modernisation

1. **Surface withheld records** (count or marker) instead of silently skipping them.
2. **Move the authority check outside the found-block** so a failed Teacher Master
   lookup cannot bypass it.
3. **Add a page-limit test** to the subfile load.
4. **Add an entry authority gate** (SGM580) as in sibling modules.
5. **Stage or rebuild STC892, STC895 and STC891CL** before migration.
6. **Use native date handling** instead of DAT506/DAT507/DAT508/SGM525.

---

*Document standard: Business View v2 | Source session: December 2026*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC887_Teacher_Token_Payment_Enquiry\STC887FM.DSPF*