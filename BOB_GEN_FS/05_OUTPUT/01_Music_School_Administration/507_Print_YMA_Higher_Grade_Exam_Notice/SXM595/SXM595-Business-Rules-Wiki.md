# Print YMA Higher Grade Exam Notice
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints and behaviour of the
Print YMA Higher Grade Exam Notice module (S507, controller SXM595CL, program
SXM595, display file SXM595FM) in plain business language. It is intended for
business stakeholders, system analysts, testers and anyone planning migration
or modernisation work.

All rules are traced directly to the staged source code. Statements marked
"Unable to determine from source code" indicate areas where the staged source
does not provide sufficient evidence.

This module is the Higher Grade counterpart of S506 (SXM597). It lets
examination staff select a Higher Grade Yamaha Music Academy (YMA) examination
by period and exam code, review the scheduled examination lines with candidate
counts, and print exam notices individually (program SXM542), in batch
(controller SXM596CL), or via the candidate / school search programs (SXM592,
SXM593).

---

## Module Metadata

| Field | Value |
|---|---|
| Module | Print YMA Higher Grade Exam Notice (S507) |
| Primary Program | SXM595 |
| Controller | SXM595CL |
| Display File | SXM595FM (subfile screen) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination / school administration staff |
| Files Accessed | SXMSDHL2, SXMSDD, SGMEXML1, SXMECA, TBLSTR, MENUCTL (read) |
| Programs Called | SXM505, SXM592, SXM593, SXM542, SXM596CL, SGM525, DAT506, DAT507, DATE10, TBLSTR, MENUCTL |

---

## 1. Access and Authorisation

| ID | Rule | Evidence |
|---|---|---|
| AU-1 | Before the screen is displayed, the controller SXM595CL retrieves the user profile (RTVUSRPRF) and calls the central authorisation program SGM580 with the school environment code 'SCH', the user, the menu authority level, the program name 'SXM595', the school number and the special level. | SXM595CL |
| AU-2 | If the cancel code returned by SGM580 is anything other than 'OK', the controller ends the program immediately and the user is returned to the calling menu. No screen is shown. | SXM595CL (IF &CANCOD *NE 'OK' -- END) |
| AU-3 | The program name passed to SGM580 is the module's own name 'SXM595', so authorisation is maintained per program, not per menu. | SXM595CL (PRGNM) |

SGM580 is an available shared utility (confirmed present in the system).

---

## 2. Exam Selection and Subfile Display

| ID | Rule | Evidence |
|---|---|---|
| SF-1 | The user enters an examination period (YYYYMM) and an examination code. The subfile lists the examination schedule lines (file SXMSDHL2) whose schedule status is 'S' (scheduled) and whose period matches the entered examination period. | SXM595.RPG |
| SF-2 | The candidate count shown per schedule line is derived from the schedule detail records in file SXMSDD whose detail status is 'S'. | SXM595.RPG |
| SF-3 | Command 03 (Srch Exam) calls the exam search program SXM505 so the user can look up valid examination codes for the period without typing the code from memory. (Note: on this screen the exam search is Cmd 03, not Cmd 02 as in the Lower Grade module.) | SXM595.RPG (CALL SXM505) |
| SF-4 | The user marks individual subfile lines with 'X' to select them for batch printing, or with 'I' to request individual printing. | SXM595FM (Select with an 'X'; View Detail = 'I' & Prt Individual) |
| SF-5 | Command 04 calls the print-by-candidate program SXM592, allowing a notice to be produced by candidate number. | SXM595.RPG (CALL SXM592) |
| SF-6 | Command 05 calls the print-by-school program SXM593, allowing notices to be produced by school. | SXM595.RPG (CALL SXM593) |

---

## 3. Input Validation

| ID | Error | Rule |
|---|---|---|
| V-1 | ERR1 | Examination code is required. Accept (Cmd 07 / F7) is refused if the exam code is blank. |
| V-2 | ERR2 | The entered examination code must exist in the exam code master (SGMEXML1). Unknown codes are rejected. |
| V-3 | ERR3 | The examination period (YYYYMM) must be present and in valid format. |
| V-4 | ERR4 | The examination period must be a valid period according to the period validity programs SGM525 / DAT506. |
| V-5 | ERR11 | The examination category of the selected exam must be 'HG' (Higher Grade). Exams of any other category are rejected on this screen. The meaning of the category code letters is not defined in the staged source. |
| V-6 | ERR9 / ERR10 | The reporting time (in minutes) is validated by the VALIDP subroutine: it must be present and must be a whole number between 1 and 60. The precise split of the two error codes on this screen is as displayed by the display file. |

Validation messages are displayed on the screen next to the affected field.
The exact wording of each message text is not preserved in the staged RPG and
is therefore not reproduced here.

---

## 4. Individual Notice Printing

| ID | Rule | Evidence |
|---|---|---|
| IV-1 | When a subfile line is marked 'I' (View Detail / Print Individual), the program calls the individual notice program SXM542 with option '1' and the exam type of the selected exam. | SXM595.RPG (CALL SXM542) |
| IV-2 | The exam type (ETYPE) is derived from the exam and passed to the printing programs: 'P' = Practical, 'W' = Written. | SXM595.RPG |
| IV-3 | The layout and content of the individual notice itself are produced by SXM542, which is not staged for this module. Unable to determine from source code. | -- |

---

## 5. Batch Notice Printing

| ID | Rule | Evidence |
|---|---|---|
| BT-1 | When lines are marked 'X' (selected) and the user accepts (Cmd 07 / F7), the program calls the batch printing controller SXM596CL, which submits the batch notice printing job. The exam type (Practical 'P' or Written 'W') is passed with the call. | SXM595.RPG (CALL SXM596CL) |
| BT-2 | The behaviour of the batch job itself (printing sequence, report form, spool routing) is controlled by SXM596CL, which is not staged for this module. Unable to determine from source code. | -- |

---

## 6. Candidate and School Printing

| ID | Rule | Evidence |
|---|---|---|
| CS-1 | Cmd 04 opens SXM592, the print-by-candidate program. The selection and validation performed inside SXM592 are not staged: unable to determine from source code. | SXM595.RPG (CALL SXM592) |
| CS-2 | Cmd 05 opens SXM593, the print-by-school program. The selection and validation performed inside SXM593 are not staged: unable to determine from source code. | SXM595.RPG (CALL SXM593) |

---

## 7. Technical Observations

- The authorisation pattern (RTVUSRPRF + SGM580 with environment 'SCH') is the
  standard pattern used across the S500 series CLP controllers.
- Commented-out code: a second grade check (GRD2 line) is commented out in
  SXM595.RPG; the active control is the exam category check ERR11 (category
  must be 'HG'). The commented line is recorded here per the modification
  policy and must not be treated as active logic.
- Screen commands visible on the display file: Cmd 01 = Return, Cmd 03 = Srch
  Exam, Cmd 07 = Accept; selection with 'X', 'I' for view detail / individual
  print. Cmd 04 / Cmd 05 labels are as displayed on screen (search by
  candidate / search by school).

---

## Modification History

No change-log entries beyond the staged source headers were recorded in this
documentation pass. See the SXM595.RPG and SXM595CL headers for the original
author and compile history.
