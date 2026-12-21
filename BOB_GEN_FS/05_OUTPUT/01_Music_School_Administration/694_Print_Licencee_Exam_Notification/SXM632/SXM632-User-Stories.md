# Print Licencee Exam Notification

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print
Licencee Exam Notification module (SXM632CL/SXM632) from the point of view
of the people who use it. Stories are written in plain business language and
grouped by theme so that business stakeholders, product owners and testers
can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must
be true for the story to be considered complete.

Three boundaries matter when reading the criteria:

1. The module is a **print selector, not a printer**. It collects the exam,
   the period, the studio and the row selections, and hands every selected
   row to the partner print program SXM634CL on F7. The source of SXM634CL
   is not staged, so criteria about the notification layout stop at the
   call ("Unable to determine from source code.").
2. The module writes **no business record**; it never changes a schedule
   or a candidate status itself. Any status or audit work happens inside
   SXM634CL or SXM635, which are not staged.
3. Only exams of the **lower-grade family** (category LG, LP or AT) can be
   processed here; the panel rejects every other exam outright.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print Licencee Exam Notification (S694) |
| Primary Program | SXM632 (selection/print-dispatch panel, 447 source lines) |
| Controller | SXM632CL (39 source lines) |
| Display File | SXM632FMCF (referenced by the program, not staged); staged base SXM632FM.DSPF (3 record formats SCRN1/SCRN2/SCRN3, 120 source lines) |
| Called print program | SXM634CL (per selected row on F7) -- source not staged |
| Called detail program | SXM635 (per row marked I) -- source not staged |
| Batch job | none -- everything runs in the interactive job (no SBMJOB, no MSGJOBQ) |
| Menu | S694 Print Licencee Exam Notification |
| Business Area | Music School Administration -- licensee lower-grade examination notifications |
| Primary Users | Exam administration staff with school-user group SCH and access level 1 or higher |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM632CL.CLP, SXM632.RPG, SXM632FM.DSPF (staged); SGM580, DATE10, DAT507, SGM525, DAT506 (staged references); MENUCTL, SGMEXML1, SXMECA, SXMSDHL2, SXMSDD, SFCMST, OPTIONX (files referenced, no DDS staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Getting to the panel safely | US-01, US-02 | Authorized entry, a screen I can trust |
| E2 -- Preparing the notification run | US-03, US-04, US-05 | Pick the exam, search for it, mark the rows |
| E3 -- Running the print and closing | US-06, US-07 | Clear rejections, F7 print and exit |

---

## Epic E1 -- Getting to the panel safely

### US-01 -- Only authorized exam administrators can open the panel

**As a** exam administrator,
**I want to** be checked against my school-user rights before the print
panel appears,
**so that** nobody without notification-printing authority can reach it.

**Acceptance criteria**

1. Before the screen is shown, the controller performs the standard
   school-user check (SGM580) for user group SCH, minimum access level 1,
   program name SXM632 (BR-01).
2. If the check returns anything other than OK, the program ends
   immediately and the screen is never displayed (BR-01).
3. The whole run, including every print call, happens in my own interactive
   job -- no background job is started (BR-02).

### US-02 -- The panel shows reliable context before I start typing

**As a** exam administrator,
**I want to** see the standard programme captions and today's date and time
at the top of the panel,
**so that** I am working in the right programme and I know the current date
while I key the exam period.

**Acceptance criteria**

1. The top and bottom caption lines come from the central menu control file
   (MENUCTL, record 1) -- the same captions used across the examination
   menus (BR-03).
2. The system date (with century) is shown on line 1 and the system time on
   line 2 of the screen (BR-04).
3. If the menu control record is missing, the captions show blank and the
   panel still opens -- the missing record does not stop the session
   (BR-03; source-observable behaviour, no miss handler exists).
4. The screen is titled "Licencee Lower Grade Exam Notification" and tells
   me the selection codes: Select Record = X, View Detail = I (staged DSPF
   lines 58-59, 110-114).

---

## Epic E2 -- Preparing the notification run

### US-03 -- I pick the exam, the period and the studio and see the matching sessions

**As a** exam administrator,
**I want to** key the examination code, the examination period (YYYYMM) and
the studio number, and immediately see the matching examination schedule
rows,
**so that** I know exactly which notifications are available for the
session I am preparing.

**Acceptance criteria**

1. The screen offers: Examination Code with its description (line 4, shown
   in pink), Examination Period in YYYYMM form (line 5, hint "( YYYYMM )")
   and Studio # (line 6, added 14/6/19) (BR-05, BR-08, BR-09).
2. Keying or changing the exam code, period or studio reloads the list and
   clears all my row marks and reporting-time entries; the list shows up
   to 11 rows per page, and the rollup key advances to the next page while
   more sessions remain (BR-16).
3. Each row shows: the selection flag, the schedule batch number, the exam
   date in D/M/YYYY form, the centre name, the candidate count and the
   reporting time in minutes (BR-10).
4. Only schedule sessions that are in listed status (S), whose year-month
   equals the keyed period, and whose centre is a known centre are listed;
   the candidate count counts only candidates in listed status (S)
   (BR-10).
5. Only lower-grade exams pass: a keyed exam whose category is not one of
   LG, LP or AT is rejected with "Printing is only allowed for Yamaha
   Lower Grade Examination!" (BR-07).
6. The exam period is checked as a valid calendar month and as a year
   within the system option year range before any rows are processed
   (BR-08).
7. The studio number must be keyed before anything can be accepted
   (BR-09).

### US-04 -- I can search for the exam code I do not remember

**As a** exam administrator,
**I want to** use Cmd 02 to search the examination code,
**so that** I can find an exam by its name or other attribute and let the
panel fill the code in for me.

**Acceptance criteria**

1. Cmd 02 (F2) opens the exam code search; if the search returns a code,
   the panel loads the exam name (shown in pink) and rebuilds the schedule
   list for that exam before returning to the screen (BR-06).
2. If the search returns nothing, the code and the name are cleared and the
   panel is re-issued without validation (BR-06).
3. What the search lets me find by (name, partial code, etc.) is determined
   by the search program SXM505, whose source is not staged -- "Unable to
   determine from source code."

### US-05 -- I mark exactly the rows to print, and I can inspect a row before printing

**As a** exam administrator,
**I want to** mark rows X to select them for printing, mark a row I to view
its detail, and use Cmd 06 to select every row in one action,
**so that** I control precisely what is printed and I can check any
session before it goes to the printer.

**Acceptance criteria**

1. Each row accepts only X (select), I (view detail) or blank; any other
   character is rejected with "Please key in X=SELECT and I=VIEW Detail
   only !" and the row highlighted (BR-11).
2. Every row that carries a selection needs a reporting time of at least 1
   and at most 60 minutes; violations are rejected with the row's time
   field highlighted (BR-12).
3. Cmd 06 (F6) marks every row with a non-zero batch number as X and then
   continues into the normal validation -- it never bypasses the checks
   (BR-13).
4. A row marked I is handed to the detail program SXM635 with the row's
   batch number, its reporting time and the studio number; afterwards the
   row's flag is cleared and the screen is re-issued. What the detail
   screen shows is "Unable to determine from source code." (SXM635 not
   staged) (BR-14).
5. Nothing I do on the panel changes any schedule or candidate data in the
   database -- the only marks stored anywhere are my X/I selections on the
   screen (BR-18).

---

## Epic E3 -- Running the print and closing

### US-06 -- I get a precise rejection with the offending field highlighted

**As a** exam administrator,
**I want to** get one specific message in the red line with the exact field
highlighted whenever something is wrong,
**so that** I correct the right field and re-issue without re-keying the
whole panel.

**Acceptance criteria**

1. Header rejections, in check order: exam code not keyed (error 01), exam
   code does not exist (02), exam not in the lower-grade family (08), exam
   period not keyed (03), exam period not a valid month (04), period year
   outside the allowed range (the year-range utility's own message), studio
   not keyed (11) -- each highlights its own field (BR-05 to BR-09, BR-17).
2. Row rejections: invalid selection code (05), reporting time blank (09),
   reporting time longer than 60 minutes (10) -- each highlights the
   offending row field and parks the cursor on that row (BR-11 to BR-12).
3. My keyed data is preserved on every rejection; I re-issue with Enter and
   continue from where I stopped (BR-17).
4. No stale highlight survives: before every screen issue the highlights
   are cleared and the error line blanked (BR-17).

### US-07 -- I press F7, the selected notifications are printed, and the run ends

**As a** exam administrator,
**I want to** press Cmd 07 (F7) to print every selected notification and
have the program end when it is done,
**so that** a print run is a deliberate, closed action.

**Acceptance criteria**

1. On F7, the program walks the subfile once and calls the print program
   SXM634CL once per row marked X, in row order, passing the row's batch
   number, its reporting time and the studio number (BR-15).
2. The calls are synchronous and happen in my own job -- I see the print
   activity as it occurs (BR-15, BR-02).
3. After the walk the program ends unconditionally, whether or not any row
   was selected; there is no on-screen confirmation that printing
   completed, and no result of a print call is inspected (BR-15).
4. What SXM634CL prints and whether it updates any status is "Unable to
   determine from source code." (source not staged).

---

## Traceability

| Story | Business Rules (BR) | Source evidence |
|---|---|---|
| US-01 | BR-01, BR-02 | SXM632CL.CLP lines 9, 16, 26-29, 37; no SBMJOB in CLP |
| US-02 | BR-03, BR-04 | SXM632.RPG lines 59-72; SXM632FM.DSPF lines 53, 56-65, 106, 110-114 |
| US-03 | BR-05 to BR-10, BR-16 | SXM632.RPG lines 100-226, 346-426; SXM632FM.DSPF lines 20-50, 95-100 |
| US-04 | BR-06 | SXM632.RPG lines 95-115 |
| US-05 | BR-11 to BR-14, BR-18 | SXM632.RPG lines 120-136, 261-304, 313-341 |
| US-06 | BR-17 (with BR-05 to BR-12) | SXM632.RPG lines 83-84, 138-289, 433-443 |
| US-07 | BR-15, BR-02 | SXM632.RPG lines 313-341 |
