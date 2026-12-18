# Business Rules Wiki — STC687 Merging Of Teacher Comm and Adjustment

**Program:** STC687  
**Menu S No:** 384  
**Module Title:** Merging Of Teacher Comm and Adjustment  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

This module merges teacher commission records and adjustment records for a specified payroll year/month into a consolidated payroll file. It is accessible only to HRD users and enforces a time-bound approval window before the merge can proceed. The merge is submitted as a batch job after all pre-conditions are satisfied.

---

## 2. Access Control

| Rule ID | Rule |
|---------|------|
| BR-687-001 | Only users registered in the HRD User table may access the main processing screen. Non-HRD users see a warning screen (SCRN1) and must press F1 to exit. |
| BR-687-002 | Standard school-level authority is verified via SGM580 at level 1 before the program chain executes. |

---

## 3. Pre-Condition Checks (Payroll Yr/Mth Validation)

| Rule ID | Rule |
|---------|------|
| BR-687-010 | Payment Yr/Mth must not be zero/blank. |
| BR-687-011 | The entered year/month must be a valid calendar date (validated via SGM525 and DAT506/DAT507). |
| BR-687-012 | A Teacher Payroll Header record (STCPRHL1) must exist for the specified Yr/Mth; absence means payroll has not been processed. |
| BR-687-013 | At least one Teacher Payroll Header batch must have status **Approved ('A')**. If none are approved, the merge is blocked. |
| BR-687-014 | A YMS Teacher Payroll record in the payroll run file (STCLPR) must exist for the specified Yr/Mth (checked for all months except April 2020 bypass). |
| BR-687-015 | A Licensee Payroll record (SFLPRD) must exist for the specified Yr/Mth (checked for all months except May/June 2020 bypass). |
| BR-687-016 | No adjustment records with class number = 0 may remain outstanding in STCLPR for the specified Yr/Mth; such records indicate payroll processing is incomplete. |
| BR-687-017 | If a payroll run record in STCLPR already has status **'C'** (Completed) for the Yr/Mth, re-processing is blocked with message "Payroll YM already processed." |

---

## 4. Approve-Day Window Rules

| Rule ID | Rule |
|---------|------|
| BR-687-020 | The Teacher Payroll Processing Date (PDAY) is retrieved from the SGM Transaction Date table (SGMTRD) using the current system Yr/Mth. If not found, the merge is blocked. |
| BR-687-021 | The current system day must be **greater than** PDAY; attempting to merge on or before PDAY is not permitted. |
| BR-687-022 | An approval window (number of days) is retrieved from the OPTIONS table (option key 8439). If the value is zero, the merge is blocked. |
| BR-687-023 | The calculated approve-due-day (PDAY + days − 1) must be less than the 27th of the month; otherwise the configuration is flagged as erroneous. |
| BR-687-024 | The current system day must be **after** the approve-due-day; attempting to merge before the due day is blocked and the due day is shown in the error message. |

---

## 5. Pre-Processing Calls (Upstream Modules)

| Rule ID | Rule |
|---------|------|
| BR-687-030 | Before the merge screen is shown, the system calls **STC854** (YMS/Lic/Sat Teacher Pay Status Enquiry) to present a pay-status overview. If the user exits with Cancel (KA) from STC854, the entire process is aborted. |
| BR-687-031 | After STC854, the system calls **STC857** (View Teacher Referral Commission Before Payment). If the user exits with Cancel (KA), the entire process is aborted. |

---

## 6. Batch Submission

| Rule ID | Rule |
|---------|------|
| BR-687-040 | Upon user confirmation (Cmd 07 = Accept on SCRN2), a batch job for program **STC553JQ** is submitted to the job queue specified by MENU16 option 8228, with the payroll Yr/Mth as a parameter. |
| BR-687-041 | After submission, MSGJOBQ is called to display the job queue message for STC553JQ. |
| BR-687-042 | The job is submitted under the job name **STC553**. |

---

## 7. Screen Descriptions

| Screen | Record Format | Title | Purpose |
|--------|---------------|-------|---------|
| SCRN1 | SCRN1 | (STC686-1 header) | HRD-only warning — displayed when user is not registered as HRD user |
| SCRN2 | SCRN2 | Merging Of Tchr Comm+Adj (Incl Licensee) | Main merge confirmation screen — user enters/confirms Payment Yr/Mth |

**SCRN2 key fields:**

| Field | Description |
|-------|-------------|
| Payment Yr/Mth | Six-digit numeric YYYYMM value; pre-filled with current system Yr/Mth |

**SCRN2 function keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Return / Cancel |
| Cmd 07 (F7) | Accept — trigger pre-condition checks and batch submission |

---

## 8. Error Messages

| Msg # | Text |
|-------|------|
| 01 | Payment Yr/Mth must not be blank! |
| 02 | Payment Yr/Mth has no records, please check! |
| 03 | Records have either been merged or not been approved! |
| 04 | Tchr Payroll Processing Date not found, check with EDU! |
| 06 | Year/Month not in correct format! |
| 07 | YMS Teacher Payroll not process yet, please check! -STCLPR |
| 08 | Licensee Payroll not process yet, please check w EDUCATION! |
| 09 | Payroll Processing is over, please check! |
| 10 | Payroll YM already processed. Not allow to process again. |
| 11 | Teacher commission pay for this month not process yet. |
| 12 | No of days allowed to approve tchr commission pay not found. |
| 13 | Error in setting no of days for teacher pay approve due day. |
| 14 | Not allow to merge. This month approve due day is {day}. |

---

## 9. Special / Hardcoded Bypass Dates

| Rule ID | Bypass Condition |
|---------|-----------------|
| BR-687-050 | STCPRHL1 existence check is **skipped** for Yr/Mth 202005 and 202006 (COVID-19 period). |
| BR-687-051 | SFLPRD licensee check is **skipped** for Yr/Mth 202005 and 202006. |
| BR-687-052 | STCLPR YMS check is **skipped** for Yr/Mth 202004. |

---

## 10. Related Programs

| Program | Relationship |
|---------|-------------|
| STC687CL | CL controller — performs auth check, calls STC854, STC857, STC687 in sequence, then submits STC553JQ |
| STC854 | Pre-step: Teacher Pay Status Enquiry |
| STC857 | Pre-step: View Teacher Referral Commission Before Payment |
| STC553JQ | Batch merge job submitted to job queue |
| SGM580 | Authority check |
| MENU16 | Retrieves job queue name (option 8228) |
| MSGJOBQ | Displays job queue message |
| DAT507 | Date format conversion |
| DAT508 | Retrieve system date with century |
| SGM525 | Date validity check |
| DAT506 | Date range check |
