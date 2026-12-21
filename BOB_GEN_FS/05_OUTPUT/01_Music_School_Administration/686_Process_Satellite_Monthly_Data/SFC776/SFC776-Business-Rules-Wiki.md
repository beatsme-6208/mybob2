# Process Satellite Monthly Data - Business Rules Wiki

**Menu Function:** 686 - Process Satellite Monthly Data
**Primary Program:** SFC776
**Document Type:** Business Rules Wiki (Business View)
**Document Version:** 1.0
**Prepared From:** OPM RPG / CL / DDS source code only

---

## Table of Contents

1. [Document Control](#1-document-control)
2. [Module Summary](#2-module-summary)
3. [Who Uses This Module](#3-who-uses-this-module)
4. [The Screen At A Glance](#4-the-screen-at-a-glance)
5. [Functional Flow](#5-functional-flow)
6. [Business Rules](#6-business-rules)
7. [Validation Rules](#7-validation-rules)
8. [Data Read And Data Written](#8-data-read-and-data-written)
9. [Batch Submission And Scheduling Rules](#9-batch-submission-and-scheduling-rules)
10. [Error Message Catalogue](#10-error-message-catalogue)
11. [Known Defects, Dead Logic And Quirks](#11-known-defects-dead-logic-and-quirks)
12. [Rule To Source Tracing](#12-rule-to-source-tracing)

---

## 1. Document Control

| Item | Value |
|---|---|
| Module | 686 - Process Satellite Monthly Data |
| CL wrapper (entry program) | SFC776CL |
| Interactive program | SFC776 |
| Display file | SFC776FM |
| Batch program submitted | SFC777JQ (source NOT staged - see Known Gaps) |
| Source staged folder | 01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data |
| Document date | 2026-12-20 |
| Document standard | v2 Business View |
| Twin module | 674 - Process Licensee Monthly Data (SFC707): same family, same shared files, licensee ids below 100 |
| Staged source status | SFC776CL.CLP 84 lines, SFC776.RPG 419 lines, SFC776FM.DSPF 107 lines |

---

## 2. Module Summary

This module lets an authorised user start the **monthly satellite data
processing run** for one satellite (branch) and one processing year/month.
The monthly satellite run covers the Teacher Payroll, Royalty, Teacher
Teaching Hour and Enrolment count processes (as stated by the on-screen
warning text).

The interactive program SFC776 is a **validation front end only**. It:

1. Confirms the teacher payroll deadline for the current month has not passed.
2. Confirms the satellite id is valid, is a satellite (id 100 or above), and
   that the signed-in user is authorised for that satellite.
3. Confirms the processing year/month is valid, not in the future, and not
   already processed.
4. Confirms monthly data actually exists for the satellite and month.
5. Computes the derived **Royalty Year/Month** shown to the user.
6. Submits the real processing work as a **batch job** (job and program name
   SFC777JQ), either immediately or at a user-scheduled date and time.

SFC776 itself **writes no records**. The source of the batch program
SFC777JQ is not in this repository, so what the batch job actually
calculates and updates is **Unable to determine from source code**; the
list of processes above is known only from the warning text on the screen.

The twin module 674 (SFC707, licensee monthly data) uses the same shared
master and detail files; satellites are distinguished from licensees by
having ids of 100 or above. This module is the evolved version of that
front end: it adds the satellite id entry, the satellite authorisation
check, and the Royalty Year/Month output passed to the batch job
(source history code 060317).

---

## 3. Who Uses This Module

| Role | What they do | Access control |
|---|---|---|
| Monthly process coordinator (office administration) | Starts the monthly processing run for one satellite and month, either now or scheduled | Two gates: program level authorisation for SFC776, and satellite level authorisation for the specific satellite id entered |
| System administrator | Maintains the satellite master, the user-satellite authorisation table, and the teacher payroll process dates table | Not a role of this screen |

Access control detail:

- **Program level:** the CL wrapper calls the authorisation program SGM580
  with the signed-in user id and the exact program name **SFC776** (no
  cross-naming quirk in this module). The minimum level requested is 1, and
  the user level returned by SGM580 must permit entry; if the cancel code
  returned is not OK, the program ends without showing the screen.
- **Satellite level:** inside SFC776, the user's internal number plus the
  satellite id entered must exist in the user-satellite authorisation table
  (SFRUAL); otherwise error 14 is raised.

The internal user number of the signed-in user is passed as a parameter to
the submitted batch job, so the batch run is attributable to the person who
started it.

---

## 4. The Screen At A Glance

Display file SFC776FM, screen SCRN1, 24 x 80. On-screen legends read
"Cmd 01 = Return" and "Cmd 07 = Accept" (these are function keys F1 and F7
in project convention, see Quirk Q5).

| Screen field | Direction | Default | Notes |
|---|---|---|---|
| Satellite Id | Input | 0 (not pre-filled) | Must be 100 or above; user must be authorised for it |
| Satellite Description | Output | blank | Filled from the satellite master once the id validates |
| Process Yr/Mth (YYYYMM) | Input | current year/month | Month to be processed |
| Royalty Yr/Mth (YYYYMM) | Output | blank until accepted | Computed from Process Yr/Mth, see BR-11 |
| Run At Date (dd/mm/yyyy) | Input | today | Blank plus Run At Time blank means run immediately |
| Run At Time (hh:mm:ss) | Input | 0 | Required when Run At Date is entered, see V-09 |
| Processing Option | Input | blank | 1 = Trial processing, 2 = Actual processing |
| System Date / System Time | Output | from the system | Shown for reference |
| Error message | Output | blank | Shown in red; one of the 17 catalogue messages |
| Menu header fields | Output | from menu control | Standard menu control banner |

Function keys:

| Key | Screen legend | Effect |
|---|---|---|
| F1 | Cmd 01 = Return | End the program; nothing is submitted |
| F7 | Cmd 07 = Accept | Run all validations; if passed, submit the batch job and end |

On-screen warning text (paraphrased from the DDS source): submitting starts
the Teacher Payroll, Royalty, Teacher Teaching Hour and Enrolment count
processes; if any error occurs an error listing is produced and processing
is stopped.

---

## 5. Functional Flow

```mermaid
flowchart TD
  A[Menu 686 selected] --> B{User authorised for SFC776}
  B -->|no| E1[Program ends]
  B -->|yes| S[Show screen with defaults]
  S --> K{Command key}
  K -->|F1 Return| E2[End - no batch job]
  K -->|F7 Accept| V1{Payroll date gate passed}
  V1 -->|no| ERR[Show error and re-display screen]
  ERR --> K
  V1 -->|yes| V2{Satellite Id valid and authorised}
  V2 -->|no| ERR
  V2 -->|yes| V3{Process month valid and not future}
  V3 -->|no| ERR
  V3 -->|yes| V4{Processing option 1 or 2}
  V4 -->|no| ERR
  V4 -->|yes| V5{Run date and time consistent}
  V5 -->|no| ERR
  V5 -->|yes| V6{Month already processed}
  V6 -->|yes| ERR
  V6 -->|no| V7{Active monthly data exists}
  V7 -->|no| ERR
  V7 -->|yes| V8[Compute royalty year/month]
  V8 --> B1[Submit batch job SFC777JQ]
  B1 --> B2[Post job message via MSGJOBQ]
  B2 --> E3[End]
```

Step narrative:

1. The user selects menu function 686. The CL wrapper retrieves the signed-in
   user id and calls SGM580 with program name SFC776. If not authorised, the
   program ends.
2. SFC776 initialises the screen: it obtains the system date and time, sets
   Process Yr/Mth to the current year/month, Run At Date to today, Run At
   Time to 0, and Satellite Id to 0. It then performs the teacher payroll
   date check (BR-02) for the current month and displays the screen.
3. The user enters or confirms Satellite Id, Process Yr/Mth, the Run At
   date/time, and the Processing Option, and presses F7.
4. SFC776 attempts a re-check of the payroll date gate (unreachable in the
   staged display file -- Quirk Q10), then validates in this exact
   order: satellite id required, satellite id at least 100, user-satellite
   authorisation, satellite master existence, process month not blank,
   process month format, process month year range, process month not
   future, processing option entered, processing option 1 or 2, run date
   and time consistency, month-not-already-processed, monthly-data-exists.
   Any failure shows the corresponding red error message and re-displays
   the screen.
5. On the Royalty Yr/Mth computation (BR-11) the derived month is stored and
   will be passed to the batch job.
6. When all validations pass and F7 was used, SFC776 returns to the CL
   wrapper with an accept flag. The wrapper looks up the configured job
   queue, submits job SFC777JQ (immediately, or scheduled if a run date and
   time were entered), posts a job-submission message via MSGJOBQ, and ends.
7. F1 at any time returns to the menu with nothing submitted.

---

## 6. Business Rules

| ID | Rule | On failure |
|---|---|---|
| BR-01 | Only a user authorised for program SFC776 (SGM580, minimum level 1, exact program name SFC776) can use the module. | Program ends; no screen shown. |
| BR-02 | The teacher payroll process date for the **current** month must exist in the teacher payroll dates table (SGMTRD). If it exists, today's date must be **before** it. This gate protects the whole module: satellite monthly processing must finish before the teacher payroll process date of the month. The condition is evaluated **once** when the screen loads. A re-check that should re-assert it on every F7 exists in the program but is unreachable in the staged display file (see Quirk Q10). | Error 16 (no record) or error 17 (date passed) is displayed on the initial screen display; because of Quirk Q10 it is not re-enforced when the user presses F7. |
| BR-03 | A Satellite Id must be entered. | Error 12. |
| BR-04 | The Satellite Id must be 100 or above; ids below 100 are not satellites (they belong to the licensee family). | Error 15. |
| BR-05 | The signed-in user must be authorised for the specific satellite id (user-satellite authorisation table SFRUAL, keyed by internal user number plus satellite id). | Error 14. Note: this check runs **before** the master existence check, so an id that does not exist and the user is not authorised for reports error 14, not error 13 (see Quirk Q3). |
| BR-06 | The Satellite Id must exist in the satellite master (SFCMST). On success the satellite description is shown on screen and the id is confirmed for the batch job. | Error 13. |
| BR-07 | Process Yr/Mth must be entered. | Error 1. |
| BR-08 | Process Yr/Mth must be a valid YYYYMM value (a real month). Checked by reformatting and calling the date-format validator SGM525. | Error 6. |
| BR-09 | The year part of Process Yr/Mth must be within the supported year range (year-range checker DAT506; its own explanatory message is shown). | DAT506 message text. |
| BR-10 | Process Yr/Mth must not be a future month (later than the current year/month). | Error 7. |
| BR-11 | The **Royalty Yr/Mth** is derived from Process Yr/Mth by a fixed month-group table (added in source history 060317) and is displayed for information and passed to the batch job: processing months 01, 04, 07, 10 map to the same month; months 02, 05, 08 map to plus 2 months; months 03, 06, 09 map to plus 1 month; months 11 and 12 map to January of the year after the system year (see Quirk Q2 on the year source). | No error; display only. |
| BR-12 | The Processing Option must be entered and must be 1 (Trial) or 2 (Actual). Trial vs Actual is passed to the batch job so the run mode is under the user's control. | Error 9 (blank) or error 10 (other value). |
| BR-13 | Scheduling is all-or-nothing: Run At Date and Run At Time are both blank, or both entered. If both are blank the batch job runs immediately. If both are entered, the date must be a real calendar date, within the supported year range, not before today, the time must be a valid hh:mm:ss, and if the date is today the time must be later than the current time. | Errors 2, 3, 4 or 5 (see Validation Rules). |
| BR-14 | A satellite month may be processed **only once**: if a processing record already exists for (Process Yr/Mth, Satellite Id) in the satellite processing record table (SFLPRD), the run is rejected. | Error 8. |
| BR-15 | Monthly data must exist before processing: an active (status A) record for (Process Yr/Mth, Satellite Id) must exist in the satellite royalty detail table (SFRDTLL2). | Error 11. |
| BR-16 | On F7 with all checks passed, the CL wrapper submits batch job SFC777JQ carrying: the internal user number, the confirmed satellite id, the process year/month, the derived royalty year/month, and the processing option. The job queue is the one configured in the menu system (control code 8228). A job-submission confirmation is posted via MSGJOBQ. | N/A (submission path). |
| BR-17 | On F1 (Return) nothing is submitted and the program ends. The interactive program SFC776 never writes records itself. | N/A. |

---

## 7. Validation Rules

| ID | What is validated | How (business terms) | Failure message |
|---|---|---|---|
| V-01 | Teacher payroll process date record exists for the current month | Read the payroll dates table (SGMTRD) for the current year/month | Error 16 |
| V-02 | Today is before the teacher payroll process date | Compare system date with the payroll date found | Error 17 |
| V-03 | Satellite Id entered | Satellite Id not zero | Error 12 |
| V-04 | Satellite Id is a satellite | Satellite Id at least 100 | Error 15 |
| V-05 | User authorised for the satellite | User-satellite authorisation table (SFRUAL) lookup by internal user number plus satellite id | Error 14 |
| V-06 | Satellite exists | Satellite master (SFCMST) lookup by satellite id | Error 13 |
| V-07 | Process Yr/Mth entered | Year/month not zero | Error 1 |
| V-08 | Process Yr/Mth is a valid YYYYMM | Reformat to a first-of-month date, then run the date format validator SGM525 | Error 6 |
| V-09 | Process Yr/Mth year in supported range | Year-range checker DAT506 (its own message text is displayed) | DAT506 text |
| V-10 | Process Yr/Mth not in the future | Year/month not greater than the current year/month | Error 7 |
| V-11 | Processing Option entered and 1 or 2 | Blank check, then value check | Error 9 or 10 |
| V-12 | Run At Date and Run At Time consistent | Both blank means immediate. Otherwise: date is a real calendar date (built and checked with DAT505 and IDATE), year in range (DAT506, its own message), date not before today (century and date compared after conversion with DATCHG), time required, time within 000000 to 235959 with minutes and seconds each 59 or less, and for a same-day run the time must be after the current system time | Error 2, 3, 4, 5 or DAT506 text |
| V-13 | Month not already processed | Satellite processing record table (SFLPRD) lookup by year/month plus satellite id | Error 8 |
| V-14 | Monthly data exists | Satellite royalty detail table (SFRDTLL2) lookup by status A plus year/month plus satellite id | Error 11 |

Note on V-12 ordering: if the date is blank but a time was entered, the
program fails with error 2 ("Invalid Run at Date entered"); if a date was
entered but the time is 0, it fails with error 4. Only the both-blank and
the both-entered combinations are accepted.

---

## 8. Data Read And Data Written

Files read by SFC776:

| Business entity | Physical file | Key used | Purpose in this module |
|---|---|---|---|
| Menu control | MENUCTL | record 1 | Screen banner/menu name. The chain result indicator is never tested (Quirk Q4). |
| Teacher payroll process dates | SGMTRD | current year/month | Supplies the month's payroll process date for BR-02. |
| Satellite master | SFCMST | satellite id | Proves the satellite exists and supplies its description. Shared with the licensee family (module 674); satellites are ids 100 and above. |
| User satellite authorisation | SFRUAL | internal user number plus satellite id | Proves the user may process this satellite (BR-05). |
| Satellite processing record | SFLPRD | process year/month plus satellite id | Proves the month has not already been processed (BR-14). |
| Satellite royalty detail table | SFRDTLL2 | status A plus process year/month plus satellite id | Proves monthly data exists (BR-15). |
| Error messages | ERR | message number 01 to 17 | The 17 catalogue messages, 60 characters each. |

Files read by SFC776CL: none directly (menu settings are read by the
utility MENU16, control code 8228, to obtain the configured job queue name).

Files written: **none by SFC776 or SFC776CL.** The batch job SFC777JQ
certainly writes (it performs the monthly processing), but its source is not
in this repository, so which files it updates is **Unable to determine from
source code.**

Structure of SFLPRD, SFRDTLL2, SFCMST, SFRUAL and SGMTRD: no DDS source for
these files exists in this repository; field meanings are inferred from how
this program uses them.

---

## 9. Batch Submission And Scheduling Rules

The CL wrapper SFC776CL does the submission in the user's interactive job,
after SFC776 returns:

1. If the returned command key is KA (Return), the wrapper ends immediately;
   no batch job is submitted.
2. Otherwise the wrapper asks the menu utility MENU16 for the configured
   value of control code 8228; that value is the **job queue name** the batch
   job is submitted to.
3. The wrapper converts the confirmed values (internal user number,
   satellite id, process year/month, royalty year/month, processing option)
   to character form.
4. If both Run At Date and Run At Time are non-zero, the job is submitted
   with SCDDATE and SCDTIME (scheduled for that date and time); otherwise it
   is submitted with no schedule (runs as soon as the job queue runs it).
5. The job is always named **SFC777JQ** and always calls program **SFC777JQ**
   with the five parameters: internal user number, satellite id, process
   year/month, royalty year/month, processing option.
6. After submission the wrapper calls MSGJOBQ with the job name SFC777JQ,
   which posts the standard "job submitted" confirmation message.

Scheduling constraints that the front end already enforces (so the wrapper
never submits an impossible schedule): the run date is a real date, not in
the past, and a same-day run time must be in the future (V-12).

The batch program SFC777JQ itself: **source not staged in this repository**;
its behaviour is Unable to determine from source code.

---

## 10. Error Message Catalogue

All messages come from the error message file ERR, 60 characters wide,
numbers 01 to 17. Text below is quoted **verbatim from source, including
typos** (see Quirk Q8).

| No. | Message text (verbatim) | Raised when |
|---|---|---|
| 01 | Year/Month cannot be blank ! | Process Yr/Mth is zero (V-07). |
| 02 | Invalid Run at Date entered. | Run At Date blank while a time was entered, or the date fails the calendar-date build (V-12). |
| 03 | Run at Date cannot be before Current Date. | Run At Date earlier than today (V-12). |
| 04 | Run at Time can only be 0 if the Run at Date is blank. | Run At Date entered but Run At Time is 0 (V-12). |
| 05 | Invalid Run at Time entered. | Time outside 000000 to 235959, minutes or seconds above 59, or same-day time not in the future (V-12). |
| 06 | Year/Month must be in YYYYMM format. | Process Yr/Mth fails the date-format validator (V-08). |
| 07 | Item Year/Month must not be for FUTURE month ! | Process Yr/Mth later than the current year/month (V-10). |
| 08 | Satellite data had already processed, please check ! | A processing record already exists for this satellite and month (V-13). |
| 09 | Please specify processing option ! | Processing Option blank (V-11). |
| 10 | Please specify 1=Trial processing, 2=Actual Processing. | Processing Option neither 1 nor 2 (V-11). |
| 11 | Satellite Yr/Mth data does not exist.Not allow to process. | No active monthly detail record for this satellite and month (V-14). |
| 12 | Satellite Id must be entered. | Satellite Id is zero (V-03). |
| 13 | Satellite Id not valid Id. | Satellite id not found in the satellite master (V-06). |
| 14 | You are not authorised to access this Id.Pls check. | User not authorised for the satellite id (V-05). |
| 15 | Satellite Id must be =>100. | Satellite id below 100 (V-04). |
| 16 | Teacher payroll process date rec not found in table. | No payroll date record for the current month (V-01). |
| 17 | Not allow to process after teacher payroll procss date. | Today is on or after the current month's teacher payroll process date (V-02). |

In addition, the year-range checker DAT506 displays its own explanatory text
(not one of the 17) when the year of a Process Yr/Mth or a Run At Date is
outside the supported range.

---

## 11. Known Defects, Dead Logic And Quirks

| ID | Observation |
|---|---|
| Q1 | **Default Run At Date / Time combination is rejected.** The screen defaults to Run At Date = today and Run At Time = 0. That combination fails validation with error 4, so a user who accepts the defaults without editing the date/time gets an error. Immediate processing requires clearing the Run At Date (both date and time blank); a scheduled run requires both. The default should probably be blank, not today. |
| Q2 | **Royalty month for Nov/Dec uses a system-year work field.** The Nov/Dec branch of the royalty computation copies a work field QYY, adds 1, and combines it with month 01. The definition of QYY is not present in the staged SFC776.RPG listing, so whether it always holds the current system year is Unable to determine from source code. If it does, processing a historical November or December month (for example 2025-11 run in 2026) would produce a royalty month of January 2027 (system year plus 1) rather than January 2026 (processed year plus 1). Flag for verification against the live source. The same branch also adds 1 to the work field in place, destroying the original value (it is used only once, so no visible effect today). |
| Q3 | **Authorisation is checked before existence.** A satellite id that does not exist in the master and for which the user has no authorisation reports error 14 ("not authorised") rather than error 13 ("not valid Id"), because the SFRUAL lookup runs first. |
| Q4 | **Menu control chain result ignored.** The program chains record 1 of MENUCTL and sets a not-found indicator, but never tests it. If the record were missing the program would simply continue with a blank banner. |
| Q5 | **Screen legend wording.** The DDS legends read "Cmd 01 = Return" and "Cmd 07 = Accept". In project convention these are function keys F1 and F7; the RPG tests the corresponding command-key factors (return factor KA, accept factor KG). Functionally consistent, non-standard wording. |
| Q6 | **Batch program not staged.** SFC777JQ (the actual monthly processing: Teacher Payroll, Royalty, Teacher Teaching Hour, Enrolment count) is not in the repository. What it reads, calculates and writes is Unable to determine from source code; this module documents the front end and submission path only. |
| Q7 | **Unused SGM580 return values.** SGM580 returns a structure number and a special level to the CL wrapper, but the wrapper never uses them. |
| Q8 | **Message typos.** Error 17 contains "procss" for "process"; message 08 uses "had already processed"; message 11 has no space after the period; message 15 uses "=>100". All quoted verbatim in the catalogue. |
| Q9 | **Satellite Id is not pre-filled.** The CL wrapper passes a zero satellite id, so the screen starts with Satellite Id 0; pressing F7 without typing anything fails with error 12. (The twin module 674 behaves the same way.) |
| Q10 | **The payroll gate re-assertion is dead code (defect).** The screen loop tests B-factor bytes 19 and 20 for the character value '1' (*IN19/*IN20 equal '1'). SETON 19/20 at load time writes the numeric 1 into those bytes, not the character '1', and the staged SFC776FM has no field associated with indicator 19 or 20 (its fields use indicators 21 to 25 only), so those bytes can never become '1'. Consequence: if the gate fails at load, error 16/17 is shown on the initial screen, but on F7 the loop skips straight to the satellite checks; the payroll dates table is not re-read, and a user who completes the other fields can still submit the batch job after the teacher payroll process date has passed. If the live display file differs from the staged one (for example it carries a B-factor field on indicator 19 or 20), the behaviour would differ; based on the staged source the re-assertion is unreachable. Flag for verification against the live system. |

---

## 12. Rule To Source Tracing

All line numbers refer to the staged members in
01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data.
Lines carrying a mark in column 3 (for example 060317, 160617, 180815) are
historically modified **active** code lines in this codebase; lines with a
star in column 7 are comments.

| Rule / behaviour | Program | Staged source location |
|---|---|---|
| BR-01 program authorisation, PRGNM = SFC776, MINLVL 1 | SFC776CL | lines 41 to 44 |
| Default values (current YM, run date today, time 0, satellite id 0) | SFC776 | lines 59 to 104 |
| BR-02 payroll date check (initial) | SFC776 | lines 83 to 96 |
| Screen display loop start | SFC776 | lines 108 to 111 |
| BR-17 / F1 return handling | SFC776 | lines 114 to 117 |
| BR-02 payroll gate re-assertion on F7 (unreachable -- see Q10) | SFC776 | lines 119 to 131 |
| BR-03, BR-04 satellite id required and at least 100 | SFC776 | lines 134 to 143 |
| BR-05 user-satellite authorisation | SFC776 | lines 144 to 149 |
| BR-06 satellite master existence and description | SFC776 | lines 150 to 158 |
| BR-07 to BR-10 process month validation | SFC776 | lines 162 to 207 |
| BR-11 royalty year/month computation | SFC776 | lines 209 to 243 |
| BR-12 processing option validation | SFC776 | lines 245 to 256 |
| BR-13 run date and time validation | SFC776 | lines 260 to 364 |
| BR-14 already-processed check | SFC776 | lines 368 to 380 |
| BR-15 monthly data existence check | SFC776 | lines 382 to 393 |
| F7 accept flag and program end | SFC776 | lines 395 to 401 |
| Error message catalogue (17 messages) | SFC776 | lines 402 to 419 |
| BR-16 batch submission, job queue 8228, SCDDATE/SCDTIME, MSGJOBQ | SFC776CL | lines 52 to 82 |
| Batch program parameters (5 values) | SFC776CL | lines 72 to 80 |

Utility programs called (availability in Appendix A of the Functional
Specification): SGM580 (authorisation), DATGET, DAT508, DAT507, SGM525,
DAT506, DAT505, IDATE, DATCHG (date and time conversion and validation),
MENU16 (menu settings), MSGJOBQ (job message). SFC777JQ (the submitted
batch program) is **Not found** in the repository.

---

*End of Business Rules Wiki - SFC776 - Process Satellite Monthly Data*
