# Print YMA Lower Grade Exam Notice
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints and behaviour of the
Print YMA Lower Grade Exam Notice module (S506, controller SXM597CL, program
SXM597, display file SXM597FM) in plain business language. It is intended for
business stakeholders, system analysts, testers and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked
"Unable to determine from source code" indicate areas where the staged source
does not provide sufficient evidence.

This module lets examination staff select a Lower Grade Yamaha Music Academy
(YMA) examination by period and exam code, review the scheduled examination
lines with candidate counts, and print exam notices either individually
(program SXM542) or in batch (controller SXM596CL).

---

## Module Metadata

| Field | Value |
|---|---|
| Module | Print YMA Lower Grade Exam Notice (S506) |
| Primary Program | SXM597 |
| Controller | SXM597CL |
| Display File | SXM597FM (subfile screens SCRN1/SCRN2/SCRN3) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination / school administration staff |
| Files Accessed | SXMSDHL2, SXMSDD, SGMEXML1, SXMECA, TBLSTR, MENUCTL (read) |
| Programs Called | SXM505, SXM542, SXM596CL, SGM525, DAT506, DAT507, DATE10, TBLSTR, MENUCTL |

---

## 1. Access and Authorisation

| ID | Rule | Evidence |
|---|---|---|
| AU-1 | Before the screen is displayed, the controller SXM597CL retrieves the user profile (RTVUSRPRF) and calls the central authorisation program SGM580 with the school environment code 'SCH', the user, the menu authority level, the program name 'SXM597', the school number and the special level. | SXM597CL |
| AU-2 | If the cancel code returned by SGM580 is anything other than 'OK', the controller ends the program immediately and the user is returned to the calling menu. No screen is shown. | SXM597CL (IF &CANCOD *NE 'OK' -- END) |
| AU-3 | The program name passed to SGM580 is the module's own name 'SXM597', so authorisation is maintained per program, not per menu. | SXM597CL (PRGNM) |

SGM580 is an available shared utility (confirmed present in the system).

---

## 2. Exam Selection and Subfile Display

| ID | Rule | Evidence |
|---|---|---|
| SF-1 | The user enters an examination period (YYYYMM) and an examination code. The subfile lists the examination schedule lines (file SXMSDHL2) whose schedule status is 'S' (scheduled) and whose period matches the entered examination period. | SXM597.RPG |
| SF-2 | The candidate count shown per schedule line is derived from the schedule detail records in file SXMSDD whose detail status is 'S'. | SXM597.RPG |
| SF-3 | Command 02 (Srch Exam) calls the exam search program SXM505 so the user can look up valid examination codes for the period without typing the code from memory. | SXM597.RPG (CALL SXM505) |
| SF-4 | Command 06 (Select All) marks every line in the subfile as selected ('X'). | SXM597FM / SXM597.RPG |
| SF-5 | The user marks individual lines with 'X' to select them for batch printing, or with 'I' to request individual printing of that line. | SXM597FM (Select with an 'X'; View Detail = 'I' & Prt Individual) |

---

## 3. Input Validation

| ID | Error | Rule |
|---|---|---|
| V-1 | ERR1 | Examination code is required. Accept (Cmd 07 / F7) is refused if the exam code is blank. |
| V-2 | ERR2 | The entered examination code must exist in the exam code master (SGMEXML1). Unknown codes are rejected. |
| V-3 | ERR3 | The examination period (YYYYMM) must be present and in valid format. |
| V-4 | ERR4 | The examination period must be a valid period according to the period validity programs SGM525 / DAT506. |
| V-5 | ERR7 | The examination category of the selected exam must be one of 'LG', 'LP' or 'AT' (Lower Grade family). Exams of any other category (for example Higher Grade) are rejected on this screen. The meaning of the category code letters is not defined in the staged source. |
| V-6 | ERR8 | A second examination code validity check is made against the exam code detail file SXMECA. The precise trigger differs from ERR2; the exact boundary between ERR2 and ERR8 cannot be determined from source code. |
| V-7 | ERR9 | The reporting time (in minutes) must be entered. Blank reporting time is rejected. |
| V-8 | ERR10 | The reporting time must be a whole number between 1 and 60 minutes. Values outside this range are rejected. |

Validation messages are displayed on the screen next to the affected field.
The exact wording of each message text is not preserved in the staged RPG and
is therefore not reproduced here.

---

## 4. Individual Notice Printing

| ID | Rule | Evidence |
|---|---|---|
| IV-1 | When a subfile line is marked 'I' (View Detail / Print Individual), the program calls the individual notice program SXM542 with option '1' and the exam type of the selected exam, and the individual exam notice for that line is produced. | SXM597.RPG (CALL SXM542) |
| IV-2 | The layout and content of the individual notice itself are produced by SXM542, which is not staged for this module. Unable to determine from source code. | -- |

---

## 5. Batch Notice Printing

| ID | Rule | Evidence |
|---|---|---|
| BT-1 | When lines are marked 'X' (selected) and the user accepts (Cmd 07 / F7), the program calls the batch printing controller SXM596CL, which submits the batch notice printing job. | SXM597.RPG (CALL SXM596CL) |
| BT-2 | The choice code passed to SXM596CL depends on the base number (BASE#) of the selected exam: base number 101 (Lower Grade) passes choice '3'; base number 100, 102 or 103 passes choice '2'. If the base number is none of 100, 101, 102 or 103, no batch job is started. The business meaning of the base numbers is not defined in the staged source. | SXM597.RPG |
| BT-3 | The behaviour of the batch job itself (printing sequence, report form, spool routing) is controlled by SXM596CL, which is not staged for this module. Unable to determine from source code. | -- |

---

## 6. Reporting Time

| ID | Rule |
|---|---|
| RT-1 | The reporting time, in minutes, is a mandatory value between 1 and 60 (see V-7 / V-8) and is passed to the printing process. Its downstream use is inside SXM542 / SXM596CL, which are not staged. |

---

## 7. Technical Observations

- The authorisation pattern (RTVUSRPRF + SGM580 with environment 'SCH') is the
  standard pattern used across the S500 series CLP controllers.
- No commented-out code requiring record was identified in SXM597.RPG during
  this trace pass.
- Screen commands visible on the display file: Cmd 01 = Return, Cmd 02 = Srch
  Exam, Cmd 06 = Select All, Cmd 07 = Accept.

---

## Modification History

No change-log entries beyond the staged source headers were recorded in this
documentation pass. See the SXM597.RPG and SXM597CL headers for the original
author and compile history.
