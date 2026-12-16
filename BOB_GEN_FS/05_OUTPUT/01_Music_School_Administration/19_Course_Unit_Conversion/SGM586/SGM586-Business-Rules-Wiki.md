# Course Unit Conversion Master Maintenance
## Business Rules Wiki

**Module:** Course Unit Conversion Master Maintenance
**Primary Program:** SGM586CL / SGM586
**CSV S No:** 19
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Module Purpose

This screen defines which course unit a student should progress to after completing their current unit. Each entry maps a source course unit to a target ('convert to') course unit. These mappings drive the automatic progression suggestions in the student movement system.

---

## 2. User Interface Overview

**Screen 1 -- Unit Pair Entry**
(green-screen title: 'SGM586-1', DDS record format: SCRN1)
The user enters the short name of the source unit and the short name of the target unit. Roll keys allow browsing existing conversion pairs.

**Screen 2 -- Confirmation**
(green-screen title: 'SGM586-2', DDS record format: SCRN2)
Displays the resolved unit pair (numbers and descriptions). For new pairs, the user confirms creation. For existing pairs, the user may delete the record. Audit information (last updated user and date) is shown for existing records.

---

## 3. Navigation and Access

| Action | Key / Entry |
|---|---|
| Return / Cancel | Cmd 01 |
| Search source unit | Cmd 02 |
| Search target unit | Cmd 03 |
| Print conversion listing | Cmd 05 |
| Accept pair entry | Cmd 07 (Screen 1) |
| Confirm create new pair | Cmd 07 (Screen 2, new only) |
| Delete an existing pair | Cmd 24 (Screen 2, existing only) |
| Browse pairs | Roll Up / Roll Down |

---

## 4. Business Rules

### BR-001: One-to-One Conversion Mapping

**Rule:** Each combination of source unit and target unit is unique. A source unit can map to multiple targets (each as a separate record), but no duplicate source-target pair is allowed.

**Business Impact:**
- Pass: The pair is new; it may be created.
- Fail: Unable to determine from source code (the system writes a tentative record and confirms on SCRN2; a duplicate key would fail at the database level).

**Related Stories:** US-002

---

### BR-002: Target Cannot Equal Source

**Rule:** The target ('convert to') unit must be different from the source unit. A unit cannot convert to itself.

**Business Impact:**
- Pass: The units are different; the pair is accepted.
- Fail: 'Course unit convert to must not be same as course unit.'

**Related Stories:** US-002

---

### BR-003: Target Cannot Be the Source's Next Unit

**Rule:** The target unit must not be the same as the unit that the source unit's own next unit points to. This prevents circular conversion chains of two steps.

**Business Impact:**
- Pass: The target is not the source's next unit.
- Fail: 'Unit convert to must not be same as next course unit.'

**Related Stories:** US-002

---

### BR-004: Copy Mode Replicates Existing Conversions

**Rule:** When a new course unit is created by copying an existing one, all conversion records of the original unit are automatically replicated for the new unit.

**Detail:** This is triggered when the screen is opened with a non-zero new unit number parameter. The user does not need to do anything; the copy happens during startup.

**Business Impact:**
- Pass: All conversion mappings from the original unit are replicated to the new unit.
- Fail: Unable to determine from source code.

**Related Stories:** US-003

---

### BR-005: Tentative-Write Pattern on New Entry

**Rule:** When creating a new conversion pair, the system reserves the record immediately after the user accepts on Screen 1. If the user cancels on Screen 2, the reserved record is removed.

**Business Impact:**
- Pass: The user confirms on Screen 2; the record is committed.
- Fail (cancel): The reserved record is deleted and the user returns to Screen 1.

**Related Stories:** US-002

---

## 5. Validation Rules

| Field | Validation | Error Message |
|---|---|---|
| Source Unit Short Name | Must not be blank | 'Course unit short name must be entered.' |
| Source Unit Short Name | Must exist in course unit master | 'Course unit short name is not valid.' |
| Target Unit Short Name | Must not be blank | 'Course unit convert to must be entered.' |
| Target Unit Short Name | Must exist in course unit master | 'Course unit convert to is not valid.' |
| Target vs Source | Must not be the same | 'Course unit convert to must not be same as course unit.' |
| Target vs Next Unit | Must not equal source's next unit | 'Unit convert to must not be same as next course unit.' |

---

## 6. Process Flow (Business View)

1. The user opens the Course Unit Conversion screen and authenticates.
2. On Screen 1, the user enters or searches for the source unit short name and the target unit short name.
3. After pressing Cmd 07 (Accept), the system validates both names and checks the same-unit restrictions.
4. Screen 2 opens showing the resolved unit names, descriptions, and numbers.
5. For a new pair, the user presses Cmd 07 (Confirm) to save the conversion record.
6. For an existing pair, the user may press Cmd 24 (Delete) to remove the mapping.
7. After confirmation or deletion, the user returns to Screen 1 for the next entry.

---

## 7. Data Entities (Business View)

| Entity | Business Purpose |
|---|---|
| Course Unit Conversion | Maps each source course unit to its target ('convert to') unit |
| Course Unit Master | Provides the full name and number for each unit referenced in a conversion pair |
| School User Access | Verifies the user's access and resolves the last-updated user name |
| Screen Header Control | Provides the school name in the screen header |

---

## 8. External Interfaces

| Program / File | Purpose |
|---|---|
| SGM580 (School User Authentication) | Authenticates the user |
| SGM551 (Course Unit Search) | Popup for searching and selecting the source unit |
| SGM588 (Convert-To Unit Search) | Popup for searching and selecting the target unit |
| SGM587 (Conversion Listing Print, via SBMPGM) | Batch report of all conversion pairs |

---

## 9. Glossary

| Term | Definition |
|---|---|
| Source Unit | The course unit the student is currently enrolled in |
| Target Unit (Convert To) | The course unit the student is recommended to progress to after completing the source |
| Copy Mode | An automatic process that replicates all conversion records from an original unit to a newly created unit |
| Conversion Pair | A single record linking one source unit to one target unit |
