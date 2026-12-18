# Business Rules Wiki — STC578 Payroll Not Downloaded Listing

**Program:** STC578  
**Menu S No:** 389  
**Module Title:** Payroll Not Downloaded Listing  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

STC578 is a print-prompt module that generates the Teacher Payroll Not Downloaded Listing for a specified payroll year/month. The report is produced by the batch program STC577, which is submitted to a job queue after the user confirms the payroll period.

---

## 2. Access Control

| Rule ID | Rule |
|---------|------|
| BR-578-001 | Standard school-level authority SGM580 (level 1) is enforced by the CL controller. |

---

## 3. Payroll Year/Month Validation

| Rule ID | Rule |
|---------|------|
| BR-578-010 | Payroll YYYYMM must not be blank/zero. |
| BR-578-011 | Payroll YYYYMM must be a valid calendar year/month format (SGM525 + DAT506/DAT507). |
| BR-578-012 | Payroll YYYYMM must not be a future month (must be ≤ current system Yr/Mth). |

---

## 4. Batch Submission

| Rule ID | Rule |
|---------|------|
| BR-578-020 | The batch report program is **STC577**, submitted with payroll Yr/Mth as a character parameter. |
| BR-578-021 | The job queue name is retrieved from MENU16 option 8228. |
| BR-578-022 | MSGJOBQ is called after submission to display the job queue message for 'STC577'. |

---

## 5. Screen Descriptions

| Screen | Record Format | Title | Purpose |
|--------|---------------|-------|---------|
| SCRN1 | SCRN1 | Teacher Payroll Not Downloaded Listing | Main print-prompt screen |

**Input Fields:**

| Field | Description |
|-------|-------------|
| Payroll YYYYMM | Six-digit payroll year/month |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 07 (F7) | Accept — trigger validations and batch submission |

---

## 6. Error Messages

| Msg # | Text |
|-------|------|
| 01 | Payroll YYYYMM not allow for future month! |
| 02 | Year/Month must be in YYYYMM format. |
| 03 | Payroll YYYYMM cannot be blank! |

---

## 7. Related Programs

| Program | Relationship |
|---------|-------------|
| STC578CL | CL controller |
| STC577 | Batch report — Payroll Not Downloaded |
| SGM580 | Authority check |
| MENU16 | Retrieves job queue name (option 8228) |
| MSGJOBQ | Displays job queue message |
| DATE10 | Retrieve system date with century |
| DAT507 | Date format conversion |
| SGM525 | Date validity check |
| DAT506 | Date range check |
