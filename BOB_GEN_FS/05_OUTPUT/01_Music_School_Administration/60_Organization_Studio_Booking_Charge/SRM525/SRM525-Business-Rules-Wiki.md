# Business Rules Wiki: Organization Studio Booking Charge

**Module:** Organization Studio Booking Charge
**Primary Program:** SRM525 (CL: SRM525CL)
**Menu Option S No:** 60
**Green-screen title:** `Maintain OrganizationStudioBookingCharge` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to maintain the studio booking charge record for an organisation. The user enters or searches for a Charge Number and presses Cmd 07 to save the association. This is a simple single-screen maintenance program that links an organisation to a studio booking charge record from the Studio Booking Charge Header file (SGMSRH). The module is used to configure which charge type applies to organisation-level studio bookings.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Maintain OrganizationStudioBookingCharge`, DDS record format: SCRN1)**

| Field | Type | Description |
|---|---|---|
| Charge Number | Input | 6-digit Studio Booking Charge number |
| Description | Output | 40-character charge description (displayed after lookup) |

Command keys:
- **Cmd 01** = Return
- **Cmd 03** = Search Charge Record (opens SRM529 charge search)
- **Cmd 07** = Accept (save)
- **Roll keys** = Page through records

---

## 4. Business Rules

### BR-SRM525-001: Charge Number Entry
The user enters a 6-digit Studio Booking Charge Number. The system looks up the charge header record (from SGMSRH) and displays the charge description alongside the number for verification.

### BR-SRM525-002: Charge Number Not Found
If the entered charge number does not exist in the Studio Booking Charge Header file, an error message is displayed and the record cannot be saved.

### BR-SRM525-003: Search Charge Record (Cmd 03)
Pressing Cmd 03 calls SRM529 (Studio Booking Charge Search) which provides a lookup of available charge records. Selecting a charge populates the Charge Number field.

### BR-SRM525-004: Accept (Cmd 07)
Pressing Cmd 07 saves the organisation studio booking charge association. The charge number entered is stored as the organisation's default studio booking charge.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Studio Booking Charge Header | Provides the charge description for the entered charge number |
| Organisation Studio Booking Charge | The record being created or updated, linking an organisation to a charge |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SRM529 | Studio Booking Charge Search (Cmd 03) | Not staged (assumed available at runtime) |
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 28/04/2011 | TEECH | Created SRM525 and SRM525CL |
