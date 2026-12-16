# Course Unit Subject Details Maintenance
## Business Rules Wiki

**Module:** Course Unit Subject Details Maintenance
**Primary Program:** SGM589CL / SGM589
**CSV S No:** 20
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Module Purpose

This screen assigns subjects to course units and classifies each assignment with a subject type. A course unit may be linked to multiple subjects. These associations define the curriculum content of each course unit and are used in scheduling, teacher assignment, and reporting.

---

## 2. User Interface Overview

**Screen 1 -- Unit/Subject Pair Entry**
(green-screen title: 'SGM589-1', DDS record format: SCRN1)
The user enters the course unit short name and the subject short name. The system resolves both to their numbers and descriptions. Roll keys allow sequential browsing.

**Screen 2 -- Type Entry**
(green-screen title: 'SGM589-2', DDS record format: SCRN2)
Displays the resolved unit and subject pair. The user assigns or changes the subject type (e.g., Theory, Practical, Combined). The '?' entry opens a type selection popup. For existing records, Cmd 24 allows deletion.

---

## 3. Navigation and Access

| Action | Key / Entry |
|---|---|
| Return / Cancel | Cmd 01 |
| Search for course unit | Cmd 02 |
| Search for unit's existing subjects | Cmd 03 |
| Search subject master | Cmd 04 |
| Print subject listing | Cmd 05 |
| Accept pair entry | Cmd 07 (Screen 1) |
| Accept / save subject type | Cmd 07 (Screen 2) |
| Delete subject association | Cmd 24 (Screen 2, existing only) |
| Browse associations | Roll Up / Roll Down |

---

## 4. Business Rules

### BR-001: One Record Per Unit-Subject Combination

**Rule:** Each combination of course unit and subject number is unique. The same subject cannot be assigned to the same course unit twice.

**Business Impact:**
- Pass: The combination is new; it may be created.
- Fail: Unable to determine from source code (the write would fail at the database level on duplicate key).

**Related Stories:** US-002

---

### BR-002: Subject Type Is Required

**Rule:** Every course unit / subject association must have a subject type assigned. The subject type must be a valid code from the reference table.

**Detail:** The user may enter '?' to open a type selection popup. The type is validated against the reference table on save.

**Business Impact:**
- Pass: The type is valid; the association is saved.
- Fail: 'Subject type must be entered.' or 'Subject type is not valid.'

**Related Stories:** US-002

---

### BR-003: Course Unit Must Exist

**Rule:** The entered course unit short name must exist in the course unit master.

**Business Impact:**
- Pass: The unit number and description are retrieved.
- Fail: 'Course unit short name is not valid.'

**Related Stories:** US-002

---

### BR-004: Subject Must Exist in Subject Master

**Rule:** The entered subject short name must exist in the subject master.

**Business Impact:**
- Pass: The subject number and description are retrieved.
- Fail: 'Subject short name is not valid.'

**Related Stories:** US-002

---

### BR-005: Copy Mode Replicates Subject Associations

**Rule:** When a course unit is copied, all subject associations of the original unit are automatically replicated to the new unit.

**Business Impact:**
- Pass: All subject associations from the original unit appear on the new unit.
- Fail: Unable to determine from source code.

**Related Stories:** US-003

---

### BR-006: Subject Type May Be Changed on Existing Records

**Rule:** An existing course unit / subject association's type may be updated. All other fields (unit number, subject number) are fixed after creation.

**Business Impact:**
- Pass: The subject type is updated.
- Fail: Unable to determine from source code.

**Related Stories:** US-002

---

## 5. Validation Rules

| Field | Validation | Error Message |
|---|---|---|
| Course Unit Short Name | Must not be blank | 'Course unit short name must be entered.' |
| Course Unit Short Name | Must exist in course unit master | 'Course unit short name is not valid.' |
| Course Unit | Record must exist (Cmd03 path) | 'Course unit record does not exist.' |
| Subject Short Name | Must not be blank | 'Subject short name must be entered.' |
| Subject Short Name | Must exist in subject master | 'Subject short name is not valid.' |
| Subject Type | Must not be blank | 'Subject type must be entered.' |
| Subject Type | Must be a valid reference code (SZTYPC) | 'Subject type is not valid.' |

---

## 6. Process Flow (Business View)

1. The user opens the Course Unit Subject screen and authenticates.
2. On Screen 1, the user enters or searches for a course unit short name and a subject short name.
3. After pressing Cmd 07 (Accept), the system validates both names.
4. Screen 2 opens showing the resolved names, numbers, and descriptions.
5. The user enters or selects the subject type (using '?' for a popup if needed) and presses Cmd 07.
6. The system validates the type and saves the association (create or update type).
7. To delete a subject association, the user opens the existing record on Screen 2 and presses Cmd 24.
8. After saving or deleting, the user returns to Screen 1 for the next entry.

---

## 7. Data Entities (Business View)

| Entity | Business Purpose |
|---|---|
| Course Unit Subject Association | Links each course unit to its assigned subjects with a subject type |
| Course Unit Master | Provides the number and description for each course unit |
| Subject Master | Provides the number and description for each subject |
| Subject Type Reference | Provides valid codes and descriptions for the subject type field |

---

## 8. External Interfaces

| Program / File | Purpose |
|---|---|
| SGM580 (School User Authentication) | Authenticates the user |
| SGM551 (Course Unit Search) | Popup for searching course units |
| SGM592 (Course Unit Subject Search) | Popup for searching subjects already linked to a unit |
| SGM593 (Subject Master Search) | Popup for searching the full subject master |
| SGM594CL (Print Subject List) | Batch print of all subjects for a unit |
| Subject Type Reference Table | Validates and describes the subject type code |

---

## 9. Glossary

| Term | Definition |
|---|---|
| Course Unit | A specific level or stage within a course (e.g., Grade 1 Piano) |
| Subject | A distinct topic or discipline that forms part of a course unit's curriculum |
| Subject Type | A classification of how the subject is delivered (e.g., Theory, Practical, Combined) |
| Copy Mode | Automatic replication of subject associations from an original unit to a newly created unit |
