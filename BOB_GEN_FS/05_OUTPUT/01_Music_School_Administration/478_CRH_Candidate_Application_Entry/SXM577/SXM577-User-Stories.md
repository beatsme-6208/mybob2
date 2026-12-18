# CRH Candidate Application Entry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **CRH Candidate Application Entry** module (SXM577CL / SXM577 /
SXM577FM), module S478. Each story is traceable to source logic; acceptance criteria can be
tested directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | CRH Candidate Application Entry -- S478 |
| Primary Program | SXM577 (OPM RPG) |
| Controller | SXM577CL |
| Menu | Examination menu (Cmd 01 Return, Cmd 02 Srch Application, Cmd 03 View Subject Taken, Cmd 07 Accept, Cmd 09 Add Record) |
| Access Level | SGM580 school-user check ('SCH', MINLVL 1, PRGNM SXM577) + Crestar/Licencee candidate gate |
| Source Files | 01_SOURCE_FILE\SXM577CL_CRH_Candidate_Application_Entry\ (SXM577.RPG, SXM577CL.CLP, SXM577FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Maintain applications | US-001, US-002 |
| Epic 2: Application lookup | US-003 |
| Epic 3: Access control | US-004 |

## How to Access This Module

From the examination menu. SXM577CL authenticates the signed-on user through SGM580 and then
opens screen SXM577FM ("CRH Exam Candidate Application Entry") with the Exam Application# as
the only input field.

## Epic 1: Maintain applications

### US-001 | Maintain an examination application for a Crestar / Licencee candidate

**As a** school examination administrator
**I want to** enter or maintain an examination application for a candidate from the Crestar
Centre or a Licencee school
**So that** their exam application is recorded in the same system as in-house candidates

Acceptance Criteria:
- Cmd 02 searches for an existing application (SXM579); when found, the candidate number and
  type load from it and the program moves to the accept point.
- Cmd 09 (Add Record) sets the add flag and starts a new entry at the accept point.
- Cmd 07 (Accept) calls SXM578 with the user number, application #, candidate #, type and add
  flag; the program then refreshes the display and clears the add flag. The program itself
  writes no records -- SXM578 performs the entry.

Source: SXM577.RPG lines 76-100, 165-168, 301-338.

### US-002 | Be restricted to Crestar and Licencee candidates

**As a** examination data controller
**I want** this screen to reject candidates who are not from the Crestar Centre or a
Licencee school
**So that** in-house and other candidates are maintained through their proper channels

Acceptance Criteria:
- For non-student candidates the candidate type (SXNTYP from the candidate file) must be 'C'
  (Crestar) or 'L' (Licencee); anything else raises error 03 "Candidate not from Crestar
  Ctr/Licencee, not allow to maintain!".
- The gate runs on the Enter validation path only. The gate work field is set from SXNTYP
  only for non-student candidates, so a student (type '1') application leaves it blank and
  is also rejected with error 03 on that path. The Cmd 02 search and Cmd 09 add paths jump
  to the accept point before the gate and are not subject to it.

Source: SXM577.RPG lines 256-268, 290-295; ERR line 372.

## Epic 2: Application lookup

### US-003 | Search, scroll and view subjects taken

**As a** school examination administrator
**I want to** search for an application, scroll through applications, and view the subjects
taken for one
**So that** I maintain exactly the right application

Acceptance Criteria:
- Cmd 02 (Srch Application) opens the application search; a zero return redisplays; a
  missing application raises error 02 "Examination Application# not exist, please check !".
- A blank application number raises error 01 "Examination Application# cannot be blank !".
- Cmd 03 (View Subject Taken) loads the candidate, grade name (grade master), completed flag
  ('C' when the application status is completed) and type description, then calls SXM537 to
  display the subjects taken.
- The roll-up / roll-down keys move to the first / last application record, loading the
  candidate and type information.

Source: SXM577.RPG lines 76-100, 105-161, 170-240, 244-288.

## Epic 3: Access control

### US-004 | Be limited by school-user authority

**As a** system security officer
**I want** the application entry function to require the school-user authority check
**So that** only authorised users can maintain applications

Acceptance Criteria:
- SXM577CL ends without opening the screen unless SGM580 returns cancel code 'OK' ('SCH'
  check, MINLVL 1, PRGNM 'SXM577').
- The program itself performs no further authority checks; the writer (SXM578) is not
  staged, so its authority behaviour is "Unable to determine from source code."

Source: SXM577CL.CLP lines 20-23.

## Known Gaps and Business Risks

- SXM578 (application entry), SXM579 (application search) and SXM537 (subjects-taken view)
  are not staged; their internal behaviour is "Unable to determine from source code."
- The Crestar/Licencee gate is inconsistent: it rejects student candidates on the Enter
  path (blank gate work field) but is bypassed by the Cmd 02 search and Cmd 09 add paths.
- A scroll filter that skipped non-'C' type records is commented out in the source.

## Considerations for Modernisation

- Document SXM578 / SXM579 / SXM537 before any migration.
- Reconcile the inconsistent Crestar/Licencee gate coverage (Enter path vs Cmd 02 / Cmd 09
  paths).
- Reinstate or delete the commented-out scroll filter.