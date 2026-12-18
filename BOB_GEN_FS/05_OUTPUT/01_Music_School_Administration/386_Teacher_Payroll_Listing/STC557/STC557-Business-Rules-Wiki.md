# Business Rules Wiki — STC557 Teacher Payroll Listing

**Program:** STC557  
**Menu S No:** 386  
**Module Title:** Teacher Payroll Listing  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

STC557 is a print-prompt module that allows authorised school users to print the Teacher Payroll Listing for a specified payroll year/month. The user may filter the report to a specific school/store or print for all authorised schools. An optional additional feature allows the report to be received as a PDF e-mail attachment. The print job is submitted to the batch queue.

---

## 2. Access Control

| Rule ID | Rule |
|---------|------|
| BR-557-001 | Standard school-level authority SGM580 (level 1) is enforced by the CL controller before the prompt screen is displayed. |
| BR-557-002 | The user's default school is pre-loaded on entry using their internal user number and the school-user link table (SCHUALL1). |
| BR-557-003 | When a specific school number is entered, school authority is verified via SGM527; if the user is not authorised for that school, an error is shown. |

---

## 3. Print Parameters

| Rule ID | Rule |
|---------|------|
| BR-557-010 | Payroll YYYYMM must not be blank/zero. |
| BR-557-011 | Payroll YYYYMM must be a valid calendar year/month format (validated via SGM525 and DAT506/DAT507). |
| BR-557-012 | Payroll YYYYMM must not be a future month (must be ≤ current system Yr/Mth). |
| BR-557-013 | The HR Merge process for the specified Yr/Mth must be complete (STCLPR must have a record with status 'C'); printing is blocked if the merge is not yet done. |

---

## 4. School/Store Selection

| Rule ID | Rule |
|---------|------|
| BR-557-020 | If the School/Store field is left blank (zero), the report covers all authorised schools for the user. The school text shows "All Authorised Schools." |
| BR-557-021 | If a specific school number is entered, it must exist in TBLSTR; non-existent numbers trigger error "School/Store not exist, please check!" |
| BR-557-022 | If a specific school number is entered, the user must be authorised for that school via SGM527; unauthorised access triggers error "You are not authorised to access this school." |
| BR-557-023 | The user may press Cmd 02 (F2) to invoke the school search program (SGM526) to look up and select an authorised school. |

---

## 5. Additional Feature — PDF E-mail

| Rule ID | Rule |
|---------|------|
| BR-557-030 | An optional "Additional Feature" field (ADD1) is shown when the user has a registered e-mail address (determined via SGM670). |
| BR-557-031 | If the additional feature is selected, the value must be 'X'; any other non-blank value triggers an input error. |
| BR-557-032 | The PDF e-mail feature is only available when the user has a registered e-mail address; if no e-mail address is found, the field is protected (non-enterable). |

---

## 6. Batch Job Routing

| Rule ID | Rule |
|---------|------|
| BR-557-040 | If School/Store is blank (all schools), the batch job **STC541JQ** is submitted with parameters (PYYMMC, ADDFLG). Job name: STC541JQ. |
| BR-557-041 | If a specific school number is entered, the batch job **STC617JQ** is submitted with parameters (PYYMMC, STR#C, ADDFLG). Job name: STC617JQ. |
| BR-557-042 | The job queue name is retrieved from MENU16 option 8228 before submission. |
| BR-557-043 | MSGJOBQ is called after each submission to display the job queue message. |

---

## 7. Screen Descriptions

| Screen | Record Format | Title | Purpose |
|--------|---------------|-------|---------|
| SCRN1 | SCRN1 | Teacher Payroll Listing Printing | Main print-prompt screen |

**SCRN1 key fields:**

| Field | Description |
|-------|-------------|
| Payroll YYYYMM | Six-digit payroll year/month |
| School/Store | 3-digit school/store number; blank = all authorised schools |
| Additional Feature | 'X' to request PDF e-mail; shown only if user has e-mail address |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 02 (F2) | Search for Authorised School |
| Cmd 07 (F7) | Accept — trigger validations and batch submission |

---

## 8. Error Messages

| Msg # | Text |
|-------|------|
| 01 | Commission YYYYMM not allow for future month! |
| 02 | Year/Month must be in YYYYMM format. |
| 03 | Printing Year / Month must not be blank! |
| 04 | Please select by 'X' only. |
| 05 | You are not authorised to access this school. |
| 06 | All Authorised Schools (shown as school text, not an error) |
| 07 | School/Store not exist, please check! |
| 08 | HR Payroll process not complete yet. Not allow to print. |

---

## 9. Related Programs

| Program | Relationship |
|---------|-------------|
| STC557CL | CL controller — auth check, calls STC557, routes to STC541JQ or STC617JQ |
| STC541JQ | Batch print for all authorised schools |
| STC617JQ | Batch print for a specific school/store |
| SGM580 | Authority check |
| SGM526 | School search lookup |
| SGM527 | School authority verification |
| SGM670 | Check if user has e-mail address |
| MENU16 | Retrieves job queue name (option 8228) |
| MSGJOBQ | Displays job queue message |
| DAT507 | Date format conversion |
| DAT508 | Retrieve system date with century |
| SGM525 | Date validity check |
| DAT506 | Date range check |
