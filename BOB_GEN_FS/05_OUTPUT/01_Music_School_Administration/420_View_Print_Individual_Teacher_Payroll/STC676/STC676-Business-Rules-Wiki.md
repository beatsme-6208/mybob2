# Business Rules Wiki — STC676 View/Print Individual Teacher Payroll

**Program:** STC676  
**Menu S No:** 420  
**Module Title:** View/Print Individual Teacher Payroll  
**Last Updated:** 2026-12-18 (copied+adapted from S393 set per rule 10.1; spot-checked against staged STC676CL.CLP and STC676.RPG)  
**Status:** Active

---

## 1. Purpose

STC676 is an interactive prompt module that enables school administrators to view or print the payroll details for an individual teacher over a specified date range (From–To YYYYMM). It checks both YMS class commission records (STCLPRL3) and Licensee/Satellite payroll records (SFLPRDL7) before dispatching to the detail view program STC677.

---

## 2. Access Control

| Rule ID | Rule |
|---------|------|
| BR-676-001 | Standard school-level authority SGM580 (level 1) is enforced by the CL controller. |
| BR-676-002 | Per-YMS-record school access is verified via SGM527; the user must be authorised for at least one YMS record's school within the date range. |
| BR-676-003 | Franchise/Licensee payroll access is controlled via SFRUAL (Franchise User link) and the authority flag set by SCHPAL (school program access level). |
| BR-676-004 | MKTSLP is checked on startup; if the user has type 'C', the Franchise view authority flag (indicator 61) is set. |
| BR-676-005 | SCHPAL is checked for program STC677 to determine if the user's school access level (SCHALN) meets the program's required level (SCHPSL); if met, indicator 61 is set. |

---

## 3. Input Validation

### 3.1 Teacher Number

| Rule ID | Rule |
|---------|------|
| BR-676-010 | Teacher number (TNUM) must not be blank/zero. |
| BR-676-011 | Teacher number must exist in STCMST. |
| BR-676-012 | Teacher name is retrieved via SST508 from STCMST fields. |

### 3.2 From Payroll YYYYMM

| Rule ID | Rule |
|---------|------|
| BR-676-020 | From Payroll YYYYMM must not be blank/zero. |
| BR-676-021 | From Payroll YYYYMM must be a valid calendar date format (SGM525 + DAT506/DAT507). |

### 3.3 To Payroll YYYYMM

| Rule ID | Rule |
|---------|------|
| BR-676-030 | To Payroll YYYYMM must not be blank/zero. |
| BR-676-031 | To Payroll YYYYMM must be a valid calendar date format (SGM525 + DAT506/DAT507). |
| BR-676-032 | To Payroll YYYYMM must not be earlier than From Payroll YYYYMM. |

---

## 4. Payroll Record Authority Check

| Rule ID | Rule |
|---------|------|
| BR-676-040 | STCLPRL3 is scanned for the teacher within the date range; per record, SGM527 verifies school authority. |
| BR-676-041 | If YMS records are found with at least one authorised record, proceed to STC677. |
| BR-676-042 | If no YMS records are found, the system also checks SFLPRDL7 for Licensee/Satellite payroll records with status 'P'. |
| BR-676-043 | For SFLPRDL7 records, if indicator 61 = '0' (no broad authority), SFRUAL is checked by INNUMB + SFLLID; if found, authority is granted. |
| BR-676-044 | If neither YMS nor Licensee records are found → error 06 (no payroll records). |
| BR-676-045 | If records exist but user has no authority for any → error 07 (not authorised). |

---

## 5. Screen Display Call

| Rule ID | Rule |
|---------|------|
| BR-676-050 | After all validations pass, **STC677** is called with TNUM, FRYM, and TOYM. |
| BR-676-051 | After returning from STC677, the user may modify search criteria and press Cmd 07 again. |

---

## 6. Screen Descriptions

| Screen | Record Format | Title | Purpose |
|--------|---------------|-------|---------|
| SCRN1 | SCRN1 | Teacher Payroll Enquiry | Main prompt: Teacher#, From/To YYYYMM |

**Input Fields:**

| Field | Description |
|-------|-------------|
| Teacher# (TNUM) | 5-digit teacher number |
| From Payroll YYYYMM (FRYM) | Start of payroll date range |
| To Payroll YYYYMM (TOYM) | End of payroll date range |

**Output Fields:**

| Field | Description |
|-------|-------------|
| TNAME | Teacher name (40 chars) |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 03 (F3) | Search Teacher# (calls STC501) |
| Cmd 07 (F7) | Accept — trigger validations and call STC677 |

---

## 7. Error Messages

| Msg # | Text |
|-------|------|
| 01 | Payroll YYYYMM From must not be blank! |
| 02 | Payroll YYYYMM To must not be blank! |
| 03 | Teacher Number must not be blank! |
| 04 | Teacher Not exist, please check! |
| 05 | Payroll YYYYMM To must not be earlier than YYYYMM From! |
| 06 | There is no payroll rec for this teacher. |
| 07 | You are not authorised to view this teacher payroll. |
| 08 | From YYYYMM must be in YYYYMM format. |
| 09 | To YYYYMM must be in YYYYMM format. |

---

## 8. Related Programs

| Program | Relationship |
|---------|-------------|
| STC676CL | CL controller |
| STC677 | Detail/print view — called with TNUM, FRYM, TOYM |
| STC501 | Teacher search |
| SGM580 | Authority check |
| SGM527 | Per-school access check |
| SST508 | Retrieve teacher full name |
| DATE10 | Retrieve system date |
| DAT507 | Date format conversion |
| SGM525 | Date validity check |
| DAT506 | Date range check |
