# Fixed Pay Teacher Incentive-ByTchr
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Fixed Pay Teacher
Incentive-ByTchr enquiry module (STC875CL / STC875) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Fixed Pay Teacher Incentive-ByTchr |
| Primary Program | STC875 |
| Controller | STC875CL |
| Menu | Music School Administration -- Fixed Pay / Teacher Incentive (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Payroll (Fixed Pay) |
| Primary Users | Payroll administrators, finance reviewers, school auditors |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC875CL.CLP, STC875.RPG, STC875FM.DSPF (staged; RPG staging truncated) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the enquiry (menu and Cmd02 hand-off routes) |
| Epic 2: Browsing Batches | US-002, US-003 | One teacher's batches / all teachers' batches |
| Epic 3: Reading the Figures | US-004, US-005 | Input validation and column interpretation |

---

## How to Access This Module

| Route | Menu / Caller | Called Program | Teacher Number |
|---|---|---|---|
| Menu enquiry | Music School Administration -- Fixed Pay / Teacher Incentive (option not confirmed) | STC875CL -> STC875 | As typed; blank = all teachers |
| Month-enquiry hand-off | STC873 Cmd02 | STC875 (direct call) | 99999 literal = all teachers (browse-all mode) |

There is no authentication in the controller; access depends on menu visibility and IBM i
object authority.

---

## Epic 1: Access

### US-001 | Open the By-Teacher Enquiry

**As a** payroll administrator,
**I want to** open the by-teacher incentive enquiry from the menu,
**so that** I can inspect incentive batches per teacher.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, then the controller (STC875CL) calls the enquiry program
  with the teacher number and payment month I typed (or blank). No security check runs in
  the controller.
- Given I passed a specific teacher number (from STC873 Cmd02 the constant 99999 means
  "none given"), then the header shows the teacher's name (resolved from the Teacher
  Master via the shared name-split program) and the teacher-number field is protected.
- Given no teacher was given, then the teacher field stays editable with the
  '(Blank for all)' hint and the payment month defaults to the highest month present in
  the incentive file.

**Business Rules Covered:** BR-001, BR-002

---

## Epic 2: Browsing Batches

### US-002 | Browse One Teacher's Incentive Batches for a Month

**As a** payroll administrator,
**I want to** list every incentive batch for one teacher in one month,
**so that** I can see everything that feeds that teacher's pay.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a valid teacher number and payment month and press Enter, then the
  program positions the incentive file at (teacher, month) and reads forward, loading
  every batch row for that teacher, 12 rows per page.
- Given roll keys, then the file repositions and the next/previous page loads.
- Given the teacher has no rows for the month, then the listing opens empty.

**Business Rules Covered:** BR-004, BR-008

#### User Interface

**Screen:** Fixed Pay Tchr Details Enquiry-By-Tchr# (SCRN1, green-screen title 'STC875').
Teacher Number input (row 4, col 23; protected blue when a specific teacher was passed)
with teacher name beside it; '(Blank for all)' hint; Payment Month input (row 5, col 23,
'    /  ' edit). Two-line headers (rows 7-8): 'Pay Incentive - Fixed <-- Incentive-->' /
'Month Month <--- School ---> Batch#/Seq# Pay/Sch Payable Paid'.

---

### US-003 | Browse ALL Teachers' Batches for a Month

**As a** finance reviewer,
**I want to** leave the teacher number blank and list the whole month,
**so that** I can reconcile every incentive batch across teachers.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the teacher number is blank (or 99999 was passed by the month enquiry), then the
  payment month defaults to the highest month present and the listing reads forward from
  the start of the month's row set.
- Given a large month, then roll keys page through the rows 12 at a time.
- Given the incentive file is empty, then the month stays zero and the listing opens
  empty.

**Business Rules Covered:** BR-002, BR-004

---

## Epic 3: Reading the Figures

### US-004 | Get Clear Errors for Bad Input

**As a** payroll administrator,
**I want** immediate feedback on a bad teacher number or month,
**so that** I do not read an empty listing as "no payments".

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a teacher number that does not exist in the Teacher Master, then the message
  "Teacher Number is not valid. Please check." is shown.
- Given a blank teacher number where one is required, then "Teacher Number must not be
  blank." is shown.
- Given a payment month that is not a valid YYYY/MM date, then "Payment month must be in
  YYYYMM format." or the year-range message is shown and the listing is not reloaded.

**Business Rules Covered:** BR-003

---

### US-005 | Understand the School, School Pay and Payable-Paid Columns

**As a** finance reviewer,
**I want to** trust the School and Pay columns,
**so that** I can attribute each batch to a school and see what is payable.

**Priority:** P0 -- Must Have | **Confidence:** Medium (computation confirmed from source;
adjustment-entry screens are outside this module)

#### Acceptance Criteria

- Given a row, then the School column shows the school's short name: from the school
  table when the row's school id is 0, or from the school cross-reference otherwise; a
  missing school record leaves the name blank.
- Given a row, then Pay/Sch (School Pay) is displayed exactly as stored on the incentive
  row.
- Given a row, then Payable Paid is computed live: the sum of the Payment Detail lines
  with payment code 'M' (manual) under the row's batch/seq reference. Zero means no
  manual adjustments exist -- not an error.

**Business Rules Covered:** BR-005, BR-006

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Staged source truncated | The staged RPG ends after error-table entry 03; later logic/messages may exist in the live member. | All |
| SST508 is a placeholder | The header name-split program is a stub in staging; its internal behaviour is undocumented. | US-001 |
| Physical layouts not staged | STCFID/STCFIDL2, TBLSTR, SFCSTR, STCPRD fields inferred from usage. | US-005 |
| No authentication | No security check in the controller or the program. | US-001 |
| No drill-down | This listing is a pure browse -- there is no Sel column and no detail hand-off. | US-002, US-003 |

---

## Considerations for Modernisation

1. **Recover the full source member and all file DDLs** before migration.
2. **Add an authentication gate** in the controller.
3. **Replace the 99999 sentinel** with an explicit interface flag.
4. **Guard the browse-all read path** for high-volume months.
5. **Consider materialising Payable-Paid** if the live summation becomes slow.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC875_Fixed_Pay_Teacher_Incentive_By_Teacher\STC875FM.DSPF*