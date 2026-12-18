# Create New Achievement Test Schedule -- Business Rules Wiki
## SXM604CL / SXM604 -- Music School Administration System

> **Module:** S473 -- Create New Achievement Test Schedule
> **Controller:** SXM604CL (CL program, 32 lines)
> **Screen program:** SXM604 (OPM RPG III, 1019 lines, written 15 Feb 2007 by TEECH;
> modified 18 Feb 2011 -- SXMTCH address fields widened 30 to 40 characters; modified
> 09 Mar 2012 by Janice Tay -- added SGM527 sales-team/staff-file user access check)
> **Display file:** SXM604FM (record format SCRN1, 24x80)
> **Document standard:** Business View v2 -- business terms only, no RPG field names or
> indicator numbers in the prose. Source-traced; ASCII only.
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Module Summary](#1-module-summary)
2. [Business Rule Catalogue](#2-business-rule-catalogue)
3. [Validation Message Inventory](#3-validation-message-inventory)
4. [Program Call Inventory](#4-program-call-inventory)
5. [Known Gaps](#5-known-gaps)

---

## 1. Module Summary

The Create New Achievement Test Schedule module lets an authorised exam-administration
user create one achievement test schedule: centre, test date, studio, exam code, exam
grade, start/end times, and up to three examiners (examiner 1 required; examiners 2 and
3 optional). Cmd07 (Grouping/Accept) first runs an internal VALID routine that copies
matching exam-application rows into a work file, then hands the payload to SXM601CL.

The program header states the module's design intent explicitly: "Creation will not
check for clashing of own teacher and examiner as most of the time the teaching teacher
is the one to assess the candidates. Also, all the candidates will take test at a same
time in a specific studio." Consequently there is NO same-school clash check and NO
time-overlap test; only a date-based cross-school examiner clash scan exists. There is
also no duplicate-schedule scan (the schedule-key klist declared for it is unused).

---

## 2. Business Rule Catalogue

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
(SXM604CL) retrieves the IBM i user profile and calls SGM580 (program type 'SCH',
minimum access level 1, program name 'SXM604') before launching SXM604. If the check
fails, the program ends silently with no message. Pass: the schedule screen opens. Fail:
the program exits silently and the user returns to the calling menu.
Source: SXM604CL.CLP lines 21-24.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.
Source: SXM604CL.CLP line 6 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

### BR-003: User Number Passed to the Screen Program

The controller passes the internal user number resolved by SGM580 to SXM604 as its only
parameter; the screen program uses it for the school-authority check.
Source: SXM604CL.CLP line 30; SXM604.RPG lines 52-53.

### BR-004: Achievement Test Centre Is Required and Must Exist

On every Enter the Achievement Test Centre (school number) must be keyed and must exist
in the School Master. When found, the centre short name is displayed beside the field.
Fail: "Examination Centre cannot be blank !" / "Examination Centre not found, please
check !".
Source: SXM604.RPG lines 346-358.

### BR-005: User Must Be Authorised for the Examined Centre

The shared authority program SGM527 checks whether the signed-in user's internal user
number is authorised for the entered school (added 09 Mar 2012 for the sales-team/staff
file user access). If SGM527 does not return 'Y', the entry is rejected. (The older
per-store user-access file check SCHUAL was commented out in March 2009 in this copy.)
Fail: "You are not authorised to access this school."
Source: SXM604.RPG lines 360-373.

### BR-006: Achievement Test Date Is Required and Must Be a Valid Calendar Date

The Achievement Test Date must be keyed, must pass the shared calendar-date check
(SGM525), and must pass a second shared date check (SST510) that supplies its own
message text on rejection. Scheduling on past dates is allowed (the declared message
"Schedule for passed date is not allowed !" is never used). The date is converted to a
YMD number and a Y/M value for the clash scan and the VALID routine.
Fail: "Schedule Date cannot be blank !" / "Invalid Date keyed in !" / SST510 message.
Source: SXM604.RPG lines 377-411.

### BR-007: Studio For Test Is Required and Must Exist

The Studio For Test number must be keyed and must exist in the Studio Master (the
validation chain chains GMSTD; the Cmd03 search helper checks SXMSTD). When found, the
exam type / base name is resolved through the Exam Base file keyed by type, base, and
two category values; if the Exam Base record is missing the type is left blank without
error. Fail: "Examination Studio must not be blank !" / "Examination Studio not found,
please check !".
Source: SXM604.RPG lines 413-432 and 149-174.

### BR-008: Examination Code Must Exist (No Exam-Type Restriction)

The Examination Code must be keyed and must exist in the Exam Code Lookup (SGMEXML1).
Unlike the fundamental-exam module there is NO course-base restriction here -- the
"Only Fundamental Exam is allowed" test is commented out of the source, so any valid
exam code is accepted. Fail: "Examination Code must not be blank !" / "Examination Code
not found, please check !".
Source: SXM604.RPG lines 434-454 (fundamental test commented out at lines 441-445).

### BR-009: Examination Grade Is Required, Must Exist, and Must Match the Exam

The Examination Grade code must be keyed, must exist in the Grade Master lookup (record
format GRDL1), and the grade's exam number must equal the scheduled exam number. The
grade number and grade description are resolved for the schedule. Fail: "Examination
Grade must not be blanks !" / "Examination Grade not exist, please check !" /
"Examination Grade and Exam Code not match, please check !".
Source: SXM604.RPG lines 456-478.

### BR-010: Schedule Start and End Times Are Required and Ordered

Both times must be keyed. Each must be a valid time (0 to 2359 with minutes 00-59). The
end time must be later than the start time. This module has NO break-window fields (the
tea-break and lunch-break messages are declared but unused). Fail: "Schedule Start/End
Time must not be blank !" / "Invalid Time entered !" / "Schedule End Time must be later
than Start Time !".
Source: SXM604.RPG lines 480-530.

### BR-011: Examiner 1 Is Required; Examiners 2 and 3 Are Optional but Must Exist

Examiner slot 1 must be filled; slots 2 and 3 may be blank. Each keyed examiner number
must exist in the Examiner Master (SXMENR). Fail: "Examiner Number must not be blank !"
/ "Examiner not exist, please check !".
Source: SXM604.RPG lines 534-552 (EN1), 595-609 (EN2), 650-666 (EN3).

### BR-012: Examiner Name and Type Are Resolved from Teacher or Contract-Teacher Master

Each existing examiner is classified by type from the Examiner Master. Type '1' means a
teacher: the name is resolved from the Teacher Master (STCMST) through SST508. Any other
type means a contract teacher: the name is resolved from the Contract Teacher Master
(SXMTCH) through SST508. If the underlying master record is missing, the name is left
blank (no error). NOTE: this program does NOT check the teacher quit date.
Source: SXM604.RPG lines 553-585 (and repeated blocks for slots 2/3).

### BR-013: Examiner Must Hold a Valid Invigilate Grade for This Exam

Each keyed examiner must have an invigilate-grade record (SXMIVG) whose valid window
covers the examination date and whose grade entry (via the Grade Master, GMGRD) matches
the exam being scheduled. Expiry date zero means "no expiry" (treated as 99999999).
Fail: "Examiner not allow to invigilate this exam, please check!".
Source: SXM604.RPG CHKNER subroutine lines 897-947; called for EN1 (line 591), EN2 (line
646), EN3 (line 705).

### BR-014: No Duplicate Examiner Within the Schedule

The same examiner number may not appear in more than one examiner slot (pairs 1-2, 1-3,
2-3). Fail: "Duplicate Examiner, please check !".
Source: SXM604.RPG lines 710-731.

### BR-015: Examiner Cross-School Clash Check (Date-Based, No Time Test, No Same-School Check)

The program scans the schedule file (SXMSDH, record format SDHL3) for all non-void rows
on the SAME test date. Rows for the SAME school are skipped. For rows at OTHER schools,
if any of the new schedule's three examiners appears in any of the row's three examiner
slots, the entry is rejected. This implements the header's stated design: the module
deliberately does NOT check clashes for the school's own teacher/examiner, because the
teaching teacher usually assesses the candidates, and all candidates take the test at
the same time in one studio. There is also NO time-overlap test -- any other-school
same-date row sharing an examiner blocks the entry, even if the times do not overlap.
Fail: "Examiner schedule clashes with other school,please check !".
Source: SXM604.RPG lines 733-800; header comment lines 5-10.

### BR-016: Cmd02 Search for Authorised Exam School/Store

Pressing Cmd02 opens the shared school search (SGM526) for the signed-in user. If a
school number is returned, it is copied into the Achievement Test Centre field and the
screen refreshes (the centre short name is resolved from the School Master).
Source: SXM604.RPG lines 131-143.

### BR-017: Cmd03 Search Exam Studio

Pressing Cmd03 opens the studio search (SXM533, not staged) passing the centre and
receiving the studio number, exam type, and model. If the returned studio exists in the
Studio search file (SXMSTD), the studio description is resolved and the screen
redisplays. If the studio is NOT found, the screen shows "You are not authorised to
access this school." -- a mislabelled message for a studio lookup failure.
Source: SXM604.RPG lines 149-174.

### BR-018: Cmd04 Search Exam Code

Pressing Cmd04 opens the exam code search (SXM505, not staged) and fills the
Examination Code. When the returned code exists in the Exam Code Lookup, the exam number
and description are resolved; a blank result clears the description.
Source: SXM604.RPG lines 179-196.

### BR-019: Cmd05 / Cmd06 / Cmd08 Search Examiners 1 / 2 / 3

Cmd05, Cmd06 and Cmd08 open the examiner search (SXM546) for examiner slots 1, 2 and 3
respectively. Each passes the user number, receives the examiner number plus a grade and
an exam date placeholder, then resolves the examiner's real number, type, and name from
the Teacher or Contract-Teacher Master exactly as the Enter chain does.
Source: SXM604.RPG lines 201-243 (Cmd05), 248-292 (Cmd06), 297-341 (Cmd08).

### BR-020: Cmd07 (Grouping/Accept) Runs VALID Then Hands the Schedule to SXM601CL

After validation passes, pressing Cmd07 first runs the VALID routine, which scans the
Exam Application List (SXMEAPL2) for the centre and year-month: rows whose grade number
matches the keyed grade and whose exam matches the scheduled exam are copied into the
Exam Work File (WRKEXM) after checking the Exam Fundamental Flag file (SXMECA) -- a row
passes when SXMECA says the exam is not a fundamental exam (flag 'N') with application
status 'S' or 'A', or when the status is 'A'. VALID then calls SXM601CL with 12
parameters (user number, centre, studio, exam number, grade number, date, start time,
end time, examiner 1, examiner 2, examiner 3, command key). If SXM601CL returns 'KA' the
screen redisplays unchanged; otherwise all entry fields are cleared. The actual
accept/save behaviour is inside SXM601CL, which is NOT staged: Unable to determine from
source code.
Source: SXM604.RPG lines 808-835 (accept block) and 843-892 (VALID routine).

### BR-021: Cmd01 (Return) Exits

Pressing Cmd01 at any point ends the program; the controller then ends.
Source: SXM604.RPG lines 125, 837-838.

### BR-022: Schedule Batch Status Field Is Displayed But Not Validated

The screen carries a "Schedule Batch Status" input field and its description, but no
validation reads it and the Cmd07 hand-off does not pass it; INITV clears it on reset.
Its business purpose: Unable to determine from source code.
Source: SXM604FM.DSPF lines 88-94; SXM604.RPG line 969 (INITV clear only).

---

## 3. Validation Message Inventory

32 messages are declared in the compile-time ERR table; 24 are actually reachable.

| # | Message | Shown? |
|---|---|---|
| 01 | Examination Centre cannot be blank ! | Yes |
| 02 | Examination Centre not found, please check ! | Yes |
| 03 | Schedule Date cannot be blank ! | Yes |
| 04 | Invalid Date keyed in ! | Yes |
| 05 | Examination Studio must not be blank ! | Yes |
| 06 | Examination Studio not found, please check ! | Yes |
| 07 | Examination Code must not be blank ! | Yes |
| 08 | Examination Code not found, please check ! | Yes |
| 09 | Schedule Start Time must not be blank ! | Yes |
| 10 | Schedule End Time must not be blank ! | Yes |
| 11 | Schedule End Time must be later than Start Time ! | Yes |
| 12 | Tea Break Start Time must not be blank ! | No -- no break fields |
| 13 | Tea Break End Time must not be blank ! | No -- no break fields |
| 14 | Tea Break End Time must be later than Start Time ! | No -- no break fields |
| 15 | Invalid Lunch Break Start Time ! | No -- no break fields |
| 16 | Lunch Break End Time must not be blank ! | No -- no break fields |
| 17 | Lunch Break End Time must be later than Start Time ! | No -- no break fields |
| 18 | Invalid Time entered ! | Yes |
| 19 | Examiner Number must not be blank ! | Yes |
| 20 | Examiner not allow to invigilate this exam, please check! | Yes |
| 21 | Examiner not exist, please check ! | Yes |
| 22 | The timing keyed in is out of range, please check ! | No -- never assigned |
| 23 | Duplicate Examiner, please check ! | Yes |
| 24 | You are not authorised to access this school. | Yes -- but shown on Cmd03 studio-search failure (mislabelled) |
| 25 | Schedule for passed date is not allowed ! | No -- past-date check commented out |
| 26 | Duplicate Schedule for same school/studio, please check ! | No -- no duplicate-schedule scan |
| 27 | You are not authorised to access this school. | Yes (SGM527 authority failure) |
| 28 | Examiner schedule clashes with other school,please check ! | Yes |
| 29 | Only Fundamental Exam is allowed for SCHEDULE ! | No -- fundamental test commented out |
| 30 | Examination Grade must not be blanks ! | Yes |
| 31 | Examination Grade not exist, please check ! | Yes |
| 32 | Examination Grade and Exam Code not match, please check ! | Yes |

---

## 4. Program Call Inventory

| Callee | Caller | Purpose | Availability |
|---|---|---|---|
| SGM580 | SXM604CL | Auth gate (type 'SCH', level 1) | Available (SCSRC) |
| DATE10 | SXM604 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM604 | Date conversion DMY<->YMD | Available (CTLSRC; staged _SUBPROGRAMS) |
| SGM526 | SXM604 Cmd02 | Authorised school search | Available (_SUBPROGRAMS) |
| SXM533 | SXM604 Cmd03 | Studio search | Not found |
| SXM505 | SXM604 Cmd04 | Exam code search | Not found |
| SXM546 | SXM604 Cmd05/06/08 | Examiner search (x3) | Available (staged folder SXM546_*) |
| SST508 | SXM604 | Name formatting | Available (_SUBPROGRAMS) |
| SGM525 | SXM604 | Calendar date validation | Available (_SUBPROGRAMS) |
| SST510 | SXM604 | Second date check with message | Available (_SUBPROGRAMS) |
| SGM527 | SXM604 | School authority check | Available (_SUBPROGRAMS) |
| SXM601CL | SXM604 Cmd07 | Accept hand-off | Not found |

---

## 5. Known Gaps

| Gap | Detail |
|---|---|
| SXM601CL not staged | The Cmd07 accept/save behaviour cannot be re-implemented from staging alone. |
| SXM533 / SXM505 not staged | Cmd03 and Cmd04 search screens undocumented. |
| Exam master file layouts not staged | SXMSDH (SDHL3), GMSTD, SXMSTD, GMBSE, SGMEXML1, GMGRD (GRDL1), SXMENR, STCMST, SXMTCH, SXMIVG, SXMEAPL2, SXMECA, WRKEXM -- fields inferred from usage only. |
| Schedule Batch Status purpose | Field on screen; no logic reads it. Unable to determine from source code. |
| No same-school clash check / no time-overlap test | Deliberate per program header; differs from other create modules. |

---

*End of SXM604 Business Rules Wiki -- Business View v2.0*
*All rules traced to staged source: SXM604CL.CLP, SXM604.RPG, SXM604FM.DSPF*
*Document standard: Business View v2 | December 2026*