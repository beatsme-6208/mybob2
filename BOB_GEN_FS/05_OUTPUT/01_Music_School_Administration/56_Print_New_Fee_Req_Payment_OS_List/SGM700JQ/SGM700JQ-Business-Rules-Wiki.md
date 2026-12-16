# Business Rules Wiki: Print New Fee Request Payment/OS List

**Module:** Print New Fee Request Payment/OS List
**Primary Program:** SGM700JQ (invoked via SBMPGM)
**Menu Option S No:** 56
**Type:** Batch print program — no interactive screen

---

## 1. Purpose

This module produces a printed listing of New Course Unit Fee Request records showing payment and outstanding balance status. It is a batch print job invoked through SBMPGM (the system batch job launcher). The CL (SGM700JQ) manages a temporary user-specific work file, calls three sequential print programs (SGM700, SGM702, SGM701), then cleans up the work file on completion. There is no interactive screen for this module.

---

## 2. Access Control

- SGM700JQ is a batch CL program with no authentication call.
- Access is controlled at the menu level via SBMPGM.

---

## 3. Process Description

The batch job SGM700JQ performs the following steps:

1. **Obtain work member** — Calls MBRGET to generate a unique member name for the current user session.
2. **Create work file members** — Calls ADDMBR to add the member to WRKDBT (work debit file), and ADDLFMBR to add matching members to logical files WRKDBTL5 and WRKDBTL7.
3. **Override database files** — Overrides WRKDBT, WRKDBTL5, and WRKDBTL7 to use the user-specific member.
4. **Call SGM700** — Produces the first section of the payment/OS listing.
5. **Call SGM702** — Produces the second section of the listing.
6. **Call SGM701** — Produces the third section (summary or total) of the listing.
7. **Clean up** — Calls ZAPMBR to remove the work members from WRKDBTL5, WRKDBTL7, and WRKDBT, and deletes all file overrides.

---

## 4. Business Rules

### BR-SGM700JQ-001: Work File Isolation
Each execution of SGM700JQ uses a unique work member (via MBRGET) to ensure multiple concurrent users do not interfere with each other's print data.

### BR-SGM700JQ-002: Three-Stage Print
The report is produced in three sequential calls: SGM700 (data selection/format), SGM702 (secondary processing), and SGM701 (summary/totals). All three must complete before the work file is cleaned up.

### BR-SGM700JQ-003: Work File Cleanup
After the print programs complete, ZAPMBR is called for each logical file member (WRKDBTL5, WRKDBTL7) and then for the base file member (WRKDBT). File overrides are deleted.

### BR-SGM700JQ-004: Shared Work File Access
The WRKDBT file is overridden with SHARE(*YES), allowing the three called programs to share the same open file instance during the job.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Work Debit File (WRKDBT) | Temporary user-specific work file for print data preparation |
| New Course Fee Request | Source of fee request records for the payment/OS listing |
| Payment Records | Source of payment status data displayed in the listing |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| MBRGET | Work member generation | Not found |
| ADDMBR | Add member to work file | Not found |
| ADDLFMBR | Add logical file member | Not found |
| ZAPMBR | Delete work member on completion | Not found |
| SGM700 | First print stage | Not staged (assumed available) |
| SGM702 | Second print stage | Not staged (assumed available) |
| SGM701 | Third print stage / summary | Not staged (assumed available) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| (unknown) | (unknown) | SGM700JQ batch CL created |
