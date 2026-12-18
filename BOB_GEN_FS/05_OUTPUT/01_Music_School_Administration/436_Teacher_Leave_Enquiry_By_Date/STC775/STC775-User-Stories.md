# Teacher Leave Enquiry By Date
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Teacher Leave Enquiry By Date** module (STC775CL / STC775 / STC775FM).
Each story is traceable to source logic; acceptance criteria are written so they can be
tested directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Teacher Leave Enquiry By Date |
| Primary Program | STC775 (OPM RPG) |
| Controller | STC775CL |
| Menu | School administration menu system (Cmd 01 = Return, Cmd 02 = Search Teacher#) |
| Access Level | SGM580 school-user authority check ('SCH', MINLVL 1, PRGNM STC775) + row-level SGM527 school access |
| Source Files | 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\ (STC775.RPG, STC775CL.CLP, STC775FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Enquire on teacher relief leave | US-001, US-002 |
| Epic 2: Find and open records | US-003, US-004 |
| Epic 3: Authority and protection | US-005 |

## How to Access This Module

Start STC775CL from the school administration menu. After the SGM580 authority check passes,
the Teacher Leave Enquiry By Date screen appears with the menu control strip, the system
date/time, a teacher number field, filter fields (class #, applied day, date range, leave
type) and a 10-row subfile of relief-leave records.

## Epic 1: Enquire on teacher relief leave

### US-001 | List a teacher's relief leave by date range

As a school administration user,
I want to list all relief-leave records for a teacher within a date range,
so that I can see which classes the teacher was relieved from and when.

Acceptance Criteria:
- The teacher number must exist in the teacher master; otherwise "Please enter valid
  teacher number." is shown and the screen restarts.
- Date From and Date To are mandatory; missing values raise errors 05 / 07.
- Both dates must be valid DDMMYYYY calendar dates; invalid dates raise errors 06 / 08.
- Date To earlier than Date From raises "Date To must be >= Date From." (error 09).
- Records are read in relief-date order from Date From; listing stops when the leave-applied
  date exceeds Date To.
- Up to 10 records are shown per page; Cmd 03 (roll) pages forward while more records exist.

### US-002 | Filter the list by class, day code and leave type

As a school administration user,
I want to narrow the enquiry by class number, applied day code and leave type,
so that I can focus on the records I care about.

Acceptance Criteria:
- Class number: when entered, only relief records for that class are listed (exact match;
  blank lists all classes).
- Applied day: blank lists all; '?' shows the valid day codes from the SZDAYC table; an
  entered code that is not an active SZDAYC entry raises "Please eneter a valid day code"
  (error 03). The last accepted day value is remembered on refresh.
- Leave type: blank lists all; '?' shows the valid leave types from the SAPLVT table. The
  last accepted value is remembered on refresh.
- Voided relief records (status 'V') are never listed.

## Epic 2: Find and open records

### US-003 | Search for a teacher by number

As a school administration user,
I want to use the teacher search screen from the enquiry,
so that I can find a teacher without typing the number.

Acceptance Criteria:
- Cmd 02 starts the teacher search screen (STC501); the number returned replaces the entered
  teacher number and the enquiry restarts with the new teacher.
- When the module was started embedded by another program (call flag 'I'), Cmd 02 is not
  offered.

### US-004 | View the detail of a listed leave application

As a school administration user,
I want to open the leave-application detail for a listed relief record,
so that I can see the application behind the relief.

Acceptance Criteria:
- Typing 'I' in the Sel column of a row clears any previous selection, refreshes the subfile
  and calls the detail program STC732 with the user number, the leave-application number and
  the application sequence from that row.
- Rows whose leave application cannot be matched still display; the leave type and
  application date columns are then blank.
- The detail program's own behaviour is outside this module (STC732 is not staged; see Known
  Gaps).

## Epic 3: Authority and protection

### US-005 | Be blocked from viewing rows outside your authorised school

As a school administration user,
I want rows for schools I am not authorised for to be visibly protected,
so that I cannot open detail I have no right to see.

Acceptance Criteria:
- For each displayed record the program checks the signed-on user's access to the record's
  school via SGM527.
- If not authorised, the row is shown protected (blue, protected attribute) and cannot be
  selected; if authorised, the row is selectable.

## Known Gaps and Business Risks

- STC732 (row detail viewer) is not staged -- behaviour beyond the call parameters is
  "Unable to determine from source code."
- SST508 (teacher name lookup) is staged as a placeholder stub only.
- The default Date To value cannot be fully interpreted from source (date-utility month
  arithmetic); documented as unable to determine.
- ERR table messages 02 and 04 are unreachable in current logic.

## Considerations for Modernisation

- Make the default date range explicit and configurable.
- Externalise error messages; fix "eneter" spelling.
- Document or retire the embedded-call coupling (flag 'I' / STC732).