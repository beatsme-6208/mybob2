# Licensee/Satellite Tch Pay Summary

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Tch Pay Summary module (SFC760CL/SFC760) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners, and
testers can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story is considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Tch Pay Summary (S679) |
| Primary Program | SFC760 (selection screen) |
| Controller | SFC760CL |
| Batch report job | SFC758JQ -- source not staged |
| Menu | Music School Administration option S679 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Licensee/Satellite teacher commission reporting |
| Primary Users | Licensee/franchise administration and finance users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC760CL.CLP, SFC760.RPG, SFC760FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Accessing the module | US-01 | Authorised entry and screen context |
| E2 -- Scoping the report | US-02, US-03, US-04 | Licensee range and payroll month |
| E3 -- Requesting the print | US-05 | Immediate batch submission and confirmation |
| E4 -- Clean exit | US-06 | Return without side effects |

---

## Epic E1 -- Accessing the module

### US-01 -- Open the Pay Summary Request Screen

**As a** licensee/franchise administration user,
**I want to** open the Licensee/Satellite Teacher Pay Summary request screen
and see today's date and the system caption,
**so that** I know I am in the right tool before I scope a print run.

**Acceptance criteria**

1. Only an authorised school user (SGM580: user group 'SCH', minimum level 1,
   program 'SFC760') reaches the screen; a rejected user's run ends before the
   screen is shown, with no message raised by this module's own controller.
2. The screen shows the caption line and footer from the shared menu-control
   record, the current date with century (dd/mm/yyyy) in the header, and the
   title "Licensee/Satellite Teacher Pay Summary".
3. (Known gap, acknowledged) The 'Time.' header area is defined on the screen
   but never filled by the program -- it shows blank.
4. The legend lists Cmd 01 = Return and Cmd 07 = Accept Print only.

---

## Epic E2 -- Scoping the report

### US-02 -- Start From the Licensees I Am Allocated

**As a** licensee/franchise administration user,
**I want to** the Id From and Id To fields to be pre-filled with the first and
last licensee/satellite IDs allocated to me, with their descriptions shown,
**so that** I can print my whole book of licensees with a single accept, or
narrow from a known starting point.

**Acceptance criteria**

1. On entry the user's allocation rows (SFRUAL) are scanned: the first
   allocated ID becomes Id From, the last becomes Id To.
2. The licensee master description (SFFRDS in SFCMST) is shown beside each
   entered ID.
3. A user with no allocations gets both fields blank and must type them.
4. With a zero internal user number no scan happens (both fields start blank).

### US-03 -- Enter a Valid Licensee/Satellite Id Range

**As a** licensee/franchise administration user,
**I want to** every accept to check that both ends of my ID range exist, are
allocated to me and are in the right order,
**so that** the print job never runs on a meaningless or unauthorised range.

**Acceptance criteria**

1. Id From blank is rejected and locks the field (message item 05; its wording
   is not defined in the staged source -- "Unable to determine from source
   code.").
2. Id To blank is rejected and locks the field (message item 06, same text
   gap).
3. An ID not allocated to me is rejected (message item 08, same text gap) via
   the allocation file SFRUAL.
4. An ID absent from the licensee master is rejected (message item 07, same
   text gap) and its description is blanked.
5. Id To lower than Id From is rejected (message item 09, same text gap) and
   both fields are locked; Id From equal to Id To is allowed.
6. (Known gap, acknowledged) IDs strictly between the two endpoints are not
   checked against my allocations by this screen -- the range is passed to the
   batch job as typed.

### US-04 -- Specify the Teacher Payroll Month

**As a** licensee/franchise administration user,
**I want to** enter the teacher payroll year/month (YYYYMM) that the summary
should cover,
**so that** the listing reports exactly one payroll period.

**Acceptance criteria**

1. A blank month is rejected with "Printing Year / Month must not be blank !".
2. A month that does not form a real calendar date (built as YYYYMMDD with day
   01) is rejected with "Year/Month must be in YYYYMM format."
3. A month outside the allowed year range is rejected with the shared
   year-range utility's own message text.
4. On any of these the year/month field is locked for re-entry.

---

## Epic E3 -- Requesting the print

### US-05 -- Accept and Have the Print Job Submitted

**As a** licensee/franchise administration user,
**I want to** press Cmd 07 (Accept Print) and have the batch summary job
submitted at once with a confirmation,
**so that** the licensee teacher-commission summary lands on my print queue
without further steps.

**Acceptance criteria**

1. Accept with a clean validation returns code 'KG' to the controller.
2. The controller reads the print job queue name from system option 8228 and
   submits the job SFC758JQ on that queue, carrying: internal user number, Id
   From, Id To, payroll year/month (character form).
3. The submission is always immediate -- the screen collects no run-at date or
   time and the SBMJOB carries no schedule attributes.
4. A job-queued confirmation (MSGJOBQ) is shown for job SFC758JQ.
5. (Known gap, acknowledged) The report content, layout and any further
   filtering are done by SFC758JQ, whose source is not staged -- "Unable to
   determine from source code."

---

## Epic E4 -- Clean exit

### US-06 -- Leave Without Requesting Anything

**As a** licensee/franchise administration user,
**I want to** press Cmd 01 (Return) at any point,
**so that** I leave the module without a print job being submitted.

**Acceptance criteria**

1. Cmd 01 (F1) returns code 'KA' and the controller ends immediately: no
   option lookup, no job submission, no confirmation message.
2. The module writes nothing to any file, so cancel leaves no residue.
3. (Known gap, acknowledged) Cmd 02 (F2) is enabled in the display file but
   has no legend and no handler; it only triggers a validation pass and a
   re-display. Its intended purpose is "Unable to determine from source code."

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-01 | SFC760CL.CLP lines 40-43; SFC760.RPG lines 55-57, 76-86, 113; SFC760FM.DSPF lines 12-36 |
| US-02 | BR-02 | SFC760.RPG lines 90-109; SFC760FM.DSPF lines 37-48 |
| US-03 | BR-03, BR-04, BR-05, BR-06, BR-07 | SFC760.RPG lines 47-53, 125-173 |
| US-04 | BR-08, BR-09, BR-10 | SFC760.RPG lines 182-220; ERR items 01-02 lines 233-234 |
| US-05 | BR-11, BR-12, BR-13 | SFC760.RPG lines 222-224; SFC760CL.CLP lines 56-71 |
| US-06 | BR-14, BR-15 | SFC760.RPG lines 119-122, 222; SFC760CL.CLP line 52; SFC760FM.DSPF lines 9-11, 30-33 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC760CL_LicenseeSatellite_Tch_Pay_Summary*
