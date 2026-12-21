# Studio Income Listing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document states what the **Studio Income Listing** module (SPM160CL /
SPM160, menu option S662) does for the people who use it. Each story is written
in plain business language in the form "As a [role], I want to [do something],
so that [business outcome]", followed by acceptance criteria that can be tested
against the shipped behaviour.

Every statement is traceable to the staged source of this module
(`SPM160CL.CLP`, `SPM160.RPG`, `SPM160FM.DSPF`) and, for the shared pieces it
relies on, to the staged sources of the multi-school picker and the shared
utilities. Where the source cannot prove something the document says exactly:
"Unable to determine from source code." The batch report job **SPM161JQ** is
not staged, so everything about the printed listing itself is out of scope.

---

## Metadata

| Field | Value |
|---|---|
| Module | Studio Income Listing (S662) |
| Primary Program | SPM160 (OPM RPG selection panel, 365 lines) |
| Controller | SPM160CL (CLP, 72 lines) |
| Batch report job | SPM161JQ, submitted as job name SPM161JQ (source not staged) |
| Screen | SPM160FM, record format SCRN1 (24 x 80) |
| Menu | Music School Administration -- studio/finance section; exact menu number Unable to determine from source code |
| Business area | Music School Administration -- Studio income / finance reporting |
| Primary users | Finance and school administration users who run studio income reports |
| Entry authorization | None in the staged entry path (no SGM580, no GETUSR, no DEV500) |
| Data written | One work member in WRKDLC (one record per selected school) |
| Document version | 2.0 (Business View) |
| Generated | December 2026 |
| Source files | SPM160CL.CLP, SPM160.RPG, SPM160FM.DSPF (staged); SST632.RPG (shared picker) |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic E1 -- Requesting the listing | US-01, US-02 | Open the panel, choose the month, choose the report(s) |
| Epic E2 -- School scope | US-03, US-04 | All schools / one school / picked set, inside my school authority |
| Epic E3 -- Scheduling | US-05 | Run now or book the job for a later date and time |
| Epic E4 -- Control of the request | US-06 | Accept once, or cancel without leaving anything behind |
| Epic E5 -- Getting the job under way | US-07 | Automatic submission to the print job queue plus confirmation |

---

## How to Access This Module

The module is opened from the studio/finance section of the Music School
Administration menu as option **S662 "Studio Income Listing"** (exact menu
number: Unable to determine from source code.). The menu runs the controller
`SPM160CL`, which prepares a private work member and then displays the panel
SCRN1.

| Menu | Option | Called program |
|---|---|---|
| Music School Administration (studio/finance section) | S662 (menu number not confirmed from source) | SPM160CL |

**Access check:** the staged entry path performs no authorization call -- the
controller goes directly from work-member setup to the panel call
(SPM160CL.CLP lines 31-36). Entry therefore depends on the menu being
presentation-restricted and on IBM i object authority for SPM160CL / SPM160;
school-level control is enforced later, on the panel (US-04).

**Command keys on every screen:** Cmd 01 = F1 (Return), Cmd 02 = F2 (Multi
School), Cmd 07 = F7 (Accept Selections). No other command key is enabled.

---

## Epic E1 -- Requesting the Listing

---

### US-01 | Request the monthly studio income listing

**As a** finance or school administration user,
**I want to** open the Studio Income Listing screen and choose the report month,
**so that** the studio income of a specific month can be listed for review or
month-end close.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, then the screen appears with the title "Studio Income
  Listing", the program reference 'SPM160', the current date (DD/MM/YYYY) and
  the current time, the school field showing the caption "(Blank = all
  authorised schools)", an empty report month, both report check-boxes empty,
  and both schedule fields empty -- nothing is pre-filled and nothing is run
  until I press Cmd 07.
- Given I leave the report month empty and press Cmd 07, then the message
  "Report month must not be blank !" appears and the month field is highlighted
  and positioned for input.
- Given I enter a value that cannot be a real calendar month (for example month
  13, or a stray non-numeric value), then the message "Report month must be in
  YYYYMM format." appears and the month field is locked for correction.
- Given I enter a year outside the range configured in the system option table,
  then the standard year-range message is shown on the error line and the month
  field is flagged.
- Given I enter a month later than the current month, then the message "Report
  month must be <= system month." appears; the current month itself is
  accepted.
- Given I enter a valid, non-future month, then it is accepted and passed to the
  report job as the reporting period when I accept.

**Business rules covered:** BR-12, BR-13, BR-14, BR-15, BR-22
(Business Rules Wiki, section 4)

#### User Interface

**Screen:** Studio Income Listing -- selection panel (record SCRN1, 24 rows x 80
columns). "Report Month..:" label at row 7 column 10, the month field at row 7
column 28 (6-digit numeric, zero-suppressed edit) and the format hint
"(YYYYMM)" at row 7 column 35. The blinking error line is at row 21; the caption
line at row 22; the key legend at row 23.

---

### US-02 | Choose which reports the run produces

**As a** finance user,
**I want to** tick the detail listing, the summary listing, or both,
**so that** the run produces exactly the reports I need and no more.

**Priority:** P0 -- Must Have | **Confidence:** High (the meaning of each report
is visible on the screen; what the batch job prints is not staged)

#### Acceptance Criteria

- Given I tick nothing and press Cmd 07, then "At least one report must be
  selected." appears and the Report 1 check-box is highlighted and positioned.
- Given I tick option "1. Details by School,Student/Payer#" only, then the run
  requests the detail listing only.
- Given I tick option "2. Summary By School" only, then the run requests the
  summary listing only.
- Given I tick both options, then both are requested -- the source imposes no
  restriction on combining them.
- Given I type a character other than 'X' in a check-box, then the current
  validation still passes (any non-blank, non-'X' character is accepted) and the
  character is passed unchanged to the report job; the message "Please use 'X'
  only" exists on the panel but is never shown -- as-coded behaviour, recorded
  as a gap.

**Business rules covered:** BR-16 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Studio Income Listing -- selection panel. "Report(s) Include" heading
at row 10 column 10 with the "(X)" hint at row 10 column 28; the Report 1
check-box at row 11 column 30 next to the green text " 1. Details by
School,Student/Payer#" (row 11 column 32); the Report 2 check-box at row 12
column 30 next to "2. Summary By School" (row 12 column 33).

---

## Epic E2 -- School Scope

---

### US-03 | Decide which schools the listing covers

**As a** finance user,
**I want to** run the listing for all schools, for one named school, or for a
set of schools I pick myself,
**so that** one request covers exactly the schools I am reporting on.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the school field empty, then the caption "(Blank = all
  authorised schools)" is shown, no school record is registered, and the
  accepted request carries the scope flag 'N' (no school list). How the report
  job interprets "all" is Unable to determine from source code (SPM161JQ is not
  staged).
- Given I type a 3-digit school number that exists, then the school's name is
  displayed next to the number and, when I accept, that school is registered in
  my request with the scope flag 'Y'.
- Given I accept twice (or press Cmd 07 repeatedly) with the same school, then
  the school is registered only once -- an existing registration is not written
  again.
- Given I press Cmd 02 (F2), then the shared multi-school picker opens; after I
  tick at least one school and accept there, the school number field is
  write-protected and replaced by the caption "Multi-selected" and the accepted
  request carries the scope flag 'Y' with one work record per picked school.
- Given I press Cmd 02 and then return out of the picker with Cmd 01, then every
  school record is removed from the request and the school field returns to the
  "blank = all" state (picker scope flag 'N').
- Given I have picked schools with Cmd 02 and then accept with Cmd 07, then this
  module adds no further school records -- the picker already wrote them.

**Business rules covered:** BR-08, BR-09, BR-11, BR-21 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Studio Income Listing -- selection panel. "School........:" label at
row 5 column 10; the school number field at row 5 column 28 (3-digit numeric,
zero-suppressed) and the school caption/name field at row 5 column 35 (40
characters, pink; underlined when editable and hidden/protected in
multi-selection mode). Key legend at row 23: "Cmd 02 = Multi School" at column
26.

---

### US-04 | Stay inside my school authority

**As a** school administrator,
**I want to** be blocked from naming a school I am not entitled to see,
**so that** studio income data stays inside my area of responsibility.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a school number that is not in the school master, then "School
  selected does not exist." is shown, the school field is highlighted and
  positioned, and the panel does not accept the request.
- Given I type a school number that exists but the shared school-authority check
  does not answer 'Y' for me, then "You are not authorised to access this
  school." is shown and the school field is flagged.
- Given I use the multi-school picker, then only schools that pass the same
  authority check are offered for selection (picker behaviour).
- Given my signed-on profile is not registered in the user master, then no
  school can pass the authority check (the internal user number becomes 0) and I
  see the school messages above rather than a clear "user not registered"
  message -- a documented usability gap.
- Given I leave the school field empty, then this panel applies no per-school
  filtering at all; whether the report restricts itself to my schools is Unable
  to determine from source code.
- Given I can call SPM160 without the menu, then no entry-level authorization
  check stops me (none exists in the staged entry path); IBM i object authority
  is the only remaining control.

**Business rules covered:** BR-03, BR-07, BR-09, BR-10, BR-11 (Business Rules
Wiki, sections 4 and 9)

#### User Interface

**Screen:** Studio Income Listing -- selection panel; the school field (row 5,
column 28) is highlighted and cursor-positioned on failure; the blinking red
error line is at row 21 column 10.

---

## Epic E3 -- Scheduling

---

### US-05 | Run now, or book the job for later

**As a** finance user,
**I want to** either release the listing immediately or schedule it for a chosen
date and time,
**so that** the report runs at a sensible point in the month-end cycle instead
of adding load during office hours.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given both Run at Date and Run at Time are empty, then no schedule validation
  runs and, on accept, the job is submitted to the print job queue for immediate
  processing (no scheduled start).
- Given I fill in Run at Time but leave Run at Date empty, then "Invalid Run at
  Date entered." is shown and the date field is flagged.
- Given I enter a date that is not a real calendar date, then "Invalid Run at
  Date entered." is shown; given the year is outside the configured range, the
  standard year-range message is shown instead.
- Given I enter a date earlier than today, then "Run at Date cannot be before
  Current Date." is shown; today is accepted.
- Given I enter a Run at Date but leave the Run at Time at zero, then "Run at
  Time can only be 0 if the Run at Date is blank." is shown and the time field
  is flagged.
- Given I enter a time above 23:59:59, or a minute or second part greater than
  59, then "Invalid Run at Time entered." is shown.
- Given the Run at Date is today and the Run at Time is earlier than the current
  system time, then "Invalid Run at Time entered." is shown; a time equal to the
  current time is accepted.
- Given I accept with a valid date and time, then the job is submitted with a
  scheduled start date and time rather than being released at once.

**Business rules covered:** BR-17, BR-18, BR-19, BR-20, BR-05 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** Studio Income Listing -- selection panel. "Run at Date.......:" at
row 15 column 10, the date field at row 15 column 30 (8-digit numeric with the
edit word DD/MM/YYYY) and the hint "(DD/MM/YYYY)" at row 15 column 42; "Run at
Time.......:" at row 17 column 10, the time field at row 17 column 30 (6-digit
numeric with the edit word HH:MM:SS) and the hint "(HH:MM:SS)" at row 17 column
42. Both fields start empty; affected fields are shown reverse-video, underlined
and cursor-positioned on error.

---

## Epic E4 -- Control of the Request

---

### US-06 | Accept once, or cancel without leaving anything behind

**As a** finance user,
**I want to** accept my selection with one key, or return out of the screen and
discard everything,
**so that** only deliberate requests reach the batch queue and abandoned
requests leave no trace.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation passes and I press Cmd 07 (F7, "Accept Selections"),
  then the screen closes, the request is marked accepted and control returns to
  the controller for job submission.
- Given any validation is failing, then Cmd 07 does not accept: the relevant
  message is shown, the offending field is flagged, and the panel stays open.
- Given I press Cmd 01 (F1, "Return") at any time, then the request is marked
  cancelled, no job is submitted, and the private work member created for this
  session is deleted -- no data is left behind.
- Given I press Cmd 02 (F2) instead, then the multi-school picker opens; after
  the picker returns, the month / report / schedule checks still run, so a
  partially completed request can show a validation message immediately after
  the picker closes.
- Given I press any other key, then the panel simply redisplays (no other
  command key is enabled).
- Given the panel ends abnormally (for example the session is ended while the
  panel is open), then the work member is not deleted by this module; the
  cleanup afterwards is Unable to determine from source code.

**Business rules covered:** BR-04, BR-11, BR-21, BR-23 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Studio Income Listing -- selection panel; key legend on row 23:
"Cmd 01 = Return" at column 2, "Cmd 02 = Multi School" at column 26, "Cmd 07 =
Accept Selections" at column 54 (F1, F2 and F7 respectively).

---

## Epic E5 -- Getting the Job Under Way

---

### US-07 | Have the accepted request queued and confirmed automatically

**As a** finance user,
**I want to** the accepted selection to become a queued batch job without any
further steps, and to be shown that it was queued,
**so that** I can leave the reporting to the batch system with proof that the
request was registered.

**Priority:** P0 -- Must Have | **Confidence:** Low for the report content (the
report generator SPM161JQ is not staged); High for the submission behaviour

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured job queue from system option 8228 and submits the batch report
  program **SPM161JQ** under the job name SPM161JQ onto that queue, passing the
  report month (as text), the two report flags, the school-scope flag and the
  name of the work member holding my selected schools.
- Given I supplied a schedule, then the job is submitted with that scheduled
  start date and time; given I did not, then the job is released to the queue
  immediately.
- Given the job is submitted, then a confirmation screen naming the submitted
  job is shown before I return to the menu.
- Given the scope flag is 'Y', then the job receives the work member that
  contains my school rows; given the scope flag is 'N' (blank school), then no
  school rows exist for it and the requester's identity is not part of the
  submitted parameters either -- so how "all schools" is scoped is Unable to
  determine from source code.
- Given the job runs, then it produces the requested detail and/or summary
  studio income listing; the report content, layout, and the files it reads are
  Unable to determine from source code (SPM161JQ is not staged).
- Given the job completes, then whether it deletes the work member is Unable to
  determine from source code; this module never deletes an accepted member.

**Business rules covered:** BR-01, BR-02, BR-04, BR-05, BR-06 (Business Rules
Wiki, sections 4 and 8)

#### User Interface

None beyond the job-queue confirmation screen; the listing itself is a batch
output produced by SPM161JQ.

---

## Known Gaps and Business Risks

| Area of risk | What business needs to know | Affected story |
|---|---|---|
| Report program not staged | SPM161JQ (the listing generator) has no staged source: report content, layout, source files and any school scoping cannot be documented. | US-01, US-02, US-03, US-07 |
| No entry authorization call | Nothing in the staged entry path checks the user (no SGM580/GETUSR); calling SPM160 directly bypasses the menu gate. | US-04 |
| Requester identity not passed to the job | The submitted command carries the month, two report flags, the scope flag and the member name only -- no user number, so "all schools" cannot be tied to the requester from the parameters. | US-03, US-04, US-07 |
| Silent user-master miss | A profile missing from MENUPRF gets internal user number 0 and sees school-related error messages instead of a clear "user not registered" message. | US-04 |
| Check-box values other than X pass | The panel accepts any non-blank character and forwards it to the batch job; the "Please use 'X' only" message is never triggered. | US-02, US-07 |
| Work member left behind on accepted runs | An accepted request's member is left for the batch job to consume; if the job does not clean up, obsolete members accumulate. | US-06, US-07 |
| Scheduling relies on unstaged date services | DATGET and DATCHG are staged only as placeholder stubs, so the exact internal date field order behind the scheduled start cannot be verified. | US-05 |
| Job-queue name length | The job-queue variable in the controller holds 8 characters while the configured option value is 10; a longer queue name would be truncated. | US-07 |
| Picker return clears the member | Returning from the multi-school picker with F1 deletes every school row, so a picker visit always replaces earlier choices. | US-03 |
| Screen debris | The record description still reads "Event performance reporting selection screen", an unused print portion is declared, and one screen indicator on the Report 2 check-box is never set. | US-01, US-02 |

---

## Considerations for Modernisation

1. **Recover or rebuild SPM161JQ first.** Until the listing generator exists,
   the module cannot be re-platformed or tested end-to-end.
2. **Add an entry authorization gate** (the family-standard school-user check)
   and a distinct message when the signed-on profile is not registered as a
   system user.
3. **Pass the requester's identity** to the report job, or store it with the
   request, so that an "all schools" run is scoped and auditable.
4. **Replace the work-file hand-off** (WRKDLC member + MBRGET/ADDMBR/ZAPMBR +
   MBRROLL counter) with a request/parameter record or a direct API call, and
   make cleanup explicit instead of relying on the batch job.
5. **Tighten the check-box domain** ('X' or blank) and pass typed report
   selections as boolean choices rather than characters.
6. **Use native date/time and a real scheduler** for the run-at date and time;
   retire DATGET, DATCHG, DATE10, DAT505, DAT506, DAT507, SGM525 and IDATE.
7. **Move the job-queue choice** from system option 8228 to ordinary
   configuration, sized for real queue names.
8. **Clean the screen definition**: remove the inherited record description and
   print portion, use the unused caption or delete it, and wire or delete the
   unused Report 2 indicator.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-12, BR-13, BR-14, BR-15, BR-22 | SPM160.RPG lines 79-122, 334-345, 348-353; SPM160FM.DSPF lines 56-64 |
| US-02 | BR-16 | SPM160.RPG lines 124-129, 358; SPM160FM.DSPF lines 67-84 |
| US-03 | BR-08, BR-09, BR-11, BR-21 | SPM160.RPG lines 58-72, 256-272, 282-293; SST632.RPG lines 59-79, 181-188, 212-231 |
| US-04 | BR-03, BR-07, BR-09, BR-10, BR-11 | SPM160CL.CLP lines 31-36; SPM160.RPG lines 39-41, 286-304; SGM527.RPG lines 44-82 |
| US-05 | BR-05, BR-17, BR-18, BR-19, BR-20 | SPM160.RPG lines 131-238; SPM160CL.CLP lines 53-66 |
| US-06 | BR-04, BR-11, BR-21, BR-23 | SPM160.RPG lines 47-53, 240-247, 256-272; SPM160CL.CLP lines 38-40, 70; SPM160FM.DSPF lines 9-11, 35-38 |
| US-07 | BR-01, BR-02, BR-04, BR-05, BR-06 | SPM160CL.CLP lines 31-36, 46-59, 63-67; MENU16.rpg; MSGJOBQ.CLP |

---

*Document standard: Business View v2 | Generated from staged sources in
01_SOURCE_FILE\SPM160CL_Studio_Income_Listing (SPM160CL.CLP 72 lines, SPM160.RPG
365 lines, SPM160FM.DSPF 103 lines) with SST632.RPG and the shared utilities
from 01_SOURCE_FILE\_SUBPROGRAMS*
