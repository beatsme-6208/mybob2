# Update Budget for Enrolment Enq
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S624 | Primary Program: SCH523 | Controller: SCH523CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Update Budget for
Enrolment Enq** module (menu S624). The module is a scheduling front-end. A
school/education administration user selects a budget (from the SENDET budget master)
for their own company, and the controller then schedules -- or runs immediately -- a
background job that updates the budget data used by the Enrolment Enquiry function.

The interactive program does only two things: let the user pick a valid budget name,
and, once accepted, hand the selection to the controller. The controller decides when
to run the work, which job queue it runs on, and submits the background update program.
The actual budget-update processing lives in that background program, which is not part
of the staged source.

The content is derived strictly from the staged source:

- `SCH523CL.CLP` (controller, 60 lines)
- `SCH523.RPG` (main program, 141 lines)
- `SCH523FM.DSPF` (display file, 1 record format: SCRN1, 63 lines)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

> Source note: the staged `SCH523.RPG` does not contain a D-specification section, and
> two of its TAG definitions (the loop start and the exit) carry a column-7 comment
> marker in the staged listing even though the active `GOTO` instructions reference
> them. Both points are treated as staging/transcription artifacts and are flagged in
> section 11 and in the Functional Specification (Technical Observations). The business
> logic documented here is read from the complete C-specification logic, the display
> file, and the controller.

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

**Update Budget for Enrolment Enq** is a scheduling module of the Music School
Administration System. Its purpose is to trigger a background update of the budget data
that the Enrolment Enquiry relies on, for a chosen budget and the user's company.

The flow is:

1. The user is presented with the selection screen. The user's company is filled in
   automatically and shown as read-only.
2. The user chooses a budget name -- by typing it, paging through the company's budget
   list with the roll keys, or using the budget search command (Cmd 03). The budget
   description is displayed for a valid budget.
3. The user presses Accept (Cmd 07). Returning (Cmd 01) simply cancels.
4. On acceptance the controller asks when to run the update (immediately or at a
   scheduled date and time), determines the target job queue from a system menu option,
   and submits the background update program to that job queue.
5. A confirmation message about the job queue is shown, and the session ends.

The heavy lifting (the actual "update budget for enrolment enquiry" work) is performed
by the background program `SCH523JQ`, which is **not staged**; its internal processing
is "Unable to determine from source code."

## 2. How to Access This Module

- Menu S624 "Update Budget for Enrolment Enq" calls controller program **SCH523CL**.
- The controller does **not** perform an in-program authority check. It calls program
  **SCH523** directly, which presents the selection screen. Access to the module is
  enforced by the calling menu and by IBM i object authority on the programs.
- When the user accepts a budget, the controller runs the scheduling step (program
  **DAT502** -- not staged), resolves the job queue from menu option 9322 (via program
  **MENU16**), and submits the background job **SCH523JQ** (not staged) to that job
  queue. It then displays a job-queue confirmation message (program **MSGJOBQ**) and
  ends.

## 3. User Stories

Full stories with acceptance criteria are in `SCH523-User-Stories.md`.

- US-001 | Enter the module and have my company filled in for me
- US-002 | Be gated by menu and object authority rather than an in-module check
- US-003 | Choose a budget by name and see its description
- US-004 | Page through the budget list with the roll keys
- US-005 | Search for a budget with the budget search command
- US-006 | Be told when a budget is missing or does not exist
- US-007 | Accept a budget to schedule the update
- US-008 | Run the update now or at a scheduled time
- US-009 | Have the update submitted to the configured job queue
- US-010 | See a confirmation that the job was queued
- US-011 | Cancel out without submitting anything

## 4. Business Rules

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

## 5. Process Flow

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

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Budget name must not be blank | "Budget name must be entered." |
| V02 | Budget name must exist in the budget master for the company | "Budget name doesn't exist." |
| V03 | The scheduling step must be confirmed (proceed key) or no job is submitted | No on-screen message in staged source; the controller ends without submitting |

## 7. Data Entities

Business names; physical file names in parentheses:

- Budget Header (SENBGH) -- the SENDET budget master; company and budget name form the
  key; holds the budget name and budget description
- Menu Control (MENUCTL) -- control/option records; read at initialisation, and the
  source of the job-queue value (option 9322) retrieved by the controller
- Budget Update Request (business object) -- the accepted selection handed to the
  background job: company, budget name, job queue, scheduled date and time

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SCH523 | SCH523CL | Main program (this module) -- budget selection screen | Available (staged) |
| DAT502 | SCH523CL | Scheduling prompt -- returns effective date/time and a proceed/decline key | Not found |
| MENU16 | SCH523CL | Retrieve the job-queue name from menu option 9322 | Available (CTLSRC) |
| SCH523JQ | SCH523CL | Background program that performs the actual budget update (submitted as a job) | Not found |
| MSGJOBQ | SCH523CL | Display a job-queue confirmation message ('SCH_Budget') | Available (CTLSRC) |
| GETCMP | SCH523 | Fill in the signed-in user's company number | Not found |
| SCH526 | SCH523 | Budget-name search (Cmd 03) | Not found |
| DATE10 | SCH523 | Get the system date (with century) for the screen banner | Available (CTLSRC) |

### Database Files Used

| File | Use in this module |
|---|---|
| SENBGH | Read (budget master: paged and looked up by company and budget name; description read) |
| MENUCTL | Read (a control record read at initialisation) |
| SCH523FM | Display (SCRN1 selection screen) |

## 9. Security and Authorization

- There is **no in-program authority check** in the entry controller (SCH523CL). It does
  not call SGM580, GETUSR, or SGM527. This is in contrast to most SCH modules, which are
  gated by SGM580.
- Access is therefore enforced by the **calling menu** (menu S624) and by **IBM i object
  authority** on the SCH523CL, SCH523, SCH523JQ and utility programs.
- The company scope is derived from the signed-in user (via the company-lookup program)
  rather than from an authority grant; the user can only act within their own company.
- No additional menu-level or object-level control is visible in the staged source
  beyond the above.

## 10. Error Messages

Messages as defined in the staged program:

| # | Text | When shown |
|---|---|---|
| 1 | Budget name must be entered. | The budget name is blank when the selection is validated |
| 2 | Budget name doesn't exist. | The budget name does not exist in the budget master for the company |

The controller displays a job-queue confirmation message (MSGJOBQ, 'SCH_Budget') after
submitting the job; the exact wording of that message is produced by MSGJOBQ and is
"Unable to determine from source code." for this module.

## 11. Known Gaps and Business Risks

- **The background update program SCH523JQ is not staged.** The actual "update budget
  for enrolment enquiry" logic, its success/failure handling, and any files it updates
  are "Unable to determine from source code." The module's observable behaviour stops at
  the point of submitting the job.
- **DAT502 (scheduling prompt) and GETCMP (company lookup) and SCH526 (budget search)
  are not staged.** Their exact screens and internal logic are "Unable to determine from
  source code."; their roles are documented from the call sites only.
- **The SENBGH budget-master file definition is not staged.** Only the fields referenced
  by the program (company, budget name, budget description) are documented; the complete
  file layout is "Unable to determine from source code."
- **The entry controller performs no authority check.** Unlike most SCH modules there is
  no SGM580/GETUSR/SGM527 gate; the business must rely on menu and object authority.
  Whether this is intentional is "Unable to determine from source code."
- **Staging artifacts in the staged RPG (flagged, not silently ignored):**
  - The staged SCH523.RPG has no D-specification section, so the entry parameters
    (company out, budget name out, cancel code), the accept/return indicator, and other
    in-program fields are not defined in the staged listing. Their meaning is inferred
    from the complete C-spec logic, the display file and the budget file.
  - The two TAG definitions (the loop start and the exit) carry a column-7 comment
    marker in the staged listing even though the active `GOTO` instructions reference
    them; they are documented as active tags (as they must be to run) and the
    discrepancy is flagged in the Functional Specification.
- **The initialisation read of the menu control record is unused** by the visible
  selection logic; its purpose is "Unable to determine from source code."

## 12. Considerations for Modernisation

- Add an explicit authority gate (consistent with the rest of the SCH module family) or
  document why this module intentionally relies on menu/object authority alone.
- Stage the background program SCH523JQ (and DAT502, GETCMP, SCH526, and the SENBGH
  file definition) so the end-to-end behaviour of the budget update can be verified and
  documented.
- Replace the menu-option-number (9322) job-queue lookup with a named, documented
  configuration item.
- Move the selection screen to a standard search-and-select pattern with the roll keys
  and the search command, and surface the job-queue confirmation as a clear "submitted
  to job queue X" status message.
- Provide visible success/failure feedback from the background job (the current module
  only confirms that the job was queued, not that the update succeeded).
