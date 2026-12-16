# Course Referral Maintenance
## Business Rules Wiki

**Primary Program:** SGM664  
**Menu Description:** Course Referral Maintenance  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## 1. Purpose

Course Referral Maintenance allows school staff to record and navigate referral arrangements between a course and a school, effective from a given date. This module acts as the entry and navigation shell; actual record editing is handled by a linked maintenance screen.

---

## 2. User Interface

| Screen | Green-screen Title | DDS Record Format | Purpose |
|---|---|---|---|
| SCRN1 | Course Referral Maintenance | SCRN1 | Entry, navigation, trigger for record edit |

**Available Actions:** Cmd01=Return, Cmd02=Search school, Cmd03=Search course, Cmd04=Search referral record, Cmd07=Accept, Cmd09=Add, Roll keys=Navigate.

---

## 3. Access Control

| Item | Value |
|---|---|
| User Group Required | School user (SCH) |
| Authentication | SGM580 with program key SWS556 (not SGM664) |

**Note:** The access check uses the SWS556 program entry in the school access control table. This is intentional.

---

## 4. Business Rules

### BR-001: Course code must exist

**Rule:** The course code entered must correspond to an existing course in the course master.

**Business Impact:**
- Pass: Course description is shown.
- Fail: 'Course Code must not be blank !' or 'Course Code not exist !' is shown.

### BR-002: School must be registered

**Rule:** The school number must be provided and must correspond to a registered school or store.

**Business Impact:**
- Pass: School name is shown.
- Fail: 'Store / School must not be blanks !' or 'Store / School not exist, please check !' is shown.

### BR-003: Effective date must be valid

**Rule:** An effective date must be provided, must be a valid calendar date in day/month/year format, and must be a valid business date.

**Business Impact:**
- Pass: Date is converted and accepted.
- Fail: 'Effective Date must be entered !', 'Date format invalid, please check !', or business date error.

### BR-004: Duplicate referral records are not allowed

**Rule:** A referral record combining the same course, school, and effective date cannot be added if one already exists.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Record already exist, please check !' is shown.

### BR-005: Record editing is handled by the maintenance sub-screen

**Rule:** After validation on this screen, actual record creation or update is performed by opening the Course Referral record maintenance screen (a linked program). SGM664 passes the validated key values to that screen.

---

## 5. Validation Summary

| Field | Condition | Error Shown |
|---|---|---|
| Course code | Blank or not found | Required / not found |
| School number | Zero or not in master | Required / not found |
| Effective date | Zero | Required |
| Effective date | Invalid format | Invalid format |
| Duplicate key | Record already exists | Record already exists |

---

## 6. Data Entities

| Business Name | Description | Key Attributes |
|---|---|---|
| Course Referral | Association between a course and a school effective from a date | Course number, school number, effective date |
| Course | The course being referred | Course number, course code, description |
| School | The receiving school | School number, school name |

---

## 7. Integration Points

| System | Interaction |
|---|---|
| Course search | SGM507 provides course code lookup |
| School search | TBL009 provides school number lookup |
| Referral record search | SGM666 provides referral record search popup |
| Record maintenance | SGM665 handles the actual read/write of referral records |
