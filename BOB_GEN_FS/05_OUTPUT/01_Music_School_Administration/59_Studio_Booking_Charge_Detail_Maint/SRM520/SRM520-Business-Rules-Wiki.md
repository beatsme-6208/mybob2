# Business Rules Wiki: Studio Booking Charge Detail Maintenance

**Module:** Studio Booking Charge Detail Maintenance
**Primary Program:** SRM520 (CL: SRM520CL)
**Menu Option S No:** 59
**Green-screen title:** `Studio Booking Charge Header` (DDS record format: SCRN1 / SCRN2)

---

## 1. Purpose

This module allows authorised School (SCH) users to maintain Studio Booking Charge Detail records for a given Charge Header. A Charge Detail defines the specific criteria under which a charge applies — including student type, group/individual booking, booking purpose, instrument department, model code, and minimum booking hours. This information determines how studio booking fees are calculated. The module uses a two-screen design: an entry screen (SCRN1) for locating the charge number, and a detail screen (SCRN2) for maintaining the charge criteria.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Studio Booking Charge Header`, DDS record format: SCRN1)**

Entry/search screen (same layout as SRM508 SCRN1):

| Field | Type | Description |
|---|---|---|
| Charge Number | Input | 6-digit charge number to retrieve detail for |

Command keys on SCRN1:
- **Cmd 01** = Return
- **Cmd 03** = Search Charge No.
- **Cmd 04** = Maintain Detail (proceed to detail maintenance)
- **Cmd 05** = Print File
- **Cmd 07** = Accept (proceed to view/edit header summary)
- **Roll keys** = Page through charge headers

**Screen SCRN2 (green-screen title: `Studio Booking Charge Header`, DDS record format: SCRN2)**

Charge detail maintenance screen:

| Field | Type | Description |
|---|---|---|
| Charge Number | Output | 6-digit charge number (read-only context) |
| Description | Output | 40-character header description (from SCRN1 lookup) |
| Student Type | Input | 1-character student type (? = prompt) |
| Group/Individual | Input | 1-character booking type (? = prompt) |
| Booking Purpose | Input | 1-character booking purpose (? = prompt) |
| Instrument Dept | Input | 3-digit instrument department code |
| Model Code | Input | 3-character instrument model code |
| Minimum Booking Hr | Input | Decimal minimum booking hours |
| GL Interface No. | Output | Inherited from header (read-only) |
| Charge Status | Output | Inherited from header (read-only) |
| Last Updated By | Output | User ID and name |
| Last Updated Date | Output | Date and time |

Command keys on SCRN2:
- **Cmd 01** = Return
- **Cmd 02** = Search GL No.
- **Cmd 03** = View Detail Records
- **Cmd 04** = Search Dept (opens instrument department search)
- **Cmd 07** = Accept (save detail record)
- **Cmd 24** = Delete (delete the detail record — only available when record exists)

---

## 4. Business Rules

### BR-SRM520-001: Charge Number Lookup
The user enters a 6-digit charge number on SCRN1. The system retrieves the charge header to validate it exists.

### BR-SRM520-002: Wave Batch Number
The RPG program uses a fixed Wave Batch Number of 03 for studio booking GL entries, set internally.

### BR-SRM520-003: Student Type, Group/Individual, Booking Purpose
These three fields each accept a 1-character code. The ? prompt next to each field displays valid values. The corresponding description is displayed alongside the entered code.

### BR-SRM520-004: Instrument Department Search (Cmd 04 on SCRN2)
Pressing Cmd 04 opens the instrument department lookup. The selected department code and description populate the Instrument Dept field.

### BR-SRM520-005: Instrument Model Code Prompt
The Instrument Model Code field has a ? prompt. Entering a valid model code displays the model description.

### BR-SRM520-006: Minimum Booking Hours
The Minimum Booking Hours field accepts a decimal value specifying the minimum duration for a studio booking to trigger this charge.

### BR-SRM520-007: Accept (Cmd 07) — Create or Update
Pressing Cmd 07 saves the charge detail record. If the combination of charge number and detail criteria is new, a new detail record is created. If it already exists, it is updated.

### BR-SRM520-008: Delete (Cmd 24)
Pressing Cmd 24 deletes the current charge detail record. This is only enabled when a matching detail record was found (indicator 53).

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Studio Booking Charge Header | Parent record providing context (charge number, description, GL number, status) |
| Studio Booking Charge Detail | The detail records being created or maintained |
| Instrument Department Table | Provides department codes and descriptions |
| GL Interface Number Table | Provides GL number context from the header |
| School User | Provides audit information (created/updated by) |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| DAT508 | Date formatting utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 06/10/2008 | TEECH | Created SRM520 — split from SRM508 to separate AFD and EDU maintenance |
