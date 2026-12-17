# Business Rules Wiki: Studio Occupancy Listing

**Module:** Studio Occupancy Listing
**Primary Program:** SRM515 (interactive parameter screen)
**CL Controller:** SRM515CL
**Display File:** SRM515FM
**Batch Print Program:** SRM516JQ (called via SBMJOB)
**Menu Option S No:** 64
**Created:** 07/04/2003 (Janice Tay)
**Last Modified:** 21/02/2012 (Janice Tay — include check for sales team/staff file for user access stores)

---

## 1. Module Overview

The Studio Occupancy Listing module provides an interactive parameter entry screen. The user selects report month, day, report types (1–3), and optionally enables download mode. The CL prepares user-specific work file members (WRKDPT, WRKDLC), calls the interactive selection screen (SRM515), and on Accept, submits the batch report job (SRM516JQ). No SGM580 authentication is used — access is menu-level only.

---

## 2. Access Control

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM515-001 | No SGM580 authentication. Access is controlled at the menu level | SRM515CL source |
| BR-SRM515-002 | The user's internal user number is retrieved from MENUPRF | SRM515 source |

---

## 3. Work File Isolation

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM515-003 | MBRGET is called to generate a unique work member name before the interactive screen is displayed | SRM515CL source |
| BR-SRM515-004 | ADDMBR is called for WRKDPT and WRKDLC with the generated member name | SRM515CL source |
| BR-SRM515-005 | Both files are overridden (OVRDBF) to use the generated member | SRM515CL source |
| BR-SRM515-006 | On cancel (CANCOD = 'CANCEL'), DLTOVR is called and both WRKDPT and WRKDLC members are removed via ZAPMBR | SRM515CL source |

---

## 4. Email Check (Download Mode)

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM515-007 | Before displaying the selection screen, SGM670 is called to check if the user has an email address on file | SRM515 source (Oct 2011 amendment) |
| BR-SRM515-008 | If the user has no email address (QDWNYN = 'N'), the download option is blocked and indicator 81 is not set | SRM515 source |
| BR-SRM515-009 | If the user has an email address, indicator 81 is set and the download option is available | SRM515 source |

---

## 5. Multi-Select School and Course Code

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM515-010 | Cmd B (Cmd key B) opens SST632 for multi-school selection; if selections are made, the school name field is write-protected and shows "Multiple" | SRM515 source |
| BR-SRM515-011 | Cmd D opens SST640 for multi-course code selection; if selected, course code field is write-protected and shows "Multiple" | SRM515 source |
| BR-SRM515-012 | Multi-selected store keys are written to WRKDLC; multi-selected course codes are written to WRKDPT | SRM515 source |

---

## 6. Report Parameters

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM515-013 | Report month (WRPYM) is a 6-digit YM value (YYYYMM) | SRM515 source |
| BR-SRM515-014 | Day field (WCJDAY) is a 1-character value | SRM515 source |
| BR-SRM515-015 | Three report type flags (WREP1, WREP2, WREP3) are each 1-character indicators | SRM515 source |
| BR-SRM515-016 | WDWNYN (1 char) indicates whether the user wants data download (Y/N) | SRM515 source |

---

## 7. Batch Submission

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM515-017 | The job queue is retrieved from MENU16 using option 9322 | SRM515CL source |
| BR-SRM515-018 | SBMJOB submits SRM516JQ with parameters: report month, day, report types, download flag, and work member name | SRM515CL source |
| BR-SRM515-019 | If a scheduled date and time are entered (XRUNDT non-zero), the job is submitted with SCDDATE and SCDTIME for deferred execution | SRM515CL source |
| BR-SRM515-020 | MSGJOBQ is called with job name 'Studio_Lst' to notify the user of submission | SRM515CL source |
