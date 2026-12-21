# SCH523 -- Update Budget for Enrolment Enq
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

**Update Budget for Enrolment Enq** (menu S624) is a scheduling module. A
school/education administration user selects a budget from the SENDET budget master for
their own company, and the controller then schedules -- or runs immediately -- a
background job that updates the budget data used by the Enrolment Enquiry function.

The interactive program (SCH523) does only selection: it fills in the user's company,
lets the user choose a valid budget name (by typing, paging, or searching), shows the
budget description, and returns the selection with an accept/return status. The
controller (SCH523CL) then prompts for the run time (immediate or scheduled), resolves
the target job queue from menu option 9322, submits the background update program
(SCH523JQ) to that job queue, and shows a job-queue confirmation message. The actual
"update budget for enrolment enquiry" processing is in SCH523JQ, which is not staged.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SCH523CL.CLP | 60 | Controller: budget-selection call, scheduling, job-queue resolution, job submission, confirmation |
| SCH523.RPG | 141 | Main program: selection screen, budget paging/search, validation, return status |
| SCH523FM.DSPF | 63 | Display file: SCRN1 selection screen |

Source attribution (from the program header comments): SCH523 written 05 Mar 2004
(programmer TAYLH; note "Enrolment Enq - Update SENDET budget data"); SCH523CL written
08 March 2004 (programmer LIM SWEE ANN).

### 1.2 Scope

In scope: the controller call chain, the selection screen and its budget paging/search,
the budget validation rules, the scheduling and job-submission logic, and the job-queue
resolution.
Out of scope / not traceable: the internal behaviour of SCH523JQ (background update),
DAT502 (scheduling prompt), GETCMP (company lookup), SCH526 (budget search), and the
SENBGH/MENUCTL file definitions -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SCH523CL (CLP, controller)

1. Declares variables for the selection (company, budget name, cancel code), the
   scheduling result (effective date, effective time, effective key), and the job-queue
   lookup (option number and the returned job-queue value).
2. Calls SCH523 with three parameters (company, budget name, cancel code) -- the
   interactive selection screen.
3. If the returned cancel code is the "return" value ('KA'), jumps to END and does
   nothing else (no job submitted).
4. Converts the numeric company to a character value.
5. Calls DAT502 (scheduling prompt) with three return parameters (effective date,
   effective time, effective key). If the effective key is not 'KG' (proceed), jumps to
   END without submitting.
6. Sets the option number to 9322, calls MENU16 to retrieve the option value, and uses
   that value as the job-queue name.
7. If the effective date is zero (immediate), submits the job immediately (SBMJOB CALL
   SCH523JQ with company, budget name and job queue, no scheduled date/time). Otherwise
   it converts the effective date/time to character values and submits the job with a
   scheduled start date and time (SBMJOB ... SCDDATE SCDTIME).
8. Calls MSGJOBQ with 'SCH_Budget' to display a job-queue confirmation message.
9. Ends.

There is no authority check (no SGM580, GETUSR or SGM527) in the controller.

### 2.2 SCH523 (RPG, main program)

A fixed-format OPM display program. It:

- initialises (INIT): opens the menu control file and reads a control record, zeros the
  company, blanks the budget name/description and the cancel code, calls GETCMP to fill
  the company, defines the budget key (company + budget name), and calls DATE10 to get
  the system date (with century) for the banner;
- runs the selection screen loop (SCRN1): on each pass it reads the screen, clears the
  error, handles Cmd 01 (return), Cmd 03 (budget search), the roll-up/roll-down keys
  (paging the budget master, wrapping at the ends), then validates the selection, and
  handles Cmd 07 (accept);
- validates the selection (CHKSEL): the budget name must be present and must exist in
  the budget master for the company; a valid budget's description is fetched for
  display; a blank or non-existent budget shows the corresponding error and re-enters;
- on exit (END1) copies the company and the budget name into the return parameters and
  returns, with the cancel code set to 'KA' (return) or 'KG' (accept).

Subroutines: INIT (initialisation), CHKSEL (selection validation).

> Note: the staged SCH523.RPG contains no D-specification section. The entry parameters,
> the accept/return indicator, and other in-program fields are referenced in the C-spec
> but not defined in the staged listing. The business logic below is read from the
> complete C-spec logic, the display file, and the controller; see section 23.3.

### 2.3 SCH523FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Selection: read-only company, budget name (input), budget description (display), system date/time banner, error line, and the return/budget-search/accept commands with roll-up/roll-down keys |

## 3. Functional Specification

### 3.1 Selection Screen (SCRN1)

The screen (green-screen title: 'Update Budget For Enrolment Enquiry') shows the system
date and time, the user's company (read-only), the budget name (input) and the budget
description (display), and an error line. Command hints are shown: "Cmd 01 = Return",
"Cmd 03 = Budget File Search", "Cmd 07 = Accept", and "Roll Keys to Page".

On initialisation the company is looked up from the signed-in user (GETCMP) and the
system date (with century) is obtained (DATE10) for the banner.

Sequence per screen entry:

1. Cmd 01 (Return): set the cancel code to the "return" value and exit -- the controller
   will end without submitting a job.
2. Cmd 03 (Budget File Search): open the budget search (SCH526) for the company; the
   returned budget name fills the budget field; the selection is then validated and the
   screen re-displays.
3. Roll up (88): page forward to the next budget name in the budget master; at the top,
   wrap to the lowest budget. Re-display.
4. Roll down (89): page backward to the previous budget name; at the bottom, wrap to
   the highest budget. Re-display.
5. Validate the selection (CHKSEL): the budget name must be present (else "Budget name
   must be entered.") and must exist in the budget master for the company (else "Budget
   name doesn't exist."); a valid budget's description is shown.
6. Cmd 07 (Accept): set the cancel code to the "accepted" value and exit -- the
   controller proceeds to schedule and submit the job.

### 3.2 Scheduling And Job Submission (controller)

After acceptance:

1. The scheduling prompt (DAT502) asks when to run the update; it returns an effective
   date, an effective time and a proceed/decline key. A non-'KG' key aborts (no job).
2. The job-queue name is read from menu option 9322 (via MENU16).
3. The job SCH523JQ is submitted to that job queue: immediately if the effective date is
   zero, or as a scheduled job with the effective date/time otherwise.
4. A job-queue confirmation message (MSGJOBQ, 'SCH_Budget') is displayed.

The submitted job receives the company, the budget name, and the job queue as its
parameters. What SCH523JQ does with them is "Unable to determine from source code."

## 4. Logical Application Structure

```
Menu S624
  +-- SCH523CL (controller)
      +-- SCH523 ............ main program (budget selection)
      |     +-- GETCMP ........ company lookup (company auto-fill)
      |     +-- DATE10 ........ system date (with century) for the banner
      |     +-- SCH526 ........ budget search (Cmd 03)
      |     +-- SENBGH ........ budget master (paging / lookup / description)
      |     +-- MENUCTL ....... menu control record (read at init)
      +-- DAT502 ............ scheduling prompt (now or date/time)
      +-- MENU16 ............ job-queue name from option 9322
      +-- SCH523JQ .......... background update job (submitted, not staged)
      +-- MSGJOBQ ........... job-queue confirmation message
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which calls the selection program directly (no
in-module authority gate). The selection screen shows the user's company (read-only) and
prompts for a budget name. The user types a budget, pages through the company's budget
list with the roll keys, or opens the budget search (Cmd 03). Each pass validates the
budget: it must be present and must exist in the budget master; a valid budget's
description is shown; an invalid one raises the appropriate error and re-enters. Cmd 01
(return) ends the run with a cancel status and the controller does nothing. Cmd 07
(accept) returns the company and budget to the controller. The controller then prompts
for the run time (immediate or scheduled) via the scheduling program; a decline aborts
without submitting. Otherwise it reads the job-queue name from menu option 9322,
submits the background update job (SCH523JQ) to that queue (immediately, or scheduled
with the chosen date and time), shows a job-queue confirmation message, and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S624 Update Budget for Enrolment Enq] --> B[Controller SCH523CL]
    B --> C[Run SCH523 selection screen, company auto-filled]
    C --> D[Screen SCRN1: choose budget name]
    D --> E{Cmd 01 Return}
    E -- yes --> K[Cancel status, controller ends, no job]
    E -- no --> F{Roll keys page the budget list}
    F -- yes --> D
    F -- no --> G{Cmd 03 Budget search SCH526}
    G -- yes --> D
    G -- no --> H{Budget name valid and exists}
    H -- no --> D
    H -- yes --> I{Cmd 07 Accept}
    I -- no --> D
    I -- yes --> J[Return company and budget to controller]
    J --> L[Schedule step DAT502: now or date/time]
    L --> M{Schedule confirmed, key KG}
    M -- no --> K
    M -- yes --> N[Get job queue from menu option 9322 via MENU16]
    N --> O{Effective date immediate}
    O -- yes --> P[Submit SCH523JQ now to job queue]
    O -- no --> Q[Submit SCH523JQ at scheduled date and time]
    P --> R[Show job queue message MSGJOBQ SCH_Budget]
    Q --> R
    R --> Z[End]
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Cmd 01 (return) pressed | command key | continue selection handling |
| D2 | Cmd 03 (budget search) pressed | command key | continue selection handling |
| D3 | Roll-up / roll-down key pressed | command key (88/89) | continue selection handling |
| D4 | Budget name not blank | user/search input | error "Budget name must be entered.", re-enter |
| D5 | Budget exists in budget master for the company | budget master lookup (company + budget name) | error "Budget name doesn't exist.", re-enter |
| D6 | Cmd 07 (accept) pressed | command key | re-enter (no accept) |
| D7 | Scheduling key is 'KG' (proceed) | DAT502 return key | controller ends, no job |
| D8 | Effective date is zero (immediate) | DAT502 effective date | submit as a scheduled job (else immediate) |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Selection screen (company filled) |
| Selection screen | Cmd 01 Return | Ended (cancel status; no job) |
| Selection screen | Cmd 03 Budget search | Selection screen (budget from search, validated) |
| Selection screen | Roll up / roll down | Selection screen (next/previous budget, validated) |
| Selection screen | blank or non-existent budget | Selection screen (error shown) |
| Selection screen | valid budget + Cmd 07 Accept | Scheduling step (controller) |
| Scheduling step | key not 'KG' (decline) | Ended (no job) |
| Scheduling step | key 'KG', immediate | Job submitted now; confirmation; ended |
| Scheduling step | key 'KG', scheduled | Job submitted at date/time; confirmation; ended |

## 8. Business Rules

(Embedded in full from `SCH523-Business-Rules-Wiki.md`.)

### BR-001: The Company Is Derived From The User's Environment, Not Chosen
The company is filled in automatically from the signed-in user's own company and is
shown as read-only on the screen. The user cannot change the company; the selection is
always made within the user's own company scope.
Source: SCH523.RPG INIT (company zeroed, then CALL GETCMP to populate the company);
SCH523FM.DSPF (company is an output-only field).

### BR-002: A Budget Name Is Required
A budget name must be selected before the module can proceed. If the budget name is
blank, the message "Budget name must be entered." is shown and the user stays on the
screen.
Source: SCH523.RPG CHKSEL (blank check); SCH523.RPG error text 1.

### BR-003: The Budget Must Exist In The Budget Master
The chosen budget name must resolve to a budget record for the user's company. If it
does not exist, the message "Budget name doesn't exist." is shown and the user stays on
the screen.
Source: SCH523.RPG CHKSEL (budget master lookup by company and budget name);
SCH523.RPG error text 2.

### BR-004: The Budget Description Is Shown For A Valid Budget
Once a valid budget name is selected, its description is fetched from the budget master
and displayed beside the budget name so the user can confirm the correct budget.
Source: SCH523.RPG CHKSEL (budget description copied from the budget record for
display).

### BR-005: The Budget List Can Be Paged With The Roll Keys
The roll-up and roll-down command keys page forward and backward through the company's
budget names in the budget master. At either end the paging wraps around (rolling up
past the top returns to the lowest budget; rolling down past the bottom returns to the
highest budget).
Source: SCH523.RPG main loop (roll-up and roll-down blocks; wrap-to-lowest/highest on
boundary).

### BR-006: Cmd 03 Opens The Budget File Search
The budget-search command (Cmd 03) opens a separate budget-name search program
(SCH526 -- not staged) for the user's company. The budget returned by the search is
filled into the budget field and then validated against the budget master as normal.
Source: SCH523.RPG main loop (Cmd 03 block calling SCH526 with the company and budget
name).

### BR-007: Cmd 01 Return Cancels Without Submitting Any Job
The return command (Cmd 01) ends the selection with a cancel status. The controller
recognises this status and ends the program without running the scheduling step and
without submitting any job.
Source: SCH523.RPG main loop (Cmd 01 sets the cancel code and exits);
SCH523CL.CLP (if the returned cancel code is the "return" value, jump to end).

### BR-008: Cmd 07 Accept Passes The Selection To The Controller
The accept command (Cmd 07) finalises the selection. The program returns the company,
the chosen budget name, and an "accepted" status back to the controller, which then
proceeds to schedule and submit the background update job.
Source: SCH523.RPG main loop (Cmd 07 sets the "accepted" cancel code) and the exit
routine (company and budget name returned to the caller).

### BR-009: The Update Is Scheduled Or Run Immediately
After acceptance, the controller prompts for when to run the update (via the
scheduling program DAT502 -- not staged). If the chosen run time is "immediate" (an
effective date of zero), the job is submitted at once; otherwise the job is submitted
with a scheduled start date and time.
Source: SCH523CL.CLP (DAT502 call; if effective date equals zero submit immediately,
else submit with the scheduled date and time).

### BR-010: Declining The Schedule Step Aborts Without Submitting
If the user does not confirm the scheduling step (the returned key is not the
"proceed" value), the controller ends without submitting any job.
Source: SCH523CL.CLP (if the scheduling key is not 'KG', jump to end).

### BR-011: The Target Job Queue Is Taken From A Menu Option
The job queue on which the background update runs is not entered by the user. It is
determined at runtime from system menu option 9322 (retrieved via the menu-option
program MENU16) and passed to the submitted job.
Source: SCH523CL.CLP (option number set to 9322; CALL MENU16; resulting value used as
the job queue name).

### BR-012: A Job-Queue Confirmation Message Is Displayed
After the job is submitted (whether scheduled or immediate), the controller displays a
job-queue confirmation message (program MSGJOBQ) identifying 'SCH_Budget', so the user
knows where the update job was placed.
Source: SCH523CL.CLP (CALL MSGJOBQ with 'SCH_Budget' on both the scheduled and
immediate paths).

### BR-013: The Actual Update Is A Separate Background Program
The "update budget for enrolment enquiry" processing itself is performed by the
background program SCH523JQ, which receives the company, the budget name and the job
queue. This program is not staged, so its detailed processing is "Unable to determine
from source code."
Source: SCH523CL.CLP (SBMJOB CALL SCH523JQ with company, budget name and job queue);
SCH523JQ not present in the staged source.

### BR-014: A Menu Control Record Is Read At Initialization
During initialisation the program opens the menu control file and reads a control
record. The value read is not used by the visible selection logic, so the purpose of
this read is "Unable to determine from source code."
Source: SCH523.RPG INIT (open the menu control file, read a control record, close).

### BR-015: No Authority Check Is Performed In The Entry Controller
The controller does not call the standard school-authority program (SGM580) or any
group/user check (GETUSR), and it performs no cross-school check (SGM527). Access to the
module is enforced only by the calling menu and by IBM i object authority on the
programs.
Source: SCH523CL.CLP (no SGM580, GETUSR or SGM527 call in the controller).

## 9. User Stories

(Embedded in full from `SCH523-User-Stories.md`.)

### US-001 | Enter the module and have my company filled in for me
As a **school/education administration user**, I want my company to be filled in
automatically and shown as read-only, so that I can only select budgets for my own
company and never for another company.
Acceptance criteria:
- On start, my company is looked up from the signed-in user's environment and shown in
  the company field.
- The company field is not editable; it cannot be changed on screen.
- The budget list I can page through and the budgets I can select are limited to my
  company.

### US-002 | Be gated by menu and object authority rather than an in-module check
As a **school/education administration user**, I want access to be controlled by the
menu and by object authority, so that the module behaves consistently with how I am
permitted to reach it.
Acceptance criteria:
- The module is reached only through menu S624.
- No in-program authority (SGM580/GETUSR) or cross-school (SGM527) check is executed in
  the entry controller.
- If I do not have object authority to the module's programs, the module does not run
  (handled by the operating system, not by the module).

### US-003 | Choose a budget by name and see its description
As a **school/education administration user**, I want to enter a budget name and have
its description displayed, so that I can confirm I have picked the right budget before
accepting.
Acceptance criteria:
- I can type a budget name into the budget name field.
- When the budget name is valid for my company, its description is shown beside it.
- A blank budget name produces the message "Budget name must be entered."
- A budget name that does not exist produces the message "Budget name doesn't exist."

### US-004 | Page through the budget list with the roll keys
As a **school/education administration user**, I want to page through the company's
budget list with the roll keys, so that I can browse available budgets without typing.
Acceptance criteria:
- The roll-up key moves to the next budget name in order.
- The roll-down key moves to the previous budget name in order.
- At the top, rolling up wraps to the lowest budget; at the bottom, rolling down wraps
  to the highest budget.
- After paging, the selected budget is re-validated and its description shown.

### US-005 | Search for a budget with the budget search command
As a **school/education administration user**, I want to search for a budget, so that
I can find a specific budget quickly rather than paging.
Acceptance criteria:
- The budget-search command (Cmd 03) opens the budget search for my company.
- The budget I return from the search is filled into the budget name field.
- The returned budget is then validated against the budget master as normal (blank /
  not-exist checks apply).

### US-006 | Be told when a budget is missing or does not exist
As a **school/education administration user**, I want a clear message when my budget
entry is blank or does not exist, so that I do not accept an invalid budget.
Acceptance criteria:
- A blank budget name shows "Budget name must be entered."
- A non-existent budget name shows "Budget name doesn't exist."
- In both cases I remain on the selection screen and can correct the entry.

### US-007 | Accept a budget to schedule the update
As a **school/education administration user**, I want to accept my chosen budget with a
single command, so that the update can be scheduled.
Acceptance criteria:
- The accept command (Cmd 07) finalises the selection.
- On acceptance, my company and the chosen budget name are passed to the controller.
- Acceptance only proceeds when the budget has already been validated as valid and
  existing.

### US-008 | Run the update now or at a scheduled time
As a **school/education administration user**, I want to choose whether the update runs
immediately or at a later date and time, so that I can time the update to a quiet period.
Acceptance criteria:
- After acceptance, I am prompted for the run time (scheduling step).
- If I choose to run immediately, the job is submitted at once.
- If I choose a future date and time, the job is submitted as a scheduled job with that
  start date and time.
- If I do not confirm the scheduling step, no job is submitted and the module ends.

### US-009 | Have the update submitted to the configured job queue
As a **school/education administration user**, I want the update to be submitted to the
configured job queue rather than one I choose, so that jobs run on the system-managed
queue.
Acceptance criteria:
- The target job queue is taken from system menu option 9322 (via the menu-option
  program) and is not entered by me.
- The background update job is submitted to that job queue with my company, my budget
  name and the job queue as its parameters.

### US-010 | See a confirmation that the job was queued
As a **school/education administration user**, I want to see confirmation that the job
was placed on the job queue, so that I know the update has been scheduled.
Acceptance criteria:
- After submission (immediate or scheduled), a job-queue confirmation message
  identifying 'SCH_Budget' is displayed.
- The confirmation reflects the job queue the job was submitted to.

### US-011 | Cancel out without submitting anything
As a **school/education administration user**, I want to leave the module at any point
without submitting the update, so that a mistaken selection cannot trigger a job.
Acceptance criteria:
- The return command (Cmd 01) on the selection screen ends the run with a cancel status.
- When cancelled, the controller ends without running the scheduling step and without
  submitting any job.
- No budget update is scheduled or run as a result of a cancel.

## 9A. Embedded ERD (Business View)

(Full content of `SCH523-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Budget Header | SENBGH | Company + Budget name | The SENDET budget master; the user selects one budget from here |
| Menu Control | MENUCTL | Control/option key | Read at initialisation; source of the job-queue value (option 9322) |
| Budget Update Request | (business object; not a staged file) | Company + Budget name | The accepted selection handed to the background job SCH523JQ |

Note: the SENBGH and MENUCTL file definitions are not staged; only the fields referenced
by the staged program are documented. The Budget Update Request is a transient business
object built by the controller (it is not a persistent file in the staged source).

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    BUDGET_HEADER ||--o| BUDGET_UPDATE_REQUEST : "selected for update"
    MENU_CONTROL ||--o{ BUDGET_UPDATE_REQUEST : "supplies job queue"

    BUDGET_HEADER {
        string Company
        string BudgetName
        string BudgetDescription
    }
    MENU_CONTROL {
        string OptionNumber
        string JobQueueName
    }
    BUDGET_UPDATE_REQUEST {
        string Company
        string BudgetName
        string JobQueue
        date ScheduledDate
        time ScheduledTime
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Budget Header (SENBGH)

The SENDET budget master used by the Enrolment Enquiry. The user's company plus the
budget name form the key; the file is paged (roll keys) and looked up (chain) by that
key.

| Field | Type | Business meaning |
|---|---|---|
| Company | Numeric 3 | The company/school the budget belongs to (key part 1; read-only on screen) |
| Budget name | Char 8 | The budget identifier selected by the user (key part 2) |
| Budget description | Char 40 | The description shown on screen for the selected budget |

(File definition not staged; only the fields referenced by the program are documented.
The complete layout is "Unable to determine from source code.")

#### 9A.3.2 Menu Control (MENUCTL)

The control/option store. A control record is read at initialisation by the program
(its use is not traceable), and the controller reads option 9322 from the option store
(via MENU16) to obtain the job-queue name.

| Field | Type | Business meaning |
|---|---|---|
| Control/option number | Char/Numeric | The key of a control/option record |
| Value (e.g. job queue name for option 9322) | Char | The stored value; option 9322 holds the job queue for the update job |

(File definition not staged; the option store layout and the exact fields used by
MENU16 are "Unable to determine from source code.")

#### 9A.3.3 Budget Update Request (business object)

The accepted selection assembled by the controller and passed to the background program
SCH523JQ. It is transient (built in the controller) and not a persisted file in the
staged source.

| Field | Type | Business meaning |
|---|---|---|
| Company | Char 3 | The company (from the selection) |
| Budget name | Char 8 | The budget to update (from the selection) |
| Job queue | Char 8 | The job queue taken from menu option 9322 |
| Scheduled date | Numeric/Date | The run date; zero means run immediately |
| Scheduled time | Numeric/Time | The run time (used when a future date/time is chosen) |

### 9A.4 Relationship Descriptions

- **BUDGET_HEADER -- BUDGET_UPDATE_REQUEST:** a single budget-header record (for the
  user's company) is selected and becomes the budget-update request; the request carries
  the company and the budget name onward to the background job.
- **MENU_CONTROL -- BUDGET_UPDATE_REQUEST:** the job-queue value (option 9322) read from
  the option store is attached to the request and determines the job queue on which the
  background update runs.
- **BUDGET_UPDATE_REQUEST -> background job:** the request is submitted as a job
  (SCH523JQ) -- scheduled or immediate -- to the job queue. The background program is not
  staged; its data handling is "Unable to determine from source code."

### 9A.5 Key Design Notes

- The module is read-only against both persisted files: SENBGH is only read (paged and
  looked up) and MENUCTL is only read. The only "output" is the transient budget-update
  request handed to the background job.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The Budget Update Request is a process/selection object, not a stored entity; it is
  shown to make the controller-to-job hand-off explicit.
- The company dimension comes from the signed-in user (company-lookup program) and
  scopes all budget reads to that company.

### 9A.6 Known Gaps and Migration Notes

- The SENBGH and MENUCTL file definitions are not staged; their full layouts (beyond the
  fields referenced in the program) are "Unable to determine from source code."
- The background program SCH523JQ (which consumes the budget-update request) is not
  staged; the files it reads or updates are "Unable to determine from source code."
- The option-store layout used by MENU16 (option 9322) is not staged; the job-queue
  value is documented behaviourally from the controller.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Budget name must not be blank | "Budget name must be entered." |
| V02 | Budget name must exist in the budget master for the company | "Budget name doesn't exist." |
| V03 | The scheduling step must be confirmed (proceed key) or no job is submitted | No on-screen message in staged source; the controller ends without submitting |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Company (read-only) | selection screen | The signed-in user's company; scopes all budget reads |
| Budget selection | selection screen | The chosen budget name + its description |
| Budget Update Request | controller | Company + budget + job queue + scheduled date/time; the payload for the background job |
| Scheduled / immediate job | controller | The submitted SCH523JQ job on the resolved job queue |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SCH523FM | Display | read/write | SCRN1 selection screen |
| SENBGH | Disk | read (setgt/setll/read/redpe/chain by company + budget name) | Budget master: paging and lookup; description read |
| MENUCTL | Disk | read (open/chain/close at initialisation) | A control record read at start (purpose not traceable) |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters a budget name on SCRN1; the roll keys and Cmd 03 (SCH526)
   drive the budget selection.
2. **Derivation:** the company is derived from the signed-in user (GETCMP); the system
   date (with century) is obtained (DATE10) for the banner; the budget description is
   fetched from SENBGH for a valid budget.
3. **Validation:** the budget name must be present and must exist in SENBGH for the
   company; otherwise the corresponding error is shown and the screen re-enters.
4. **Scheduling:** after acceptance the controller calls DAT502 (run time), reads the
   job-queue name from option 9322 (MENU16), and submits SCH523JQ (immediately or
   scheduled) to that queue.
5. **Output:** a job-queue confirmation message (MSGJOBQ, 'SCH_Budget'); the submitted
   job (SCH523JQ) then performs the update -- behaviour "Unable to determine from source
   code."

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection screen

(green-screen title: 'Update Budget For Enrolment Enquiry')

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date (with century) and time (display only) |
| Company | Read-only; auto-filled from the signed-in user's company |
| Budget name | Editable; typed or set by the search; validated |
| Budget description | Display; fetched from the budget master for a valid budget |
| Error line | "Budget name must be entered." / "Budget name doesn't exist." |
| Keys | Cmd 01 Return, Cmd 03 Budget File Search, Cmd 07 Accept, Roll up, Roll down |

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SCH523 | SCH523CL | Main program (this module) -- budget selection | Available (staged) |
| 2 | DAT502 | SCH523CL | Scheduling prompt (effective date/time and proceed key) | Not found |
| 3 | MENU16 | SCH523CL | Retrieve the job-queue name from option 9322 | Available (CTLSRC) |
| 4 | SCH523JQ | SCH523CL | Background update job (submitted as a job) | Not found |
| 5 | MSGJOBQ | SCH523CL | Job-queue confirmation message ('SCH_Budget') | Available (CTLSRC) |
| 6 | GETCMP | SCH523 | Fill in the signed-in user's company number | Not found |
| 7 | SCH526 | SCH523 | Budget-name search (Cmd 03) | Not found |
| 8 | DATE10 | SCH523 | System date (with century) for the banner | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SCH523FM | SCRN1 | SCH523 |

## 17. Error Handling

- The two selection errors ("Budget name must be entered." / "Budget name doesn't
  exist.") are shown on the error line and the user is returned to the selection screen;
  no data is lost on re-entry.
- Cmd 01 (return) exits with a cancel status; the controller treats the "return" status
  as "do not submit" (it ends before the scheduling step).
- A non-'KG' scheduling key ends the controller before any job is submitted.
- There is no explicit error handling in the controller around the utility calls
  (DAT502, MENU16, MSGJOBQ); their failure modes are "Unable to determine from source
  code." (DAT502 not staged; MENU16/MSGJOBQ staged but not analysed here).
- The module confirms only that the job was queued; it does not confirm that the
  background update succeeded (SCH523JQ not staged).

## 18. Security

- There is **no in-program authority gate** in the entry controller (SCH523CL). It does
  not call SGM580, GETUSR, or SGM527.
- Access is enforced by the **calling menu** (menu S624) and by **IBM i object
  authority** on the programs (SCH523CL, SCH523, SCH523JQ and the utilities).
- The company scope is derived from the signed-in user (company-lookup program); the
  user acts only within their own company.
- No cross-school (SGM527) check is present in the staged entry path.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S624 Update Budget for Enrolment Enq] --> L2[Level 2: SCH523CL controller]
    L2 --> L3a[SCH523 main program]
    L2 --> L3b[DAT502 scheduling prompt]
    L2 --> L3c[MENU16 job queue option]
    L2 --> L3d[SCH523JQ background update job]
    L2 --> L3e[MSGJOBQ job queue message]
    L3a --> L4a[GETCMP company lookup]
    L3a --> L4b[SCH526 budget search]
    L3a --> L4c[DATE10 system date]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S624 | 1 |
| 2 | SCH523CL | 1 |
| 3 | SCH523, DAT502, MENU16, SCH523JQ, MSGJOBQ | 5 |
| 4 | GETCMP, SCH526, DATE10 | 3 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S624] --> CLP[SCH523CL controller]
    CLP --> P[SCH523 main program]
    CLP --> A1[DAT502 scheduling prompt]
    CLP --> A2[MENU16 job queue option 9322]
    CLP --> A3[SCH523JQ background update job]
    CLP --> A4[MSGJOBQ job queue message]
    P --> B1[GETCMP company lookup]
    P --> B2[SCH526 budget search]
    P --> B3[DATE10 system date]
    P --> F1[SENBGH budget master]
    P --> F2[MENUCTL menu control]
    P --> F3[SCH523FM display file]
```

## 21. Logical Architecture

- **Presentation:** a single 5250 display screen (SCRN1) with company, budget name,
  budget description, date/time banner, error line, and the return/search/accept
  commands plus roll keys.
- **Business logic:** a single OPM RPG program (SCH523) implementing company auto-fill,
  budget paging/search, budget validation, and the accept/return status.
- **Control/orchestration:** an OPM CL controller (SCH523CL) owning the scheduling step,
  job-queue resolution, job submission, and the confirmation message.
- **Data:** read-only master data (SENBGH budget master, MENUCTL control) plus a
  transient budget-update request as the hand-off payload to the background job.
- **External:** the actual budget update is performed by the background job SCH523JQ
  (not staged).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- SCH523 is a short (141-line) fixed-format OPM RPG with a single main loop (GOTO/TAG
  based) and two subroutines (INIT, CHKSEL). Control flow is tag-based rather than
  subroutine-decomposed.
- The roll-up and roll-down blocks are near-symmetric paging loops (SETGT/READE vs
  SETLL/REDPE) with wrap-to-lowest/highest at the file boundaries.
- The controller is a straightforward sequential CL program (select, schedule, resolve
  queue, submit, message) with one immediate/scheduled branch.

### 23.2 Notable Patterns

- Controller-managed job submission (SBMJOB) with an immediate-vs-scheduled branch, and
  the job queue resolved at runtime from a menu option (9322) via MENU16 -- a shared
  pattern across the CLP scheduling modules.
- Company auto-fill from the signed-in user (GETCMP) with a read-only company field on
  screen; all budget reads are scoped to that company.
- Standard roll-key paging of a keyed master file (SENBGH) with wrap-around.
- A two-state cancel code ('KA' return / 'KG' accept) returned to the controller, which
  uses it to decide whether to submit a job.
- A job-queue confirmation message (MSGJOBQ 'SCH_Budget') shown after submission on both
  the scheduled and immediate paths.

### 23.3 Missing Documentation

- SCH523JQ (background update), DAT502 (scheduling), GETCMP (company lookup), SCH526
  (budget search): not staged -- interfaces documented from call sites only; their
  internal behaviour is "Unable to determine from source code."
- SENBGH and MENUCTL file definitions: not staged -- only the fields referenced by the
  program are documented.
- **The staged SCH523.RPG has no D-specification section.** The entry parameters (the
  company-out, budget-name-out and cancel-code parameters), the accept/return indicator,
  and other in-program fields are referenced in the C-spec but are not defined in the
  staged listing. Their business meaning is inferred from the complete C-spec logic, the
  display file (SCH523FM, whose fields enter the program via the work-station file spec)
  and the SENBGH file fields; where a D-spec definition would be required for a precise
  statement, "Unable to determine from source code." is used.
- Business meaning of the menu option number 9322 (job queue) beyond its use as the
  target job queue is not documented in the staged source.

### 23.4 Commented-out / removed code

| Location | Marker | Note |
|---|---|---|
| SCH523.RPG line 24 (START TAG) | column-7 `*` in the staged listing | The loop-start TAG appears with a column-7 comment marker, yet the active `GOTO START` instructions reference it. Treated as a staging/transcription artifact; documented as an active tag (as it must be to run). Flagged, not silently ignored. |
| SCH523.RPG line 85 (END1 TAG) | column-7 `*` in the staged listing | The exit TAG appears with a column-7 comment marker, yet the active `GOTO END1` instructions reference it. Treated as a staging/transcription artifact; documented as an active tag. Flagged, not silently ignored. |

No column-7 `-` (intentional removal) lines are present in the staged SCH523.RPG. No
code in the controller is commented out.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SCH523FM | Display file (staged) | Available (staged) |
| SENBGH | Budget master (SENDET budget header) | Not found (file definition not staged; used read-only) |
| MENUCTL | Menu control / option store | Available (CTLSRC) |

(Physical file definitions for SENBGH are not staged in this folder; availability marks
reflect staged source. File layouts are documented only where fields are referenced in
the staged program.)

### A.2 Programs

| Program | Availability |
|---|---|
| SCH523 | Available (staged) |
| SCH523CL | Available (staged) |
| DAT502 | Not found |
| MENU16 | Available (CTLSRC) |
| SCH523JQ | Not found |
| MSGJOBQ | Available (CTLSRC) |
| GETCMP | Not found |
| SCH526 | Not found |
| DATE10 | Available (CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| SCH523FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 8 external program references: 4 Available (SCH523, MENU16, MSGJOBQ, DATE10) and 4 Not
  found (DAT502, SCH523JQ, GETCMP, SCH526).
- 1 display file staged; 0 printer files.
- 2 database files referenced (SENBGH, MENUCTL); SENBGH definition not staged.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SCH523CL.CLP | 60 | 01_SOURCE_FILE/SCH523CL_Update_Budget_for_Enrolment_Enq/SCH523CL.CLP |
| SCH523.RPG | 141 | 01_SOURCE_FILE/SCH523CL_Update_Budget_for_Enrolment_Enq/SCH523.RPG |
| SCH523FM.DSPF | 63 | 01_SOURCE_FILE/SCH523CL_Update_Budget_for_Enrolment_Enq/SCH523FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SCH523CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SCH523 | Main program (3 parameters incl. returned cancel code) | This module folder |
| DAT502 | Scheduling prompt (effective date/time + proceed key) | Not found |
| MENU16 | Job-queue name from menu option 9322 | CTLSRC (confirmed available) |
| SCH523JQ | Background update job (submitted via SBMJOB) | Not found |
| MSGJOBQ | Job-queue confirmation message ('SCH_Budget') | CTLSRC (confirmed available) |

### D.2 SCH523 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| GETCMP | Fill in the signed-in user's company number | Not found |
| DATE10 | System date (with century) for the banner | CTLSRC (confirmed available) |
| SCH526 | Budget-name search (Cmd 03) | Not found |
