# Print Fundamental Exam Notice
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print
Fundamental Exam Notice module (S508, controller SXM623CL, program SXM623,
batch job SXM618JQ, batch program SXM618) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme,
and each story is linked to the business rules that implement it.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print Fundamental Exam Notice (S508) |
| Primary Program | SXM623 |
| Controller | SXM623CL |
| Batch Job | SXM618JQ |
| Batch Program | SXM618 |
| Notice Form | SXM618IP |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration staff |

---

## Theme A -- Access and Authorisation

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S508-01 | As examination staff I want to be checked for authorisation before I can open the module, so that only authorised users can start exam notice runs. | The system checks the user profile and calls the central authorisation program with program name SXM623. If authorisation fails, no screen appears and the user returns to the menu. | High | AU-1, AU-2 |
| US-S508-02 | As examination staff I want the authorisation check to use my own user and school, so that authority is applied per user, per program and per school. | The controller passes the user ID, menu authority, school number and special level to SGM580. | High | AU-1, AU-3 |

## Theme B -- Entering the Examination Run

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S508-03 | As examination staff I want to search for the examination centre, so that I do not have to type store codes from memory. | Pressing Cmd 02 opens the store search program (SGM526). | Medium | SC-2 |
| US-S508-04 | As examination staff I want to search for valid examination codes, so that I select the right exam. | Pressing Cmd 04 opens the exam search program (SXM505). | Medium | SC-3 |
| US-S508-05 | As examination staff I want the system to reject a non-existent examination centre, so that notices are never staged for an invalid school. | Blank centre (ERR1) or unknown centre (ERR2) is refused with an on-screen error. | High | V-1, V-2 |
| US-S508-06 | As examination staff I want the examination date to be validated, so that notices cannot be staged for an impossible exam date. | A missing or invalid date (ERR3 / ERR4) is refused. | High | V-3, V-4 |
| US-S508-07 | As examination staff I want the system to accept only Fundamental exams, so that this screen cannot be misused for other exam families. | A blank exam code (ERR7), unknown exam (ERR8) or non-Fundamental base number (ERR29, base must be 104) is refused. | High | V-5, V-6, V-10 |
| US-S508-08 | As examination staff I want the examination grade to be validated against the exam, so that notices go out under the correct grade. | Grade missing (ERR30) or grade not matching the exam (ERR31 / ERR32) is refused. | High | V-7, V-8, V-9 |
| US-S508-09 | As examination staff I want to set the reporting time in minutes before printing, so that the notice carries the right reporting window. | Reporting time must be entered (ERR33) and must be between 1 and 60 (ERR34). | High | V-11, V-12 |

## Theme C -- Staging and Printing the Notices

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S508-10 | As examination staff I want only valid applications to receive notices, so that no notice is produced for cancelled or incomplete applications. | Only application records with status 'S' for the school, period and grade are staged in the work file. | High | ST-1, ST-3 |
| US-S508-11 | As examination staff I want the notice run to happen in a batch job, so that the screen is not blocked and a large run can be produced. | The controller stages the work file and submits the batch job SXM618JQ, which prints via SXM618. | High | BJ-1, BJ-2 |
| US-S508-12 | As a candidate I want my notice to show my correct name and address, whether I am an enrolled student or not. | Students take name/address from the student master and status, with membership address where applicable; non-students take them from the candidate record. | High | BP-2 |
| US-S508-13 | As a candidate I want my notice to list the exam subjects I am sitting, so that I know what to prepare. | The subject list on the notice is built from the exam subject files. | High | BP-4 |
| US-S508-14 | As a candidate I want my notice to show a clear candidate number, so that I can identify myself on exam day. | The candidate number is obtained via the GETALP lookup. | Medium | BP-5 |
| US-S508-15 | As a candidate I want my notice only if I am actually scheduled on the exam date, so that I am not asked to attend an exam I am not entered for. | Applications without a scheduled entry (detail status 'S') on the exam date are skipped. | High | BP-1 |
| US-S508-16 | As the school I want a notice report by email after the run, so that I get confirmation without checking the spool. | The batch job calls the email report program DEV583CL after printing. Behaviour inside DEV583CL: unable to determine from source code. | Medium | BJ-2, BJ-3 |
| US-S508-17 | As examination staff I want to return to the menu without printing, so that I can abandon the operation safely. | Cmd 01 / F3 returns to the calling menu without staging or printing. | Medium | -- |

---

## Stories Outside Staged Source

The overlay form SXM596A and the email report program DEV583CL are not staged
for this module. Those behaviours are marked "Unable to determine from source
code" throughout this set of documents.
