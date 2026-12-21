# Generate Licensee Monthly Data

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Generate
Licensee Monthly Data module (SFC752CL / SFC752) from the point of view of the
people who use it. Stories are written in plain business language and grouped
by theme so that business stakeholders, product owners and testers can review
them without understanding the underlying AS/400 system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria state what must be true
for the story to be considered complete. Where a criterion describes behaviour
that is a defect or an acknowledged gap, it is labelled as such.

---

## Metadata

| Field | Value |
|---|---|
| Module | Generate Licensee Monthly Data (S672) |
| Primary Program | SFC752 (selection panel) |
| Controller | SFC752CL |
| Batch job started | SFC751 (job name SFC751) -- source not staged |
| Menu | Licensee/satellite (franchisor) menu option S672 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Licensee/satellite monthly payroll and royalty data |
| Primary Users | Franchisor (head office) operations users; licensee/satellite administrators |
| Authorization | SGM580 (group 'SCH', min level 1, PRGNM 'SFC752') + SFRUAL licensee access list |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC752CL.CLP, SFC752.RPG, SFC752FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Starting the monthly generation | US-01, US-02 | Kick off the job for the right block of licensees |
| E2 -- Scope and entitlement | US-03, US-04 | Only my licensees, and the boundary of that rule |
| E3 -- Right month, once only | US-05, US-06 | Month default and double-run protection |
| E4 -- Control and feedback | US-07 | Accept deliberately, cancel cleanly, know it started |

---

## Epic E1 -- Starting the monthly generation

### US-01 -- Start the monthly data generation for a block of licensees

**As a** franchisor operations user,
**I want to** enter a "Licensee/Satellite Id From", a "Licensee/Satellite Id To"
and a "Generate Year/Month" (yyyymm) and press F7,
**so that** the monthly licensee payroll and royalty data for that block of
licensees is produced by the batch job without me touching data directly.

**Acceptance criteria**

1. With a valid, authorised, not-yet-processed selection, F7 releases one batch
   job named SFC751 carrying: id from, id to, an "actual" year/month and the
   generate year/month.
2. The panel itself produces no data and writes no records; the generation is
   done by the batch job (what that job builds is "Unable to determine from
   source code." -- SFC751 is not staged).
3. The job starts immediately: this panel offers no "run later" facility
   (no schedule fields exist on the screen).
4. The two ids are 1-999 whole numbers; the month is a 6-digit yyyymm.

### US-02 -- See clearly what I am about to run for

**As a** franchisor operations user,
**I want to** see the licensee name next to each id I type, plus the application
date and the system clock on the screen,
**so that** I can confirm the scope before a batch job is released.

**Acceptance criteria**

1. When a valid id is entered, its 40-character description from the licensee
   master appears beside the field; an id that is not on the master shows
   "Licensee/Satellite Id not valid Id." and the description stays blank.
2. The date shown is the application date including the century, in DD/MM/YYYY
   form, and is display-only; the time is the clock.
3. The header and the control line come from the shared menu-control table, so
   the screen identifies the system it belongs to.
4. Any rejected entry is explained on one red error line and the cursor is
   placed back on the field at fault.

---

## Epic E2 -- Scope and entitlement

### US-03 -- Have the range default to exactly the licensees I am responsible for

**As a** franchisor operations user,
**I want to** open the panel and find the id range already filled in with the
lowest and highest licensee ids my user is registered for,
**so that** the normal case -- "run my whole book of licensees" -- needs no
typing and cannot accidentally reach outside my area.

**Acceptance criteria**

1. The range is taken from the licensee access list maintained against my user
   number: From = my lowest id, To = my highest id, both descriptions shown.
2. If my user number is 0 (not passed by the authorisation step) no range is
   offered and I must type both ids.
3. Whatever I leave in the fields is re-checked on acceptance: required,
   entitled, valid on the master.

### US-04 -- Be held inside my licensee entitlement

**As a** internal auditor,
**I want to** be sure that an operator cannot generate monthly data for
licensees they are not registered for,
**so that** franchisor financial data stays within the responsible team.

**Acceptance criteria**

1. Both typed ids must exist in the operator's access list -- otherwise "You
   are not authorised to access this Id.Pls check." is shown (BR-09).
2. Both ids must exist on the licensee master -- otherwise "Licensee/Satellite
   Id not valid Id." is shown.
3. Id To must not be lower than Id From -- otherwise the range message is shown
   and both fields are highlighted.
4. (Known gap, acknowledged) Only the two endpoints are entitlement-checked. A
   registered user for ids 100 and 300 may submit 100-300, which includes ids
   they are not registered for; whether the batch job re-checks each id is
   "Unable to determine from source code."
5. (Known gap, acknowledged) An operator with no access-list rows at all can
   reach the panel but can never pass validation -- the diagnostic they get is
   the "not authorised" message, not "you have no licensee access set up".

---

## Epic E3 -- Right month, once only

### US-05 -- Be offered the month that fits where we are in the cycle

**As a** franchisor operations user,
**I want to** have the Generate Year/Month field default according to the
teacher-payroll/royalty processing day of the current month,
**so that** before the cut-off I am generating the current month and from the
cut-off onwards I am generating the following month.

**Acceptance criteria**

1. The default is the current month (yyyyMM) while today's day number is before
   the payroll processing day held for the current month.
2. On or after that day the default rolls forward one month, and from December
   into January of the next year.
3. If no processing day has been set up for the current month, I am told
   "TeacherPayroll/Royalty Processing Day not being set up !" but I can still
   continue by entering a month myself.
4. I can always overtype the default with any valid past or current month.
5. (Known defect, acknowledged) From the processing day onwards the offered
   default is next month, and the panel then refuses any month later than the
   current month -- so the default it offers can never be accepted and has to
   be corrected by hand every time.

### US-06 -- Never produce the same month twice

**As a** finance controller,
**I want to** have the system refuse a request when monthly data has already
been generated for the month -- for any licensee inside the requested range,
**so that** payroll and royalty figures are never double-generated and
reprocessed by mistake.

**Acceptance criteria**

1. If the licensee year/month register already contains a licensee inside the
   range for that month, the request is refused with "Licensee Yr/Mth data had
   already processed, please check !".
2. If the generated monthly detail file already contains a licensee inside the
   range for that month, the request is refused with "Records for the
   Year/Month had been created, pls check !".
3. The month itself must be real (a genuine year/month combination), inside the
   system's permitted year range, and not later than the current month.
4. (Known limitation, acknowledged) The check is all-or-nothing: one processed
   licensee inside the range blocks the whole range, with no "process only the
   remaining ids" option -- the operator must split the range manually.

---

## Epic E4 -- Control and feedback

### US-07 -- Accept deliberately, cancel cleanly, and know it started

**As a** franchisor operations user,
**I want to** release the job only when I press F7 (Cmd 07 = Accept), leave with
F1 (Cmd 01 = Return) without starting anything, and see a confirmation naming
the job,
**so that** a stray Enter never launches a monthly run and I always know the
outcome of my action.

**Acceptance criteria**

1. Only two keys exist: F1 (Cmd 01) = Return, F7 (Cmd 07) = Accept. Enter
   re-validates the data but, when everything is valid, simply redisplays the
   screen and starts nothing.
2. F1 ends the run; nothing is submitted and nothing needs to be undone (the
   panel writes no records).
3. After a successful F7 the controller shows the standard "job submitted"
   confirmation naming job SFC751 (the exact wording comes from the shared
   MSGJOBQ utility; its source is not staged -- "Unable to determine from
   source code.").
4. If the authorisation step rejects me, the run ends before the panel is even
   shown; the message I see belongs to the shared authorisation program.
5. (Known gap, acknowledged) The controller reads the configured job-queue
   option (8228) but does not use it, so the job actually lands on the job
   queue of the interactive session rather than the configured batch queue.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-03, BR-04, BR-06 | SFC752.RPG line 267; SFC752CL.CLP lines 46-47, 68-69 |
| US-02 | BR-08, BR-16, BR-17 | SFC752.RPG lines 114-117, 142-149, 55, 67-68, 122-123; SFC752FM.DSPF lines 20-41, 62, 67 |
| US-03 | BR-02, BR-07 | SFC752.RPG lines 99-118; SFC752CL.CLP lines 39-40, 46-47 |
| US-04 | BR-01, BR-09, BR-10(range) | SGM580 call SFC752CL.CLP lines 38-41; SFC752.RPG lines 131-180 |
| US-05 | BR-10, BR-11, BR-12 | SFC752.RPG lines 67-97, 81-87, 182-226 |
| US-06 | BR-12, BR-13 | SFC752.RPG lines 182-226, 230-247, 249-263 |
| US-07 | BR-04, BR-05, BR-14, BR-15, BR-18, BR-19 | SFC752.RPG lines 125-128, 265-267; SFC752CL.CLP lines 49, 53-58, 68-71; SFC752FM.DSPF lines 15-16, 39-40, 56 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC752CL_Generate_Licensee_Monthly_Data*
