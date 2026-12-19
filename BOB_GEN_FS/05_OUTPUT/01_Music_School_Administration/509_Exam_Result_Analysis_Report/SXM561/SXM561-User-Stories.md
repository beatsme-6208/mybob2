# Exam Result Analysis Report
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam
Result Analysis Report module (S509, controller SXM561CL, program SXM561,
batch job SXM561JQ, report programs SXM562 / SXM569 / SXM570 / SXM573) from
the perspective of the people who use it. Stories are written in plain
business language, grouped by theme, and each story is linked to the business
rules that implement it.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Result Analysis Report (S509) |
| Primary Program | SXM561 |
| Controller | SXM561CL |
| Batch Job | SXM561JQ |
| Report programs | SXM562 (by exam grade), SXM569 (by teaching teacher), SXM573 (by examiner), SXM570 (by all examiners) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination / school administration staff |

---

## Theme A -- Access and Authorisation

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S509-01 | As examination staff I want to be checked for authorisation before I can open the module, so that only authorised users can run result analysis. | The system checks the user profile and calls the central authorisation program with program name SXM561. If authorisation fails, no screen appears and the user returns to the menu. | High | AU-1, AU-2 |
| US-S509-02 | As examination staff I want to be able to run the analysis only for schools I am authorised for, so that I cannot read other schools' results. | The selected school is checked against the school authorisation file; an unauthorised school is refused with error 3. | High | AU-3 |

## Theme B -- Selecting the Analysis Scope

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S509-03 | As examination staff I want to search for the school, exam code, teachers and examiner, so that I do not have to type numbers from memory. | Cmd 02 store search (SGM526), Cmd 03 exam search (SXM505), Cmd 04 YMS teacher search (STC501), Cmd 05 non-YMS teacher search (STC621), Cmd 06 examiner search (SXM543CL). | Medium | SC-2 to SC-6 |
| US-S509-04 | As examination staff I want the system to know whether my teacher is a YMS or non-YMS teacher, so that the analysis joins the right teacher file. | A teacher found via Cmd 04 is typed '1' (YMS, STCMST); via Cmd 05 typed '0' (non-YMS, SXMTCH). | High | SC-4, SC-5 |
| US-S509-05 | As examination staff I want the system to prevent me combining a teacher and an examiner in one run, so that the report is not ambiguous. | Selecting both a teaching teacher and an examiner is refused with error 17. | High | V-2 |
| US-S509-06 | As examination staff I want the other required fields validated before the run is accepted, so that the batch job never fails on missing data. | The validation matrix (errors 1 to 21) runs on Cmd 07; failures are shown on the screen. | High | V-3 |

## Theme C -- Choosing the Analysis View

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S509-07 | As examination staff I want the default report to show results by exam grade, so that I get the standard "All The Exam Grades" analysis without extra selection. | No analysis option selected gives report type '1', which runs SXM562. | High | RT-1, RT-2 |
| US-S509-08 | As examination staff I want to see how results break down by teaching teacher, so that I can compare teacher outcomes. | The by-teaching-teacher option gives report type '2', which runs SXM569. | High | RT-1, RT-2 |
| US-S509-09 | As examination staff I want to see how results break down by examiner, so that I can compare examiner outcomes. | The by-examiner option gives report type '3', which runs SXM573. | High | RT-1, RT-2 |
| US-S509-10 | As examination staff I want a combined view of all examiners across all grades broken by exam date, so that I can review the whole cycle. | The all-examiners option gives report type '4', which runs SXM570. | Medium | RT-1, RT-2 |

## Theme D -- Running and Receiving the Report

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S509-11 | As examination staff I want the analysis to run in a batch job, so that the screen is not blocked by a long run. | The controller submits SXM561JQ to the report output queue and posts a confirmation message (MSGJOBQ). | High | BJ-1 |
| US-S509-12 | As examination staff I want to be able to run two analyses at the same time without corrupting each other, so that I am not blocked by another user's run. | Each job gets its own private work-file members (WRKEAN + WRKEANL1/2/3) via MBRGET / ADDMBR / ADDLFMBR and OVRDBF. | High | BJ-2 |
| US-S509-13 | As examination staff I want the work files cleaned up after the run, so that stale data does not affect the next run. | The job deletes its work-file members (ZAPMBR) and removes all database overrides (DLTOVR *ALL) after printing. | Medium | BJ-4 |
| US-S509-14 | As examination staff I want to cancel the accept without running anything, so that I can abandon the operation safely. | If the accept is cancelled (return flag 'KA'), the controller ends without submitting a job. | Medium | RT-3 |

---

## Stories Outside Staged Source

The search programs SGM526, SXM505, STC501, STC621 and SXM543CL are not
staged for this module. The interactive behaviour inside them is marked
"Unable to determine from source code" where it matters.
