# Business Rules Wiki — STC800 Teacher ML/PL/SP Leave Class Pay Listing

**Program:** STC800  
**Menu S No:** 388  
**Module Title:** Teacher ML/PL/SP Leave Class Pay Listing  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

STC800 is a print-prompt module that allows school administrators to generate the Teacher Maternity Leave / Paternity Leave / Study/Sabbatical Leave Class Pay Listing for a specified payroll year/month. The job can be run immediately or scheduled to run at a specific date and time in the future.

---

## 2. Access Control

| Rule ID | Rule |
|---------|------|
| BR-800-001 | Standard school-level authority SGM580 (level 1) is enforced by the CL controller. |

---

## 3. Payroll Year/Month Validation

| Rule ID | Rule |
|---------|------|
| BR-800-010 | Payroll YYYYMM must not be blank/zero. |
| BR-800-011 | Payroll YYYYMM must be a valid calendar year/month format (SGM525 + DAT506/DAT507). |
| BR-800-012 | Payroll YYYYMM must not be a future month (must be ≤ current system Yr/Mth). |

---

## 4. Scheduled Run Date Validation

| Rule ID | Rule |
|---------|------|
| BR-800-020 | If both Run at Date (WWRUND) and Run at Time (WRUNTM) are blank/zero, the job is submitted for immediate execution (no scheduling). |
| BR-800-021 | If Run at Date is provided but Run at Time is omitted (zero), the system shows an error: "Run at Time can only be 0 if the Run at Date is blank." |
| BR-800-022 | The Run at Date must be a valid calendar date, validated via DAT505 (convert DDMMYYYY) and IDATE. |
| BR-800-023 | The Run at Date must be validated within a valid year range (DAT506). |
| BR-800-024 | The Run at Date must not be before the current system date. |
| BR-800-025 | The Run at Time (HHMMSS) must be a valid time: minutes ≤ 59, seconds ≤ 59, and overall range 0–235959. |
| BR-800-026 | If Run at Date equals the current date, Run at Time must be in the future (> current system time). |

---

## 5. Batch Submission

| Rule ID | Rule |
|---------|------|
| BR-800-030 | The batch print program is **STC799JQ**, submitted with the payroll Yr/Mth as a parameter. |
| BR-800-031 | If a Run at Date and Run at Time are provided, the job is submitted with SCDDATE and SCDTIME for future scheduling. |
| BR-800-032 | If no schedule is provided, the job is submitted for immediate execution. |
| BR-800-033 | The job queue name is retrieved from MENU16 option 8228. |
| BR-800-034 | MSGJOBQ is called after submission to display the job queue message for 'STC799'. |

---

## 6. Screen Descriptions

| Screen | Record Format | Title | Purpose |
|--------|---------------|-------|---------|
| SCRN1 | SCRN1 | Teacher ML/PL/SP Leave Class Pay List | Main print-prompt screen |

**Input Fields:**

| Field | Description |
|-------|-------------|
| Payroll YYYYMM | Six-digit payroll year/month |
| Run at Date | Optional scheduled run date in DD/MM/YYYY format (blank = immediate) |
| Run at Time | Optional scheduled run time in HH:MM:SS format (required if Run at Date is provided) |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 07 (F7) | Accept — trigger validations and batch submission |

---

## 7. Error Messages

| Msg # | Text |
|-------|------|
| 01 | Payroll YYYYMM not allow for future month! |
| 02 | Year/Month must be in YYYYMM format. |
| 03 | Payroll YYYYMM cannot be blank! |
| 05 | Invalid Run at Date entered. |
| 06 | Run at Date cannot be before Current Date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. |
| 08 | Invalid Run at Time entered. |

---

## 8. Related Programs

| Program | Relationship |
|---------|-------------|
| STC800CL | CL controller — auth check, calls STC800, submits STC799JQ |
| STC799JQ | Batch report program for ML/PL/SP Leave Class Pay Listing |
| SGM580 | Authority check |
| MENU16 | Retrieves job queue name (option 8228) |
| MSGJOBQ | Displays job queue message |
| DATGET | Retrieve system date |
| DATCHG | Date format conversion |
| DATE10 | Retrieve system date with century |
| DAT507 | Date format conversion |
| DAT505 | Convert scheduled date (DDMMYYYY) |
| IDATE | Date validity check |
| SGM525 | Date validity check |
| DAT506 | Date range check |
