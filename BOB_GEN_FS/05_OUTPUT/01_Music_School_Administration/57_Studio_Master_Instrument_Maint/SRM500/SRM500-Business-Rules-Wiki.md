# Business Rules Wiki: Studio Master/Instrument Maintenance

**Module:** Studio Master/Instrument Maintenance
**Primary Program:** SRM500 (CL: SRM500CL)
**Menu Option S No:** 57
**Green-screen title:** `Studio Master Maintenance` (DDS record format: SCRN1 / SCRN2)

---

## 1. Purpose

This module allows authorised School (SCH) users to create and maintain Studio Master records. A studio is a physical practice or teaching room associated with a school store. The user locates a studio by entering a school number and studio number on the search screen, then views or edits the studio details on the detail screen. The module also supports assignment of instruments to a studio (Cmd 04 — Studio Instrument). Studios can be deleted (Cmd 24) subject to validation.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Studio Master Maintenance`, DDS record format: SCRN1)**

Entry/search screen where the user enters a school number and studio number.

| Field | Type | Description |
|---|---|---|
| School Number | Input | 3-digit school store number |
| Studio Number | Input | 3-digit studio number |
| School Name | Output | 30-character school name (displayed after lookup) |
| Studio Description | Output | 40-character studio description (displayed after lookup) |

Command keys on SCRN1:
- **Cmd 01** = Return
- **Cmd 02** = Search School (opens school search)
- **Cmd 03** = Search School/Studio combination
- **Cmd 04** = Maintain Studio Instrument
- **Cmd 05** = Print File
- **Cmd 07** = Accept (proceed to detail)
- **Roll keys** = Page through studios

**Screen SCRN2 (green-screen title: `Studio Master Maintenance`, DDS record format: SCRN2)**

Detail screen for creating or editing studio attributes.

| Field | Type | Description |
|---|---|---|
| School Number | Output | 3-digit school store (displayed, not editable) |
| Studio Number | Output | 3-digit studio number (displayed, not editable) |
| Description | Input | 40-character studio description |
| Seating Capacity | Input | 6-digit numeric seating capacity |
| Studio Type | Input | 3-digit studio type code (lookup available) |
| Studio Status | Input | 1-character status (? = prompt for valid values) |
| Last Updated By | Output | User ID and name of last updater |
| Last Updated Date | Output | Date and time of last update |

Command keys on SCRN2:
- **Cmd 01** = Return
- **Cmd 04** = Search Studio Type
- **Cmd 07** = Accept (save)
- **Cmd 24** = Delete (delete the studio record)

---

## 4. Business Rules

### BR-SRM500-001: Studio Lookup
The user enters a school number and studio number on SCRN1. The system looks up the school name from the Store Table and the studio description from the Studio Master file.

### BR-SRM500-002: Search School (Cmd 02)
Pressing Cmd 02 opens a school search to find a school number. The selected school number populates the field on SCRN1.

### BR-SRM500-003: Accept to Detail (Cmd 07 on SCRN1)
Pressing Cmd 07 on SCRN1 navigates to the detail screen (SCRN2), showing all editable studio attributes.

### BR-SRM500-004: Create New Studio
If the entered school and studio number combination does not exist, the detail screen (SCRN2) is presented with blank fields for new record entry. Pressing Cmd 07 on SCRN2 creates the new studio record.

### BR-SRM500-005: Update Existing Studio
If the studio exists, its attributes are loaded into SCRN2 for editing. Pressing Cmd 07 saves the changes.

### BR-SRM500-006: Studio Status Prompt (?)
The Studio Status field has a prompt character (?). The status description is displayed alongside the status code once a valid code is entered.

### BR-SRM500-007: Maintain Studio Instrument (Cmd 04)
Pressing Cmd 04 on SCRN1 navigates to the Studio Instrument assignment screen, allowing instruments to be associated with the studio.

### BR-SRM500-008: Delete Studio (Cmd 24)
Pressing Cmd 24 on SCRN2 deletes the studio record. Deletion is blocked if the studio has an occupancy schedule (SGMSTC). A modification from August 2001 added this validation.

### BR-SRM500-009: Last Updated Audit
The system records the user ID, name, date, and time of the last update on each studio record. These fields are displayed in read-only mode on SCRN2.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Studio Master | The studio records being created or maintained |
| School Store Table | Provides and validates the school number |
| Studio Instrument Assignment | Maintained via Cmd 04 for each studio |
| Studio Occupancy Schedule | Checked before deletion to prevent orphaning |
| School User | Provides audit information (created/updated by) |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 18/09/2000 | TAYLH | Created SRM500 |
| 22/08/2001 | TAYLH | Block delete if studio has occupancy schedule |
