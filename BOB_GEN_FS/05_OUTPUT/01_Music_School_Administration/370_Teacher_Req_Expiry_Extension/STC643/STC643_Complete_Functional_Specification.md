# Functional Specification — Teacher Requisition Expiry Extension (STC643)

**Module:** Teacher Requisition Expiry Extension  
**Program Group:** STC643CL → STC643  
**Menu Reference:** S No 370 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0 | **Generated:** December 2026  
**AS/400 Files Downloaded:** None | **Prepared By:** Bob (AI-assisted reverse engineering)

---

## 1. Module Overview

The **Teacher Requisition Expiry Extension** module allows EDU group users to extend the purchase expiry date of a teacher textbook requisition that is in Work or Partial status. The user enters a new future date, which replaces the existing expiry date in the requisition record.

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 370 | STC643CL |

---

## 3. User Interface

### Screen STC643-1 — Requisition Expiry Extension
*(green-screen title: 'Requisition Expiry Extension')*

| Field | Type | Description |
|-------|------|-------------|
| Requisition Number | Input | Enter known or use Cmd 03 search |
| Membership Number | Display | From requisition record |
| Member Name | Display | From member master |
| Current Expiry | Display | Existing expiry date |
| New Expiry Date | Input | DD/MM/YYYY; must be future |

**Commands:** Cmd 01 = Return, Cmd 03 = Requisition Search (STC644), Cmd 07 = Accept

---

## 4. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 370]) --> B[STC643CL\nGETUSR EDU/C]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC643-1\nRequisition Expiry Extension]
    C -->|Cmd 03| D[STC644\nRequisition Search]
    D -->|Selected| C
    C -->|Cmd 07 Valid| E[Update Requisition\nExpiry Date]
    E --> C
    C -->|Cmd 01| F([Exit])
```

*Diagram placeholder: diagrams\fig2_STC643_ScreenFlow.jpg*

---

## 5. Business Rules Summary

| Rule ID | Description | Impact if Violated |
|---------|-------------|-------------------|
| BR-001 | GETUSR EDU/C | Module exits |
| BR-002 | Requisition must not be zero | Error shown |
| BR-003 | Requisition must be W or P status | Error shown |
| BR-004 | New expiry date must be entered | Error shown |
| BR-005 | Date must be valid | Error shown |
| BR-006 | Date must be future | Error shown |
| BR-007 | Cmd 07 saves new expiry | Requisition updated |

---

## 6. Error Messages

| Message | Trigger |
|---------|---------|
| The requisition number cannot be zero. | Zero requisition number |
| The new expiry date must be entered. | Zero expiry date |
| Invalid new expiry date | Invalid calendar date |
| Expiry date must be greater than current date | Date not in future |
| The requisition is not in work or partial status ! | Status is not W or P |

---

## 7. External Dependencies

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check |
| STC644 | Requisition search helper |
| DATCHG / DAT505 / IDATE | Date utilities |
| Teacher Requisition Header (STCSRH) | Requisition records (update) |
| Member Master (MKTCIR) | Member name lookup |
| Education User Master (EDUUSR) | Audit user number |

---

## 8. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|------|-----------------------------|
| No maximum extension limit | Business should define a maximum permitted extension period. |
| W or P status only | Completed or voided requisitions cannot be re-extended. |

---

*End of Functional Specification — STC643 Teacher Requisition Expiry Extension*
