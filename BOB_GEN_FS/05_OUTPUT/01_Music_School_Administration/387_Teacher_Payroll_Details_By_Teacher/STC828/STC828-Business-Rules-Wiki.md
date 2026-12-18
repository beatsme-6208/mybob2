# Business Rules Wiki — STC828 Teacher Payroll Details By Teacher

**Program:** STC828  
**Menu S No:** 387  
**Module Title:** Teacher Payroll Details By Teacher  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

STC828 allows school administrators to view and print the detailed payroll breakdown for an individual teacher for a specified payroll year/month. The module retrieves YMS commission/adjustment amounts and Franchise payroll amounts, then dispatches to appropriate sub-report programs based on the payment types found.

---

## 2. Access Control

| Rule ID | Rule |
|---------|------|
| BR-828-001 | Standard school-level authority SGM580 (level 1) is enforced by the CL controller. |
| BR-828-002 | Per-school access is verified via SGM527 for the teacher's base school; if the user is not authorised for the teacher's base school, the authority flag is set to "not all schools." |
| BR-828-003 | When accessing YMS payroll records across multiple schools (STCLPRL3 scan), each record's school is checked via SGM527; records from schools the user is not authorised for are skipped. |
| BR-828-004 | Franchise payroll records (SFLPRDL7) with Franchise Centre ID not in the user's Franchise User link (SFRUAL) are skipped. |

---

## 3. Payroll Year/Month Validation

| Rule ID | Rule |
|---------|------|
| BR-828-010 | Payroll Yr/Mth must not be blank/zero. |
| BR-828-011 | Payroll Yr/Mth must be a valid calendar year/month format (SGM525 + DAT506/DAT507). |
| BR-828-012 | If SGMTRD has a processing date for the entered Yr/Mth, the calculated processing date (PYYMM × 100 + SGMPRD) must not exceed the current date — meaning the payroll must be released for viewing. |
| BR-828-013 | If SGMTRD does not have a record for the entered Yr/Mth, the month must not be in the future (PYYMM ≤ current Yr/Mth). |

---

## 4. Teacher Validation

| Rule ID | Rule |
|---------|------|
| BR-828-020 | Teacher number (Teacher#) must not be blank/zero. |
| BR-828-021 | Teacher# must exist in the Teacher Master table (STCMST). |
| BR-828-022 | The teacher's name is retrieved via SST508 (using fields from STCMST). |

---

## 5. Payment Existence Check

| Rule ID | Rule |
|---------|------|
| BR-828-030 | After reading all YMS and Franchise records, if commission amount (COMAMT), Franchise commission (FRCAMT), and adjustment amount (ADJAMT) are all zero, the system shows "No payment rec for the payroll yr/month." and blocks report generation. |

---

## 6. Report Dispatching

Based on payment amounts found, the following sub-report programs are called:

| Condition | Program Called | Description |
|-----------|---------------|-------------|
| COMAMT ≠ 0 | STC679JQ | Print teacher payroll commission (JQ program) |
| COMAMT ≠ 0 | STC680JQ | Print teacher payroll additional detail (JQ program) |
| ADJAMT ≠ 0 | STC821 | Identify adjustment types (returns WTYP1–WTYP10, WTYPM) |
| WTYPM = 'Y' | STC799CL | Print adjustment type — mixed/multiple |
| WTYP1 = 'Y' | STC819CL | Print adjustment type 1 |
| WTYP2 = 'Y' | STC820CL | Print adjustment type 2 |
| WTYP3 = 'Y' | SXM689CL | Print adjustment type 3 |
| WTYP4 = 'Y' | STC903 | Print adjustment type 4 |
| WTYP5 = 'Y' | STC890C2 | Print adjustment type 5 |
| WTYP6 = 'Y' | SST223 | Print adjustment type 6 |
| WTYP7 = 'Y' | SXM717 | Print adjustment type 7 |
| FRCAMT ≠ 0 | SFC704CL | Print Franchise payroll details (school range 1–999) |

---

## 7. YMS Payroll Accumulation Logic

| Rule ID | Rule |
|---------|------|
| BR-828-040 | STCLPRL3 is read by teacher/PYYMM key; each record's school is checked for user authority. |
| BR-828-041 | STCCOA (course amount) accumulates to COLAMT (total collection amount). |
| BR-828-042 | If SCLNUM ≠ 0 AND STCTYP = 'C' (commission), STCAPA accumulates to COMAMT (commission). |
| BR-828-043 | Otherwise (SCLNUM = 0 or type ≠ 'C'), STCAPA accumulates to ADJAMT (adjustment). |
| BR-828-044 | If STCPRF = 'C' (processed), STCAPA accumulates to PDAMT (amount paid). |

---

## 8. Franchise Payroll Accumulation Logic

| Rule ID | Rule |
|---------|------|
| BR-828-050 | SFLPRDL7 is read by teacher/PYYMM key. |
| BR-828-051 | Only records with status 'P' (processed) are included. |
| BR-828-052 | SFLPTT accumulates to FRTAMT; SFLPCM accumulates to FRCAMT. |
| BR-828-053 | If SFLPRF = 'C', SFLPCM accumulates to PDAMT. |

---

## 9. Screen Descriptions

| Screen | Record Format | Title | Purpose |
|--------|---------------|-------|---------|
| SCRN1 | SCRN1 | Teacher Payroll Details List By Teacher# | Main prompt: Payroll Yr/Mth and Teacher# entry |

**Input Fields:**

| Field | Description |
|-------|-------------|
| Payroll Yr/Mth | 6-digit numeric YYYYMM |
| Teacher# | 5-digit numeric teacher identification number |

**Output Fields:**

| Field | Description |
|-------|-------------|
| MTCHNM | Teacher name (40 chars) — displayed when Teacher# is validated |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Cancel / Return |
| Cmd 02 (F2) | Search Teacher# (calls STC501) |
| Cmd 07 (F7) | Accept — trigger validations and report generation |

---

## 10. Error Messages

| Msg # | Text |
|-------|------|
| 01 | Payroll Yr/Mth must not be blank. |
| 02 | Payroll Yr/Mth must be in YYYYMM format. |
| 03 | Payroll Yr/Mth not process yet. Not allow to print. |
| 04 | Teacher# must not be blank. |
| 05 | Teacher does not exist, please check. |
| 06 | No payment rec for the payroll yr/month. |
| 07 | Payroll Yr/Mth > Current Yr/Mth. |

---

## 11. Related Programs

| Program | Relationship |
|---------|-------------|
| STC828CL | CL controller |
| STC501 | Teacher search lookup |
| STC821 | Identify adjustment types (returns WTYP1–WTYP10) |
| STC679JQ | Print teacher commission |
| STC680JQ | Print teacher payroll additional detail |
| STC799CL | Print mixed adjustment |
| STC819CL | Print adjustment type 1 |
| STC820CL | Print adjustment type 2 |
| SXM689CL | Print adjustment type 3 |
| STC903 | Print adjustment type 4 |
| STC890C2 | Print adjustment type 5 |
| SST223 | Print adjustment type 6 |
| SXM717 | Print adjustment type 7 |
| SFC704CL | Print Franchise payroll |
| SGM580 | Authority check |
| SGM527 | Per-school access check |
| SST508 | Retrieve teacher full name |
| DAT507 | Date format conversion |
| DAT508 | Retrieve system date |
| SGM525 | Date validity check |
| DAT506 | Date range check |
