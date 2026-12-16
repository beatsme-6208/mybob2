# Student Movement Table Maintenance
## Business Rules Wiki

**Module:** Student Movement Table Maintenance
**Primary Program:** SST611CL / SST611
**CSV S No:** 11
**Standard:** Business View v2
**Date:** December 2026

---

## Table of Contents

1. [Module Purpose](#1-module-purpose)
2. [User Interface Overview](#2-user-interface-overview)
3. [Navigation and Access](#3-navigation-and-access)
4. [Business Rules](#4-business-rules)
5. [Validation Rules](#5-validation-rules)
6. [Process Flow (Business View)](#6-process-flow-business-view)
7. [Data Entities (Business View)](#7-data-entities-business-view)
8. [External Interfaces](#8-external-interfaces)
9. [Error Handling](#9-error-handling)
10. [Known Gaps and Open Questions](#10-known-gaps-and-open-questions)
11. [Modernisation Notes](#11-modernisation-notes)
12. [Glossary](#12-glossary)

---

## 1. Module Purpose

This screen allows an authorised school user to create, update, and delete movement transaction type records. Movement transaction types define the rules that govern how student class movements -- such as transfers, withdrawals, and upgrades -- are processed throughout the system. Each type carries its own configuration for date restrictions, school-transfer behaviour, reason code requirements, target class behaviour, and search visibility.

---

## 2. User Interface Overview

The module presents two green screens in sequence:

**Screen 1 -- Movement Transaction Code Entry**
(green-screen title: 'SST611-1', DDS record format: SCRN1)

The user enters or searches for a movement transaction code. The system retrieves and displays the current description alongside the entered code. Roll keys allow the user to page through existing codes sequentially.

**Screen 2 -- Movement Transaction Detail**
(green-screen title: 'SST611-2', DDS record format: SCRN2)

The user maintains the full set of configurable attributes for the transaction type. For existing records, the last-updated user and date are shown at the bottom of the screen. The Delete option (Cmd 24) is visible only when viewing an existing record.

---

## 3. Navigation and Access

| Action | Key / Entry |
|---|---|
| Return to previous screen | Cmd 01 |
| Search for a movement code | Cmd 02 (opens code search popup) |
| Accept / Save changes | Cmd 07 |
| Delete a movement code | Cmd 24 (existing records only) |
| Page forward through codes | Roll Up |
| Page backward through codes | Roll Down |

**Access Requirement:** The user must be a registered school user with a minimum access level of 1. Access is validated automatically when the screen is opened; if the user is not authorised, the system returns without displaying any screen.

---

## 4. Business Rules

### BR-001: Authentication Required

**Rule:** Only registered school users with a minimum access level of 1 may open this screen.

**Detail:** Access is controlled by the centralised school user authentication function. If the user does not have the required access, the system exits silently.

**Business Impact:**
- Pass: The movement table maintenance screens are displayed.
- Fail: The system exits without showing any screen or error message.

**Related Stories:** US-001

---

### BR-002: Movement Code 11 -- Special Backward Month Limit

**Rule:** Transaction type code 11 has a fixed maximum backward dating limit of 24 months.

**Detail:** This limit applies regardless of the general backward month limit set in the system options. It is a hard-coded upper bound specific to this transaction type.

**Business Impact:**
- Pass: The backward month value is accepted.
- Fail: 'No. of months backward cannot be greater than 24 months.'

**Related Stories:** US-004

---

### BR-003: General Backward Month Limit from System Options

**Rule:** For all movement codes other than code 11, the backward dating limit is controlled by a system option configured by account management.

**Detail:** The limit is retrieved from the system options table at startup. If the option is not configured, the limit defaults to zero, which effectively blocks backward dating.

**Business Impact:**
- Pass: The backward month value is at or within the configured limit.
- Fail: 'No. of months exceed limit.Pls get approval from account.'

**Related Stories:** US-004

---

### BR-004: Short Name Must Be Unique

**Rule:** Each movement transaction type must have a unique short name across all codes.

**Detail:** Short names are used as quick-reference identifiers. The system checks all existing records before saving.

**Business Impact:**
- Pass: The short name is accepted.
- Fail: 'Short name already exist in other record.'

**Related Stories:** US-003

---

### BR-005: Code In Use Cannot Be Deleted

**Rule:** A movement transaction code cannot be deleted if any student movement history record references it as an exit transaction type.

**Detail:** The system scans the student movement history to check for any usage before allowing a delete.

**Business Impact:**
- Pass: No student movement records reference the code; the code is deleted.
- Fail: 'Movement txn exist in student class rec.Not allow to delete.'

**Related Stories:** US-005

---

### BR-006: Target Class Flag Must Be a Valid Reference Code

**Rule:** The target class behaviour flag must be a valid code from the system reference table.

**Detail:** The user may enter '?' in the target class field to open a popup and select a valid code. The system validates the code against the reference table on save.

**Business Impact:**
- Pass: The target class flag is accepted.
- Fail: 'Target class flag is not valid.'

**Related Stories:** US-003

---

### BR-007: Tentative Record Pattern on New Entry

**Rule:** When creating a new movement code, the system reserves the record immediately after the user accepts the code on Screen 1. If the user cancels on Screen 2, the reserved record is removed.

**Detail:** This prevents gaps in the sequence and ensures data consistency if a session ends unexpectedly.

**Business Impact:**
- Pass: The user completes Screen 2 and saves; the record is confirmed.
- Fail (cancel): The reserved record is removed and the user returns to Screen 1.

**Related Stories:** US-002

---

### BR-008: Change Audit Trail

**Rule:** Every time the backward or forward month values are changed on an existing record, the system writes an audit log entry recording the before and after values, the program, the file, and the user.

**Detail:** Two separate log entries are written per save -- one for backward months and one for forward months -- even if only one value changed.

**Business Impact:**
- Pass: Audit log entries are created.
- Fail: Unable to determine from source code.

**Related Stories:** US-003

---

## 5. Validation Rules

| Field | Validation | Error Message |
|---|---|---|
| Movement Code | Must not be zero | 'Movement txn code must be entered.' |
| Description | Must not be blank | 'Description must be entered.' |
| Short Name | Must not be blank | 'Short name must be entered.' |
| Short Name | Must be unique | 'Short name already exist in other record.' |
| Move to Other School | Must not be blank | 'Move to other school flag must be entered.' |
| Move to Other School | Must be Y or N | 'Move to other school flag must be ''Y'' or ''N''.' |
| Exit Reason Required | Must not be blank | 'Class exist reason code flag must be entered.' |
| Exit Reason Required | Must be Y or N | 'Class exist reason code flag must be ''Y'' or ''N''.' |
| Target Class | Must not be blank | 'Target class flag must be entered.' |
| Target Class | Must be valid reference code | 'Target class flag is not valid.' |
| Display Record | Must not be blank | 'Display record flag must be entered.' |
| Display Record | Must be Y or N | 'Display record flag must be ''Y'' or ''N''.' |
| Backward Months (code 11) | Cannot exceed 24 | 'No. of months backward cannot be greater than 24 months.' |
| Backward Months (other) | Cannot exceed system limit | 'No. of months exceed limit.Pls get approval from account.' |
| Delete | Code must not be in use | 'Movement txn exist in student class rec.Not allow to delete.' |

---

## 6. Process Flow (Business View)

1. The user opens the Student Movement Table screen. The system verifies the user's access level.
2. The user enters or searches for a movement transaction code on Screen 1.
3. If the code exists, its current description is shown. If new, the system reserves a placeholder record.
4. After pressing Accept (Cmd 07) on Screen 1, Screen 2 opens with all configurable attributes.
5. The user enters or modifies all required fields and presses Accept (Cmd 07).
6. The system validates all entries. If any validation fails, an error message is shown and the cursor is positioned at the failing field.
7. On successful validation, the record is saved and the system returns to Screen 1 for the next entry.
8. To delete a code, the user opens the existing record on Screen 2 and presses Cmd 24. The system checks for usage before deleting.

---

## 7. Data Entities (Business View)

| Entity | Business Purpose |
|---|---|
| Movement Transaction Code Table | Stores each movement type with its configurable rules (backward/forward dating limits, school-transfer flag, reason code requirement, target class behaviour, display flag) |
| Student Movement Transaction History | Read-only reference checked during delete to ensure a code is not in use |
| System Options | Provides the EDU-user backward month limit for non-code-11 movements |
| School User Access | Validates that the logged-on user has the required school access level |
| Screen Header Control | Provides the school name displayed in the screen header |

---

## 8. External Interfaces

| Program / File | Purpose |
|---|---|
| SGM580 (School User Authentication) | Verifies the user's school access before any screen is shown |
| SST612 (Movement Code Search) | Popup for searching and selecting a movement transaction code |
| Reference Table (Target Class codes) | Validates and describes the target class flag value |
| Audit Log Writer | Records before-and-after changes to backward and forward month values |

---

## 9. Error Handling

All error messages are displayed on row 21 (SCRN1) or row 21 (SCRN2) of the respective screen in blinking highlighted format. The cursor is positioned at the field that caused the error. The user must correct the value and press Accept again.

One special error (ERR,13) is a warning shown by the record lock handler when another user has the same record locked. The user may press '1' to cancel or any other key to retry.

---

## 10. Known Gaps and Open Questions

- The SGLNUM field ('provision for future reference') in the movement code table is defined in the file but never written to or read by this program. Its intended purpose is undocumented.
- The search popup (SST612) source was not fully analysed. The popup returns a numeric code and is called in mode 'M' (maintenance mode).
- The exact list of valid target class codes in the reference table (partition SMVTGT) is not available from this source alone; the reference table is maintained separately.

---

## 11. Modernisation Notes

- The backward month limit logic uses two separate validation paths (code 11 vs all others), which could be simplified into a single data-driven rule if the OPTIONS table were extended.
- CHG001 is called with a hard-coded '*END' sentinel to terminate the log session; this pattern is non-obvious and should be documented as a constraint if CHG001 is ever replaced.
- The tentative-write pattern creates an orphan risk if a job ends abnormally during Screen 2 entry; there is no recovery mechanism visible in this source.

---

## 12. Glossary

| Term | Definition |
|---|---|
| Movement Transaction Code | A numeric code identifying a type of student class movement (e.g., transfer, withdrawal, upgrade) |
| Backward Month Limit | The maximum number of months in the past that a movement may be dated |
| Forward Month Limit | The maximum number of months in the future that a movement may be dated |
| Month Gap | The minimum number of months that must elapse between consecutive movements of this type |
| Move to Other School | Flag indicating whether this movement type permits a student to move to a different school |
| Exit Reason Required | Flag indicating whether the user must supply a reason code when applying this movement type |
| Target Class Flag | A reference code defining the behaviour regarding the student's target class after movement |
| Short Name | A 3-character abbreviation used in search and display screens |
