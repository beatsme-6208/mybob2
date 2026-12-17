# Business Rules Wiki: Studio Occupancy Summary Download

**Module:** Studio Occupancy Summary Download
**Primary Program:** SRM531 (interactive parameter screen)
**CL Controller:** SRM531CL
**Display File:** SRM531FM
**Batch Program:** SRM533JQ (called via SBMJOB); SRM532 (school store sub-screen)
**Menu Option S No:** 66
**Created:** 25/02/2020 (Janice Tay)

---

## 1. Module Overview

The Studio Occupancy Summary Download module allows users to download studio occupancy summary data for one or more school stores. The CL prepares a work file member (WRKDLC), calls the parameter screen (SRM531), then enters a loop calling SRM532 for school store selection. For each selected store, a separate batch download job (SRM533JQ) is submitted. The loop continues until the user cancels.

---

## 2. Access Control

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM531-001 | No SGM580 authentication. Access is controlled at the menu level | SRM531CL source |
| BR-SRM531-002 | The user's internal user number is retrieved from MENUPRF | SRM531 source |

---

## 3. Work File Isolation

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM531-003 | MBRGET generates a unique work member name | SRM531CL source |
| BR-SRM531-004 | ADDMBR adds the member to WRKDLC and OVRDBF overrides the file | SRM531CL source |
| BR-SRM531-005 | On cancel from SRM531 or SRM532, DLTOVR is called and WRKDLC member is removed via ZAPMBR | SRM531CL source |

---

## 4. Multi-School Selection

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM531-006 | Cmd B opens SST632 for multi-school selection from the main parameter screen | SRM531 source |
| BR-SRM531-007 | Store names are retrieved from TBLSTR | SRM531 source |
| BR-SRM531-008 | Studio-related data is sourced from SGMCLSL5 (a logical view of the Class file keyed by store) | SRM531 source |
| BR-SRM531-009 | TBLSTX is also used for extended store information | SRM531 source |
| BR-SRM531-010 | Multi-selected school store keys are written to WRKDLC | SRM531 source |

---

## 5. Period Parameter

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM531-011 | Report month (WRPYM) is a 6-digit YM value (YYYYMM) and must not be zero | SRM531 source |
| BR-SRM531-012 | Report month is validated before proceeding to the store selection loop | SRM531 source |

---

## 6. Store Selection Loop (SRM532)

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM531-013 | After the main parameter screen is accepted, SRM531CL enters a loop calling SRM532 for each store to include | SRM531CL source |
| BR-SRM531-014 | Cancelling from SRM532 (CANCO2 = 'CANCEL') terminates the loop and cleans up | SRM531CL source |
| BR-SRM531-015 | Each accepted store selection triggers an immediate SBMJOB to SRM533JQ for that store | SRM531CL source |

---

## 7. Batch Submission

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM531-016 | The job queue is retrieved from MENU16 using option 9322 | SRM531CL source |
| BR-SRM531-017 | Each SBMJOB call passes the report month (RPYMC) and store number (STRC) to SRM533JQ | SRM531CL source |
| BR-SRM531-018 | MSGJOBQ is called with job name 'Studio_Lst' after at least one job has been submitted (RUNC = 'Y') | SRM531CL source |
