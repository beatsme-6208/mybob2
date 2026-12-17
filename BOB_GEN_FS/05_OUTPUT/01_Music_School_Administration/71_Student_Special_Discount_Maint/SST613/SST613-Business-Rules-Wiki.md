# Student Special Discount Maintenance
## Business Rules Wiki

**Module:** Student Special Discount Maintenance
**Primary Program:** SST613CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## Section 1: System Overview

This module allows authorised school staff to maintain special discount records assigned to individual students. Special discounts are granted based on the student's relationship to a Yamaha teacher, staff member, or employee. The module enforces complex eligibility rules based on user role (HRD or EDU), discount code type, staff and teacher linkage, citizenship, and identity document details. It is one of the most complex maintenance programs in the system with over 20 years of incremental amendments.

| Program | Type | Purpose |
|---|---|---|
| SST613CL | CL Controller | Authenticates via SGM580 (SCH, min level 1); calls SST613 |
| SST613 | RPG OPM | Main maintenance: multi-screen subfile with header and detail |
| SST614CL | CL | Print student special discount details (Cmd 05) |
| SST616 | RPG | Search for approved discount number (popup) |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Student Special Discount Maint. | SST613CL |

Authentication: SGM580 called with group 'SCH', minimum level 1, program reference 'SST613'. If authentication fails, program terminates without displaying screens.

---

## Section 3: User Stories Summary

| Story | Title | Priority |
|---|---|---|
| US-001 | Authenticate and Access the Discount Maintenance Screen | P0 |
| US-002 | View Student Discount Records | P0 |
| US-003 | Add a New Student Special Discount Record | P0 |
| US-004 | Maintain an Existing Student Special Discount Record | P0 |
| US-005 | Delete a Student Special Discount Record | P1 |
| US-006 | Apply HRD User Validation Rules | P0 |
| US-007 | Apply EDU User Validation Rules | P0 |
| US-008 | Validate Child Discount Eligibility (Citizenship and DOB) | P1 |
| US-009 | Print Student Special Discount Details | P2 |

---

## Section 4: Business Rules

### BR-001: User Authentication Is Mandatory
School user authentication via SGM580 is required before any screen is displayed. If the returned code is not 'OK', the program terminates immediately.

### BR-002: User Role Determines Available Discount Codes and Fields
The system differentiates between HRD users (*IN67 = ON) and EDU users (*IN68 = ON) and both (*IN66 = ON). HRD users must input a teacher number or staff number; EDU users must leave these fields blank.

### BR-003: Student Must Exist in the Membership File
Before adding a discount record, the student number must be confirmed in the membership file (ECMMBR). Records where the membership status is manually inactive (EMBSTS = 'I') cannot have discounts added (amendment 29/07/2022).

### BR-004: Discount Code Drives Eligibility Validation
Different discount codes trigger different validation paths. Code 09 (Employee Children) triggers citizenship, identity document, and date of birth validation. Code 11 (Part Time Staff for HRD) is a separate path. Code 08 (ITE) is blocked (amendment 11/05/2022).

### BR-005: Teacher or Staff Number Required for HRD Discounts
For HRD users, a teacher number or staff number must be provided. The system checks the number against the teacher master, staff employee file, and satellite teacher records (via member file). The teacher/staff number and the student number are compared; if different, indicator *IN71 is set.

### BR-006: Teacher and Staff Fields Must Be Blank for EDU Discounts
For EDU users, the teacher number and staff number must both be blank. Additional validations (approved number, discount end date, discount amount for code 09) also apply for EDU users.

### BR-007: Discount End Date Cannot Be in the Past
If the discount end date is earlier than the system date (*IN65 = ON since amendment 08/04/2008), the discount is considered expired and certain operations are restricted.

### BR-008: Approved Number Must Exist in the Approved Number File
When a student has an approved number, it is validated against SST616 (approved number search). The search popup is available via Cmd 03 on the discount screen.

### BR-009: Maximum Discount Amount Retrieved from System Options
The maximum allowed discount amount for code 09 (Employee Children) is retrieved from system options (option code 8299). Amounts exceeding this limit are not accepted.

### BR-010: Child Discount Requires Citizenship, Identity Document, and Date of Birth
For discount codes that apply to employee children (code 09), the citizenship code, IC/passport number (up to 4 characters since 17/05/2019), and date of birth must be entered and stored in the extension file (SSTDSX).

### BR-011: Discount Amount Added (Jul 2012)
A discount amount field (SSDAMT) was added to SSTDSD in July 2012. The maintenance screen was amended to include this field.

### BR-012: Audit Trail Maintained
Created-by and updated-by user IDs, dates, and times are recorded for all discount records.

### BR-013: Multiple Child Discounts Allowed (Sep 2023)
From September 2023, more than one child discount record is allowed per student (amendment 19/09/2023 by TAYLH).

---

## Section 5: Process Flow

1. SST613CL authenticates the user via SGM580.
2. SST613 opens MENUCTL and displays the subfile control screen (SCRN1) with the student number field.
3. The user enters a student number. The system validates the student exists and checks membership status.
4. The system loads all existing discount records for the student into a subfile (SCRN2 rows).
5. The user can select a record with 'I' to view/maintain it in the detail screen.
6. Cmd 09 opens the add-new-record screen for the selected student.
7. The user enters discount code, start/end dates, teacher/staff number (HRD) or leaves blank (EDU), and other fields depending on the discount type.
8. All validation rules are applied. On success, the record is written or updated.
9. Cmd 05 triggers SST614CL to print the discount details.
10. Cmd 01 returns to the previous screen.

---

## Section 6: Validation Rules

| Field | Rule | Error |
|---|---|---|
| Student Number | Must not be zero | ERR,xx |
| Student Number | Must exist in student master | ERR,xx |
| Membership Status | Must not be 'I' (inactive) | ERR,xx |
| Discount Code 08 | Blocked (ITE) | ERR,xx |
| Teacher/Staff # | Required for HRD users | ERR,xx |
| Teacher/Staff # | Must be blank for EDU users | ERR,xx |
| Discount Amount | Must not exceed option 8299 max | ERR,xx |
| Citizenship/IC/DOB | Required for code 09 (child) | ERR,xx |

---

## Section 7: Security and Authorization

| Action | Required Access |
|---|---|
| Access module | School user, minimum level 1 (via SGM580) |
| View discounts | Same as access |
| Add/Update/Delete discounts | Same as access; role (HRD/EDU) determines available fields |

---

## Section 8: Data Entities

| Entity | File | Access | Key |
|---|---|---|---|
| Student Special Discount Header | SSTDSH | Read/Write/Update/Delete | SSTDSH key |
| Student Special Discount Detail | SSTDSD | Read/Write/Update/Delete | Composite key |
| Student Special Discount Extension | SSTDSX | Read/Write/Update/Delete | Composite key |
| Student Master | SSTMST | Update (lock) | Student number |
| Membership File | ECMMBR | Read | Member number |
| Discount Master Header | SGMDSH | Read | Discount code |
| Discount Master Detail | SGMDSD | Read | Discount code + level |
| Course Unit | SGMCCU | Read | Course unit number |
| Class Master | SGMCLS | Read | Class number |
| Teacher Master | STCMST | Read | Teacher number |
| Employee File | SYSEMPL4 | Read | Staff number |
| System Options | OPTIONS | Read | Option code |
| Screen Header Control | MENUCTL | Read | Record 1 |
| Store Reference | TBLSTR | Read | Store number |

---

## Section 9: Error Messages

Error messages are defined in the ERR array (75 entries, 60 characters each). Specific message numbers are traceable to source lines but require full source read to enumerate exhaustively.

---

## Section 10: External Interfaces

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | School user authentication | Not found in BIBASSRC |
| SST614CL | Print student special discount details | Available -- BIBASSRC/SCSRC |
| SST616 | Approved number search popup | Available -- BIBASSRC/SCSRC |
| DATE10 / DAT507 / DAT508 | Date utilities | Not found in BIBASSRC |
| MKTCID / MKTCIDL1 / MKTCIDL3 | Membership lookup by logical keys | Available |
| SGMTRD | Teacher payroll date reference | Available |

---

## Section 11: Known Gaps and Risks

| Gap | Risk |
|---|---|
| SGM580 not in BIBASSRC | Authentication logic unverifiable |
| 24 years of amendments (2001-2024) | High complexity; multiple code paths partially commented out |
| Satellite teacher lookup uses student# (2009 amendment) | Complex cross-entity validation |
| MBRGET/ADDMBR/ZAPMBR pattern absent (no work files) | Simpler than SGM600/SST638; direct file I/O |
