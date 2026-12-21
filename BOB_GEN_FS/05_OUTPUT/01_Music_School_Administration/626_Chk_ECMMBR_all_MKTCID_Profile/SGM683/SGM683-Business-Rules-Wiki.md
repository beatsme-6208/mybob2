# Chk ECMMBR & all MKTCID Profile
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S626 | Primary Program: SGM683 (NOT staged) | Controller: SGM683CL (staged)

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Chk ECMMBR & all MKTCID
Profile** module (menu S626). The module is a background batch check: the staged entry
program submits a batch job that runs the checking program, and the calling session ends
once the job has been submitted and a submission message is shown.

The content is derived strictly from the staged source:

- `SGM683CL.CLP` (controller / batch submitter, 24 lines) -- the ONLY staged file for
  this module.

Staging gaps (noted and carried through all four documents):

- The main program **SGM683 (RPG)** is NOT staged, and it is NOT called anywhere in the
  staged CLP. Its behaviour is "Unable to determine from source code."
- **ECM996**, the program the CLP actually submits for background execution, is NOT
  staged. The check logic described by the menu name is "Unable to determine from
  source code."
- **MENU16**, the job-queue selection utility called first by the CLP, is NOT staged.
  Its internal behaviour is "Unable to determine from source code."

Where behaviour could not be traced from the staged source, this document states:
"Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

**Chk ECMMBR & all MKTCID Profile** is a maintenance check module of the Music School
Administration System. Per the menu name, the underlying check is expected to cover the
ECMMBR (EC membership) member records and all marketing ID (MKTCID) profiles. The staged
source shows the following run pattern:

1. The menu invokes controller program **SGM683CL**.
2. The controller loads a system control record (control key 8228) through program
   **MENU16**, which resolves the job queue to be used (the six variables exchanged with
   MENU16 include a 10-character name variable that the controller reuses as the job
   queue name).
3. The controller submits a detached background job, named **ECM996**, that executes
   program **ECM996** in the selected job queue. No selection parameters are passed.
4. The controller then calls **MSGJOBQ** with the job name 'ECM996' so the user is shown
   the standard submission message for the just-submitted job.
5. The controller ends. The checking work itself is performed by the detached background
   job.

Everything that happens inside the background job (which records are checked, what rules
are applied, what output is produced) is "Unable to determine from source code." (ECM996
is not staged.)

## 2. How to Access This Module

- Menu S626 "Chk ECMMBR & all MKTCID Profile" calls controller program **SGM683CL**.
- The staged CLP performs NO user authorisation call (no SGM580, no GETUSR). Access is
  enforced by the calling menu and by IBM i object authority on the controller program.
- The controller requires no user input in its staged source: it resolves a job queue
  through MENU16 (control record 8228), submits the ECM996 batch job, displays the
  submission message via MSGJOBQ, and ends.
- The module's interactive footprint is therefore: whatever MENU16 presents (job queue
  selection -- "Unable to determine from source code."), followed by the job submission
  message.

## 3. User Stories

Full stories with acceptance criteria are in `SGM683-User-Stories.md`.

- US-001 | Have access controlled by the menu and object authority
- US-002 | Have the check run in the background without any entry fields
- US-003 | Have the background job routed by the system-selected job queue
- US-004 | Be confirmed that the job has been submitted
- US-005 | Be able to track the background job by its fixed name

## 4. Business Rules

### BR-001: No In-Program User Authorisation In The Staged Entry Point
The staged controller SGM683CL performs no user authorisation call of any kind (no
SGM580, no GETUSR, no user profile retrieval). Whether the signed-on user may run the
module is enforced by the calling menu and by IBM i object authority on the controller
program. Any authorisation that might exist inside the main program SGM683 is "Unable to
determine from source code." (SGM683 is not staged.)
Source: SGM683CL.CLP lines 1-24 (full listing; no RTVUSRPRF/SGM580/GETUSR present).

### BR-002: The Target Job Queue Is Resolved At Run Time From Control Record 8228
The controller initialises a 4-digit decimal variable to 8228 and calls program MENU16
passing, in order: the control key (8228), a 60-character description variable, a
1-character status variable, a 10,3 numeric value variable, a 1-character end-date
variable, and a 10-character name variable. After the call, the 10-character name
variable is copied to a job-queue variable and used as the job queue for the submitted
job. The job queue is therefore not hardcoded; it is determined at run time through the
system control record 8228. How MENU16 populates the returned name variable (e.g. user
selection among configured queues) is "Unable to determine from source code." (MENU16 is
not staged.)
Source: SGM683CL.CLP lines 3-9 (declarations), 14-18 (CHGVAR 8228; CALL MENU16; CHGVAR
&JOBQ = &CTLQAL).

### BR-003: The Module Runs As A Submitted Background Batch Job
The controller's only production action is to submit a job: it submits the command
`CALL PGM(ECM996)` as a job named ECM996 in the job queue resolved in BR-002. The
submission is detached (no wait-for-job command follows), so the controller returns to
the user immediately while the check executes in the background.
Source: SGM683CL.CLP line 20 (SBMJOB CMD(CALL PGM(ECM996)) JOB(ECM996) JOBQ(&JOBQ)).

### BR-004: The Actual Check Is Performed By ECM996, Which Receives No Parameters
The menu name ("Chk ECMMBR & all MKTCID Profile") indicates that the check covers the
ECMMBR member records and all marketing ID (MKTCID) profiles. The staged CLP passes no
parameters to the submitted program, so ECM996 runs with a fixed, program-internal
scope. Which records are checked, which rules are applied, and what output or messages
the check produces are "Unable to determine from source code." (ECM996 is not staged.)
Source: SGM683CL.CLP line 20 (CALL PGM(ECM996) with no parameter list).

### BR-005: The Submitted Job Has A Fixed Job Name
The background job is always submitted under the fixed job name ECM996 (JOB(ECM996)),
which allows operators and users to locate the running job in the job queue and to
identify it on the job message screen.
Source: SGM683CL.CLP line 20.

### BR-006: The Job Queue Name Returned By MENU16 Is Used Without Validation
The controller copies the 10-character value returned from MENU16 directly into the job
queue variable and submits the job to it. It performs no check that the value is
non-blank or that the job queue exists; any validation is inside MENU16, whose
behaviour is "Unable to determine from source code."
Source: SGM683CL.CLP lines 16-20.

### BR-007: The Submission Result Is Not Checked Before Messaging
The controller does not test the completion code of the SBMJOB command; it unconditionally
calls MSGJOBQ with the job name 'ECM996' to display the job status/submission message,
and then ends. How a failed submission would be surfaced is "Unable to determine from
source code."
Source: SGM683CL.CLP lines 20-23.

### BR-008: The User Session Ends After The Submission Message
The controller performs no further processing after MSGJOBQ: no wait-for-job, no
result-retrieval, no display of check results. From the user's perspective the module
consists of the MENU16 interaction (if any) and the submission message; the check
results are obtained by other means (e.g. job log, spool, or status output of ECM996 --
"Unable to determine from source code.").
Source: SGM683CL.CLP lines 20-24 (ENDPGM immediately after MSGJOBQ).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S626 Chk ECMMBR and all MKTCID Profile] --> B[Controller SGM683CL]
    B --> C[Load control record 8228 via MENU16]
    C --> D[Job queue name resolved by MENU16, used as-is]
    D --> E[Submit detached background job ECM996 running program ECM996 in that queue]
    E --> F[Show job submission message for job ECM996 via MSGJOBQ]
    F --> G[Controller ends, user session returns to menu]
    E --> H[Background job ECM996 runs the membership and marketing ID profile check, details undeterminable from staged source]
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | None in the staged entry point. SGM683CL accepts no user input and defines no validation. Any validation is inside MENU16 or ECM996: "Unable to determine from source code." | n/a |

## 7. Data Entities

Business names; physical file names in parentheses:

- Job Queue Selection (control record 8228, exchanged with MENU16; no file staged) --
  control key 8228, description, status, value, end date, and the returned job queue
  name; the file behind this control record is "Unable to determine from source code."
- Submitted Batch Job (job ECM996) -- job name, command (CALL PGM(ECM996)), job queue.
- EC Membership Record (ECMMBR, implied by the menu name; NOT staged) -- the membership
  records expected to be checked; layout "Unable to determine from source code."
- Marketing ID Profile (MKTCID, implied by the menu name; NOT staged) -- the marketing ID
  profiles expected to be checked; layout "Unable to determine from source code."

The staged CLP opens no database files itself.

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| MENU16 | SGM683CL | Resolve the job queue from control record 8228 (6 parameters in, 6 out) | Not found |
| ECM996 | SGM683CL (as submitted batch job, CALL PGM) | Perform the ECMMBR / MKTCID profile check (no parameters) | Not found |
| MSGJOBQ | SGM683CL | Show the submission/status message for job 'ECM996' | Available (CTLSRC) |

### Database Files Used

| File | Use in this module |
|---|---|
| (none) | The staged CLP opens no database files. Files behind control record 8228 and used by ECM996: "Unable to determine from source code." |

## 9. Security and Authorization

- There is NO authorisation call in the staged entry point: no SGM580, no GETUSR, no
  user profile retrieval anywhere in SGM683CL.CLP.
- Access to the module is therefore enforced by the calling menu (the menu system that
  offers S626) and by IBM i object authority (execute authority on the controller
  program).
- The submitted batch job runs in the user context of the submitting session under the
  default SBMJOB behaviour (the CLP passes no user specification).
- Whether the main program SGM683 or the check program ECM996 performs any internal
  authorisation is "Unable to determine from source code." (neither is staged).
- No cross-school check (SGM527) is present in the staged source.

## 10. Error Messages

The staged CLP defines no message text of its own. The only message the user sees is
the standard job message produced by MSGJOBQ for job 'ECM996' (message wording defined
inside MSGJOBQ -- Available (CTLSRC); the exact text for a successful submission is the
standard IBM i job-submitted notice). Error messages that may be raised during the
background check are "Unable to determine from source code." (ECM996 not staged).

## 11. Known Gaps and Business Risks

- **Staging gap (major):** only ONE source file is staged for this module
  (SGM683CL.CLP). The main program SGM683 (RPG) -- the "Called Program" paired with the
  menu entry -- is not staged, and it is not even called by the staged CLP. Everything
  about its existence, behaviour and interface is "Unable to determine from source
  code."
- **The real work program ECM996 is not staged.** The check content implied by the menu
  name (ECMMBR member records and all MKTCID profiles), the selection scope, the check
  rules, the output, and the failure handling are all "Unable to determine from source
  code."
- **MENU16 is not staged.** How control record 8228 translates into the job queue name
  (single configured queue, user selection, priority logic) is "Unable to determine
  from source code."
- **No validation of the job queue name.** If MENU16 returned a blank or invalid value,
  the controller would attempt SBMJOB with it; the outcome is not handled in the staged
  CLP.
- **No result handling.** The submission result is not checked; a failed submission is
  only visible through whatever MSGJOBQ displays.
- **Naming mismatch:** the staged folder and menu pairing name the module after
  SGM683CL/SGM683, while the CLP's production action concerns ECM996. The relationship
  between SGM683 and ECM996 (e.g. whether SGM683 is a legacy entry or the check program
  itself) cannot be established from the staged source.

## 12. Considerations for Modernisation

- Stage and analyse ECM996, MENU16 and SGM683 so that the actual check content and the
  queue-selection logic can be documented; the current module documentation is
  necessarily limited to the submission pattern.
- Validate the job queue name returned by MENU16 before SBMJOB and handle a failed
  submission explicitly (message the user instead of relying on the job message alone).
- Provide a way to see the check results (job log link, spool reference, or status
  record) so that the menu name's promise ("Chk ... Profile") is visible to the user.
- Reconcile the S626 menu entry with the program that actually performs the work
  (ECM996), and document or retire the SGM683 main program pairing.
- Consider an explicit audit log of the submitted check job (user, date/time, queue)
  for traceability of membership and marketing profile checks.
