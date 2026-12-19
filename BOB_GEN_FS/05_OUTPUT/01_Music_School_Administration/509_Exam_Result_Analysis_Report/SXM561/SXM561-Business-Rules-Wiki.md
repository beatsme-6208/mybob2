# Exam Result Analysis Report
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints and behaviour of
the Exam Result Analysis Report module (S509, controller SXM561CL, program
SXM561, display file SXM561FM, batch job SXM561JQ, report programs SXM562 /
SXM569 / SXM570 / SXM573 with print files SXM562RP / SXM569RP / SXM570RP /
SXM573RP) in plain business language. It is intended for business
stakeholders, system analysts, testers and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked
"Unable to determine from source code" indicate areas where the staged source
does not provide sufficient evidence.

This module lets examination staff select a school, examination period, exam
code, an optional teaching teacher or examiner, and choose the analysis view
(by exam grade, by teaching teacher, by examiner, or by all examiners). The
result analysis is then run in a batch job and printed as one of four report
layouts.

---

## Module Metadata

| Field | Value |
|---|---|
| Module | Exam Result Analysis Report (S509) |
| Primary Program | SXM561 |
| Controller | SXM561CL |
| Display File | SXM561FM (single screen) |
| Batch Job | SXM561JQ (CL) |
| Report programs | SXM562 (by exam grade), SXM569 (by teaching teacher), SXM573 (by examiner), SXM570 (by all examiners, all grades, break by exam date) |
| Print files | SXM562RP, SXM569RP, SXM570RP, SXM573RP |
| Work files | WRKEAN (base) + WRKEANL1 / WRKEANL2 / WRKEANL3 (level members) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination / school administration staff |
| Screen commands | Cmd 01 Return, Cmd 02 Srch Store, Cmd 03 Srch Exam, Cmd 04 Srch YMS Tchr, Cmd 05 Srch NonYMS Tchr, Cmd 06 Srch Examiner, Cmd 07 Accept Print |

---

## 1. Access and Authorisation

| ID | Rule | Evidence |
|---|---|---|
| AU-1 | Before the screen is displayed, the controller SXM561CL retrieves the user profile (RTVUSRPRF) and calls the central authorisation program SGM580 with the school environment code 'SCH', the user, menu authority level 1, the program name 'SXM561', the school number and the special level. | SXM561CL |
| AU-2 | If the cancel code returned by SGM580 is anything other than 'OK', the controller ends the program immediately and the user is returned to the calling menu. | SXM561CL (IF &CANCOD *NE 'OK' -- END) |
| AU-3 | In addition, SXM561 performs a school authorisation check against the school authorisation file (SCHUAL): the selected school must be authorised for the user. This check is ACTIVE in this module and raises error 3 when the school is not authorised. (Unlike S508, where the equivalent chain is commented out.) | SXM561.RPG (SCHUAL open + error 3) |
| AU-4 | The program name passed to SGM580 is the module's own name 'SXM561', so authorisation is maintained per program. | SXM561CL (PRGNM) |

SGM580 is an available shared utility (confirmed present in the system).

---

## 2. Screen Entry and Searches

| ID | Rule | Evidence |
|---|---|---|
| SC-1 | The screen has one entry panel: School / Store, Examination Period (YYYYMM), Examination Code, Teaching Teacher number, Teacher Type and Examiner number, plus the "Analysis To Be Printed By" option. | SXM561FM |
| SC-2 | Command 02 (Srch Store) calls the store search program SGM526. | SXM561.RPG |
| SC-3 | Command 03 (Srch Exam) calls the exam search program SXM505. | SXM561.RPG |
| SC-4 | Command 04 (Srch YMS Tchr) calls the YMS teacher search program STC501. A YMS teacher found is a teacher of type '1' and is resolved against the YMS teacher master (STCMST). | SXM561.RPG (STC501, TTYPE '1', STCMST) |
| SC-5 | Command 05 (Srch NonYMS Tchr) calls the non-YMS teacher search program STC621. A non-YMS teacher is a teacher of type '0' and is resolved against the external teacher file (SXMTCH). | SXM561.RPG (STC621, TTYPE '0', SXMTCH) |
| SC-6 | Command 06 (Srch Examiner) calls the examiner search controller SXM543CL. A found examiner is resolved against the examiner register (SXMENR) and, for name lookup, against the YMS teacher master or the external teacher file. | SXM561.RPG (SXM543CL, SXMENR) |
| SC-7 | Command 07 (Accept Print) validates the selection and returns the report type to the controller. | SXM561FM / SXM561CL |

---

## 3. Input Validation

The screen applies a validation matrix of errors 1 to 21 on Cmd 07. The
specific rules evidenced in the staged source are:

| ID | Error | Rule |
|---|---|---|
| V-1 | ERR3 | School authorisation: the selected school must be authorised for the user in the school authorisation file (SCHUAL). Not authorised raises error 3. |
| V-2 | ERR17 | Mutual exclusion: a teaching teacher and an examiner must not both be selected on the same run; doing so raises error 17. |
| V-3 | ERR1-21 | The remaining codes in the 1 to 21 matrix cover the required and existence checks for the screen fields (school, period, exam code, teacher number / type, examiner number) as displayed on the screen. The individual meaning of each remaining code is not preserved in the staged RPG text; follow the display-file messages. |

Validation messages are displayed on the screen next to the affected field.

---

## 4. Report Type Derivation

| ID | Rule | Evidence |
|---|---|---|
| RT-1 | The report type (RTYPE) is derived from the "Analysis To Be Printed By" selection: no analysis option selected (neither teacher nor examiner analysis) gives report type '1' (by exam grade, "All The Exam Grades"); the by-teaching-teacher option (BYTCH) gives type '2'; the by-examiner option (BYENR) gives type '3'; the all-examiners option (BYALLE) gives type '4'. | SXM561.RPG |
| RT-2 | The report type is returned to the controller, which passes it to the batch job; the batch job runs exactly one report program based on it (see Section 5). | SXM561CL / SXM561JQ |
| RT-3 | If the user cancels the accept (return key flag 'KA'), the controller ends without submitting any batch job. | SXM561CL (IF &KEY1 *EQ 'KA') |

---

## 5. Batch Job (SXM561JQ) and Report Programs

| ID | Rule | Evidence |
|---|---|---|
| BJ-1 | After SXM561 returns a valid selection, the controller asks MENU16 for the report output queue (query 8228) and submits the batch job SXM561JQ to that queue, passing institution, school, exam code, period, teacher number, teacher type, examiner number and report type. It then calls MSGJOBQ to post the submission confirmation. | SXM561CL |
| BJ-2 | SXM561JQ obtains a unique member name (MBRGET), creates a private work-file member for WRKEAN (ADDMBR + OVRDBF) and three linked level members WRKEANL1, WRKEANL2, WRKEANL3 (ADDLFMBR + OVRDBF), so that concurrent jobs do not interfere with each other. | SXM561JQ |
| BJ-3 | The batch job runs exactly one report program according to the report type: type '1' calls SXM562, type '2' calls SXM569, type '3' calls SXM573, type '4' calls SXM570. Each receives institution, school, exam code, period, teacher number, teacher type and examiner number. | SXM561JQ |
| BJ-4 | After the report runs, the job deletes the work-file members (ZAPMBR for WRKEANL1, WRKEANL2, WRKEANL3 and WRKEAN) and removes all database overrides (DLTOVR *ALL). | SXM561JQ |
| RP-1 | Report type '1' -- SXM562 -- "Examination Result Analysis - By Grades": analyses results by exam grade. It works on the WRKEAN base member and the exam application / result files (SXMEAPL2, SXMEAPL3) and writes the report to SXM562RP ("Exam Result Analysis Report-By Grades"). | SXM562.RPG / SXM562RP.PRTF |
| RP-2 | Report type '2' -- SXM569 -- "Examination Result Analysis - By Teaching Teachers": analyses results by teaching teacher. It works on the WRKEANL1 member and writes the report to SXM569RP ("Exam Result Analysis Report-By Teaching Teachers"). | SXM569.RPG / SXM569RP.PRTF |
| RP-3 | Report type '3' -- SXM573 -- "Examination Result Analysis - By Examiner": analyses results by examiner. It works on the WRKEANL2 member and writes the report to SXM573RP. | SXM573.RPG / SXM573RP.PRTF |
| RP-4 | Report type '4' -- SXM570 -- "Examination Result Analysis By All Examiner - all Grades break by Exam Date": analyses results across all examiners, all grades, broken by exam date. It works on the WRKEANL3 member and writes the report to SXM570RP. | SXM570.RPG / SXM570RP.PRTF |
| RP-5 | The report programs read the staged exam application / result data, aggregate it into their WRKEAN level member (and update WRKEAN), and drive the page layout of their print file. The exact column layout is as defined in the staged PRTF. | SXM562/569/570/573 + RP PRTFs |

---

## 6. Technical Observations

- The authorisation pattern (RTVUSRPRF + SGM580 with environment 'SCH') is
  the standard pattern used across the S500 series CLP controllers; this
  module additionally carries the SCHUAL school-authorisation check, which is
  active here (contrast with S508 / SXM623, where the equivalent chain is
  commented out).
- The work-file design (private member per job + three linked level members)
  supports concurrent runs of different report types without interference.
- The four report programs share a common structure (SETLL / READ loop over
  the WRKEAN level member, chain, update, write); they differ in the
  aggregation key (grade / teaching teacher / examiner / all examiners by
  exam date).
- SXM570 carries a 2012 modification adding printing logic for a second
  examiner scenario (per its header) and a 2005 change for the "all
  examiners" variant.

---

## Modification History

- 2005 (05/03/2004 header): SXM573 modified to allow printing of the
  analysis by all examiners.
- 2011 (18 Feb 2011): SXM569 / SXM570 / SXM573 recompiled due to address
  fields in SXMTCH changing from 30 to 40 characters.
- 2012 (30 Oct 2012): SXM570 added printing logic for the second examiner
  scenario (per source header).
- 2024 (260924, TAYLH): result update count for LG exam changed in the report
  programs.
- No commented-out code requiring record was identified in SXM561.RPG during
  this trace pass.
