# Business Rules Wiki — STC622 Teacher Payroll Report By All Courses

**Program:** STC622  
**Menu S No:** 390  
**Module Title:** Teacher Payroll by All Courses Report  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

STC622 is a print-prompt module that generates the Teacher Payroll Report By All Courses for a specified payroll year/month. The report is produced by the batch program STC622JQ, which is submitted to a job queue after the user confirms the payroll period.

---

## 2. Access Control

| Rule ID | Rule |
|---------|------|
| BR-622-001 | Standard school-level authority SGM580 (level 1) is enforced by the CL controller. |

---

## 3. Payroll Year/Month Validation

| Rule ID | Rule |
|---------|------|
| BR-622-010 | Teacher Payroll YYYYMM must not be blank/zero. |
| BR-622-011 | Teacher Payroll YYYYMM must be a valid calendar year/month format (SGM525 + DAT506/DAT507). |
| BR-622-012 | Teacher Payroll YYYYMM must not be a future month (must be ≤ current system Yr/Mth). |

---

## 4. Batch Submission

| Rule ID | Rule |
|---------|------|
| BR-622-020 | The batch report program is **STC622JQ**, submitted with payroll Yr/Mth as a character parameter. |
| BR-622-021 | The job queue name is retrieved from MENU16 option 8228. |
| BR-622-022 | MSGJOBQ is called after submission to display the job queue message for 'STC622JQ'. |

---

## 5. Screen Descriptions

| Screen | Record Format | Title | Purpose |
|--------|---------------|-------|---------|
| SCRN1 | SCRN1 | Teacher Payroll Report By All Courses | Main print-prompt screen |

**Input Fields:**

| Field | Description |
|-------|-------------|
| Teacher Payroll YYYYMM | Six-digit payroll year/month |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 07 (F7) | Accept — trigger validations and batch submission |

---

## 6. Error Messages

| Msg # | Text |
|-------|------|
| 01 | Teacher Payroll YYYYMM not allow for future month! |
| 02 | Teacher Payroll YYYYMM must not be blank! |
| 03 | Year/Month must be in YYYYMM format. |

---

## 7. Related Programs

| Program | Relationship |
|---------|-------------|
| STC622CL | CL controller |
| STC622JQ | Batch report — Teacher Payroll By All Courses |
| SGM580 | Authority check |
| MENU16 | Retrieves job queue name (option 8228) |
| MSGJOBQ | Displays job queue message |
| DAT508 | Retrieve system date with century |
| DAT507 | Date format conversion |
| SGM525 | Date validity check |
| DAT506 | Date range check |
