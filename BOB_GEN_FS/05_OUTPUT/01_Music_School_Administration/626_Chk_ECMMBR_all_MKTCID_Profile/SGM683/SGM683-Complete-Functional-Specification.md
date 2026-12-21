# Chk ECMMBR & all MKTCID Profile
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

**Chk ECMMBR & all MKTCID Profile** (menu S626) is a maintenance check module. The
staged entry program (controller SGM683CL) performs exactly three actions: it resolves
a job queue through program MENU16 using system control record 8228, it submits a
detached background job named ECM996 that executes program ECM996 (no parameters) in
that queue, and it displays the standard job submission message for job ECM996 via
program MSGJOBQ. The user session then returns to the menu while the check runs in the
background.

Per the menu name, the check is expected to cover the ECMMBR (EC membership) member
records and all marketing ID (MKTCID) profiles. The actual check logic lives in program
ECM996, which is not staged; its selection scope, rules and output are "Unable to
determine from source code."

**Staging gap (binding for this document):** only ONE source file is staged for this
module -- `SGM683CL.CLP` (24 lines). The main program **SGM683 (RPG)** is NOT staged
and is NOT called anywhere in the staged CLP; the check program **ECM996** is NOT
staged; the queue-selection utility **MENU16** is NOT staged. All aspects below that
depend on these programs are stated as "Unable to determine from source code."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SGM683CL.CLP | 24 | Controller: job-queue resolution (MENU16), batch job submission (ECM996), submission message (MSGJOBQ) |

### 1.2 Scope

In scope: the complete behaviour of the staged controller SGM683CL -- its variables,
the MENU16 call, the SBMJOB submission, the MSGJOBQ message call, and the absence of
in-program authorisation, validation and error handling.
Out of scope / not traceable: the internals of MENU16, ECM996 and SGM683 -- "Unable to
determine from source code." (none of the three is staged).

## 2. Program Overview

### 2.1 SGM683CL (CLP, controller / batch submitter)

The 24-line OPM CL program does the following:

1. Declares seven local variables: a 10-character job-queue name variable, a 4-digit
   decimal control-key variable, a 60-character description variable, a 1-character
   status variable, a 10,3 numeric value variable, a 1-character end-date variable, and
   a 10-character name variable (the last six carry the CTLQ naming pattern).
2. Sets the control-key variable to 8228.
3. Calls program **MENU16**, passing the six variables in this order: control key
   (8228), description, status, value, end date, and name (all six are by-reference
   pass-throughs; the program fills them on return).
4. Copies the returned 10-character name variable into the job-queue variable
   (unvalidated).
5. Submits a job: `SBMJOB CMD(CALL PGM(ECM996)) JOB(ECM996) JOBQ(&jobqueue)` -- a
   detached background job with the fixed job name ECM996.
6. Calls program **MSGJOBQ** with the job name 'ECM996' so the user sees the standard
   job submission/status message.
7. Ends (ENDPGM). There is no wait-for-job, no result retrieval, no cleanup and no
   authorisation call.

### 2.2 SGM683 (RPG, main program)

**Not staged, and not called by the staged controller.** The menu pairing names
SGM683 as the module's main program, but the staged SGM683CL submits ECM996 instead.
The existence, role and behaviour of an SGM683 RPG program in this flow are "Unable to
determine from source code."

### 2.3 ECM996 (background check program)

**Not staged.** Submitted for background execution with no parameters. Per the menu
name it is expected to check the ECMMBR membership records and all MKTCID profiles;
its records, rules, output and failure handling are "Unable to determine from source
code."

### 2.4 MENU16 (job-queue selection utility)

**Not staged.** Called with control key 8228 and five empty by-reference variables;
returns values in them, the last of which the controller reuses as the job queue name.
Its presentation, selection logic and the control file it reads are "Unable to
determine from source code."

## 3. Functional Specification

### 3.1 Foreground (staged, complete)

The module has no input screens of its own in the staged source. The user's foreground
experience consists of:

1. Invoking menu S626, which runs SGM683CL.
2. The job-queue step provided by MENU16 (control record 8228). What the user sees or
   enters here is "Unable to determine from source code." (MENU16 not staged.)
3. The job submission message for job ECM996 (standard MSGJOBQ output).
4. Return to the menu.

No data entry, no validation, no confirmation prompts, and no in-program authorisation
occur in the staged CLP.

### 3.2 Background (not traceable)

The submitted job executes `CALL PGM(ECM996)` in the selected job queue. Everything
performed by ECM996 -- the membership-record check, the marketing ID profile check, any
output, spool, messages or status records -- is "Unable to determine from source
code." (ECM996 not staged.)

### 3.3 Controller Hand-Off

The hand-off from the user session to the background check is the SBMJOB command
itself: command `CALL PGM(ECM996)`, fixed job name ECM996, job queue from the MENU16
result, and no parameters. The submission is detached; the controller does not wait
for or observe the job.

## 4. Logical Application Structure

```
Menu S626 Chk ECMMBR & all MKTCID Profile
  +-- SGM683CL (controller / batch submitter)
      +-- MENU16 ............ resolve job queue from control record 8228
      +-- SBMJOB ............ submit detached job ECM996 (CALL PGM(ECM996))
      |     +-- ECM996 ...... background check (ECMMBR members and MKTCID
      |                      profiles per menu name; not staged)
      +-- MSGJOBQ ........... show submission message for job ECM996
      (SGM683 RPG main program: not staged, not called by SGM683CL)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which performs no user authorisation and takes no user
input of its own. It loads system control record 8228 through MENU16, which returns
six values including a 10-character name; the controller reuses that name as the job
queue without validation. It then submits the detached background job ECM996, which
runs the check program ECM996 in that queue. The submission result is not tested; the
controller unconditionally shows the standard job message for job ECM996 via MSGJOBQ
and ends. The checking work (membership records and marketing ID profiles per the menu
name) proceeds independently in the background; its details are "Unable to determine
from source code." (ECM996 not staged.)

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S626 Chk ECMMBR and all MKTCID Profile] --> B[Controller SGM683CL]
    B --> C[Set control key to 8228]
    C --> D[Call MENU16 with control key plus five empty variables]
    D --> E[Take returned 10-char name value as the job queue, unvalidated]
    E --> F[Submit detached job ECM996: CALL PGM(ECM996) in that queue]
    F --> G[Show job message for job ECM996 via MSGJOBQ]
    G --> H[Controller ends, session returns to menu]
    F --> I[Background job ECM996 runs the membership and marketing profile check, details undeterminable from staged source]
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | MENU16 returns a job-queue name | MENU16 (not staged) | Not tested by the controller; behaviour on a blank/invalid value is "Unable to determine from source code." |
| D2 | Job submission succeeds | SBMJOB completion code | Not tested by the controller; MSGJOBQ is called unconditionally and the program ends |

The staged CLP contains no other decisions (no IF/ELSE, no select, no user input).

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | SGM683CL invoked | Queue resolution (MENU16) |
| Queue resolution | MENU16 returns | Job submission (SBMJOB) |
| Job submission | SBMJOB issued | Message display (MSGJOBQ) + background job running (detached) |
| Message display | MSGJOBQ completes | Ended (session returns to menu) |
| Background job | ECM996 runs to completion | Job ended in job queue (details: Unable to determine from source code.) |

## 8. Business Rules

(Embedded in full from `SGM683-Business-Rules-Wiki.md`.)

### BR-001: No In-Program User Authorisation In The Staged Entry Point
The staged controller SGM683CL performs no user authorisation call of any kind (no
SGM580, no GETUSR, no user profile retrieval). Whether the signed-on user may run the
module is enforced by the calling menu and by IBM i object authority on the controller
program. Any authorisation that might exist inside the main program SGM683 is "Unable
to determine from source code." (SGM683 is not staged.)
Source: SGM683CL.CLP lines 1-24 (full listing; no RTVUSRPRF/SGM580/GETUSR present).

### BR-002: The Target Job Queue Is Resolved At Run Time From Control Record 8228
The controller initialises a 4-digit decimal variable to 8228 and calls program MENU16
passing, in order: the control key (8228), a 60-character description variable, a
1-character status variable, a 10,3 numeric value variable, a 1-character end-date
variable, and a 10-character name variable. After the call, the 10-character name
variable is copied to a job-queue variable and used as the job queue for the submitted
job. The job queue is therefore not hardcoded; it is determined at run time through the
system control record 8228. How MENU16 populates the returned name variable (e.g. user
selection among configured queues) is "Unable to determine from source code." (MENU16
is not staged.)
Source: SGM683CL.CLP lines 3-9 (declarations), 14-18 (CHGVAR 8228; CALL MENU16; CHGVAR
job queue = name variable).

### BR-003: The Module Runs As A Submitted Background Batch Job
The controller's only production action is to submit a job: it submits the command
`CALL PGM(ECM996)` as a job named ECM996 in the job queue resolved in BR-002. The
submission is detached (no wait-for-job command follows), so the controller returns to
the user immediately while the check executes in the background.
Source: SGM683CL.CLP line 20 (SBMJOB CMD(CALL PGM(ECM996)) JOB(ECM996) JOBQ).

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
The controller copies the 10-character value returned from MENU16 directly into the
job queue variable and submits the job to it. It performs no check that the value is
non-blank or that the job queue exists; any validation is inside MENU16, whose
behaviour is "Unable to determine from source code."
Source: SGM683CL.CLP lines 16-20.

### BR-007: The Submission Result Is Not Checked Before Messaging
The controller does not test the completion code of the SBMJOB command; it
unconditionally calls MSGJOBQ with the job name 'ECM996' to display the job
status/submission message, and then ends. How a failed submission would be surfaced is
"Unable to determine from source code."
Source: SGM683CL.CLP lines 20-23.

### BR-008: The User Session Ends After The Submission Message
The controller performs no further processing after MSGJOBQ: no wait-for-job, no
result-retrieval, no display of check results. From the user's perspective the module
consists of the MENU16 interaction (if any) and the submission message; the check
results are obtained by other means (e.g. job log, spool, or status output of ECM996 --
"Unable to determine from source code.").
Source: SGM683CL.CLP lines 20-24 (ENDPGM immediately after MSGJOBQ).

## 9. User Stories

(Embedded in full from `SGM683-User-Stories.md`.)

### US-001 | Have access to the module controlled by the menu and system authority
As a **school administration user**, I want access to the membership and marketing ID
profile check to be controlled centrally, so that only users who may run the check can
start it.
Acceptance criteria:
- The staged entry program SGM683CL contains no in-program authorisation call (no
  SGM580, no GETUSR); the menu that offers S626 and IBM i object authority on the
  program are the only access controls visible in the staged source.
- No cross-school (SGM527) check is present in the staged source.
- Whether the non-staged programs (SGM683, ECM996) perform internal authorisation is
  "Unable to determine from source code."

### US-002 | Start the check without entering any selection data
As a **school administration user**, I want to run the ECMMBR and marketing ID (MKTCID)
profile check without filling in selection fields, so that the full check can be
triggered in one step.
Acceptance criteria:
- The staged controller defines no input fields and accepts no selection parameters.
- The controller submits the check program ECM996 with no parameters, so the check
  scope is entirely fixed inside ECM996.
- The actual records and rules checked by ECM996 are "Unable to determine from source
  code." (ECM996 is not staged.)

### US-003 | Have the background job routed by the system-selected job queue
As a **school administration user** (and as the operations team), I want the background
job to be placed in the job queue resolved through system control record 8228, so that
processing load can be directed by system configuration rather than by the menu user.
Acceptance criteria:
- The controller passes control key 8228 plus five further variables (description,
  status, value, end date, and a 10-character name) to program MENU16.
- The name value returned by MENU16 is used, without modification or validation, as the
  job queue for the submitted job.
- How MENU16 determines that name value is "Unable to determine from source code."
  (MENU16 is not staged.)

### US-004 | Be confirmed that the check job has been submitted
As a **school administration user**, I want to see a confirmation message right after
the job is submitted, so that I know the check has started without having to watch the
job queue.
Acceptance criteria:
- Immediately after the SBMJOB command, the controller calls MSGJOBQ with the job name
  'ECM996' and the standard job message is displayed.
- The controller then ends; the user session returns to the menu while the check
  continues in the background.
- If the submission itself fails, the staged CLP performs no explicit handling; the
  behaviour in that case is "Unable to determine from source code."

### US-005 | Track the background check by its fixed job name
As a **school administration user** (or an operator), I want the check to run under a
known, fixed job name, so that I can locate it in the job queue and inspect its job
log.
Acceptance criteria:
- The job is always submitted with the fixed name ECM996 (JOB(ECM996)).
- The command executed by the job is `CALL PGM(ECM996)`.
- The job runs detached: the controller does not wait for it, and the user session
  ends before the check completes.

## 9A. Embedded ERD (Business View)

(Full content of `SGM683-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Job Queue Selection | none staged (control record 8228 exchanged with MENU16) | Control key 8228 | Determines the job queue for the submitted check job |
| Submitted Batch Job | n/a (job entry, not a file) | Job name ECM996 | The detached background job that runs the check |
| EC Membership Record | ECMMBR (implied by menu name; NOT staged) | "Unable to determine from source code." | Membership records expected to be checked by ECM996 |
| Marketing ID Profile | MKTCID profile file (implied by menu name; NOT staged) | "Unable to determine from source code." | All marketing ID profiles expected to be checked by ECM996 |

Note: the staged source (SGM683CL.CLP) opens no database files. The EC Membership and
Marketing ID Profile entities are included because the menu name identifies them as the
check subjects; their physical files, keys and layouts are "Unable to determine from
source code." (neither file definition is staged, nor is the check program ECM996).

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    JOB_QUEUE_SELECTION ||--o| SUBMITTED_BATCH_JOB : "routes to queue"
    SUBMITTED_BATCH_JOB ||--o{ EC_MEMBERSHIP_RECORD : "checks membership record"
    SUBMITTED_BATCH_JOB ||--o{ MARKETING_PROFILE : "checks marketing id profile"

    JOB_QUEUE_SELECTION {
        string ControlKey
        string QueueDescription
        string QueueStatus
        decimal QueueValue
        date QueueEndDate
        string JobQueueName
    }
    SUBMITTED_BATCH_JOB {
        string JobName
        string Command
        string JobQueue
    }
    EC_MEMBERSHIP_RECORD {
        string LayoutNotDetermined
    }
    MARKETING_PROFILE {
        string LayoutNotDetermined
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Job Queue Selection (control record 8228, via MENU16)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Decimal (4,0) | Fixed value 8228 passed by SGM683CL (key) |
| Queue description | Char (60) | Received from MENU16; content "Unable to determine from source code." |
| Queue status | Char (1) | Received from MENU16; content "Unable to determine from source code." |
| Queue value | Decimal (10,3) | Received from MENU16; content "Unable to determine from source code." |
| Queue end date | Char (1) | Received from MENU16; content "Unable to determine from source code." |
| Job queue name | Char (10) | The value SGM683CL reuses as the job queue for the submitted job |

The physical file behind control record 8228 is "Unable to determine from source code."
(MENU16 and its files are not staged.)

#### 9A.3.2 Submitted Batch Job (job ECM996)

| Field | Type | Business meaning |
|---|---|---|
| Job name | Fixed 'ECM996' | Job name used on SBMJOB (JOB(ECM996)) and on MSGJOBQ |
| Command | Fixed CALL PGM(ECM996) | The command executed by the background job |
| Job queue | Char (10) | The queue name resolved through control record 8228 |

#### 9A.3.3 EC Membership Record (ECMMBR)

| Field | Type | Business meaning |
|---|---|---|
| (all fields) | n/a | Layout "Unable to determine from source code." File not staged; check program ECM996 not staged. |

Entity included on the strength of the menu name only ("Chk ECMMBR ...").

#### 9A.3.4 Marketing ID Profile (MKTCID)

| Field | Type | Business meaning |
|---|---|---|
| (all fields) | n/a | Layout "Unable to determine from source code." File not staged; check program ECM996 not staged. |

Entity included on the strength of the menu name only ("... & all MKTCID Profile").

### 9A.4 Relationship Descriptions

- **JOB_QUEUE_SELECTION -- SUBMITTED_BATCH_JOB:** the controller reads control record
  8228 through MENU16 and uses the returned 10-character name as the job queue; the
  submitted job is routed to that queue.
- **SUBMITTED_BATCH_JOB -- EC_MEMBERSHIP_RECORD:** per the menu name, the background
  job is expected to check the ECMMBR membership records. The access pattern (file
  name, keys, selection) is "Unable to determine from source code." (ECM996 not staged.)
- **SUBMITTED_BATCH_JOB -- MARKETING_PROFILE:** per the menu name, the background job
  is expected to check all MKTCID profiles. The access pattern is "Unable to determine
  from source code." (ECM996 not staged.)

No other relationships can be established from the staged source; the staged CLP opens
no files and no other programs in the call chain are staged.

### 9A.5 Key Design Notes

- The module is effectively file-less from the staged source's point of view: the
  controller performs one program call (MENU16), one job submission (SBMJOB of
  ECM996), and one message call (MSGJOBQ).
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The Submitted Batch Job is a job entry, not a stored data entity; it is shown in the
  diagram because it is the structural link between the queue selection and the check
  target records.
- The two check-target entities are documented at "menu-name" fidelity only; until
  ECM996, ECMMBR and the MKTCID profile file are staged, no field-level design can be
  stated without guessing.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | None in the staged entry point. SGM683CL accepts no user input and defines no validation. Any validation is inside MENU16 or ECM996: "Unable to determine from source code." | n/a |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Job queue selection | Control record 8228 via MENU16 | Determines the queue for the background job |
| Submitted batch job | Job queue entry (job name ECM996) | Carries the check out of the user session into the background |
| Membership check result | Inside ECM996 run | "Unable to determine from source code." |
| Marketing ID profile check result | Inside ECM996 run | "Unable to determine from source code." |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| (none) | n/a | n/a | The staged CLP opens no database files |
| File behind control record 8228 | Via MENU16 | "Unable to determine from source code." | Job-queue selection data |
| ECMMBR (implied) | Inside ECM996 | "Unable to determine from source code." | Membership records checked by the background job |
| MKTCID profile file (implied) | Inside ECM996 | "Unable to determine from source code." | Marketing ID profiles checked by the background job |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** none in the staged controller. Any input in the MENU16 step is "Unable
   to determine from source code."
2. **Derivation:** control key 8228 (set by the controller) -> MENU16 -> returned
   10-character job-queue name -> reused as the SBMJOB job queue.
3. **Hand-off:** `CALL PGM(ECM996)` (no parameters) is submitted as job ECM996 in the
   resolved queue.
4. **Output:** the job submission message (MSGJOBQ, job 'ECM996'). Background output of
   ECM996: "Unable to determine from source code."
5. **Files:** none opened by the staged controller.

## 14. User Interface Analysis

### 14.1 Staged screens

None. The staged CLP has no display file and no user fields.

### 14.2 Inferred interactive steps (not staged)

| Step | Presented by | Content |
|---|---|---|
| Job-queue step | MENU16 (not staged) | "Unable to determine from source code." |
| Job submission message | MSGJOBQ (Available, CTLSRC) | Standard IBM i job submission/status message for job 'ECM996' |

## 15. Reports

No printer file or report is referenced by the staged source. Whether the background
program ECM996 produces spool, messages or status records is "Unable to determine from
source code." (ECM996 not staged.)

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | MENU16 | SGM683CL | Resolve job queue from control record 8228 (6 parameters in/out) | Not found |
| 2 | ECM996 | SGM683CL (as submitted background job) | Perform the ECMMBR / MKTCID profile check (no parameters) | Not found |
| 3 | MSGJOBQ | SGM683CL | Show the job submission/status message for job 'ECM996' | Available (CTLSRC) |

### 16.2 Display Files

None staged; the staged CLP uses none.

## 17. Error Handling

- The staged CLP contains no error handling: no completion-code testing after the
  MENU16 call, after the SBMJOB command, or after the MSGJOBQ call.
- If MENU16 fails or returns a blank/invalid queue name, the controller proceeds to
  SBMJOB anyway; the observable outcome is "Unable to determine from source code."
- If the job submission fails, MSGJOBQ is still called; what it displays in that case
  depends on MSGJOBQ's own handling (Available, CTLSRC) and the actual job state.
- Errors raised during the background check are handled inside ECM996: "Unable to
  determine from source code." (not staged).

## 18. Security

- Entry gate: none in the staged entry point. SGM683CL performs no SGM580, no GETUSR
  and no user-profile retrieval. Access is enforced by the calling menu (which offers
  S626) and by IBM i object authority (execute authority on the controller program).
- Cross-school check: no SGM527 (or equivalent) is present in the staged source.
- The submitted job runs in the user context of the submitting session under the
  default SBMJOB behaviour (no user specification is passed).
- Internal authorisation in SGM683 or ECM996: "Unable to determine from source code."
  (neither is staged).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S626 Chk ECMMBR and all MKTCID Profile] --> L2[Level 2: SGM683CL controller]
    L2 --> L3a[MENU16 job queue resolution, control record 8228]
    L2 --> L3b[SBMJOB submit job ECM996]
    L2 --> L3c[MSGJOBQ job message for ECM996]
    L3b --> L4a[ECM996 background check program, not staged]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S626 | 1 |
| 2 | SGM683CL | 1 |
| 3 | MENU16, SBMJOB (system command), MSGJOBQ | 3 |
| 4 | ECM996 (inside submitted job) | 1 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S626] --> CLP[SGM683CL controller]
    CLP --> A1[MENU16 job queue resolution, control 8228]
    CLP --> A2[SBMJOB submission]
    CLP --> A3[MSGJOBQ job message]
    A2 --> P[ECM996 background check, not staged]
    P --> D1[ECMMBR membership records, not staged]
    P --> D2[MKTCID profiles, not staged]
```

## 21. Logical Architecture

- **Presentation:** none in the staged source; the user-visible steps are the MENU16
  interaction (not staged) and the MSGJOBQ job message.
- **Business logic:** resides in ECM996, which is not staged ("Unable to determine
  from source code."); the staged controller is purely a submitter.
- **Control/orchestration:** OPM CL controller (SGM683CL) owning queue resolution, job
  submission and the submission message.
- **Data:** no files opened by the staged controller; check-target data (ECMMBR
  membership records, MKTCID profiles) is accessed only by the non-staged background
  program.

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- The staged controller is minimal: 24 lines, three external actions (CALL MENU16,
  SBMJOB, CALL MSGJOBQ), no branching, no loops, no user input.
- The complexity (and the business content) of the module sits entirely in the
  non-staged programs: MENU16, ECM996, and the paired main program SGM683.

### 23.2 Notable Patterns

- Batch-submitter pattern: menu entry resolves a job queue from a system control
  record (8228 via MENU16) and detaches the production work as a named background job
  (ECM996), mirroring the other job-queue-based CLP patterns in this codebase.
- The six variables exchanged with MENU16 (control key, description, status, value,
  end date, name) follow the CTLQ naming pattern of system control records; the name
  field is the job-queue carrier.
- MSGJOBQ (Available, CTLSRC) is used as the standard post-submission user feedback.

### 23.3 Staging Gap (this module)

- **Only ONE file is staged:** `SGM683CL.CLP`. The staging folder
  `01_SOURCE_FILE\SGM683CL_Chk_ECMMBR_all_MKTCID_Profile\` contains no RPG, no DSPF
  and no DDS.
- **SGM683 (RPG) is not staged and is not called by the staged CLP.** The relationship
  between the menu pairing (SGM683CL/SGM683) and the program actually submitted
  (ECM996) cannot be established from the staged source.
- **ECM996 and MENU16 are not staged**; their interfaces are documented from the call
  sites only (parameter shapes, fixed job name, fixed control key).
- No live AS/400 access was available in this environment to fill the gap.

### 23.4 Commented-out / removed code (Modification History)

| Lines | Change marker | What was removed |
|---|---|---|
| (none) | (none) | The staged CLP contains NO commented-out code. The only comments are the standard banner/comment blocks at lines 1, 11-13 and 24 (program delimiter markers and the "Sbmjob program" note); no line has a column-7 '-' commented statement. No modification history is traceable from the staged source. |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| (none) | The staged CLP opens no database files | n/a |
| Control file behind record 8228 | Job-queue selection (read via MENU16) | Not found (file not staged) |
| ECMMBR | Membership records (checked by ECM996 per menu name) | Not found (not staged) |
| MKTCID profile file | Marketing ID profiles (checked by ECM996 per menu name) | Not found (not staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| MENU16 | Not found |
| ECM996 | Not found |
| MSGJOBQ | Available (CTLSRC) |
| SGM683 | Not found (paired main program; staged folder holds the CLP only) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Not used by this CLP (staged stubs only elsewhere -- Not found (staged stub only)) |

### A.3 Display Files

| File | Availability |
|---|---|
| (none) | None staged; none used by the staged CLP |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 1 staged file for this module (CLP only).
- 3 external program references: 1 Available (MSGJOBQ, CTLSRC) and 2 Not found
  (MENU16, ECM996); plus the paired main program SGM683, also Not found.
- 0 display files, 0 printer files, 0 database files opened by the staged controller.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM683CL.CLP | 24 | 01_SOURCE_FILE/SGM683CL_Chk_ECMMBR_all_MKTCID_Profile/SGM683CL.CLP |

### B.2 SGM683CL.CLP (full listing)

```
/*===================================================================*/
             PGM
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

/*===================================================================*/
/* Sbmjob program                                                */
/*===================================================================*/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(ECM996)) JOB(ECM996) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('ECM996')

 END:        ENDPGM
```

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SGM683CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Job-queue resolution from control record 8228 (6 parameters in/out) | Not found |
| ECM996 | Background check program (submitted via SBMJOB, no parameters) | Not found |
| MSGJOBQ | Job submission/status message for job 'ECM996' | Available (CTLSRC) |

### D.2 SGM683 (main program)

Not staged and not called by the staged controller -- call matrix "Unable to determine
from source code."

### D.3 ECM996 (background check program)

Not staged -- call matrix "Unable to determine from source code."
