# Teacher Schedule Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki documents the business rules governing the **Teacher Schedule
Listing** module (module S343, program STC619 / controller STC619CL). The module lets a
school user select the report month, the schools (single, multi-selected, or all) and,
optionally, a specific teacher, and then print the active teachers' teaching schedule for
that month -- either immediately or scheduled for a later date and time. The school
selection is written to a private work-file member that the background batch job
(program STC618JQ) later reads.

All statements are traceable to the staged source files:

- `STC619CL.CLP` -- CL controller
- `STC619.RPG` -- selection screen program (426 lines; includes the 02/03/2012 change set
  "02032" by Janice Tay, which is present but commented out)
- `STC619FM.DSPF` -- display file (record format SCRN1)

Where the source cannot prove a behaviour, this document states "Unable to determine from
source code."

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

The Teacher Schedule Listing prints the teaching schedules of active teachers for a given
report month (year + month). The user controls:

- Report month: the month whose schedules are listed (required).
- Schools: a single school code, a multi-selection of schools (via a separate selection
  screen), or blank for all schools.
- Teacher: optional; a specific teacher can be found by name, restricting the listing to
  that teacher; blank for all teachers in the selected schools.

The interactive program (STC619) validates the input and, on accept, writes the selected
schools into a temporary work file (a private member of the WRKDLC work file). The
controller (STC619CL) submits a background job calling **STC618JQ** with the report
month, the teacher number, and the work-file member name; the job can run immediately or
at a scheduled date and time. The job queue is taken from system option 9322 (looked up
via MENU16).

## 2. How to Access This Module

- Menu name: **Teacher Schedule Listing** (S No 343; menu item 10 of the teacher
  reporting group).
- The menu calls the controller program **STC619CL**.
- The controller performs **no school-user authority check**: there is no call to the
  school-user authority program (SGM580) anywhere in the controller. See BR-001 and Known
  Gaps.

## 3. User Stories

Full acceptance criteria are in `STC619-User-Stories.md`.

- US-001: Access the Teacher Schedule Listing
- US-002: Select the report month
- US-003: Select schools for the listing
- US-004: Optionally select a single teacher
- US-005: Schedule or immediately run the listing
- US-006: Cancel the request and clean up
- US-007: Receive confirmation that the print job was submitted

## 4. Business Rules

### BR-001: No school-user authority check is performed

Unlike its sibling modules (STC598's family uses SGM580 in most controllers), the
STC619CL controller contains no call to SGM580 or any other user-authority program.
Anyone able to reach the menu item can run the listing. This is a security gap relative to
the rest of the reporting family.

Source: STC619CL.CLP (absence of any SGM580/GETUSR call).

### BR-002: A private work-file member is allocated for the session

The controller obtains a free work-file member name (MBRGET), adds the member to the
WRKDLC work file (ADDMBR), and overrides WRKDLC to that member (OVRDBF). The selection
screen therefore writes to a private copy of the work file. On cancel, the member is
removed (ZAPMBR). On accept, the member name is passed to the batch job so the job reads
exactly the selections made in this session.

Source: STC619CL.CLP (MBRGET/ADDMBR/OVRDBF allocation; ZAPMBR in the cancel path; member
name in the batch call parameters).

### BR-003: The report month is required and must be a valid month

The report month is entered as a year/month pair. It is validated: an invalid month, or a
month earlier than the current system month, is rejected. The report month is passed to
the batch job as a single year-month value.

Source: STC619.RPG (report-month validation block); ERR messages 07-09.

### BR-004: School selection -- single, multi, or all

- A single school code must exist in the school table (TBLSTR); an unknown school is
  rejected with "School not exist" (message 01).
- Cmd03 opens the school multi-selection program (SST632). When schools are selected, the
  school field becomes write-protected and shows "Multi-selected"; the chosen schools are
  stored for the listing.
- A blank school means all schools; on accept every school in the school table is written
  to the work file.

Source: STC619.RPG (CHKSTR / WRTDTA subroutines; CF03 handling); ERR message 01.

### BR-005: Teacher selection is optional and found by name

- Blank teacher means all teachers in the selected schools.
- Cmd04 opens the teacher search program (STC501); the found teacher number is then
  verified against the teacher master (STCMST) and the teacher's name is displayed beside
  the field. A teacher that cannot be found is rejected with the teacher-not-found
  message (message 02).

Source: STC619.RPG (CF04 handling; ERR message 02).

### BR-006: The school-authorisation check exists in the code but is commented out

The 02/03/2012 change set (02032, "Include check for sales team/staff file for user access
stores") added a school-authorisation check: chain the user's authorised-schools file
(SCHUAL) and, if the school is not authorised, call the school-authority program (SGM527)
which would set a flag and show "not authorised to access this school" (message 11). In the
staged source, the SCHUAL file specification and all of the authorisation code are
commented out. As the code stands, the authorisation flag (OUTCDA) is never set, so the
authorisation branch can never fire and **any school in the table can be selected by any
user**.

Source: STC619.RPG line 17 (SCHUAL F-spec, comment marker in column 7), the commented
block around lines 307-313, the live `OUTCDA IFEQ 'Y'` guard at line 314.

### BR-007: Run date and time are optional; both zero means run immediately

If both the schedule date and schedule time are zero, the job is submitted to run
immediately. Otherwise the job is scheduled for the entered date and time.

Source: STC619.RPG (schedule block); STC619CL.CLP (immediate vs SCDDATE/SCDTIME
submission).

### BR-008: The schedule date must be a valid calendar date

When a schedule date is present it is checked for calendar validity and its year is
checked to be within the allowed range; failures produce the run-date error messages
(messages 03-04 family).

Source: STC619.RPG (schedule-date validation); ERR messages 03-04.

### BR-009: The schedule time must be a valid 24-hour time

When a schedule date is present, the time must be nonzero and must lie within
00:00:00-23:59:59 (messages 05-06 family).

Source: STC619.RPG (schedule-time validation); ERR messages 05-06.

### BR-010: Accept writes the selected schools into the work file

On Cmd05 (Accept Print):
- The teacher working field is set from the teacher search result.
- Single school: one work-file row is written for that school (deduplicated by chaining
  the work file first).
- Blank school: every school in the school table is read in sequence and one work-file
  row is written per school (deduplicated by key).
- Multi-select: the SST632 selection has already written the rows.

Source: STC619.RPG (WRTDTA subroutine, including the live assignment at line 272).

### BR-011: The batch job carries the report month, teacher number, and member name

After accept, the controller submits a job calling **STC618JQ** with the report
year-month, the teacher number, and the work-file member name. Note the batch program
number (STC618JQ) differs from the module number (STC619) -- a family quirk. The job name
is TCH_CLS on one submission path and TCH_SCH on the other, and a submission message is
posted via MSGJOBQ with job-name strings 'TCH_SCHED' / 'TCH_SCHEDU' (see Known Gaps). The
job queue is from system option 9322.

Source: STC619CL.CLP (SBMJOB + MSGJOBQ statements).

### BR-012: Cancel removes the work-file member and submits nothing

Cmd01 (Return) sets the cancel code; the controller removes the work-file member
(ZAPMBR) and ends without submitting any job.

Source: STC619.RPG (Cmd01 handling); STC619CL.CLP (cancel path).

### BR-013: The work file is locked while the screen is open

The WRKDLC work file is opened with automatic record locking, so the session's member is
protected from concurrent update while the selection screen is active.

Source: STC619.RPG (F-spec WRKDLC ... A).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Teacher Schedule Listing from menu] --> B[STC619CL allocates private WRKDLC member and overrides work file]
    B --> C[STC619 selection screen opens]
    C --> D{User action}
    D -->|Cmd03 MultiSchoolSelect| E[SST632 school multi-selection writes chosen schools to work file]
    E --> C
    D -->|Cmd04 TeacherSearch| F[STC501 teacher search finds teacher by name]
    F --> C
    D -->|Cmd01 Return| G[Delete work file member - no job submitted]
    D -->|Cmd05 Accept Print| H[Validate report month, school, teacher and schedule]
    H -->|Invalid| I[Show error - stay on screen]
    I --> C
    H -->|Valid| J[Write school selection into work file member]
    J --> K[Submit job calling STC618JQ with report month, teacher number and member name]
    K --> L[MSGJOBQ posts submission message]
```

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | Report month | Required; valid month, not earlier than the current month | Messages 07-09 (report-month family) |
| V2 | School code (single) | Must exist in the school table | School not exist (message 01) |
| V3 | Teacher (from search) | Must exist in the teacher master | Teacher-not-found (message 02) |
| V4 | Schedule date | Valid calendar date, if entered | Run-date family (messages 03-04) |
| V5 | Schedule date | Year within allowed range, if entered | Run-date family (messages 03-04) |
| V6 | Schedule time | Nonzero when a date is present | Run-time family (messages 05-06) |
| V7 | Schedule time | 00:00:00-23:59:59, min and sec <= 59 | Run-time family (messages 05-06) |
| V8 | School authorisation | Present in code but commented out -- never enforced | Message 11 defined but unreachable |

Errors are shown on the screen's error line; the offending field is highlighted; the user
corrects and re-submits.

## 7. Data Entities

### School Table (TBLSTR)

The list of schools. The module reads school codes and names; a selected (or all) schools
drive the work-file population. Read-only.

### Teacher Master (STCMST)

The master list of teachers. Read to verify the teacher number found by the search and to
display the teacher's name. Read-only.

### Work Delivery Selection (WRKDLC, multi-member work file)

Temporary holding of the selected schools for the batch job. Keyed by store and
department. A private member per session is created by the controller; the member name is
passed to the batch job.

### System Control (MENUCTL)

Read-only screen header (centered header text, screen name).

### Menu Prerequisite (MENUPRF)

Read-only menu definition/prerequisite lookup used at start-up.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| MBRGET | Obtain a free work-file member name | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| ADDMBR | Add the member to the WRKDLC work file | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| ZAPMBR | Remove the work-file member on cancel | Not found (per batch instructions; staged mirror lists it as saved -- see Known Gaps) |
| STC618JQ | Batch print program for the Teacher Schedule Listing | Not found |
| SST632 | School multi-selection; writes selections to WRKDLC | Available |
| STC501 | Teacher search by name (Cmd04) | Available |
| MENU16 | Look up system option 9322 to obtain the job queue name | Available (CTLSRC) |
| MSGJOBQ | Post the job-submission message | Available (CTLSRC) |
| SGM527 | School-authority check -- referenced only in commented-out code | Available |
| Date utilities (DAT508/DAT507/DAT505/IDATE/DAT506 family) | System date, format conversion, schedule date/time validation | Available |

### Database Files Used

| File | Role | Availability |
|---|---|---|
| TBLSTR | School table -- read only | Available |
| STCMST | Teacher master -- read only | Available |
| MENUCTL | Screen header -- read only | Available (CTLSRC) |
| MENUPRF | Menu prerequisite -- read only | Available (CTLSRC) |
| WRKDLC (multi-member work file) | Session school selection -- update, auto-locked | Available (MMSRC) |
| SCHUAL | User authorised schools -- opened in commented-out F-spec only | Available |

## 9. Security and Authorization

- **No authority gate.** The controller does not call SGM580 (or GETUSR or any other
  authority program) before opening the screen or submitting the job. Access is controlled
  only by the menu hierarchy the user can reach.
- The school-authorisation change (02032: SCHUAL chain + SGM527) is present in the source
  but entirely commented out; the "not authorised to access this school" message (11) can
  never be shown.
- Session isolation is preserved: a private WRKDLC member per session, consumed only by
  the batch job that is passed the member name.

## 10. Error Messages

| # | Message (business meaning) | Triggered when |
|---|---|---|
| 01 | School not exist | Single school code not found in the school table |
| 02 | Teacher not found | Teacher from the search not found in the teacher master |
| 03-04 | Run-at date family | Invalid / out-of-range schedule date |
| 05-06 | Run-at time family | Zero time with a date / time out of range |
| 07-09 | Report month family | Invalid report month / month earlier than current month |
| 10 | (defined, unused) | Never referenced |
| 11 | Not authorised to access this school | Defined but unreachable -- its check is commented out (see BR-006) |

Errors are shown on the screen's error line with the offending field highlighted.

## 11. Known Gaps and Business Risks

1. **No user-authority check at all.** Unlike the rest of the reporting family, STC619CL
   never calls SGM580; there is no minimum-level or school-user gate.
2. **School authorisation is commented out.** The 02032 change set added the SCHUAL/SGM527
   per-school authorisation check, but in the staged source the file specification and all
   of the check code carry comment markers. Any user can select any school; message 11 is
   unreachable dead text.
3. **Batch program name mismatch.** The module is STC619 but the submitted job calls
   STC618JQ; the two numbers differ. Unless STC618JQ is an intentional shared batch
   program, this points at a copy/paste history between the two modules.
4. **Job-name/message-string variation.** The two submission paths use job names TCH_CLS
   and TCH_SCH, while the MSGJOBQ notification strings are 'TCH_SCHED' and 'TCH_SCHEDU'
   (different lengths). If the notification looks the job up by name, one of the
   string/job-name pairs may not match -- Unable to determine from source code how MSGJOBQ
   resolves the job.
5. **Unused error message.** Message 10 is defined but never referenced.
6. **Batch program source not staged.** STC618JQ is not present in staging, so the report
   layout, the data it reads (presumably the schedule file) and how it applies the month /
   teacher / school selection are "Unable to determine from source code."
7. **Member-management utilities not staged.** MBRGET/ADDMBR/ZAPMBR are marked "Not
   found" per the batch instructions (the local staging mirror lists them as saved --
   discrepancy noted; behaviour is described from the CLP call sites only).

## 12. Considerations for Modernisation

- Add the standard school-user authority check (SGM580) to the controller, consistent with
  the rest of the reporting family.
- Decide the business intent for the 02032 school-authorisation check: re-enable it (and
  the SCHUAL file specification) or formally remove it and delete message 11.
- Align the batch program naming (STC618JQ vs STC619) or document that the batch program
  is intentionally shared; normalise the job-name / notification-string pairs to a single
  consistent name.
- Replace the multi-member work-file hand-off with a parameterised job or transient
  selection object.
- Recover or re-document STC618JQ so the end-to-end schedule listing is auditable.
