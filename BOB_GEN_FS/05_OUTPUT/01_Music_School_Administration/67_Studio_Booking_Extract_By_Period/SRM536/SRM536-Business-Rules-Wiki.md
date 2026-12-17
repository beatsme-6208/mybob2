# Business Rules Wiki: Studio Booking Extract By Period

**Module:** Studio Booking Extract By Period
**Primary Program:** SRM536 (interactive parameter screen)
**CL Controller:** SRM536CL
**Display File:** SRM536FM
**Batch Program:** SRM535JQ (called via SBMJOB)
**Menu Option S No:** 67
**Created:** 30/05/2025 (Janice Tay)

---

## 1. Module Overview

The Studio Booking Extract By Period module provides a date-range parameter screen for extracting studio booking data. The user enters a From date and a To date in DDMMYYYY format. On Accept, the CL retrieves the job queue from MENU16 (option 8228) and submits the batch extract job SRM535JQ. No authentication via SGM580 is performed.

---

## 2. Access Control

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM536-001 | No SGM580 authentication. Access is controlled at the menu level | SRM536CL source |
| BR-SRM536-002 | The user's internal user number is retrieved from MENUPRF | SRM536 source |

---

## 3. Date Validation

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM536-003 | Date From (WFRDT) is mandatory; if blank/zero, error message is displayed | SRM536 source |
| BR-SRM536-004 | Date From is converted from DMY to YMD via DAT507 for internal use | SRM536 source |
| BR-SRM536-005 | Date From is validated for DDMMYYYY format using SGM525; invalid format triggers error | SRM536 source |
| BR-SRM536-006 | Date From is validated for a valid year range using DAT506; out-of-range triggers error | SRM536 source |
| BR-SRM536-007 | Date To (WTODT) is mandatory; if blank/zero, error message is displayed | SRM536 source |
| BR-SRM536-008 | Date To is validated with the same SGM525 and DAT506 checks as Date From | SRM536 source |
| BR-SRM536-009 | Date To must be greater than or equal to Date From | SRM536 source (inferred from standard date range logic) |

---

## 4. Batch Submission

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM536-010 | The job queue is retrieved from MENU16 using option 8228 (standard SCSRC batch queue) | SRM536CL source |
| BR-SRM536-011 | SBMJOB submits SRM535JQ with the From date and To date as parameters (8-character YYYYMMDD strings) | SRM536CL source |
| BR-SRM536-012 | If XRUNDT is non-zero, the job is submitted with SCDDATE and SCDTIME for deferred execution | SRM536CL source |
| BR-SRM536-013 | MSGJOBQ is called with job name 'SRM535JQ' to notify the user of submission | SRM536CL source |
| BR-SRM536-014 | Cmd 01 (KA cancel) exits without submitting a job | SRM536 source |
