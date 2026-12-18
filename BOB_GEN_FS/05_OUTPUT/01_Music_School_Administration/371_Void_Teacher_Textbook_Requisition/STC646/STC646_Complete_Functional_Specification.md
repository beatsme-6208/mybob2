# Functional Specification — Void Teacher Textbook Requisition (STC646)

**Module:** Void Teacher Textbook Requisition  
**Program Group:** STC646CL → STC646  
**Menu Reference:** S No 371 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0 | **Generated:** December 2026  
**AS/400 Files Downloaded:** None | **Prepared By:** Bob (AI-assisted reverse engineering)

---

## 1. Module Overview

The **Void Teacher Textbook Requisition** module allows EDU group users to permanently void a teacher textbook requisition. The requisition must not already be in Completed or Voided status. On confirmation, the status is set to 'V' and the updating user and date are recorded.

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 371 | STC646CL |

---

## 3. User Interface

### Screen STC646 — Void Teacher Requisition
*(green-screen title: 'Void Teacher Requisition')*

| Field | Type | Description |
|-------|------|-------------|
| Requisition Number | Input | Enter known or use Cmd 03 |
| Membership Number | Display | From requisition record |
| Member Name | Display | From member master |
| Current Expiry | Display | Existing expiry date |

**Commands:** Cmd 01 = Return, Cmd 03 = Requisition Search (STC644), Cmd 07 = Accept (void)

---

## 4. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 371]) --> B[STC646CL\nGETUSR EDU/C]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC646\nVoid Teacher Requisition]
    C -->|Cmd 03| D[STC644\nRequisition Search]
    D -->|Selected| C
    C -->|Cmd 07 Valid| E[Set Status = Void V\nRecord Update]
    E --> C
    C -->|Cmd 01| F([Exit])
```

*Diagram placeholder: diagrams\fig2_STC646_ScreenFlow.jpg*

---

## 5. Business Rules Summary

| Rule ID | Description | Impact if Violated |
|---------|-------------|-------------------|
| BR-001 | GETUSR EDU/C | Module exits |
| BR-002 | Requisition must not be zero | Error shown |
| BR-003 | Must not be C or V status | Error shown |
| BR-004 | Cmd 07 sets status to V | Requisition voided; updating user recorded |

---

## 6. Error Messages

| Message | Trigger |
|---------|---------|
| The requisition number cannot be zero. | Zero requisition number |
| The requisition has completed OR voided ! | Status is C or V |

---

## 7. External Dependencies

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check |
| STC644 | Requisition search helper |
| Teacher Requisition Header (STCSRH) | Requisition records (update) |
| Member Master (MKTCIR) | Member name lookup |
| Education User Master (EDUUSR) | Audit user number |

---

## 8. Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Void is irreversible | Voided status cannot be reversed through any module in this range. |
| No confirmation prompt | Void executes immediately on Cmd 07. Business should consider adding a confirmation step. |

---

*End of Functional Specification — STC646 Void Teacher Textbook Requisition*
