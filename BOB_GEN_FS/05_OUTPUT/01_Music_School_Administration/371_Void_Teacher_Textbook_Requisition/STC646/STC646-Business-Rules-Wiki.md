# Business Rules Wiki — Void Teacher Textbook Requisition (STC646)

**Module:** Void Teacher Textbook Requisition  
**Program Group:** STC646CL → STC646  
**Menu Reference:** S No 371 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised Education (EDU) group users to void a teacher textbook requisition. Users enter a requisition number, review the current membership details and expiry date, and confirm the void action via Cmd 07. The requisition must not already be in Completed (C) or Voided (V) status. On acceptance, the requisition status is set to 'V' (Void) and the updating user and date are recorded.

| Program | Type | Purpose |
|---------|------|---------|
| STC646CL | CL Controller | Entry point; validates EDU user at minimum level C via GETUSR; launches STC646 |
| STC646 | RPG Maintenance | Voids a requisition by updating its status to 'V' |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 371 | STC646CL |

---

## 3. Business Rules

### BR-001 — EDU User Authority Required
GETUSR checks EDU group at minimum level C. Not authorised → module exits silently.

### BR-002 — Requisition Number Must Not Be Zero
Error: *"The requisition number cannot be zero."*

### BR-003 — Requisition Must Not Be Completed or Voided
Requisitions in Completed (C) or Voided (V) status cannot be voided again. Error: *"The requisition has completed OR voided !"*

### BR-004 — Accept Sets Status to Voided
On Cmd 07 (Accept), the requisition record's status is updated to 'V' (Void), and the updating EDU user number, century, and date are recorded.

---

## 4. Screen Description

### Screen STC646 — Void Teacher Requisition
*(green-screen title: 'Void Teacher Requisition')*

| Field | Type | Description |
|-------|------|-------------|
| Requisition Number | Input | Enter known or use Cmd 03 |
| Membership Number | Display | From requisition record |
| Member Name | Display | From member master |
| Current Expiry | Display | Existing expiry date in DD/MM/YYYY |

**Commands:** Cmd 01 = Return, Cmd 03 = Requisition Search (STC644), Cmd 07 = Accept (void)

---

## 5. Validation Rules

| Rule | Condition | Failure |
|------|-----------|---------|
| Authority check | EDU user level C | Module exits |
| Requisition must not be zero | Requisition Number | Error shown |
| Must not be C or V status | Requisition Status | Error shown |

---

## 6. Error Messages

| Message | When Shown |
|---------|-----------|
| The requisition number cannot be zero. | Zero requisition number |
| The new expiry date must be entered. | (Note: inherited from STC643 error array — not applicable for STC646 void flow) |
| Invalid new expiry date | (Inherited — not applicable) |
| Expiry date must be greater than current date | (Inherited — not applicable) |
| The requisition has completed OR voided ! | Status is C or V |

---

## 7. External Interfaces

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check — EDU group, level C |
| STC644 | Requisition search helper (Cmd 03) |
| Teacher Requisition Header (STCSRH) | Requisition records (update) |
| Member Master (MKTCIR) | Member name lookup |
| Education User Master (EDUUSR) | EDU user number for audit |

---

## 8. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|------|-----------------------------|
| Void is irreversible | Once voided (V status), the requisition cannot be re-activated through this or any other module visible in this range. |
| Error array shared with STC643 | Messages 2–4 in the error array are inherited from STC643's design but are not triggered in STC646's void flow. |
| No confirmation prompt | The void is executed immediately on Cmd 07 with no confirmation step. Business should consider adding a confirmation screen. |

---

*End of Business Rules Wiki — STC646 Void Teacher Textbook Requisition*
