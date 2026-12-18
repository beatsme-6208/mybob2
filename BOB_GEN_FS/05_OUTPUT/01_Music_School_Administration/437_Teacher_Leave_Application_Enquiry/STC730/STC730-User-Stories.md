# Teacher Leave Application Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Teacher Leave Application Enquiry** module (STC730CL / STC730 /
STC730FM). Each story is traceable to source logic; acceptance criteria can be tested
directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Teacher Leave Application Enquiry |
| Primary Program | STC730 (OPM RPG) |
| Controller | STC730CL |
| Menu | School administration menu system (Cmd 01 = Return, Roll Keys to Page, I = View Detail) |
| Access Level | SGM580 school-user authority check ('SCH', MINLVL 1, PRGNM STC730) |
| Source Files | 01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\ (STC730.RPG, STC730CL.CLP, STC730FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Enquire on leave applications | US-001, US-002, US-003 |
| Epic 2: Find and open records | US-004 |
| Epic 3: Embedded use | US-005 |

## How to Access This Module

Start STC730CL from the school administration menu. After the SGM580 check the Teacher Leave
Application Enquiry screen appears: teacher number and name, leave-status filter, start-date
filter (DDMMYYYY), leave-type filter (with '?' list), quit date and the current leave balance
(HL and MC categories, in hours), plus a 13-row subfile of leave applications.

## Epic 1: Enquire on leave applications

### US-001 | List a teacher's leave applications

As a school administration user,
I want to list a teacher's leave applications,
so that I can review their leave history on one screen.

Acceptance Criteria:
- The teacher number must be entered; blank raises "Teacher# must not be BLANK." (error 04).
- The teacher must exist in the teacher master; unknown number raises "Teacher# does not
  exist, please check." (error 05).
- When found, the teacher's display name is resolved via the name lookup and the quit date is
  shown.
- Applications are listed with application number, leave type, start date, end date, start
  time, hours, hour/day unit, reason and status; 13 rows per page with roll-key paging.

### US-002 | Filter by leave status, start date and leave type

As a school administration user,
I want to filter the list by leave status, start date and leave type,
so that I can narrow the enquiry to the applications I need.

Acceptance Criteria:
- Leave status: blank lists all statuses (default changed from 'W' to blank on 15 Oct 2014);
  '?' lists valid statuses from the SAPSTS table; the description is shown beside the field.
- Start date from: when entered, must be a valid DDMMYYYY date (else error 03 "Invalid date
  input, try again!"); applications starting earlier than the filter are excluded.
- Leave type: blank lists all; '?' lists SAPLVT values; the description is resolved from the
  leave-type master.
- Rows failing any active filter are skipped during page loading.

### US-003 | View the teacher's current leave balance

As a school administration user,
I want to see the teacher's leave balance as at now,
so that I can compare it against the applications I am reviewing.

Acceptance Criteria:
- On every search the screen shows "Bal HL/MC AsAtNow" with two hour totals.
- The totals are sums of entitlement-balance records whose effective period covers the
  current system month, per balance category ('HL' and 'MC').
- The business meaning of the HL and MC category codes is not defined in source: "Unable to
  determine from source code."

## Epic 2: Find and open records

### US-004 | Open the detail of a selected application

As a school administration user,
I want to open the detail of a listed leave application,
so that I can see the full application behind the row.

Acceptance Criteria:
- Typing 'I' in the Sel column calls the detail program STC731 with the signed-on user number
  and the row's application number, then clears the selection and refreshes the subfile.
- Any other non-blank entry in Sel raises "Please select by 'I' the record !" (error 01).
- STC731 is not staged; its own behaviour is "Unable to determine from source code."

## Epic 3: Embedded use

### US-005 | Use a locked teacher view when called by another program

As another school administration program (or a user routed through it),
I want the enquiry to open directly on a given teacher with the teacher number locked,
so that I can view that teacher's leave applications without re-entering the number.

Acceptance Criteria:
- When parameter 2 (teacher number) is passed as non-zero, the program loads the teacher,
  resolves name and quit date, runs the search automatically and sets the subfile start to
  row 1.
- The teacher-number field is rendered protected (not changeable).
- When the teacher number is passed as zero (normal CLP start), input is allowed.

## Known Gaps and Business Risks

- STC731 (detail viewer) not staged -- behaviour beyond the call parameters is unable to be
  determined from source code.
- SST508 (name lookup) staged as placeholder stub only.
- HL/MC balance category meanings undefined in source.
- ERR message 02 (status validation) unreachable -- validation block commented out.

## Considerations for Modernisation

- Remove or reinstate the dead status-validation code and message 02.
- Key the balance retrieval instead of scanning all entitlement records.
- Document HL/MC categories; externalise error text.