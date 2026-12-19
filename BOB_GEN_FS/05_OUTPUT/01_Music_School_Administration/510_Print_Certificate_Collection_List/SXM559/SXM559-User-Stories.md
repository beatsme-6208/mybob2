# Print Certificate Collection List
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Print
Certificate Collection List module (S510, controller SXM559CL, program SXM559,
report program SXM560) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, and each story is
linked to the business rules that implement it.

---

## Metadata

| Field | Value |
|---|---|
| Module | Print Certificate Collection List (S510) |
| Primary Program | SXM559 |
| Controller | SXM559CL |
| Report Program | SXM560 |
| Report File | SXM560RP |
| Business Area | Music School Administration -- Examination |
| Primary Users | School / examination administration staff |

---

## Theme A -- Access and Authorisation

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S510-01 | As school staff I want to be checked for authorisation before I can open the module, so that only authorised users can produce collection listings. | The system checks the user profile and calls the central authorisation program with program name SXM559. If authorisation fails, no screen appears and the user returns to the menu. | High | AU-1, AU-2 |
| US-S510-02 | As school staff I want the authorisation check to use my own user and school, so that authority is applied per user, per program and per school. | The controller passes the user ID, menu authority, school number and special level to SGM580. | High | AU-1, AU-3 |

## Theme B -- Selecting the Listing Scope

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S510-03 | As school staff I want to search for the school and the exam code, so that I do not have to type codes from memory. | Cmd 02 opens the store search (SGM526); Cmd 03 opens the exam search (SXM505). | Medium | SC-2, SC-3 |
| US-S510-04 | As school staff I want the system to reject a non-existent school or period, so that the job never runs on invalid parameters. | A missing school (ERR1), unknown school (ERR2) or invalid period (ERR3 / ERR4) is refused with an on-screen error. | High | V-1, V-2, V-3 |
| US-S510-05 | As school staff I want the system to tell me when there are no applications for the period, so that I do not submit an empty job. | If SXMEAPL2 has no records for the school + period, the accept is refused (ERR5). | High | V-4 |
| US-S510-06 | As school staff I want the system to stop me until the exam results have been updated, so that I never print a collection list with missing results. | If no application carries the result-updated status 'C', the accept is refused with the "results not being updated yet" message (ERR7). | High | V-5 |

## Theme C -- Producing the Collection Listing

| ID | Story | Acceptance Criteria | Priority | Rules |
|---|---|---|---|---|
| US-S510-07 | As school staff I want the listing to contain only candidates who actually have a result, so that the collection list matches who receives a certificate. | Only records with status 'C' and a non-blank result are included; records whose grade does not match the exam are skipped. | High | RP-3, RP-4 |
| US-S510-08 | As school staff I want each line to carry a certificate number, so that certificates can be issued and tracked. | The certificate number is the period year (YY) followed by the application number. | High | RP-5 |
| US-S510-09 | As school staff I want the candidate name to be correct whether or not the candidate is an enrolled student, so that the list is usable for collection. | Enrolled students take the name from the student master and status; others from the candidate file. | High | RP-6 |
| US-S510-10 | As school staff I want the responsible teacher on each line, so that the school can route the collection. | The teacher comes from the external teacher file for teacher type '0' and from the YMS teacher master otherwise. | Medium | RP-7 |
| US-S510-11 | As school staff I want a signature column on the listing, so that collection of each certificate can be signed off. | The report (SXM560RP) includes a signature column. | High | RP-8 |
| US-S510-12 | As school staff I want the listing to run as a batch job, so that the screen is not blocked. | The controller submits SXM560 to the report output queue (MENU16, 8228). | High | RP-1 |
| US-S510-13 | As school staff I want to return to the menu without printing, so that I can abandon the operation safely. | Cmd 01 / F3 returns to the calling menu without submitting. | Medium | -- |

---

## Stories Outside Staged Source

The search programs SGM526 and SXM505 are not staged for this module. The
interactive behaviour inside them is marked "Unable to determine from source
code" where it matters.
