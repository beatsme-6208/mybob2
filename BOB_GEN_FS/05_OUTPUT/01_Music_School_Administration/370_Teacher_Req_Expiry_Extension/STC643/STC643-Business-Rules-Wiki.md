# Business Rules Wiki — Teacher Requisition Expiry Extension (STC643)

**Module:** Teacher Requisition Expiry Extension  
**Program Group:** STC643CL → STC643  
**Menu Reference:** S No 370 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised Education (EDU) group users to extend the expiry date of an existing teacher textbook requisition. Users enter a requisition number (or search for one), review the current membership details and existing expiry date, then enter a new expiry date. The requisition must be in Work (W) or Partial (P) status to be eligible for extension.

| Program | Type | Purpose |
|---------|------|---------|
| STC643CL | CL Controller | Entry point; validates EDU user at minimum level C via GETUSR; launches STC643 |
| STC643 | RPG Maintenance | Requisition expiry extension with date validation |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 370 | STC643CL |

---

## 3. Business Rules

### BR-001 — EDU User Authority Required
GETUSR checks EDU group at minimum level C. Not authorised → module exits silently.

### BR-002 — Requisition Number Must Be Valid
Requisition number must not be zero. Error: *"The requisition number cannot be zero."*

### BR-003 — Requisition Must Be in Work or Partial Status
The requisition must be in Work (W) or Partial (P) status to be extended. Error: *"The requisition is not in work or partial status !"*

### BR-004 — New Expiry Date Is Mandatory
The new expiry date field must not be zero. Error: *"The new expiry date must be entered."*

### BR-005 — New Expiry Date Must Be a Valid Calendar Date
The date must be valid. Error: *"Invalid new expiry date"*

### BR-006 — New Expiry Date Must Be Greater Than Current Date
The new expiry date must be in the future. Error: *"Expiry date must be greater than current date"*

### BR-007 — Save Updates the Requisition Expiry Date
On Cmd 07 (Accept) with all validations passed, the requisition record is updated with the new expiry date, the current date, and the updating EDU user number.

---

## 4. Screen Description

### Screen STC643-1 — Requisition Expiry Extension
*(green-screen title: 'Requisition Expiry Extension')*

| Field | Type | Description |
|-------|------|-------------|
| Requisition Number | Input | Enter known number or Cmd 03 to search |
| Membership Number | Display | Auto-populated from requisition record |
| Member Name | Display | Resolved from member master |
| Current Expiry | Display | Existing expiry date in DD/MM/YYYY |
| New Expiry Date | Input | New date in DD/MM/YYYY; must be future |

**Commands:** Cmd 01 = Return, Cmd 03 = Requisition Search (STC644), Cmd 07 = Accept

---

## 5. Validation Rules

| Rule | Condition | Failure |
|------|-----------|---------|
| Authority check | EDU user level C | Module exits |
| Requisition must not be zero | Requisition Number | Error shown |
| Must be Work or Partial status | Requisition Status | Error shown |
| New expiry date required | New Expiry Date | Error shown |
| Date must be valid | Date validity | Error shown |
| Date must be in future | Date vs current | Error shown |

---

## 6. Error Messages

| Message | When Shown |
|---------|-----------|
| The requisition number cannot be zero. | Requisition number is zero |
| The new expiry date must be entered. | New expiry date is zero |
| Invalid new expiry date | Date is not a valid calendar date |
| Expiry date must be greater than current date | Date is not in future |
| The requisition is not in work or partial status ! | Requisition status is not W or P |

---

## 7. External Interfaces

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check — EDU group, level C |
| STC644 | Requisition search helper (Cmd 03) |
| DATCHG | Date format conversion |
| DAT505 | Date century extraction |
| IDATE | Date validity check |
| Teacher Requisition Header (STCSRH) | Requisition records (update-capable) |
| Member Master (MKTCIR) | Resolves member name |
| Education User Master (EDUUSR) | EDU user number for audit |

---

## 8. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|------|-----------------------------|
| Status restriction | Only W or P status requisitions can be extended. Completed or voided requisitions cannot be re-extended. |
| No upper limit on expiry extension | The system only checks that the new date is greater than today. Business should consider setting a maximum extension period. |

---

*End of Business Rules Wiki — STC643 Teacher Requisition Expiry Extension*
