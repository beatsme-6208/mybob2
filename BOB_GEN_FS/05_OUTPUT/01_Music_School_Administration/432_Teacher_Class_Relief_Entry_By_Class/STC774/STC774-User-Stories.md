# Teacher Class Relief Entry By Class
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the Teacher Class Relief Entry By Class module (STC774). Each story is
traced to the staged source code (STC774CL.CLP, STC774.RPG, STC774FM.DSPF). Roles are
written in plain business terms.

---

## Metadata

| Property | Value |
|---|---|
| Module | S432 -- Teacher Class Relief Entry By Class |
| Primary Program | STC774 |
| Controller | STC774CL |
| Menu | Teacher Class Relief Entry By Class (exact option number not confirmed from source code) |
| Access Level | School User, minimum level 1 (SGM580); per-school row access via SGM527 |
| Source Files | 01_SOURCE_FILE\STC774_Teacher_Class_Relief_Entry_By_Class\ (STC774.RPG, STC774CL.CLP, STC774FM.DSPF) |

---

## Story Map Overview

| Epic | Stories | Summary |
|---|---|---|
| Epic 1: Access and Security | US-001 | School User authentication and school-scoped row access |
| Epic 2: Selecting the Application | US-002 | Application search / entry, optional class filter |
| Epic 3: Reviewing Pending Class Records | US-003 | Subfile of status-'A' detail rows |
| Epic 4: Assigning Relief | US-004, US-005 | Relief teacher entry, 'X' selection, proceed to STC724 |

---

## How to Access This Module

From the Music School Administration menu, select Teacher Class Relief Entry By Class.
The CLP checks School User authority (SGM580, minimum level 1, 'STC774') and exits
silently on failure. The selection screen SCRN0 opens.

---

## Epic 1: Access and Security

### US-001 | Secure Access to Teacher Class Relief Entry By Class

**As a** school administration user
**I want to** open the module only with a valid School User account and to see only the
schools I am authorised for
**So that** relief assignment stays within my authority scope

#### Acceptance Criteria

- SGM580 check ('SCH', min level 1, 'STC774') runs in the CLP; failure exits silently.
- The job user is mapped to an internal user number via the User Profile master
  (0 if not found).
- While loading the subfile, each detail row is checked against SGM527 (user number +
  school number); rows whose status flag is not 'Y' are hidden.

Source: STC774CL.CLP lines 20-29; STC774.RPG lines 69-71, 346-354.

---

## Epic 2: Selecting the Application

### US-002 | Select the Leave Application and Optional Class

**As a** school administration user
**I want to** pick a teacher leave application -- by search or by typing -- and
optionally restrict to one class
**So that** I can work on the right application and, if needed, just one class

#### Acceptance Criteria

- Cmd02 opens the application search (STC720); the returned number replaces the field.
- Cmd07 validates: not blank (ERR 01), exists (ERR 02), not VOIDED (ERR 04).
- A filled Class number must exist in the application batch (ERR 09) and have at least
  one record waiting for relief update (ERR 03); blank means all classes.
- Enter alone re-validates and redisplays; only Cmd07 opens the subfile screen.

Source: STC774.RPG lines 84-158; message table lines 430-438.

---

## Epic 3: Reviewing Pending Class Records

### US-003 | Review the Class Records Waiting for Relief Update

**As a** school administration user
**I want to** see the application's class records that are waiting for relief, with the
teacher on leave and leave type shown
**So that** I can decide which classes need coverage

#### Acceptance Criteria

- The header shows the leave application number, the teacher on leave (number +
  formatted name), and the leave type code + description.
- The subfile lists detail records with status 'A' only, 12 rows per page, roll keys to
  page; columns: selection, class, course unit, school/branch, affected date, day, start
  / end time, hours, student count, creation date, record status ("ToBeR").
- Dates display as DD/MM/YYYY (converted from stored YYYYMMDD).
- Rows for schools the user is not authorised for (SGM527 flag not 'Y') are not shown.
- If a class number was entered on the selection screen, only that class's rows show,
  and they are pre-selected with 'X'.
- Cmd01 on the subfile returns to the selection screen.

Source: STC774.RPG lines 161-173, 313-416; STC774FM.DSPF lines 58-182.

---

## Epic 4: Assigning Relief

### US-004 | Enter the Relief Teacher and Select Records

**As a** school administration user
**I want to** type a relief teacher number and mark the affected class records with 'X'
**So that** the system knows who replaces whom

#### Acceptance Criteria

- Relief Teacher number is mandatory (ERR 05 if blank).
- The number must exist in the Teacher Master (ERR 06) and the teacher must still be
  active -- quit date zero or in the future (ERR 07).
- The teacher's formatted name appears beside the number.
- Selection values other than blank or 'X' are reset to blank; at least one 'X' is
  required to proceed (ERR 08).

Source: STC774.RPG lines 189-213, 259-277; message table lines 434-437.

---

### US-005 | Proceed the Selection to the Relief Update

**As a** school administration user
**I want to** press Cmd07 (Proceed) to apply the relief assignment
**So that** the selected class records are updated for the relief teacher

#### Acceptance Criteria

- On Cmd07, each 'X'-selected row triggers one call to STC724 with: internal user
  number, application number, detail sequence, relief teacher number, pay-deduction
  flag ('N' when the row's deduct-teacher-pay flag is 'Y', else 'Y'), and the literal
  '2' (source screen identifier).
- After the batch of calls, the subfile reloads.
- STC724's internal update behaviour is not staged: "Unable to determine from source
  code."

Source: STC774.RPG lines 281-304.

---

## Known Gaps and Business Risks

- STC720 and STC724 are not staged -- their behaviour cannot be verified.
- The meaning of the pay-deduction flag inside STC724 cannot be determined from source.
- STCREL/STCRELL5 record definitions are not staged.
- Exact menu option number not confirmed from source code.

---

## Considerations for Modernisation

- Combine selection and subfile into one workspace screen with context headers.
- Replace per-row SGM527 calls with a scope-filtered query.
- Surface the deduct-pay decision to the user instead of deriving it from a hidden row
  flag.