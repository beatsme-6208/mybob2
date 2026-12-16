# Business Rules Wiki: Studio Booking Charge Header Maintenance

**Module:** Studio Booking Charge Header Maintenance
**Primary Program:** SRM508 (CL: SRM508CL)
**Menu Option S No:** 58
**Green-screen title:** `Studio Booking Charge Header` (DDS record format: SCRN1 / SCRN2)

---

## 1. Purpose

This module allows authorised School (SCH) users to create and maintain Studio Booking Charge Header records. A Charge Header defines a named charge type (e.g., standard studio booking, group session) with an associated GL Interface number and status. The header is the parent record; detail-level charge criteria (student type, group/individual, booking purpose, instrument, minimum hours) are maintained via SRM520. This module handles the header portion only; AFD (Administration Finance Division) users create the header record first, and EDU users then maintain the remaining fields.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Studio Booking Charge Header`, DDS record format: SCRN1)**

Entry/search screen where the user enters a Charge Number.

| Field | Type | Description |
|---|---|---|
| Charge Number | Input | 6-digit numeric charge number to retrieve |

Command keys on SCRN1:
- **Cmd 01** = Return
- **Cmd 03** = Search Charge No. (opens charge number search)
- **Cmd 05** = Print File
- **Cmd 07** = Accept (proceed to detail)
- **Roll keys** = Page through charge headers

**Screen SCRN2 (green-screen title: `Studio Booking Charge Header`, DDS record format: SCRN2)**

Detail screen for maintaining charge header attributes.

| Field | Type | Description |
|---|---|---|
| Charge Number | Output | 6-digit charge number (displayed, not editable) |
| Description | Input | 40-character charge description |
| GL Interface No. | Input | 6-digit GL Interface number (search available) |
| Charge Status | Input | 1-character status (? = prompt for valid values) |
| Record Created By | Output | User ID and name of creator |
| Created Date | Output | Date and time of creation |
| Last Updated By | Output | User ID and name of last updater |
| Last Updated Date | Output | Date and time of last update |

Command keys on SCRN2:
- **Cmd 01** = Return
- **Cmd 02** = Search GL No. (opens GL number search)
- **Cmd 03** = View Detail Records (links to SRM520 for detail maintenance)
- **Cmd 07** = Accept (save)

---

## 4. Business Rules

### BR-SRM508-001: Charge Number Lookup
The user enters a 6-digit charge number on SCRN1. The system retrieves the charge header record for that number.

### BR-SRM508-002: Search Charge Number (Cmd 03 on SCRN1)
Pressing Cmd 03 opens a search to find an existing charge number.

### BR-SRM508-003: Create New Charge Header
If the entered charge number does not exist, the detail screen (SCRN2) presents blank fields for new record entry. Pressing Cmd 07 creates the new charge header.

### BR-SRM508-004: Update Existing Charge Header
If the charge header exists, its attributes are loaded into SCRN2 for editing. Pressing Cmd 07 saves changes.

### BR-SRM508-005: GL Interface Number Search (Cmd 02 on SCRN2)
Pressing Cmd 02 on SCRN2 opens a GL Interface number search. The selected GL number populates the field and the GL description is displayed alongside.

### BR-SRM508-006: Charge Status Prompt (?)
The Charge Status field has a prompt character (?). The status description is displayed once a valid code is entered.

### BR-SRM508-007: Status Cannot Change to Inactive if Active Details Exist
If the charge header has active detail records, the status cannot be changed to Inactive (I). This validation was added in January 2008.

### BR-SRM508-008: View Detail Records (Cmd 03 on SCRN2)
Pressing Cmd 03 navigates to SRM520 to maintain the detail records (charge criteria) for this header.

### BR-SRM508-009: Delete Blocked if Details Exist
Deleting a charge header is blocked if detail records exist for it. This validation was added in November 2007.

### BR-SRM508-010: Dual Maintenance Roles
Per the Oct 2008 modification: AFD users create the header and maintain GL Interface No. and status. EDU users maintain all other header fields. This role separation is enforced by the calling mode/user group.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Studio Booking Charge Header | The charge header records being created or maintained |
| GL Interface Number Table | Provides and validates GL interface numbers |
| System Options | Provides reference data for the charge status values |
| School User | Provides audit information (created/updated by) |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SRM520 | Studio Booking Charge Detail Maintenance (Cmd 03) | Available (SCSRC) |
| DAT508 | Date formatting utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 20/10/2000 | TAYLH | Created SRM508 |
| 26/11/2007 | TAYLH | Block delete if detail records exist |
| 14/01/2008 | TAYLH | Block status change to Inactive if active details exist |
| 02/10/2008 | TEECH | Split maintenance between AFD (GL/status) and EDU (other fields) |
