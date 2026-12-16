# Course Master Maintenance
## User Stories

**Module:** Course Master Maintenance
**Primary Program:** SGM506CL / SGM506
**CSV S No:** 18
**Standard:** Business View v2
**Date:** December 2026

---

## Epic Summary

| Epic | Description | Stories |
|---|---|---|
| EP-01 | Access | US-001 |
| EP-02 | Course Creation | US-002 |
| EP-03 | Course Update | US-003 |
| EP-04 | Navigation and Reporting | US-004 |

---

## EP-01: Access

### US-001: Authenticate Before Access

**As a** curriculum administrator,
**I want** the system to verify my school user access before showing any screen,
**So that** only authorised users can configure course records.

**Screen:** (green-screen title: 'SGM506-1', DDS record format: SCRN1)

---

## EP-02: Course Creation

### US-002: Create a New Course Record

**As a** curriculum administrator,
**I want** to define a new course with all required attributes,
**So that** course units can be built on this new course.

**Given** I press Cmd 09 (Add) on Screen 1,
**When** the add screen opens,
**Then** all fields are blank and ready for entry. The course number field is not shown (it will be assigned on save).

**Given** I enter all required fields and press Cmd 07,
**When** all validations pass,
**Then** the system assigns the next sequential course number and saves the course record.

**Given** I enter a 4-level classification that does not exist in the classification table,
**When** I press Cmd 07,
**Then** the system shows 'Course Base record not exist !'

**Screen:** (green-screen title: 'SGM506-2', DDS record format: SCRN2)

---

## EP-03: Course Update

### US-003: Maintain an Existing Course Record

**As a** curriculum administrator,
**I want** to update the attributes of an existing course,
**So that** the course configuration reflects current business requirements.

**Given** I retrieve an existing course on Screen 1 and open Screen 2,
**When** the screen is displayed,
**Then** all current attribute values are shown; the course short name field is protected and cannot be changed.

**Given** I change the payment type to monthly and the fee term is for a single month,
**When** I press Cmd 07,
**Then** the system shows 'Fee Term Code not correct for Monthly course !'

**Given** I change the fee term code and it does not exist in the fee term table,
**When** I press Cmd 07,
**Then** the system shows 'Fee Term Code not exist, please check !'

**Screen:** (green-screen title: 'SGM506-2', DDS record format: SCRN2)

---

## EP-04: Navigation and Reporting

### US-004: Browse Courses and Print a Listing

**As a** curriculum administrator,
**I want** to browse through all courses and print a report,
**So that** I can review the full course inventory.

**Given** I am on Screen 1 and press Roll Up,
**When** more courses exist,
**Then** the system shows the next course in alphabetical short-name order.

**Given** I press Cmd 05 (Print),
**When** the print job is submitted,
**Then** a batch course listing report is generated.

**Screen:** (green-screen title: 'SGM506-1', DDS record format: SCRN1)

---

## Dependency Summary

| Program | Availability |
|---|---|
| SGM580 (School User Authentication) | Available |
| SGM507 (Course Code Search) | Available |
| SGM539 (Course Base Classification Search) | Available |
| SGM561 (Fee Term Code Search) | Available |
| SGM533 (Classification Existence Check) | Available |
| AP0002 (AP Vendor Search) | Not confirmed -- check availability |
| SBMPGM (Batch Submission) | Available (CTLSRC) |
| DATE10 (Current Date) | Available (CTLSRC) |
