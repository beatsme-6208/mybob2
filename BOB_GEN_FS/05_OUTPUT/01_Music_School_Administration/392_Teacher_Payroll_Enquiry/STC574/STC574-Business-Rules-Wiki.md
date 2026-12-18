# Business Rules Wiki — STC574 Teacher Payroll Enquiry

**Program:** STC574  
**Menu S No:** 392  
**Module Title:** Teacher Payroll Enquiry  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

STC574 is an interactive enquiry prompt module that allows school administrators to view teacher payroll commission and adjustment records for a specified teacher and date range (From Yr/Mth to To Yr/Mth). After validation, it calls STC575 to display the detailed payroll view on screen.

---

## 2. Access Control

| Rule ID | Rule |
|---------|------|
| BR-574-001 | Standard school-level authority SGM580 (level 1) is enforced by the CL controller. |
| BR-574-002 | Per-school payroll access is verified via SGM527; the user must be authorised for at least one school that has payroll records for the teacher within the requested date range. |

---

## 3. Input Validation

### 3.1 Teacher Number

| Rule ID | Rule |
|---------|------|
| BR-574-010 | Teacher number (TNUM) must not be blank/zero. |
| BR-574-011 | Teacher number must exist in STCMST. |
| BR-574-012 | If TNUM is passed in as a parameter (non-zero), the teacher name is loaded at startup via SST508. |

### 3.2 From Payroll YYYYMM

| Rule ID | Rule |
|---------|------|
| BR-574-020 | From Payroll YYYYMM must not be blank/zero. |
| BR-574-021 | From Payroll YYYYMM must be a valid calendar date format (SGM525 + DAT506/DAT507). |

### 3.3 To Payroll YYYYMM

| Rule ID | Rule |
|---------|------|
| BR-574-030 | To Payroll YYYYMM must not be blank/zero. |
| BR-574-031 | To Payroll YYYYMM must be a valid calendar date format (SGM525 + DAT506/DAT507). |
| BR-574-032 | To Payroll YYYYMM must not be earlier than From Payroll YYYYMM. |

---

## 4. Payroll Record Authority Check

| Rule ID | Rule |
|---------|------|
| BR-574-040 | The system scans STCLPRL3 for the teacher's payroll records within the From–To Yr/Mth range. |
| BR-574-041 | If no payroll records are found for the teacher in the range, the system shows "There is no payroll rec for this teacher." |
| BR-574-042 | Per record, SGM527 is called to verify the user has authority for the record's school. If no authorised record is found, the system shows "You are not authorised to view this teacher payroll." |

---

## 5. Screen Display Call

| Rule ID | Rule |
|---------|------|
| BR-574-050 | After all validations pass, **STC575** is called with TNUM, FRYM, and TOYM to display the payroll details on screen. |
| BR-574-051 | After returning from STC575, the user may modify search criteria and press Cmd 07 again. |

---

## 6. Screen Descriptions

| Screen | Record Format | Title | Purpose |
|--------|---------------|-------|---------|
| SCRN1 | SCRN1 | Teacher Payroll Comm/Adj Enquiry | Main enquiry prompt screen |

**Input Fields:**

| Field | Description |
|-------|-------------|
| Teacher# (TNUM) | 5-digit teacher number |
| From Payroll YYYYMM (FRYM) | Start of date range |
| To Payroll YYYYMM (TOYM) | End of date range |

**Output Fields:**

| Field | Description |
|-------|-------------|
| TNAME | Teacher name (40 chars) — displayed when Teacher# is validated |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 03 (F3) | Search Teacher# (calls STC501) |
| Cmd 07 (F7) | Accept — trigger validations and call STC575 |

---

## 7. Error Messages

| Msg # | Text |
|-------|------|
| 01 | From Payroll YYYYMM must not be blank. |
| 02 | To Payroll YYYYMM must not be blank. |
| 03 | Teacher Number must not be blank. |
| 04 | Teacher Not exist, please check. |
| 05 | To Payroll YYYYMM must not be earlier than From YYYYMM. |
| 06 | There is no payroll rec for this teacher. |
| 07 | You are not authorised to view this teacher payroll. |
| 08 | From Payroll YYYYMM must be in YYYYMM format. |
| 09 | To Payroll YYYYMM must be in YYYYMM format. |

---

## 8. Related Programs

| Program | Relationship |
|---------|-------------|
| STC574CL | CL controller |
| STC575 | Detail view — called after validation with TNUM, FRYM, TOYM |
| STC501 | Teacher number search |
| SGM580 | Authority check |
| SGM527 | Per-school access check |
| SST508 | Retrieve teacher full name |
| DATE10 | Retrieve system date |
| DAT507 | Date format conversion |
| SGM525 | Date validity check |
| DAT506 | Date range check |
