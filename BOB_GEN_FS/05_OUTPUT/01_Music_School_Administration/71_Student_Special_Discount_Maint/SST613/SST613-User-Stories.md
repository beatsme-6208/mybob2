# Student Special Discount Maintenance
## User Stories

**Module:** Student Special Discount Maintenance
**Primary Program:** SST613CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| HRD Administrator | Manages teacher and staff family discounts; must enter teacher/staff number |
| EDU Administrator | Manages education-category discounts; must leave teacher/staff fields blank |
| School Administrator | General access; role determined at authentication |

---

## User Stories

### US-001: Authenticate and Access the Discount Maintenance Screen
**As a** School Administrator, **I want to** log in securely before accessing student discount records, **so that** only authorised users can view or change discount data.
- AC: SGM580 must return 'OK'; program terminates immediately if not.
- AC: User role (HRD/EDU/both) is determined at authentication.

### US-002: View Student Discount Records
**As a** School Administrator, **I want to** view all special discount records for a student, **so that** I can review the discounts currently assigned to them.
- AC: Entering a student number on Screen 1 loads all existing discount records into the subfile.
- AC: Student name is displayed next to the student number.
- AC: If the membership record is manually inactive (EMBSTS='I'), a warning is shown.

### US-003: Add a New Student Special Discount Record
**As an** HRD or EDU Administrator, **I want to** add a new special discount record for a student, **so that** eligible students receive their entitled discount on course fees.
- AC: Cmd 09 opens the add screen for the selected student.
- AC: Student must exist in the membership file and not be manually inactive.
- AC: Discount code 08 (ITE) is blocked.
- AC: HRD users must supply a teacher or staff number; EDU users must leave these blank.
- AC: For child discount (code 09), citizenship, IC/passport, and date of birth are required.
- AC: Discount amount must not exceed the maximum from system options (code 8299).

### US-004: Maintain an Existing Student Special Discount Record
**As a** School Administrator, **I want to** update an existing discount record, **so that** I can correct details or extend a discount's validity period.
- AC: Selecting 'I' on a subfile row opens the detail maintenance screen.
- AC: All validation rules from US-003 apply on update.
- AC: Expired discounts (end date before today) are flagged but can still be viewed.

### US-005: Delete a Student Special Discount Record
**As a** School Administrator, **I want to** delete a discount record that is no longer valid, **so that** the student's discount history remains accurate.
- AC: Delete is available from the detail screen.
- AC: Related extension records (SSTDSX) are deleted along with the detail record.

### US-006: Apply HRD User Validation Rules
**As an** HRD Administrator, **I want** the system to enforce HRD-specific rules, **so that** only qualified teachers and staff can be linked to discount records.
- AC: Teacher number or staff number is mandatory for HRD users.
- AC: The number is validated against teacher master, employee file, and satellite teacher records.
- AC: If the teacher/staff number differs from the student number, indicator *IN71 is set.

### US-007: Apply EDU User Validation Rules
**As an** EDU Administrator, **I want** the system to enforce EDU-specific rules, **so that** I can manage education-category discounts without teacher/staff linkage requirements.
- AC: Teacher number and staff number must be blank for EDU users.
- AC: Approved number, discount end date, and other EDU-specific validations apply.

### US-008: Validate Child Discount Eligibility
**As an** HRD Administrator, **I want** the system to validate citizenship, identity document, and date of birth for child discounts, **so that** only genuinely eligible children receive staff/employee child discount codes.
- AC: Citizenship code, IC/passport number (max 4 characters), and date of birth are mandatory for code 09.
- AC: These are stored in the extension file (SSTDSX).
- AC: From Sep 2023, more than one child discount per student is allowed.

### US-009: Print Student Special Discount Details
**As a** School Administrator, **I want to** print a report of a student's special discounts, **so that** I have a paper record for filing or authorisation purposes.
- AC: Cmd 05 triggers SST614CL to submit the print job.
- AC: Print is only available when a student number has been entered.

---

## AS/400 Files Downloaded This Session
**None.** All source files were already staged locally.
