# Print YMA Higher Grade Exam Notice
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print YMA
Higher Grade Exam Notice module (S507, controller SXM595CL, program SXM595)
from the perspective of the people who use it. Stories are written in plain
business language, grouped by theme, and each story is linked to the business
rules that implement it.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print YMA Higher Grade Exam Notice (S507) |
| Primary Program | SXM595 |
| Controller | SXM595CL |
| Display File | SXM595FM |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration staff |

---

## Theme A -- Access and Authorisation

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S507-01 | As examination staff I want to be checked for authorisation before I can open the module, so that only authorised users can print exam notices. | The system checks the user profile and calls the central authorisation program with program name SXM595. If authorisation fails, no screen appears and the user returns to the menu. | High | AU-1, AU-2 |
| US-S507-02 | As examination staff I want the authorisation check to use my own user and school, so that authority is applied per user, per program and per school. | The controller passes the user ID, menu authority, school number and special level to SGM580. | High | AU-1, AU-3 |

## Theme B -- Selecting the Examination

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S507-03 | As examination staff I want to search for available exam codes, so that I do not have to type codes from memory. | Pressing Cmd 03 opens the exam search program (SXM505) which lists exams for the period. | Medium | SF-3 |
| US-S507-04 | As examination staff I want the system to reject an invalid exam code, so that notices are never produced for a non-existent exam. | Blank exam code (ERR1) or unknown exam code (ERR2) is refused with an on-screen error. | High | V-1, V-2 |
| US-S507-05 | As examination staff I want the system to reject exams that are not Higher Grade exams, so that this screen cannot be misused for other exam families. | An exam whose category is not 'HG' is refused (ERR11). | High | V-5 |
| US-S507-06 | As examination staff I want the examination period to be validated, so that notices cannot be produced for a non-existent period. | A missing or malformed period (ERR3) or a period that fails the period validity check (ERR4) is refused. | High | V-3, V-4 |

## Theme C -- Reviewing and Selecting Examination Lines

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S507-07 | As examination staff I want to see the scheduled examination lines for the period with candidate counts, so that I can verify the scope before printing. | The subfile lists schedule lines with status 'S' matching the period; candidate counts come from detail records with status 'S'. | High | SF-1, SF-2 |
| US-S507-08 | As examination staff I want to mark individual lines for selection, so that I can print a subset only. | Lines can be marked 'X' (select) or 'I' (individual) independently. | High | SF-4 |

## Theme D -- Printing Individual and Batch Notices

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S507-09 | As examination staff I want to print the notice for a single examination line, so that I can issue a replacement or single notice. | Marking a line 'I' calls the individual printing program SXM542 with the exam type for that line. | High | IV-1 |
| US-S507-10 | As examination staff I want the notice to reflect whether the exam is Practical or Written, so that the right notice version is produced. | The exam type is derived as 'P' (Practical) or 'W' (Written) and passed to the printing programs. | High | IV-2 |
| US-S507-11 | As examination staff I want to submit all selected lines as a batch print, so that a full notice run can be produced in one operation. | Accepting with selected ('X') lines calls the batch controller SXM596CL, which submits the batch job with the exam type. | High | BT-1 |
| US-S507-12 | As examination staff I want to set the reporting time in minutes before printing, so that the print run uses the required reporting window. | Reporting time must be present and must be between 1 and 60; invalid values are refused with an on-screen error. | High | V-6 |
| US-S507-13 | As examination staff I want to return to the menu without printing, so that I can abandon the operation safely. | Cmd 01 / F3 returns to the calling menu without any print activity. | Medium | -- |

## Theme E -- Printing by Candidate or by School

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S507-14 | As examination staff I want to print a notice for one specific candidate, so that I can issue a targeted replacement notice. | Cmd 04 opens the print-by-candidate program SXM592. Behaviour inside SXM592: unable to determine from source code. | Medium | CS-1 |
| US-S507-15 | As examination staff I want to print notices for a whole school, so that a school-level run can be produced without selecting lines one by one. | Cmd 05 opens the print-by-school program SXM593. Behaviour inside SXM593: unable to determine from source code. | Medium | CS-2 |

---

## Stories Outside Staged Source

The content of the printed notices (SXM542, SXM596CL, SXM592, SXM593) is
produced by programs that are not staged for this module. Those behaviours are
marked "Unable to determine from source code" throughout this set of
documents.
