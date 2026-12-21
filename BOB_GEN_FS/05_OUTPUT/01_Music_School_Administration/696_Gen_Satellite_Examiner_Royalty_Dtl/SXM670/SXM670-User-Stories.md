# Gen Satellite Examiner/Royalty Dtl

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Gen
Satellite Examiner/Royalty Dtl module (SXM670CL/SXM670) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must
be true for the story to be considered complete.

This is a selection-and-generate module: it lists the qualifying satellite
exam batches for a chosen exam code and exam period, lets the user mark
them for inspection or generation, and hands the marked batches to the
generation program SXM649 (source not staged) so that the satellite
examiner and royalty detail is produced.

---

## Metadata

| Field | Value |
|---|---|
| Module | Gen Satellite Examiner/Royalty Dtl (S696) |
| Primary Program | SXM670 |
| Controller | SXM670CL |
| Display file | SXM670FM (one screen: header + exam/period fields + 12-row batch subfile + command legend) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Examinations / Satellite Examiner and Royalty Generation |
| Primary Users | School / head-office administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM670CL.CLP, SXM670.RPG, SXM670FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the generation screen (with the standard entry access check) |
| Epic 2: Selection and Load | US-002, US-003, US-004 | Search an exam and load the batch list; reload with Cmd 02; mark all with Cmd 06 |
| Epic 3: View | US-005 | Inspect a batch's detail with the I mark |
| Epic 4: Generate | US-006 | Generate the examiner/royalty detail for the marked batches |
| Epic 5: Exit | US-007 | Returning to the menu |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as
option "Gen Satellite Examiner/Royalty Dtl" (S No 696; option number not
confirmed from source). Entry is protected by the standard school-user
access check (user group 'SCH', minimum access level 1, program name
'SXM670').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SXM670CL |

---

## Epic 1: Access

---

### US-001 | Open the Satellite Examiner/Royalty Generation Screen

**As a** school or head-office administration user,
**I want to** open the generation screen and see today's date and time,
**so that** I know I am in the right module and I can work for the current
day.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am an authorized school user, when I select menu option S696,
  then the screen is shown with the program caption, the current system
  date, the current time, the exam code field, the exam period field and
  an empty batch list.
- Given I am not authorized (school user group check fails or access level
  below 1 for program 'SXM670'), when I select the menu option, then the
  program ends without showing the screen.
- Given I have opened the screen, then the batch list is empty until I
  search an exam or request a load.

**Business Rules Covered:** BR-001 (entry authorization), BR-002 (in-job
work), BR-003 (date and time on screen), BR-004 (list starts empty)
(Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen (24 rows by 80 columns). Header
row 1: program id 'SXM670' (col 3), control caption (col 20), 'Date:' +
system date (col 71, yellow); row 2: 'Satellite Exam Payment/Royalty
Gen-erate' (col 20), 'Time:' + current time (col 71, yellow). Fields:
'Exam Code....:' (row 4 col 4) with the 8-character exam code (col 19);
'Exam Period..:' (row 5 col 4) with the six-digit year-month (col 19) and
the '( YYYYMM )' hint (col 27); the exam name display (row 4 col 28,
pink). Command legend (rows 23-24): 'Cmd 01 = Return', 'Cmd 03 = Srch
Exam', 'Cmd 06 = Select All', 'Cmd 07 = Accept', "Select with an 'X'",
"View Detail = 'I'".

---

## Epic 2: Selection and Load

---

### US-002 | Search an Exam and Load the Qualifying Batch List

**As a** school or head-office administration user,
**I want to** pick an exam through the exam search and see the satellite
batches that qualify for my period,
**so that** I can choose which batches to generate the examiner/royalty
detail for.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the search popup SXM505 and the batch files are not staged)

#### Acceptance Criteria

- Given I press Cmd 03 (F3), then the exam code search is opened; the
  search returns a code or a blank.
- Given the search returns a blank (I cancelled), then the exam name
  display is cleared and the screen is re-shown without reloading the
  list.
- Given the search returns a code that resolves in the exam code master,
  then the exam number and exam name are taken into the search and the
  batch list is reloaded for that exam and the keyed period.
- Given the batch list is loaded, then it contains only batches whose
  exam status is 'C', whose exam-date year-month matches my keyed period,
  whose school is not flagged out by the staging table, and which have at
  least one valid examiner and at least one complete candidate with a
  complete application.
- Given a loaded row, then it shows: selection mark, batch, school,
  examination, number of qualifying candidates and the exam date (as
  day/month/year).

**Business Rules Covered:** BR-006 (search behaviour), BR-010 (satellite
schools only), BR-011 (valid examiner gate), BR-012 (candidate count)
(Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen. Cmd 03 (F3) opens the search
(legend row 23 col 19 'Cmd 03 = Srch Exam'). The list appears as a
12-row subfile under the header row 'X    Number    Name        Date   -
Candidates' (row 8); columns: select mark (col 3), batch/Number (col 6,
pink), school/Name (col 17), exam date (col 30, blue, shown as  /  /),
examination (hidden column driving the 'Examination' header area) and
number of candidates (col 45, yellow).

---

### US-003 | Reload the Batch List with Cmd 02

**As a** school or head-office administration user,
**I want to** re-run the load without re-searching the exam,
**so that** the list always reflects the current data for my exam and
period.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given I have keyed a valid exam code and period, when I press Cmd 02
  (F2), then the batch list is cleared and reloaded for the current exam
  and period, and the screen validation sequence runs (because Cmd 02
  falls into the same path as Accept; with no rows marked, nothing is
  generated).
- Given my exam code or period fails validation, when I press Cmd 02,
  then the corresponding error is shown instead of a reload.

**Business Rules Covered:** BR-004 (on-demand load), BR-008/BR-009
(validation shared by all Accept-path keys) (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** the single generation screen. Cmd 02 (F2) is the DDS change
key mapped by the display file (CHANGE(02)); it is not named in the
on-screen legend, which documents only Cmd 01, 03, 06 and 07.

---

### US-004 | Mark Every Loaded Batch at Once

**As a** school or head-office administration user,
**I want to** mark all the batches currently in the list for generation,
**so that** I do not have to key an X on every row.

**Priority:** P1 -- Should Have | **Confidence:** High (with the caveat that the marking continues straight into generation, see Known Gaps)

#### Acceptance Criteria

- Given the batch list contains loaded rows, when I press Cmd 06 (F6),
  then every row currently loaded is marked X.
- Given I have pressed Cmd 06, then the same sequence as Cmd 07 Accept
  runs immediately: validation, then generation of every X-marked row
  (there is no review pause between marking and generating).
- Given validation fails after the marking, then the error is shown and
  all the rows remain marked X until I re-enter the screen cycle.

**Business Rules Covered:** BR-007 (Select All continues into the Accept
path) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen. Cmd 06 (F6) legend: row 24 col
2 'Cmd 06 = Select All'.

---

## Epic 3: View

---

### US-005 | Inspect a Batch's Detail

**As a** school or head-office administration user,
**I want to** view the detail of a batch before generating it,
**so that** I can confirm the batch content is what I expect.

**Priority:** P1 -- Should Have | **Confidence:** Low (the detail viewer SXM591 is not staged; its screen content is Unable to determine from source code)

#### Acceptance Criteria

- Given I key 'I' in the selection column of a row and press Cmd 07 (or
  Enter), then after the validation chain passes, that row's detail is
  displayed by the detail program SXM591 (invoked with the batch, the
  period, the exam code, the school and the candidate count).
- Given the detail has been shown, then the I mark on that row is cleared
  and the screen returns to the start of the loop; any other marked rows
  wait for the next Accept.
- Given a row with any selection value other than X, I or blank, then
  error 5 "Please key in X=SELECT and I=VIEW Detail only." is shown and
  the selection column is highlighted.

**Business Rules Covered:** BR-013 (selection values), BR-014 (I handled
one at a time, aborts the cycle) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen. "View Detail = 'I'" (legend row
24 col 42, pink): the I is keyed in the row's selection column (col 3),
not as a command key.

---

## Epic 4: Generate

---

### US-006 | Generate the Examiner/Royalty Detail for the Marked Batches

**As a** school or head-office administration user,
**I want to** generate the satellite examiner and royalty detail for the
batches I marked X,
**so that** the downstream examiner payment and royalty reports have their
data for the period.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the generation program SXM649 is not staged; exactly what it writes is Unable to determine from source code)

#### Acceptance Criteria

- Given I have marked one or more rows X and the validation chain passes,
  when I press Cmd 07 (Accept) or plain Enter, then each X-marked row is
  handed in batch order to the generation program SXM649 with the school
  identifier, school, examination, period and batch.
- Given all X-marked rows have been processed, then the batch list is
  reloaded with the same exam and period.
- Given the list has no rows, when I press Cmd 07 (or Enter), then error
  6 "No Records available for select, please check." is shown and nothing
  is generated.
- Given a row marked I is reached before the X rows, then the I row's
  detail view takes priority for that cycle and the X rows wait for the
  next Accept.
- Given no rows are marked X, then pressing Cmd 07 (or Enter) validates
  and reloads but generates nothing.

**Business Rules Covered:** BR-014 (generation sequence), BR-015 (empty
list rejected), BR-016 (the module itself writes no business file)
(Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen. "Cmd 07 = Accept" (legend row 24
col 62, red) and "Select with an 'X'" (legend row 24 col 23, blue). Note:
the generation path is also reached by plain Enter (see Known Gaps and
Business Risks, row on Accept gating).

---

## Epic 5: Exit

---

### US-007 | Return to the Menu

**As a** school or head-office administration user,
**I want to** leave the module at any time,
**so that** I can return to the menu without committing anything.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return, F1) at any time, then the module closes
  immediately.
- Given I leave the module, then no data is written by this module (all
  writing is delegated to SXM649 only when generation is actually run).

**Business Rules Covered:** BR-005 (Return ends the module), BR-016 (no
own writes) (Business Rules Wiki, section 4)

#### User Interface

**Screen:** the single generation screen. Cmd 01 (F1) legend: row 23 col 2
'Cmd 01 = Return'.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Generation engine not staged | SXM649 (the actual examiner/royalty writer), SXM591 (batch detail view) and SXM505 (exam search) are not in staging: what is written, their validations, number allocation and their screens cannot be documented. | US-002, US-005, US-006 |
| No Accept gating | Plain Enter, Cmd 02 and the unused Cmd 04 / Cmd 05 all reach the same generation path as Cmd 07; the 'Cmd 07 = Accept' legend is cosmetic. A casual Enter with X marks present generates data. | US-006, US-004, US-003 |
| Cmd 06 marks and generates in one step | Select All leaves no review pause; if validation then fails, every row is already marked X. | US-004 |
| List capacity and paging | The loader is not limited to the 12 visible rows and the scroll keys do not page the list; a large exam/period can show at most the first 12 rows, and the run-time behaviour beyond that is not safe to assume. | US-002, US-006 |
| Master-lookup indicator polarity | The exam-code master lookup is coded with the found/not-found blocks in the reverse of standard IBM i semantics (family-wide convention across ~20 staged programs). Which outcome production actually produces is Unable to determine from source code. | US-002 |
| Stale list after a cancelled search | Cancelling the search blanks the exam code but keeps the previously loaded rows visible; the screen then fails validation on the blank code before any generation. | US-002 |
| Business file layouts not staged | The batch, candidate, examiner, school, application and staging-table file definitions are not staged; field meanings are inferred from usage. | US-002, US-005, US-006 |

---

## Considerations for Modernisation

1. **Recover or rebuild SXM649, SXM591 and SXM505** so the end-to-end
   search / inspect / generate behaviour, including validation and the
   exact written files, is known and documented.
2. **Gate generation on the Cmd 07 command key** and add a confirmation
   step before generating many batches; make Cmd 06 mark-only.
3. **Add real paging (F11/F12) and a capacity guard** for the batch list,
   or move the load and generation to a batch engine with progress
   reporting.
4. **Document the reference data** (staging-table flag, schedule /
   application / examiner status codes, options-table year range) and the
   meaning of the selection marks in the operator guide.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM670CL_Gen_Satellite_ExaminerRoyalty_Dtl\SXM670FM.DSPF*
