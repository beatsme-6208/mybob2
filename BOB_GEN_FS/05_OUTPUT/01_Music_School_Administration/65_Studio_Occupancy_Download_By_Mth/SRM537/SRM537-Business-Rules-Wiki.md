# Business Rules Wiki: Studio Occupancy Download By Month

**Module:** Studio Occupancy Download By Month
**Primary Program:** SRM537 (interactive parameter screen)
**CL Controller:** SRM537CL
**Display File:** SRM537FM
**Batch Program:** SRM538JQ (called via SBMJOB)
**Menu Option S No:** 65
**Created:** 18/09/2026 (Janice Tay)

---

## 1. Module Overview

The Studio Occupancy Download By Month module provides an interactive parameter screen for downloading studio occupancy data filtered by a year/month range and optionally by school and course code. The CL prepares user-specific work file members (WRKDPT, WRKDLC), calls the interactive selection screen (SRM537), and on Accept, submits the batch download job (SRM538JQ).

---

## 2. Access Control

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM537-001 | No SGM580 authentication. Access is controlled at the menu level | SRM537CL source |
| BR-SRM537-002 | The user's internal user number is retrieved from MENUPRF | SRM537 source |

---

## 3. Email Check

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM537-003 | Before displaying the selection screen, SGM670 is called to check if the user has an email address | SRM537 source |
| BR-SRM537-004 | If the user has no email address (QDWNYN = 'N'), the program exits without displaying the screen | SRM537 source |

---

## 4. Work File Isolation

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM537-005 | MBRGET generates a unique work member name before the interactive screen is displayed | SRM537CL source |
| BR-SRM537-006 | ADDMBR adds the member to WRKDPT and WRKDLC; both are overridden to use the generated member | SRM537CL source |
| BR-SRM537-007 | On cancel, DLTOVR is called and both WRKDPT and WRKDLC members are removed via ZAPMBR | SRM537CL source |

---

## 5. Multi-Select School and Course Code

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM537-008 | Cmd B opens SST632 for multi-school selection | SRM537 source |
| BR-SRM537-009 | Cmd D opens SST640 for multi-course code selection via SGMCCTL1 (course unit code logical view) | SRM537 source |
| BR-SRM537-010 | Multi-selected store keys are written to WRKDLC; multi-selected course codes are written to WRKDPT | SRM537 source |

---

## 6. Period Parameters

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM537-011 | Period From (WRPFYM) and Period To (WRPTYM) are 6-digit YM values (YYYYMM) | SRM537 source |
| BR-SRM537-012 | Period From must not be blank/zero; Period To must not be blank/zero | SRM537 source (inferred from CANCOD logic) |

---

## 7. Batch Submission

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM537-013 | The job queue is retrieved from MENU16 using option 9322 | SRM537CL source |
| BR-SRM537-014 | SBMJOB submits SRM538JQ with parameters: period from, period to, and work member name | SRM537CL source |
| BR-SRM537-015 | If XRUNDT is non-zero, the job is submitted with SCDDATE and SCDTIME for deferred execution | SRM537CL source |
| BR-SRM537-016 | MSGJOBQ is called with job name 'Studio_Mth' to notify the user | SRM537CL source |
