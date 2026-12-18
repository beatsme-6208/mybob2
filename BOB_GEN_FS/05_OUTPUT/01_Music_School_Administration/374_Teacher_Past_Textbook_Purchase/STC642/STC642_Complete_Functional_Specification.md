# Functional Specification — Teacher Past Textbook Purchase (STC642)

**Module:** Teacher Past Textbook Purchase  
**Program Group:** STC642CL → STC642  
**Menu Reference:** S No 374 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0 | **Generated:** December 2026  
**AS/400 Files Downloaded:** None | **Prepared By:** Bob (AI-assisted reverse engineering)

---

## 1. Module Overview

**Teacher Past Textbook Purchase** (STC642) provides a read-only view of all SKU-level textbook purchases made by a teacher through the seminar requisition system. Users enter a membership number or search for a teacher to view their purchase history. Rows can be drilled into for POS receipt details ("I") or seminar stock inquiry ("S").

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 374 | STC642CL |

---

## 3. User Interface

### Screen STC642 — Teacher Textbook Requisition Inquiry
*(green-screen title: 'Teacher Textbook Requisition Inquiry')*

**Header:** Membership Number (input), Membership Type (display), Member Name (display)

**Subfile columns:** Sel | SKU | Description | Model | Unit-Net-Price | Request# | Receipt# | Loc | Dest

**Commands:** Cmd 01 = End, Cmd 03 = Membership Search (MKT605), I = POS Inquiry, S = Seminar Detail, Roll Keys

---

## 4. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 374]) --> B[STC642CL\nGETUSR EDU/C]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC642\nTeacher Textbook Requisition Inquiry]
    C -->|Cmd 03| D[MKT605\nMember Search]
    D -->|Selected| C
    C -->|I selection| E[POS526\nPOS Receipt Inquiry]
    E -->|Return| C
    C -->|S selection| F[STC638\nSeminar Stock Inquiry]
    F -->|Return| C
    C -->|Cmd 01| G([Exit])
```

*Diagram placeholder: diagrams\fig2_STC642_ScreenFlow.jpg*

---

## 5. Business Rules

| Rule ID | Description |
|---------|-------------|
| BR-001 | GETUSR EDU/C authority check |
| BR-002 | Membership must exist in member master |
| BR-003 | Subfile shows all SKU purchases for the member |
| BR-004 | "I" opens POS526 for POS receipt detail |
| BR-005 | "S" opens STC638 for seminar stock inquiry |
| BR-006 | Cmd 03 opens member search helper |

---

## 6. Error Messages

| Message | Trigger |
|---------|---------|
| Membership# invalid ! | Member number not found |

---

## 7. External Dependencies

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check |
| MKT605 | Member search helper |
| POS526 | POS receipt inquiry |
| STC638 | Seminar stock inquiry |
| Seminar Requisition Header logical 2 (STCSRHL2) | Requisitions by member |
| Seminar Requisition Detail (STCSRD) | SKU line items |
| Member Master (MKTCIR) | Member name and type |
| Inventory Master (INVMST) | SKU description and model |
| POS Sales Header logical (POSHDRL1) | POS receipt data |
| Store/Location Reference (TBLSTR) | Location name |
| AR Cashier (ARCSHR) | Cashier name for POS |

---

## 8. Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Read-only module | No changes can be made here. |
| Receipt may be absent | "I" on a row without a receipt number will find no POS data. |

---

*End of Functional Specification — STC642 Teacher Past Textbook Purchase*
