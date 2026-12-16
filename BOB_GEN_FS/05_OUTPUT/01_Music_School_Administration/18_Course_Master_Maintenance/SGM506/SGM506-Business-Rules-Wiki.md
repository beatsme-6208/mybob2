# Course Master Maintenance
## Business Rules Wiki

**Module:** Course Master Maintenance
**Primary Program:** SGM506CL / SGM506
**CSV S No:** 18
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Module Purpose

This screen maintains the master record for each course offered by the school. Each course is identified by a short name and an auto-assigned number. The record defines the full classification hierarchy, payment model, fee calendar, regulatory registration status, and an optional royalty arrangement. All course units are built on top of a course master record.

---

## 2. User Interface Overview

**Screen 1 -- Course Short Name Entry**
(green-screen title: 'SGM506-1', DDS record format: SCRN1)
The user enters a course short name. The system retrieves and displays the matching course record. Roll keys allow sequential browsing.

**Screen 2 -- Course Detail**
(green-screen title: 'SGM506-2', DDS record format: SCRN2)
All course attributes are displayed and edited here: classification numbers, description, payment type, fee term, maximum level, course type, MOE flag, and royalty vendor. For existing records the short name field is protected. Audit information is shown at the bottom.

---

## 3. Navigation and Access

| Action | Key / Entry |
|---|---|
| Return to main menu | Cmd 01 |
| Search for a course short name | Cmd 03 (Screen 1) |
| Print course listing | Cmd 05 |
| Add a new course | Cmd 09 |
| Accept and save | Cmd 07 |
| Search course base classification | Cmd 02 (Screen 2) |
| Search fee term code | Cmd 03 (Screen 2) |
| Search royalty vendor | Cmd 04 (Screen 2) |
| Browse courses | Roll Up / Roll Down |

**Access Requirement:** School user authentication, minimum access level 1.

---

## 4. Business Rules

### BR-001: Delete Function Permanently Removed

**Rule:** Course records cannot be deleted through this screen. The delete function was permanently removed in April 2014.

**Detail:** The source comment states 'Remove <DELETE> function.' No Cmd 24 is defined on Screen 2.

**Business Impact:**
- Pass: Not applicable; delete is not available.
- Fail: Not applicable.

**Related Stories:** N/A

---

### BR-002: Course Number Is Auto-Assigned

**Rule:** When creating a new course, the system automatically assigns the next sequential course number. The user does not enter the course number.

**Detail:** The system reads the last record in the course master file and increments by one. If the file is empty, the first course is assigned number 1.

**Business Impact:**
- Pass: The course number is assigned and displayed after save.
- Fail: Unable to determine from source code.

**Related Stories:** US-002

---

### BR-003: 4-Level Classification Must Exist

**Rule:** Every course must be assigned a valid 4-level classification: a base number, sub-base number, category number, and sub-category number. All four levels must be non-zero and must exist as a combination in the classification reference table.

**Business Impact:**
- Pass: The classification is confirmed to exist and the course can be saved.
- Fail: 'Course Base record not exist !' (if the combination does not exist) or individual 'cannot be zero' messages for any missing level.

**Related Stories:** US-002

---

### BR-004: Monthly Payment Type Requires a Multi-Month Fee Term

**Rule:** A course configured as monthly payment type must use a fee term that covers more than one month.

**Business Impact:**
- Pass: The fee term is compatible with the payment type.
- Fail: 'Fee Term Code not correct for Monthly course !'

**Related Stories:** US-003

---

### BR-005: Term Payment Type Requires a 1-Month Fee Term

**Rule:** A course configured as term payment type must use a fee term of exactly one month.

**Business Impact:**
- Pass: The fee term is compatible with the payment type.
- Fail: 'Fee Term Code not correct for Term Course !'

**Related Stories:** US-003

---

### BR-006: Short Name Must Be Unique

**Rule:** Each course short name must be unique across all courses in the system.

**Detail:** Uniqueness is enforced at the application level by looking up the short name in the logical file keyed by name before saving.

**Business Impact:**
- Pass: The name is unique; the course is saved.
- Fail: Unable to determine from source code (the short name is validated on SCRN1 entry, not at save time for new records).

**Related Stories:** US-002

---

### BR-007: Reference Codes Must Be Valid

**Rule:** Course type, course payment type, and MOE registration flag must each be a valid code from the reference table. Entering '?' in any of these fields opens a code selection popup.

**Business Impact:**
- Pass: The code is valid and its description is displayed.
- Fail: 'Course Type not exist, please check !', 'Course Payment Type not exist, please check !', or 'MOE Flag not exist, please check !'

**Related Stories:** US-003

---

### BR-008: Royalty Vendor Must Exist

**Rule:** If a royalty vendor number is entered, it must exist in the accounts payable supplier file.

**Business Impact:**
- Pass: The vendor name is retrieved and displayed alongside the number.
- Fail: 'AP Vendor record not exist !'

**Related Stories:** US-003

---

## 5. Validation Rules

| Field | Validation | Error Message |
|---|---|---|
| Course Short Name (Screen 1) | Must not be blank | 'Course Code must not be blank !' |
| Course Short Name (Screen 1) | Must exist in course master | 'Course Short Name not exist !' |
| Base Number | Must not be zero | 'Course Base Number cannot be zero !' |
| Sub-Base Number | Must not be zero | 'Course Sub-Base Number cannot be zero !' |
| Category Number | Must not be zero | 'Course Category cannot be zero !' |
| Sub-Category Number | Must not be zero | 'Course Sub-Category cannot be zero !' |
| Classification combo | Must exist in classification table | 'Course Base record not exist !' |
| Course Description | Must not be blank | 'Course Description cannot be blank !' |
| Course Type | Must not be blank | 'Course Type must not be blank !' |
| Course Type | Must be a valid reference code | 'Course Type not exist, please check !' |
| Course Payment Type | Must not be blank | 'Course Payment Type must not be blank !' |
| Course Payment Type | Must be a valid reference code | 'Course Payment Type not exist, please check !' |
| Fee Term Code | Must not be zero | 'Fee Term Code must be blank !' (note: message text appears incorrect) |
| Fee Term Code | Must exist in fee term table | 'Fee Term Code not exist, please check !' |
| Fee Term / Payment compatibility | Monthly requires multi-month term | 'Fee Term Code not correct for Monthly course !' |
| Fee Term / Payment compatibility | Term requires 1-month term | 'Fee Term Code not correct for Term Course !' |
| Course Maximum Level | Must not be zero | 'Course Maximum Level must not be zero !' |
| MOE Registered Flag | Must not be blank | 'MOE Registered Flag must not be blank !' |
| MOE Registered Flag | Must be a valid reference code | 'MOE Flag not exist, please check !' |
| Royalty Vendor | If non-zero, must exist in AP supplier file | 'AP Vendor record not exist !' |

---

## 6. Process Flow (Business View)

1. The user opens the Course Master screen and authenticates.
2. On Screen 1, the user enters or searches for a course short name.
3. If the course exists, Screen 2 opens with all current attribute values.
4. The user modifies the required fields. Classification numbers, fee term, and royalty vendor can be selected via dedicated search popups.
5. The user presses Cmd 07 (Accept). The system validates all fields in sequence.
6. On successful validation, the system saves the updated or new course record.
7. For new courses, the system auto-assigns the next sequential course number.

---

## 7. Data Entities (Business View)

| Entity | Business Purpose |
|---|---|
| Course Master | The primary record defining each course's identity, classification, and configuration |
| Course Base Classification | The reference hierarchy from which course classification numbers are selected and validated |
| School Fee Term Table | Provides valid fee term codes and their monthly coverage |
| Reference Table (Types and Flags) | Provides valid codes for course type, payment type, and MOE flag |
| AP Supplier (Royalty Vendor) | Provides valid royalty vendor numbers and names |

---

## 8. External Interfaces

| Program / File | Purpose |
|---|---|
| SGM580 (School User Authentication) | Authenticates the user |
| SGM507 (Course Code Search) | Popup for searching by course short name |
| SGM539 (Course Base Classification Search) | Popup for selecting the 4-level classification |
| SGM561 (Fee Term Code Search) | Popup for selecting a fee term code |
| AP0002 (AP Vendor Search) | Popup for selecting a royalty vendor |
| SGM533 (Classification Existence Check) | Validates that the entered classification combination exists |
| SGM508 (Course Listing Print, via SBMPGM) | Batch report submitted on Cmd 05 |

---

## 9. Error Handling

Error messages are displayed on row 19 (Screen 1) or row 20 (Screen 2) in red highlighted format. The cursor is positioned at the failing field.

---

## 10. Known Gaps and Open Questions

- ERR,11 message text 'Fee Term Code must be blank !' appears to be an erroneous message inherited from the original source. The validation condition checks for zero (not blank), and the intent is clearly to require a non-zero fee term code.
- AP0002 (AP vendor search) library could not be confirmed from staged files alone.
- Delete was removed in April 2014. The original delete code is not visible in the current source (it was not commented out but completely removed by TEECH).

---

## 11. Modernisation Notes

- The 4-level classification validation (ERR,1 through ERR,4 and ERR,13) requires 5 separate database lookups for a single field set. An SQL query joining SGMBSE would simplify this to one lookup.
- The auto-assign pattern (SETGT *HIVAL then READP) is a common OPM pattern but is vulnerable to concurrent inserts. A sequence object would be safer.

---

## 12. Glossary

| Term | Definition |
|---|---|
| Course Short Name | An 8-character identifier used to look up and display a course |
| Course Number | A system-assigned sequential 6-digit number uniquely identifying each course |
| Classification Hierarchy | The 4-level structure (Base, Sub-Base, Category, Sub-Category) used to organise courses |
| Fee Term | A code defining the duration of the payment period for the course |
| Course Payment Type | Indicates the billing model: monthly (M) or term (T) |
| MOE Registered | A flag indicating whether the course is registered with the Ministry of Education |
| Royalty Vendor | An accounts payable supplier to whom royalty payments are made |
