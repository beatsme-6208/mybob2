# Teacher Class Relief Entry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the Teacher Class Relief Entry module (STC721). Each story is traced
to the staged source code (STC721CL.CLP, STC721.RPG, STC721FM.DSPF). Roles are written
in plain business terms.

---

## Metadata

| Property | Value |
|---|---|
| Module | S431 -- Teacher Class Relief Entry |
| Primary Program | STC721 |
| Controller | STC721CL |
| Menu | Teacher Class Relief Entry (exact option number not confirmed from source code) |
| Access Level | School User, minimum level 1 (SGM580) |
| Source Files | 01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\ (STC721.RPG, STC721CL.CLP, STC721FM.DSPF) |

---

## Story Map Overview

| Epic | Stories | Summary |
|---|---|---|
| Epic 1: Access and Security | US-001 | School User authentication before the module opens |
| Epic 2: Selecting a Leave Application | US-002, US-003 | Search by Cmd02 or type the application number |
| Epic 3: Proceeding to Relief Entry | US-004 | Validate and hand over to the relief entry detail program |

---

## How to Access This Module

From the Music School Administration menu, select Teacher Class Relief Entry. The CL
controller checks the School User registration (SGM580, minimum level 1, program name
'STC721') and exits silently if the user is not authorised. The screen SCRN1 then opens
with the Leave Application number field.

---

## Epic 1: Access and Security

### US-001 | Secure Access to Teacher Class Relief Entry

**As a** school administration user
**I want to** open Teacher Class Relief Entry only if my School User account is
registered with sufficient access level
**So that** relief entry can only be performed by authorised users

#### Acceptance Criteria

- The controller retrieves the IBM i user profile and calls SGM580 ('SCH', minimum
  level 1, program name 'STC721') before launching the RPG.
- If the authority check fails (cancellation code not 'OK'), the module exits silently;
  no screen is shown and no error message is produced.
- If authorised, the school user's teacher number is captured and passed to the module.

Source: STC721CL.CLP lines 20-29.

---

## Epic 2: Selecting a Leave Application

### US-002 | Select a Leave Application by Search

**As a** teacher on leave (or administrator acting for the teacher)
**I want to** search for my leave application with Cmd02 instead of remembering its
number
**So that** I can pick the correct application from a search list

#### Acceptance Criteria

- Pressing Cmd02 on SCRN1 calls the application search program (STC720) with the
  Leave Application number field; the field is filled with the selection.
- If nothing is selected (number returned as zero), the error "Leave Application# must
  not be BLANK !" is shown in red and the screen redisplays.
- If a number is returned, it is checked against the Leave Application master: a
  missing record shows "Leave Application# is not exist, please check !"; a VOIDED
  application shows "Leave Application batch is VOIDED, not allowed to proceed!".
- A valid, non-void selection proceeds directly to the relief entry detail program
  (STC722).

Source: STC721.RPG lines 50-74, 98-104; message table lines 112-115.

---

### US-003 | Select a Leave Application by Direct Number Entry

**As a** teacher on leave (or administrator acting for the teacher)
**I want to** type a Leave Application number directly
**So that** I can open relief entry quickly when I already know the number

#### Acceptance Criteria

- The Leave Application number field accepts an 8-digit numeric value.
- Accepting a blank number shows "Leave Application# must not be BLANK !".
- A number with no matching application shows "Leave Application# is not exist,
  please check !".
- A VOIDED application shows "Leave Application batch is VOIDED, not allowed to
  proceed!".
- Pressing Enter without a command key validates silently and redisplays the screen;
  it does not open relief entry.

Source: STC721.RPG lines 76-96; STC721FM.DSPF lines 45-52 (MAPP# field, Cmd hints).

---

## Epic 3: Proceeding to Relief Entry

### US-004 | Proceed to Class Relief Entry for a Validated Application

**As a** teacher on leave (or administrator acting for the teacher)
**I want to** move from the validated application to the class relief entry screens
with Cmd07 (Accept)
**So that** I can arrange replacement coverage for the affected classes

#### Acceptance Criteria

- Cmd07 on SCRN1 runs the same validation chain (not blank, exists, not VOIDED).
- When validation passes, the module calls STC722 with the logged-in user's teacher
  number and the validated Leave Application number.
- STC722's internal behaviour (the relief entry detail screens) is not staged; what
  happens inside STC722 is "Unable to determine from source code."
- After the STC722 call returns, the module redisplays SCRN1.

Source: STC721.RPG lines 82-104 (validation, NKG fall-through on Cmd07, NEXTS CALL 'STC722').

---

## Known Gaps and Business Risks

- STC720 (search) and STC722 (relief entry detail) are not staged; their behaviour
  cannot be verified from source.
- Message 03 ("Student Not exist...") and message 05 ("...before pressing Cmd 05.")
  are defined but never triggered by this program -- likely leftovers.
- The search call to STC723 is commented out in the source (role of STC723: unable to
  determine from source code).
- Exact menu option number not confirmed from source code.

---

## Considerations for Modernisation

- Merge selection and search into one flow (e.g. a list of the teacher's open
  applications) to remove the duplicate validation paths.
- Replace the red text error field with a standard message area and message IDs.
- Expose the application status domain ('V' = voided) as a reference table.