# Subject Master Maintenance
## Business Rules Wiki

**Primary Program:** SGM596  
**Menu Description:** Subject Master Maintenance  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## 1. Purpose and Scope

Subject Master Maintenance allows authorised school staff to create, edit, and delete subject records. A subject defines a named curriculum area (such as Piano Theory or Vocal Technique) with its duration in hours and the number of hours taught per session. Subjects are referenced by course units to build the curriculum structure.

---

## 2. User Interface

| Screen | Green-screen Title | DDS Record Format | Purpose |
|---|---|---|---|
| SCRN1 | Subject Master Maintenance | SCRN1 | Subject short name navigation |
| SCRN2 | Subject Master Maintenance | SCRN2 | Subject detail entry and editing |

**Available Actions on SCRN1:**
- Cmd01: Return to menu
- Cmd02: Search for a subject by short name
- Cmd05: Print subject master listing
- Cmd07: Accept to open the detail screen
- Cmd09: Add a new subject
- Roll keys: Navigate through subjects in short-name order

**Available Actions on SCRN2:**
- Cmd01: Return to SCRN1
- Cmd07: Accept (save)
- Cmd24: Delete (existing records only)

---

## 3. Access Control

| Item | Value |
|---|---|
| User Group Required | School user (SCH) |
| Minimum Access Level | 1 |
| Authentication | SGM580 |

---

## 4. Business Rules

### BR-001: Access requires a valid school user profile

**Rule:** Only users with an active school user profile may access Subject Master Maintenance.

**Business Impact:**
- Pass: Maintenance screens are displayed.
- Fail: Session terminates.

**Related Stories:** US-001

---

### BR-002: Subject short name must be unique

**Rule:** No two subjects may share the same short name. If the short name already exists for a different subject, the record cannot be saved.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Short name already exist in other record.' is shown.

**Related Stories:** US-002

---

### BR-003: Short name cannot be changed after creation

**Rule:** Once a subject has been created, its short name is locked and cannot be edited. This prevents the identifier from changing while it is referenced elsewhere.

**Business Impact:**
- Pass: N/A (field is display-only in change mode).
- Fail: N/A (field is protected by DDS).

**Related Stories:** US-002

---

### BR-004: Description is mandatory

**Rule:** A subject description must be provided.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Description must be entered.' is shown.

**Related Stories:** US-002

---

### BR-005: Total duration per subject is mandatory

**Rule:** The total hours for the subject must be a non-zero value.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Duration per subject must be entered.' is shown.

**Related Stories:** US-002

---

### BR-006: Hours per session is mandatory

**Rule:** The number of hours per teaching session must be a non-zero value.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Hours per session must be entered.' is shown.

**Related Stories:** US-002

---

### BR-007: A subject referenced in the course structure cannot be deleted

**Rule:** Deletion is blocked when the subject is referenced in the course subject file. The user must remove the subject from all course assignments before it can be deleted.

**Business Impact:**
- Pass: Deletion proceeds.
- Fail: 'Subject exist in course subject file not allow to delete.' is shown.

**Related Stories:** US-003

---

### BR-008: Subject number is automatically assigned

**Rule:** The system assigns the next subject number automatically by finding the highest existing number and adding one. The user does not enter the subject number.

**Business Impact:**
- Pass: Subject number is assigned on save.
- Fail: N/A.

**Related Stories:** US-002

---

## 5. Process Flow

1. The user logs in through the school administration menu. School user authentication is verified.
2. On SCRN1, the user enters or searches for a subject short name and presses Cmd07.
3. SCRN2 shows the subject details. For a new subject (Cmd09), all fields are blank.
4. The user enters the short name, description, total duration, and hours per session.
5. On Cmd07, all fields are validated in sequence. Any error returns the user to SCRN2 with an error message.
6. On success, the subject number is assigned and the record is saved.

---

## 6. Validation Summary

| Screen | Field | Condition | Error Shown |
|---|---|---|---|
| SCRN1 | Short name | Blank | Required |
| SCRN1 | Short name | Not found | Invalid short name |
| SCRN2 | Short name | Blank | Must be entered |
| SCRN2 | Short name | Duplicate | Already exists |
| SCRN2 | Description | Blank | Must be entered |
| SCRN2 | Duration | Zero | Must be entered |
| SCRN2 | Hours per session | Zero | Must be entered |
| SCRN2 | Delete | Referenced in course subject | Cannot delete |

---

## 7. Data Entities

| Business Name | Description | Key Attributes |
|---|---|---|
| Subject | A named teaching area with duration | Subject number (auto), short name, description, total hours, hours per session |
| Course Subject | Association between subject and course unit | Checked before delete; not maintained in this module |

---

## 8. Integration Points

| System | Interaction |
|---|---|
| Subject search | SGM593 provides subject lookup popup |
| Course subject file | SGMCUS is checked before allowing deletion |
| Subject listing | SGM598 prints the subject master in batch |
