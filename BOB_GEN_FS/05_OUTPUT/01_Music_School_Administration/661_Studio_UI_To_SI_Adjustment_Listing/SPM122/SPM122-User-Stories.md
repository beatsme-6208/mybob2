# Studio UI To SI Adjustment Listing

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Studio UI To
SI Adjustment Listing module (SPM122CL/SPM122) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story is considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Studio UI To SI Adjustment Listing (S661) |
| Primary Program | SPM122 (selection panel) |
| Controller | SPM122CL |
| Batch report job | SPM123JQ (job name SDO_UICI) -- source not staged |
| Menu | Studio/finance menu option S661 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Studio income / revenue-category adjustment |
| Primary Users | Finance and school administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM122CL.CLP, SPM122.RPG, SPM122FM.DSPF (staged); SST632.RPG (shared picker, staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Requesting the adjustment listings | US-01, US-02 | Month and report choice |
| E2 -- School scope | US-03 | One, many, or all authorised schools |
| E3 -- Scheduling | US-04 | Run now or book the batch job |
| E4 -- Trust and safety | US-05, US-06 | Authority boundaries and clean cancel |

---

## Epic E1 -- Requesting the adjustment listings

### US-01 -- Request the monthly studio adjustment listing

**As a** finance user,
**I want to** enter the report month (YYYYMM) for the studio UI-to-SI
adjustment,
**so that** the listing covers exactly the month I am reconciling.

**Acceptance criteria**

1. The month is required; leaving it blank is rejected with
   "Report month must not be blank !".
2. A month that is not a real year/month combination is rejected
   ("Report month must be in YYYYMM format." or the date utility's message).
3. A month later than the current system month is rejected
   ("Report month must be <= system month.").

### US-02 -- Choose which reports the job produces

**As a** finance user,
**I want to** tick Report 1 (Details by School, Student/Payer#), Report 2
(Summary By School), or both,
**so that** the batch job produces exactly the output I need.

**Acceptance criteria**

1. Ticking neither report is rejected with "At least one report must be
   selected.".
2. The ticked flags are passed to the submitted batch job unchanged.
3. (Known gap, acknowledged) Values other than 'X' are not rejected at the
   panel -- the "Please use 'X' only" message is never triggered; any
   non-blank character reaches the batch job.

---

## Epic E2 -- School scope

### US-03 -- Decide which schools the listing covers

**As a** school administration user,
**I want to** leave the school blank (all schools I am authorised for), enter
one school number, or press F2 to pick several schools,
**so that** the listing scope matches my task and my entitlement.

**Acceptance criteria**

1. Blank school: the screen shows "(Blank = all authorised schools)" and the
   job runs with the all-schools mode flag ('N').
2. An entered school number must be one of my schools (school-list check) --
   otherwise "School selected does not exist." is shown.
3. An entered school must also pass the authority check -- otherwise "You are
   not authorised to access this school." is shown.
4. F2 opens the multi-school picker; only schools I pass the authority check
   for can be selected; after a selection the school field is locked and
   shows "Multi-selected".
5. The schools chosen in single or multi mode are recorded in the run's
   pending-job work member that the batch job will read.

---

## Epic E3 -- Scheduling

### US-04 -- Run now or book the job for later

**As a** finance user,
**I want to** either run the job immediately or give a Run at Date and Run at
Time,
**so that** heavy listings run after hours without me staying at the screen.

**Acceptance criteria**

1. Both schedule fields blank: the job is submitted to the configured job
   queue immediately after acceptance.
2. A date must be a valid calendar date not earlier than today (today is
   allowed); violations show the date message.
3. If a date is given, a time is also required
   ("Run at Time can only be 0 if the Run at Date is blank.").
4. The time must be a real clock time; on today's date it may not be earlier
   than the current time.
5. A valid schedule submits the job with that date and time
   (SCDDATE/SCDTIME); the screen confirms via the job-queue message for job
   SDO_UICI either way.

---

## Epic E4 -- Trust and safety

### US-05 -- Stay inside my school authority

**As a** school administration user,
**I want** every school I choose -- singly or in the picker -- to be checked
against my authority,
**so that** I cannot obtain financial listings for schools I do not manage.

**Acceptance criteria**

1. Single school: both the school-list membership and the authority check
   must pass (BR-06 of the wiki).
2. Multi-school picker: candidate schools I am not authorised for are not
   selectable.
3. (Known gap, acknowledged) In all-schools mode the panel performs no
   per-school check; the filtering duty passes to the batch job
   (source not staged -- unprovable from code here).
4. (Known gap, acknowledged) The controller makes no entry-level security
   call; only menu presentation and object authority guard the panel.

### US-06 -- Cancel cleanly

**As a** finance user,
**I want** F1 (Return) to abandon my request without trace,
**so that** mistakes do not leave half-ready jobs or work-file clutter.

**Acceptance criteria**

1. Cancel returns a 'KA' code; the controller deletes the freshly created
   work member (ZAPMBR) and submits nothing.
2. Accepted runs leave their work member for the batch job (cleanup is the
   batch job's job).

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-07 | SPM122.RPG lines 79-122 |
| US-02 | BR-08 | SPM122.RPG lines 124-129; ERR list lines 355-366 |
| US-03 | BR-05, BR-06, BR-11 | SPM122.RPG lines 58-71, 277-308, 256-273; SST632.RPG |
| US-04 | BR-09, BR-10, BR-03 | SPM122.RPG lines 131-238; SPM122CL.CLP lines 44-68 |
| US-05 | BR-06, BR-04 | SPM122.RPG CHKSTR; SST632 SGM527 calls |
| US-06 | BR-12, BR-01, BR-15 | SPM122.RPG lines 50-53; SPM122CL.CLP lines 31-40, 70 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SPM122CL_Studio_UI_To_SI_Adjustment_Listing*