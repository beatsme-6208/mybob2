# Generate Satellite Monthly Data

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Generate
Satellite Monthly Data module (SFC781CL/SFC781) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Generate Satellite Monthly Data (S684) |
| Primary Program | SFC781 (selection panel) |
| Controller | SFC781CL |
| Batch generation program | SFC751 (submitted via SBMJOB; shared with licensee twin S672) -- source not staged |
| Menu | Licensee/Satellite menu option S684 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Franchise (Satellite) monthly data generation |
| Primary Users | Franchise administration / satellite liaison users (SCH user group) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC781CL.CLP, SFC781.RPG, SFC781FM.DSPF (all staged) |

---

## Story Map Overview

The 9 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Requesting the monthly data generation | US-01, US-02 | Satellite id range and the two months |
| E2 -- Trustworthy input | US-03, US-04, US-05, US-06 | Validation, echoes, guards and defaults |
| E3 -- Trust and safety | US-07 | Authorization gate and per-id entitlement |
| E4 -- Dispatch and way out | US-08, US-09 | Batch submission and clean exit |

---

## Epic E1 -- Requesting the monthly data generation

### US-01 -- Generate the monthly data for a range of satellites and one month

**As a** franchise administration user,
**I want to** enter a Satellite Id From, a Satellite Id To, a Generate
Year/Month (yyyymm) and press F7 (Cmd 07= Accept),
**so that** the monthly data for every satellite in that range is generated
for that month by a background batch job.

**Acceptance criteria**

1. With all values valid, F7 closes the screen and the controller submits a
   batch job named SFC751 carrying the four values (from id, to id,
   generation month, item month) as text parameters.
2. The same accepted request can be run at most once per month per range --
   a second attempt is refused (US-05).
3. The actual data creation happens inside the batch program SFC751, which
   is not staged: which files it writes and whether it prints anything is
   "Unable to determine from source code.".
4. The job is submitted to the system default batch queue: the controller
   looks up a configured queue name (option 8228) but the submission itself
   does not use it (known gap, acknowledged).

### US-02 -- Name an Item month that is not after the Generation month

**As a** franchise administration user,
**I want to** enter a separate "For Item Year/Month" on the same screen,
**so that** the generated month can carry an item month for downstream
processing, without it ever being later than the month being generated.

**Acceptance criteria**

1. The Item Year/Month is mandatory: blank is refused with "Yr/Mth cannot be
   blank." and the Item field highlighted.
2. Item after Generation (e.g. generate 201506 with item 201507) is refused
   with "Item Yr/Mth cannot be > Generation Yr/Mth." and both month fields
   highlighted.
3. Item equal to Generation is accepted.
4. Both months must be real calendar months (e.g. month 13 is refused) and
   their years must lie inside the system-configured year range; violations
   are refused ("Year/Month must be in YYYYMM format." or the configured
   "Year MUST be within ... and ..." message) with the relevant field
   highlighted.

---

## Epic E2 -- Trustworthy input

### US-03 -- Get precise, field-pointing error messages

**As a** user of the screen,
**I want** each input mistake to produce its own red message on the screen
and highlight the offending field,
**so that** I can fix the exact problem instead of guessing.

**Acceptance criteria**

1. From id blank: "Satellite Id From must be entered." (From highlighted);
   To id blank: "Satellite Id To must be entered." (To highlighted).
2. An id I may not use: "You are not authorised to access this Id.Pls
   check."; an id that does not exist in the satellite master: "Satellite Id
   not valid Id." (both with the relevant id highlighted and its name field
   cleared).
3. To smaller than From: "Satellite Id To must >= Satellite Id To." (the
   stored text is a typo -- it says To twice; the check is To against From)
   with both id fields highlighted.
4. After any error the screen redraws keeping everything I typed; error
   messages and highlights clear on the next pass.
5. (Known gap, acknowledged) The "Run at Date/Time" messages in the message
   table are leftovers from an earlier design and can never be shown.

### US-04 -- Know that the satellite ids I typed are real (and which ones they are)

**As a** user,
**I want** the system to check both ids against the satellite master and
echo each outlet's name beside the id,
**so that** I never generate for a wrong or non-existent outlet.

**Acceptance criteria**

1. An id not in the satellite master is rejected with "Satellite Id not
   valid Id." and its name field is blank.
2. A valid id shows the 40-character outlet name beside the id on the next
   screen refresh (From name at row 7, To name at row 9).
3. A range (From..To) is supported -- no multi-select lists, no wildcards.

### US-05 -- Be stopped when the month is already done

**As a** user,
**I want** the system to check that the chosen month has not already been
processed or already had its records created for any satellite in my range,
**so that** I cannot accidentally double-generate a month.

**Acceptance criteria**

1. If any satellite in the From..To range already has processed monthly data
   for the Generation month, the screen refuses with "Satellite Yr/Mth data
   had already processed, please check !" (Generate month highlighted).
2. If any satellite in the range already has royalty detail records for the
   Generation month carrying my Item month, the screen refuses with
   "Records for the Year/Month had been created, pls check !".
3. Both checks run on every key press that gets that far, not only on F7, so
   I see the problem before I accept.

### US-06 -- Get sensible defaults without typing

**As a** user,
**I want** the screen to arrive pre-filled: the month to generate, and my
whole authorized satellite range,
**so that** the normal monthly run takes seconds.

**Acceptance criteria**

1. The Generate Year/Month arrives as the current month -- or the next
   month when today is on or after the school's TeacherPayroll/Royalty
   Processing Day (configured in the school master), so that after the
   processing day the screen already points at the month just completed.
2. If the processing day is not configured for the current month, the screen
   shows "TeacherPayroll/Royalty Processing Day not being set up !" and only
   F1 can leave (known gap, acknowledged).
3. When my user profile has an internal user number, Satellite Id From and
   To arrive as the first and last satellite id in my authorized list, with
   both names echoed; I can still overtype either id.
4. (Known gap, acknowledged) Future months are now allowed on purpose (the
   former "must not be FUTURE month" rule was switched off in June 2017);
   only the configured year range still limits how far ahead I may go.

---

## Epic E3 -- Trust and safety

### US-07 -- Only authorized users may generate, and only their satellites

**As a** security administrator,
**I want** the controller to verify the signed-on user against the school
user authorization data before the screen appears, and the panel to refuse
satellite ids outside the user's authorized list,
**so that** franchise data cannot be generated by unauthorized staff or for
outlets outside their remit.

**Acceptance criteria**

1. The controller calls the standard gate SGM580 with user group 'SCH',
   minimum access level 1 and program name 'SFC781' (exact match with the
   called program -- no cross-naming).
2. If the gate does not return cancel code 'OK', the controller ends -- no
   screen, no batch job, no further processing.
3. Both the From and the To id must exist in the user's satellite
   entitlement list (SFRUAL); otherwise "You are not authorised to access
   this Id.Pls check." is shown and no job can be submitted.
4. (Known gap, acknowledged) Only the two range endpoints are checked
   against the entitlement list; ids strictly between From and To are not
   individually re-checked.

---

## Epic E4 -- Dispatch and way out

### US-08 -- Have the heavy work run as a background job

**As a** user,
**I want** F7 to submit the generation as a detached batch job and return
my terminal to me,
**so that** a long monthly generation does not lock my session.

**Acceptance criteria**

1. F7 with a fully valid screen returns control to the controller, which
   submits the batch job (job name SFC751, command: call SFC751 with the
   four text values) and then announces the job through MSGJOBQ('SFC751');
   the interactive program ends immediately afterwards.
2. No print override is set by this controller; any printing the batch does
   is governed by SFC751 itself (not staged -- "Unable to determine from
   source code.").
3. The interactive screen gives no success/failure confirmation of the
   batch; the outcome is only observable through the job queue mechanism and
   spool files.

### US-09 -- Leave without submitting anything (F1)

**As a** user,
**I want** F1 (screen legend "Cmd 01= Return") to close the screen
immediately,
**so that** I can abandon a mistaken request without producing output or
jobs.

**Acceptance criteria**

1. F1 exits at once -- even if the current screen contents are invalid; the
   controller ends without submitting any job.
2. Plain Enter and other unprogrammed keys never submit: they re-validate
   the screen and redraw it (only CF01/CF07 are enabled on the format, so
   F1 and F7 are the only function keys with meaning).

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-04, BR-15, BR-16 | SFC781.RPG lines 123-323; SFC781CL.CLP lines 45-70 |
| US-02 | BR-09, BR-11, BR-12 | SFC781.RPG lines 186-278 |
| US-03 | BR-06..BR-08, BR-18 | SFC781.RPG lines 133-184, 124-125; SFC781FM.DSPF lines 39-80 |
| US-04 | BR-06, BR-07 | SFC781.RPG lines 133-177; SFC781FM.DSPF lines 63, 69 |
| US-05 | BR-13, BR-14 | SFC781.RPG lines 284-316 |
| US-06 | BR-02, BR-03, BR-10 | SFC781.RPG lines 62-120, 226-230 |
| US-07 | BR-01, BR-06, BR-07 | SFC781CL.CLP lines 7, 13, 37-40; SFC781.RPG lines 139-167 |
| US-08 | BR-16 | SFC781CL.CLP lines 48-70 |
| US-09 | BR-05, BR-15 | SFC781.RPG lines 127-130, 318-320; SFC781CL.CLP line 48 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC781CL_Generate_Satellite_Monthly_Data*
