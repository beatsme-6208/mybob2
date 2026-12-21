# Exam RIA Adj To EI Listing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes what the **Exam RIA Adj To EI Listing** module (menu
option S663, controller SPM155CL, panel SPM155) delivers for the people who use
it. Stories are written in plain business language and grouped by theme so that
business owners, testers and receiving analysts can review them without reading
AS/400 source.

Every story follows the pattern: As a [role], I want to [do something], so that
[business outcome]. Acceptance criteria state what must be observably true, and
every criterion is traceable to the staged source. Where the staged source
cannot prove a behaviour -- in particular anything about the batch report job
SPM156JQ, which is not staged -- the criterion says exactly: "Unable to
determine from source code."

Roles used in this document:

- **finance/exam administration user** -- the user who prepares the month-end
  examination receipting paperwork and requests the listings;
- **school administrator** -- a user whose view is limited to the schools they
  are authorised for.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam RIA Adj To EI Listing (S663) |
| Menu text | Exam RIA Adj To EI Listing |
| Primary Program | SPM155 (OPM RPG selection panel) |
| Controller | SPM155CL (CLP, 72 lines) |
| Screen file | SPM155FM (record format SCRN1) |
| Batch report job | SPM156JQ, submitted as job name RIAEI_EI -- **source not staged** |
| Menu | Music School Administration (menu number not carried in source) |
| Business Area | Examinations -- receipt in advance adjusted to examination income |
| Access control at entry | None in program source (no SGM580 / GETUSR call) -- menu and object authority only |
| Document Standard | Business View v2 |
| Version | 2.0 (December 2026) |
| Source Files | SPM155CL.CLP, SPM155.RPG, SPM155FM.DSPF (staged); SST632.RPG, SGM527.rpg (shared, staged) |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Requesting the listing | US-01, US-02 | Month and report choice |
| E2 -- School scope | US-03 | One school, a picked set, or all authorised schools |
| E3 -- Scheduling | US-04 | Run now or book the batch job for later |
| E4 -- Trust and safety | US-05, US-06 | Authority boundaries and a clean cancel |
| E5 -- Hand-off to the batch job | US-07 | The job is queued, announced and handed the selection |

---

## How to Access This Module

The module is reached as the menu entry "Exam RIA Adj To EI Listing" (S No 663;
the menu number and menu file are not carried in the program source). The menu
calls the controller `SPM155CL`.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Exam RIA Adj To EI Listing (S663; option number not confirmed from source) | SPM155CL |

There is **no program-level authorization check** on the way in: the controller
calls neither the school-user check (SGM580) nor the group/user check (GETUSR).
Access therefore depends on the menu presenting the option and on IBM i object
authority.

---

## Epic E1 -- Requesting the listing

---

### US-01 -- Request the monthly exam RIA-adjustment listing

**As a** finance/exam administration user,
**I want to** open the "RIA EI Adj To EI Listing" panel and give it the month
the listing should cover,
**so that** I can prepare the month-end examination receipt-in-advance
adjustment paperwork for exactly one period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, then a fresh private work area (a member of the
  pending-jobs file) is created for my request before the panel appears, and my
  request never reads another user's pending request (BR-01).
- Given the panel appears, then it shows the program reference "SPM155", the
  title "RIA EI Adj To EI Listing", today's date and the current time, an empty
  School field captioned "(Blank = all authorised schools)", an empty Report
  Month field with the format hint "(YYYYMM)", the two unticked report options,
  and empty Run at Date / Run at Time fields (BR-26).
- Given I leave Report Month empty, then "Report month must not be blank !" is
  shown and the month field is flagged; nothing is submitted (BR-12).
- Given I enter a month that is not a real month (for example 202413), then
  "Report month must be in YYYYMM format." is shown (BR-13).
- Given I enter a year outside the range the year-range service accepts, then
  the service's own message is shown in the error line (BR-14).
- Given I enter a month later than the current month, then "Report month must be
  <= system month." is shown; the current month itself is accepted (BR-15).
- Given the month is valid and I accept, then the month travels to the batch job
  as the reporting period and nothing else about the period is recalculated by
  the job from this module's side (BR-22).

**Business Rules Covered:** BR-01, BR-12, BR-13, BR-14, BR-15, BR-26

#### User Interface

Panel row 5 "School........:" with the school number and name; row 7 "Report
Month..:" with "(YYYYMM)"; rows 10-12 "Report(s) Include" with "(X)"; rows 15
and 17 the schedule fields; row 21 the single error line; row 22 the system
control line; row 23 the command legend.

---

### US-02 -- Choose which reports the job produces

**As a** finance/exam administration user,
**I want to** tick the detail listing, the by-school summary, or both,
**so that** one request produces exactly the paperwork I need.

**Priority:** P0 -- Must Have | **Confidence:** High (what each report actually
contains is not verifiable -- see US-07)

#### Acceptance Criteria

- Given the panel offers exactly two options -- "1. Details by School,Student
  Number" and "2. Summary By School" -- then each is a one-character tick box
  next to an "(X)" heading (BR-26).
- Given I tick neither box and accept, then "At least one report must be
  selected." is shown and I stay on the panel (BR-16).
- Given I tick one box, then the request carries that report flag and the other
  flag unchanged (BR-02).
- Given I tick both boxes, then both flags are sent; the source imposes no
  restriction on combining them (BR-16).
- Given I type a stray character (for example 'Q') in one box while the other
  box holds 'X', then the request is still accepted and that character is
  forwarded to the batch job as a report flag -- the defined message "Please use
  'X' only" is never shown (BR-16, known gap 11.4).
- Given the job runs and produces the two listings, then the content, sort
  order, totals and layout of "Details by School,Student Number" and "Summary By
  School": Unable to determine from source code (SPM156JQ is not staged).

**Business Rules Covered:** BR-02, BR-16, BR-22

---

## Epic E2 -- School scope

---

### US-03 -- Decide which schools the listing covers

**As a** finance/exam administration user,
**I want to** point the listing at one school, at a set of schools I pick from a
list, or at every school I am authorised for,
**so that** the run matches the way my month-end paperwork is organised.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the School field empty, then the field is captioned "(Blank =
  all authorised schools)" and the accepted request is marked as the all-schools
  mode; no school record is written for me (BR-08a, BR-06).
- Given I type a 3-digit school number that is not in the school table, then
  "School selected does not exist." is shown and the field is flagged (BR-09).
- Given I type a school that exists but that I am not authorised for, then "You
  are not authorised to access this school." is shown and the field is flagged
  (BR-09).
- Given I type a school I am authorised for, then its name appears beside the
  number and, on accept, one record for that school is written into my private
  work area -- once only, even if I accept twice in the same session (BR-06,
  BR-09).
- Given I press F2 (Cmd 02), then the shared multi-school picker opens; when I
  come back having selected at least one school, the School field is locked and
  reads "Multi-selected" and the school entries in my work area are the ones the
  picker wrote (BR-08c, BR-10).
- Given I press F2 but select nothing, then the School field is released again
  and the request reverts to the all-schools/typed-school behaviour (BR-08c).
- Given I re-enter the picker, then my earlier picks are cleared and replaced by
  the new selection (BR-10).
- Given the picker mode is active, then the panel does not re-check the School
  field on Enter -- school control comes only from what the picker wrote
  (BR-11).
- Given the accepted request is the all-schools mode, then whether the batch job
  limits the listing to the schools I am authorised for: Unable to determine
  from source code.

**Business Rules Covered:** BR-06, BR-08, BR-09, BR-10, BR-11

#### User Interface

Row 5: "School........:" with a 3-digit zero-suppressed number field, a 40-
character school name/caption beside it (pink, underlined when editable, hidden
and protected in picker mode), and the command legend "Cmd 02 = Multi School" at
row 23.

---

## Epic E3 -- Scheduling

---

### US-04 -- Run now or book the job for later

**As a** finance/exam administration user,
**I want to** either release the listing job immediately or book it for a chosen
date and time,
**so that** the run happens when it suits the month-end close and not when I
happen to fill in the panel.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time empty, then no schedule
  validation runs and, on accept, the job is released to the queue for immediate
  processing (BR-17).
- Given I give a time but no date, then "Invalid Run at Date entered." is shown
  and the date field is flagged (BR-18).
- Given I give a date that is not a real calendar date, then "Invalid Run at
  Date entered." is shown; given the year is outside the supported range, then
  the year-range service's own message is shown (BR-18).
- Given I give today's date, then it is accepted; given I give any earlier date,
  then "Run at Date cannot be before Current Date." is shown (BR-19).
- Given I give a date but leave the time at zero, then "Run at Time can only be
  0 if the Run at Date is blank." is shown and the time field is flagged
  (BR-20).
- Given I give a time above 23:59:59, or with a minute or second above 59, then
  "Invalid Run at Time entered." is shown (BR-21).
- Given the date is today and the time is earlier than the current system time,
  then "Invalid Run at Time entered." is shown; a time equal to now is accepted
  (BR-21).
- Given a valid date and time and I accept, then the job is booked with that
  start date and start time instead of running at once (BR-23).

**Business Rules Covered:** BR-17, BR-18, BR-19, BR-20, BR-21, BR-23

#### User Interface

Row 15 "Run at Date.......:" with an 8-digit DD/MM/YYYY field and the format
hint "(DD/MM/YYYY)"; row 17 "Run at Time.......:" with a 6-digit HH:MM:SS field
and the hint "(HH:MM:SS)". Both fields are blank on entry -- unlike some
siblings in this family the date is not pre-filled with today.

---

## Epic E4 -- Trust and safety

---

### US-05 -- Stay inside my school authority

**As a** school administrator,
**I want to** be unable to request a listing for a school I am not responsible
for,
**so that** financial listings for other schools are not produced on my user
profile.

**Priority:** P0 -- Must Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I type a school number, then my internal user number (taken from my
  sign-on through the user master) is sent with the school number to the shared
  school-authority service, and anything other than an explicit approval is
  rejected with "You are not authorised to access this school." (BR-09).
- Given I pick schools in the multi-school picker, then the picker applies the
  same authority service to every candidate school before it can be selected
  (BR-10).
- Given my user profile is not registered in the user master, then my internal
  user number silently becomes zero, no school can ever pass, and the message I
  see blames the school instead of my registration (BR-07, known gap 11.3).
- Given the listing is requested for all authorised schools, then this module
  applies no per-school filter; any filtering inside the batch job: Unable to
  determine from source code (BR-24).
- Given there is no entry authorization call in this module's controller, then
  opening the panel itself is controlled only by menu presentation and object
  authority (BR-03, known gap 11.2).

**Business Rules Covered:** BR-03, BR-07, BR-09, BR-10, BR-24

---

### US-06 -- Cancel cleanly

**As a** user of this module,
**I want to** press the return key and abandon my request,
**so that** a change of mind leaves no job queued and no leftover request
behind.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press F1 (Cmd 01) at any time on the panel, then the panel closes
  immediately, the request is marked cancelled, and no report job is submitted
  (BR-05).
- Given I cancel, then the private work area created for me when I opened the
  module is deleted again, and the file override for the session is released
  (BR-05).
- Given I press F2 and then F1, then the picker's own rules decide what is in
  the member at that moment, but the member is deleted on the cancel path in any
  case (BR-05, BR-10).
- Given the panel was left by an error/escape rather than by F1 or F7, then the
  member is not deleted by this module -- no monitor exists on that path (known
  gap 11.8).

**Business Rules Covered:** BR-01, BR-05, BR-25

---

## Epic E5 -- Hand-off to the batch job

---

### US-07 -- See the job queued and know what happens next

**As a** finance/exam administration user,
**I want to** be told that my accepted request became a real batch job,
**so that** I know the listing is coming and which job name to look for on the
queue.

**Priority:** P0 -- Must Have | **Confidence:** Low -- the report program
SPM156JQ is not staged, so nothing about the report output is verifiable

#### Acceptance Criteria

- Given the panel returned an accepted request, then the controller looks up the
  configured job queue from system option 8228 through the shared option service
  and submits the listing program `SPM156JQ` on that queue under the job name
  `RIAEI_EI` (BR-22).
- Given the job is submitted, then the shared job-queue confirmation panel is
  shown naming job `RIAEI_EI`, and the session's file overrides are released
  (BR-23).
- Given the job is submitted, then it carries the month (as text), the two
  report flags, the school-scope mode flag and the name of my private work
  member -- it does not carry the school list itself (BR-02, BR-24).
- Given I scheduled the run, then the job is booked with my start date and start
  time; given I did not, then it is released immediately (BR-23).
- Given the job runs, then the listing content, the files it reads, its layout
  and its print output: Unable to determine from source code.
- Given the job completes, then the private work member is not deleted by this
  module; whether the batch job removes it: Unable to determine from source
  code (BR-25, known gap 11.7).

**Business Rules Covered:** BR-02, BR-22, BR-23, BR-24, BR-25

---

## Traceability

| Story | Business Rules | Source evidence |
|---|---|---|
| US-01 | BR-01, BR-12 to BR-15, BR-26 | SPM155CL.CLP 31-36; SPM155.RPG 34-36, 78-121, 311-315, 335-342; SPM155FM.DSPF 54-62 |
| US-02 | BR-02, BR-16, BR-22 | SPM155.RPG 123-128, 349-360; SPM155FM.DSPF 44-45, 65-82; SPM155CL.CLP 56-58 |
| US-03 | BR-06, BR-08 to BR-11 | SPM155.RPG 57-74, 241-246, 255-271, 275-306, 311-315; SST632.RPG CLRFLE/WRTFLE |
| US-04 | BR-17 to BR-21, BR-23 | SPM155.RPG 130-239; SPM155CL.CLP 53-68 |
| US-05 | BR-03, BR-07, BR-09, BR-10, BR-24 | SPM155.RPG 38-40, 275-306; SGM527 interface; SPM155CL.CLP (absence of any auth call) |
| US-06 | BR-01, BR-05, BR-25 | SPM155.RPG 49-52; SPM155CL.CLP 31-33, 38-40, 70-72 |
| US-07 | BR-02, BR-22 to BR-25 | SPM155CL.CLP 44-68, 70-72 |

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch report job not staged | SPM156JQ is not in the staged source set. The listing content, layout, files read, and whether the output is restricted to the requester's authorised schools cannot be documented. | US-02, US-03, US-05, US-07 |
| No entry authorization | The controller makes no authorization call at all (neither the school-user check nor the group/user check); the module relies on menu presentation and object authority. | US-01, US-05 |
| Unregistered user is misdiagnosed | A user missing from the user master gets internal number 0 and then only ever sees school-related errors. | US-05 |
| Tick-box domain not enforced | Any non-blank character is accepted in a report box as long as the other box holds X; the "use X only" message is dead code. | US-02 |
| Second report box never highlights | The screen prompts report 2 on a flag the program never sets, so a missing selection only ever highlights report 1. | US-02 |
| Members are not cleaned after accept | Accepted requests leave their work member in WRKDLC; nothing staged removes it. | US-06, US-07 |
| No failure handling in the controller | A failing submit leaves the member behind and surfaces a raw escape to the user. | US-06, US-07 |
| Option 8228 semantics | The target job queue comes from a shared option-table entry used by most listing controllers; its maintenance is outside this module. | US-07 |
| Job queue name truncation | The queue name read from the option table is 10 characters but is held in an 8-character variable. | US-07 |
| "EI" undefined | Neither "RIA" nor "EI" is expanded anywhere in source; the business definition of the adjustment must come from business owners. | US-01, US-02 |

---

## Considerations for Modernisation

1. **Recover or rewrite SPM156JQ first.** Without the report program the module
   has no documented output and the RIA-to-EI business rules cannot be verified.
2. **Replace the work-member hand-off** (member-per-request in a multi-member
   work file plus allocate/create/delete utilities) with a request/parameter
   table keyed by request id.
3. **Add an entry authorization gate** and a distinct "user not registered"
   message; do not let a user-master miss look like a bad school number.
4. **Enforce the tick-box domain** and align the two report fields so both
   prompt identically when nothing is chosen.
5. **Extract the twelve validation rules** (month and schedule) into one shared
   service -- the family duplicates them in every listing controller.
6. **Replace scheduling and the option-8228 queue lookup** with a job scheduler
   and a configuration entry; replace the queue-name confirmation panel with a
   normal submission receipt.

---

*Document standard: Business View v2 | Generated December 2026*
*Screen references confirmed from 01_SOURCE_FILE\SPM155CL_Exam_RIA_Adj_To_EI_Listing\SPM155FM.DSPF*
