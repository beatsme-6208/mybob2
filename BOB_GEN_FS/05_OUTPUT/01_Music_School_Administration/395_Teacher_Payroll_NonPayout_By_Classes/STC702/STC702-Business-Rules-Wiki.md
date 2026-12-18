# Business Rules Wiki — STC702 Teacher Payroll NonPayout By Classes

**Program:** STC702  
**Menu S No:** 395  
**Module Title:** Teacher Payroll NonPayout By Classes  
**Last Updated:** 2026-12-17  
**Status:** Active

---

## 1. Purpose

STC702 is an interactive subfile enquiry module that displays classes where the teacher has not yet been paid for the current payroll period. The user searches by teacher number and the system shows all active classes (from SGMCLJL2) that have not been processed for payroll. The user may select classes with 'X' (Cmd 07) to record them in the payroll control file (STCCLP), or drill into class details with 'L' (class detail) or 'S' (class students).

The CL controller (STC702CL) uses a temporary work file member (WRKREG) to stage data between the LDSFLE subroutine and the subfile display. MBRGET/ADDMBR allocate the work member; ZAPMBR cleans it up on exit.

**Note:** MBRGET and ZAPMBR are listed as "Not found" in the available utility list — these are system-level member management utilities.

---

## 2. Access Control

| Rule ID | Rule |
|---------|------|
| BR-702-001 | Standard school-level authority SGM580 (level 1) is enforced by the CL controller. |

---

## 3. Payroll Year/Month Determination

| Rule ID | Rule |
|---------|------|
| BR-702-010 | On startup, the system retrieves the Teacher Payroll Processing Date (PDAY) from SGMTRD using the current system Yr/Mth (CURYM). |
| BR-702-011 | If SGMTRD has no record for the current Yr/Mth, SCRN4 (a pop-up window) is displayed: "Teacher Payroll Processing Date for {CURYM} is not being set up, please check with Education Department." The user presses Cmd 01 to exit. |
| BR-702-012 | If the current system day (DAY) ≥ PDAY, the payroll Yr/Mth (PYYMM) is incremented by 1 (advance to next month). If the month part exceeds 12, PYYMM is incremented by 88 (wrap to next year January). |
| BR-702-013 | If DAY < PDAY, PYYMM = current system Yr/Mth. |

---

## 4. Teacher Number Selection

| Rule ID | Rule |
|---------|------|
| BR-702-020 | Teacher number (ZTCNUM) must exist in STCMST; invalid numbers trigger error 01. |
| BR-702-021 | Cmd 02 (F2) invokes the teacher search program STC501. |
| BR-702-022 | Teacher name is retrieved via SST508 from STCMST fields. |

---

## 5. Subfile Display

| Rule ID | Rule |
|---------|------|
| BR-702-030 | SGMCLJL2 is read by teacher number; each class is validated against SGMCLS (must be active, status 'A'). |
| BR-702-031 | Only classes with an active schedule (from SGMCLJL1) with a valid start date relative to the system date are included. |
| BR-702-032 | The work file WRKREG is used to stage records for the subfile; it is cleared before each teacher's load. |
| BR-702-033 | 13 records are displayed per page (SFLSIZ=14, SFLPAG=13). |
| BR-702-034 | If a class already has an STCCLP record for the PYYMM+YCLNUM+ZTCNUM key, the row is pre-selected with 'X'. |

---

## 6. Record Selection Actions

| Selection | Action |
|-----------|--------|
| X | Records the class in the payroll control file (STCCLP): update if exists, write new record if not |
| L | Calls **SGM601** with the class number for class detail view |
| S | Calls **SST605** with the class number for class student listing |

---

## 7. Payroll Control Record (STCCLP) Write

| Rule ID | Rule |
|---------|------|
| BR-702-040 | When 'X' is selected on a class row (via Cmd 07), the system chains STCCLP by PYYMM+YCLNUM+ZTCNUM. |
| BR-702-041 | If found (exists): update SFPSUH (update time), SFPSUD (update date), SFPSUM (update user). |
| BR-702-042 | If not found: write a new STCCLP record with PYYMM, YCLNUM, ZTCNUM, school (YTRNUM), course name (YGUSNM), schedule time, create date/time/user. |

---

## 8. Screen Descriptions

| Screen | Record Format | Description |
|--------|---------------|-------------|
| SCRN2 | SCRN2 (SFL) | Subfile — one row per class |
| SCRN1 | SCRN1 (SFLCTL) | Subfile control — teacher number, payroll Yr/Mth |
| SCRN3 | SCRN3 | Footer — command key legends |
| SCRN4 | SCRN4 | Pop-up window — no processing date configured |

**SCRN1 filter fields:**

| Field | Description |
|-------|-------------|
| Teacher Number (ZTCNUM) | 5-digit teacher number |
| Payroll Yr/Mth (PYYMM) | Current payroll period (output only) |

**Function Keys:**

| Key | Action |
|-----|--------|
| Cmd 01 (F1) | Return |
| Cmd 02 (F2) | Search Teacher# |
| Cmd 07 (F7) | Accept (process 'X' selections) |
| Roll Up | Load next page |
| Change (02) | Reload subfile with current teacher |

---

## 9. Error Messages

| Msg # | Text |
|-------|------|
| 01 | Please enter valid teacher number. |

---

## 10. Related Programs

| Program | Relationship |
|---------|-------------|
| STC702CL | CL controller; manages WRKREG work member |
| STC501 | Teacher search |
| SST508 | Retrieve teacher full name |
| SGM601 | Class detail view |
| SST605 | Class student listing |
| SGM580 | Authority check |
| MBRGET | Allocate work member (not found in staged source) |
| ADDMBR | Add work member (not found in staged source) |
| ZAPMBR | Delete work member (not found in staged source) |
| DATE10 | Retrieve system date |
| DAT507 | Date format conversion |
