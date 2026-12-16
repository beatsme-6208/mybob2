# School OPTIONS Maintenance (O&M)
## Business Rules Wiki

**Module:** School OPTIONS Maintenance for Operations and Management
**Primary Program:** SGM618CL / SGM618
**CSV S No:** 12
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

This screen allows an authorised school administrator to view and change a predefined set of operational parameters that control school-level behaviour across the system. These parameters include flags, numeric limits, and descriptions for areas such as student movement backdating, refund allowance periods, registration amounts, and cash handling limits.

---

## 2. User Interface Overview

**Screen 1 -- Selected Options Maintenance**
(green-screen title: 'SGM618', DDS record format: SCRN1 as subfile controller)

The screen presents a scrollable list of option entries. Each row shows:
- The option code number.
- A description of what the option controls.
- The current stored value.
- An input field where the user can enter a new value.

Different options accept different value types: some accept a Y/N flag, others accept a number, and some allow a description text to be changed.

---

## 3. Navigation and Access

| Action | Key / Entry |
|---|---|
| Return without saving | Cmd 01 |
| Accept and save all changes | Cmd 07 |
| Toggle display of existing values | Cmd 06 |
| Page forward / backward | Roll keys |

**Access Requirement:** The user must be a registered school user. The minimum access level required is defined in the program access level table for this screen. If no entry exists for this screen, the strictest possible restriction applies and no user can access it.

---

## 4. Business Rules

### BR-001: Restricted Option Scope

**Rule:** Only school-specific system options are shown on this screen. General system options or options belonging to other departments are never displayed.

**Detail:** The screen is scoped to the 'SCH' system code in the options table.

**Business Impact:**
- Pass: School administrators see only options relevant to their operational scope.
- Fail: Unable to determine from source code.

**Related Stories:** US-001

---

### BR-002: Access Level Enforcement

**Rule:** The user's school access level must meet or exceed the minimum level configured for this screen in the program access control table.

**Detail:** If the program access control table has no entry for this screen, the system defaults to the strictest restriction, preventing all users from accessing it. This is a potential misconfiguration risk.

**Business Impact:**
- Pass: The options list is displayed.
- Fail: The screen is not shown; the system exits silently.

**Related Stories:** US-001

---

### BR-003: Y/N Flag Validation for Option 8251

**Rule:** Option 8251 (a system-level flag) must be set to either 'Y' or 'N'. No other value is accepted.

**Business Impact:**
- Pass: The value is accepted and saved.
- Fail: 'Please enter Y or N.'

**Related Stories:** US-002

---

### BR-004: Backward Month Limit Must Be in Range 1 to 24

**Rule:** Option 8258 (the EDU-user student movement backward month limit) must be set to a value between 1 and 24, inclusive.

**Detail:** This value is used by the student movement processing screens to restrict how far back a student movement may be dated. Setting it too low blocks legitimate corrections; setting it too high creates an audit risk.

**Business Impact:**
- Pass: The value is accepted and saved; the student movement limit is updated immediately for subsequent logins.
- Fail (below 1): 'Please enter >=1 for no. of month allowed for student movement.'
- Fail (above 24): 'No. of months allowed for student movement cannot be > 24.'

**Related Stories:** US-002

---

### BR-005: Audit Trail for Every Changed Value

**Rule:** Every time an option value is changed and saved, the system writes an audit log entry recording the option code, the program, the value before the change, and the value after the change.

**Detail:** Audit entries are written for changes to the string value, the numeric value, and the description field independently. Only fields that actually changed are logged.

**Business Impact:**
- Pass: The audit log accurately reflects the change history.
- Fail: Unable to determine from source code.

**Related Stories:** US-003

---

### BR-006: Description Field Is Editable

**Rule:** The description of each option (what the option controls) can also be modified by the school user and is audited independently if changed.

**Business Impact:**
- Pass: The description is updated and logged.
- Fail: Unable to determine from source code.

**Related Stories:** US-002

---

## 5. Validation Rules

| Option | Field | Validation | Error Message |
|---|---|---|---|
| 8251 | Value (Y/N flag) | Must be 'Y' or 'N' | 'Please enter Y or N.' |
| 8258 | Numeric value | Must be >= 1 | 'Please enter >=1 for no. of month allowed for student movement.' |
| 8258 | Numeric value | Must be <= 24 | 'No. of months allowed for student movement cannot be > 24.' |

---

## 6. Process Flow (Business View)

1. The user opens the School Options Maintenance screen.
2. The system verifies the user's access level and loads all accessible option codes into the display list.
3. The user reviews the current values and enters new values in the input fields for any options they wish to change.
4. The user presses Cmd 07 (Accept) to save all changes.
5. The system validates each changed row. If a validation fails, an error message is shown and the user must correct the value.
6. For each valid change, the system updates the option record and writes an audit log entry.
7. After all changes are processed, the system returns to the main menu.

---

## 7. Data Entities (Business View)

| Entity | Business Purpose |
|---|---|
| System Options | Contains the operational parameter values that this screen maintains |
| School Program Access Level | Defines the minimum user access level required to open this screen |
| School User Access Level | Stores each user's current school access level for comparison |
| Menu User Profile | Maps the IBM i user ID to a numeric user number for access level lookup |
| Audit Log | Records before-and-after values for every changed option |

---

## 8. External Interfaces

| Program / File | Purpose |
|---|---|
| SGM580 (School User Authentication) | Verifies the user's school access before the screen is shown |
| Audit Log Writer | Records changes to option values and descriptions |
| Program Access Level Table | Provides the minimum access level required to open this screen |

---

## 9. Error Handling

Error messages are displayed in row 21 of the screen in red blinking format. The user must correct the offending field and press Cmd 07 again to retry.

---

## 10. Known Gaps and Open Questions

- Two message entries (percentage > 100 and 'please enter description') are defined in the source but are not triggered by any current validation path. These may be legacy messages from an earlier version.
- The exact list of all 16 option codes exposed by this screen (8251, 8258, 8282-8285, 8202, 8302-8303, 8306-8310, 8237, 8238) is known from the source, but the full business meaning of options 8302-8303 and 8306-8310 is not documented in the source header comments.

---

## 11. Modernisation Notes

- The option code list is hard-coded as a compile-time array (OPT array). Adding new option codes requires a source change and recompile.
- The access level check against SCHPAL with a default of 9 (most restrictive) if the program is not in SCHPAL creates a configuration dependency. If SCHPAL is not updated when the program is deployed, the screen is inaccessible.
- The audit log pattern (CHG001 with '*END' sentinel) is consistent with other SGM/SST modules but is non-obvious for maintenance developers.

---

## 12. Glossary

| Term | Definition |
|---|---|
| System Option | A configurable parameter stored in the OPTIONS file that controls system behaviour |
| SCH option scope | Options whose system code is 'SCH', meaning they apply to school-level operations |
| Backward Month Limit | The maximum number of months in the past that a student movement may be dated |
| Access Level | A numeric value defining the tier of access granted to a school user |
| Audit Log | A record of changes made to data values, capturing the before and after state |
