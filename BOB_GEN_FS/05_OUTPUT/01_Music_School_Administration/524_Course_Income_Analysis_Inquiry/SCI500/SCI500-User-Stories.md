# Course Income Analysis Inquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Course Income Analysis Inquiry** module (SCI500CL / SCI500 /
SCI500FM), module S524. Each story is traceable to source logic; acceptance criteria can
be tested directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Course Income Analysis Inquiry -- S524 |
| Primary Program | SCI500 (OPM RPG, access validation) |
| Controller | SCI500CL (workfile allocation, calls SCI501) |
| Inquiry Dispatcher | SCI501 (not staged -- "control of which program to call" per CLP comment) |
| Menu | Course income area (calling menu option not confirmed from staged source) |
| Access Level | No auth program call in the staged entry point; instead an in-program registered-user check (MENUPRF + SCICTL), plus the calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SCI500_Course_Income_Analysis_Inquiry\ (SCI500.RPG, SCI500CL.CLP, SCI500FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access | US-001, US-002 |
| Epic 2: Private workfile | US-003 |
| Epic 3: Handover and cleanup | US-004, US-005 |

## How to Access This Module

From the calling school administration menu, via SCI500CL. Registered users are taken
straight through to the inquiry program (SCI501, not staged). Users who fail the
registered-user check see a single error screen headed "Course Income Inquiry Access
Validation" with "Cmd 01 = End".

## Epic 1: Access

### US-001 | Be validated as a registered school user

**As a** system security officer
**I want** the course income inquiry to admit only users with a registered school user
number
**So that** sales/school data is visible only to registered school users

Acceptance Criteria:
- The signed-on IBM i user ID is chained to the menu preference file (MENUPRF). If the
  user ID is not found, or the registered school user number on the record is zero, the
  user gets the error screen with "Sorry, You are not a registered school user."
- A found, non-zero school user number is then chained to the school control file
  (SCICTL); if it is not found, the user gets "Sorry, You are not a registered user."
- No SGM580 / GETUSR auth program call exists in the staged entry point; on top of this
  in-program check, access is also bounded by the calling menu and IBM i object
  authority.
- The CLP header comment mentions SOE072, but no such call exists in the staged code
  (stale comment).

Source: SCI500.RPG lines 34-46, 49-65, TTL lines 67-70; SCI500CL.CLP lines 5-8, 46-53.

### US-002 | End the session when I am rejected

**As a** user who is not registered
**I want** a clear message and a simple way out
**So that** I understand why I cannot proceed

Acceptance Criteria:
- The error screen shows the header "Course Income Inquiry Access Validation" and the
  applicable "Sorry, ..." message on the error line, with the system date/time and the
  "Cmd 01 = End" hint.
- Pressing any key other than Cmd 01 redisplays the same screen.
- Cmd 01 sets the cancel code '1'; the controller ends the program with no workfile
  allocation and no further processing.

Source: SCI500.RPG lines 49-65; SCI500FM.DSPF lines 7-32; SCI500CL.CLP lines 51-53.

## Epic 2: Private workfile

### US-003 | Get a private inquiry workfile without waiting

**As a** school sales user
**I want** my own private copy of the inquiry workfile every time I enter
**So that** my inquiry results cannot interfere with other users'

Acceptance Criteria:
- The controller tries ten fixed workfile members (SCIA0001 to SCIA0010 of SCIINQ) one
  at a time with exclusive allocation; the first free member is mine.
- If all ten are busy, a new member name is generated (MBRGET), the member created
  (ALCMBR), and seven alias members (SCIINQL1 to SCIINQL7) are built on it.
- The school detail file (SCHDET) is opened with sharing allowed for the session.
- I never see a "workfile busy" prompt; the allocation is fully automatic.

Source: SCI500CL.CLP lines 55-148.

## Epic 3: Handover and cleanup

### US-004 | Be passed to the inquiry program with my school user number

**As a** school sales user
**I want** the inquiry program to know exactly which school user number to work for
**So that** the inquiry returns my data

Acceptance Criteria:
- My registered school user number (MENUSR from MENUPRF) is resolved by the validation
  program and passed to the inquiry dispatcher (SCI501) as its single parameter.
- If my MENUPRF record has a second entry (several sales person user IDs), a "multi"
  flag is set to 'Y'; the staged controller holds the flag but does not pass it to
  SCI501 (its effect, if any, is in the un-staged SCI501).
- Per the controller comment, "Control of which program to call will be done in RPG
  program SCI501"; SCI501 and everything behind it are not staged ("Unable to
  determine from source code.").

Source: SCI500.RPG lines 36, 40-42; SCI500CL.CLP lines 20, 51-53, 151-153.

### US-005 | Have my workfile cleaned up on exit

**As a** system administrator
**I want** every inquiry session to leave the workfile pool clean
**So that** the next user always starts from an empty workfile

Acceptance Criteria:
- After the inquiry dispatcher returns, all file overrides are removed (DLTOVR FILE
  (*ALL)).
- For a fixed-pool member: the member is cleared (CLRPFM) and the exclusive allocation
  is released (DLCOBJ).
- For a dynamically created member: all eight members (SCIINQL1 to SCIINQL7 plus the
  SCIINQ member) are zapped (ZAPMBR).
- The job's message queue is set to *BREAK at start-up, so unmonitored messages during
  the inquiry hold the job for inspection rather than failing silently.

Source: SCI500CL.CLP lines 46-48, 155-169.

## Known Gaps and Business Risks

- SCI501 (the inquiry dispatcher and the actual inquiry screens) is not staged; the
  workfile content and the downstream programs are "Unable to determine from source
  code."
- SCICTL, SCIINQ, SCIINQL1-L7, SCHDET and ALCMBR are not staged.
- The SOE072 header comment does not match the code (no such call exists).
- Cleanup only runs on the normal return path; a break-message abort can leave a member
  allocated/dirty in the pool until a later session clears it.

## Considerations for Modernisation

- Replace the fixed member pool with a system temporary table per job.
- Remove the stale SOE072 comment and the unused CLP variables (&LEVEL, &NAME,
  &VALUSR).
- Decide whether the multi-user flag should be passed to SCI501.

---
*End of SCI500 User Stories (Business View v2.0)*
*Document standard: Business View v2 | Source session: December 2026*
