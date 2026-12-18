# Business Rules Wiki — Teacher Past Textbook Purchase (STC642)

**Module:** Teacher Past Textbook Purchase  
**Program Group:** STC642CL → STC642  
**Menu Reference:** S No 374 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised Education (EDU) group users to view a teacher member's past textbook purchases — specifically the SKU items they have previously requisitioned through the seminar system. Users enter a membership number (or use the member search helper) to load a subfile of all SKU-level requisition detail records for that member. Users can drill into a POS (Point of Sale) receipt inquiry ("I") or view the associated seminar stock inquiry ("S") for each row. No data is modified.

| Program | Type | Purpose |
|---------|------|---------|
| STC642CL | CL Controller | Entry point; validates EDU user at minimum level C via GETUSR; launches STC642 |
| STC642 | RPG Enquiry | Subfile of past textbook purchases per member with drill-down options |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 374 | STC642CL |

---

## 3. Business Rules

### BR-001 — EDU User Authority Required
GETUSR checks EDU group at minimum level C.

### BR-002 — Membership Number Must Be Valid
The membership number must exist in the member master (MKTCIR). Error: *"Membership# invalid !"*

### BR-003 — Subfile Shows All SKU-Level Purchases for the Member
Each row shows: SKU number, SKU description, model, unit net price, requisition number, receipt number, store location, and destination type. The list is populated from the seminar requisition header and detail records linked to the member.

### BR-004 — "I" Selection Opens POS Receipt Inquiry
Entering "I" beside a row (that has a receipt number) opens POS526 to view the full POS receipt details.

### BR-005 — "S" Selection Opens Seminar Stock Inquiry
Entering "S" beside a row opens STC638 for the associated seminar, to view the seminar's requisition records.

### BR-006 — Member Search (Cmd 03)
Pressing Cmd 03 opens the member search helper (MKT605 in search mode). The returned member number reloads the list.

---

## 4. Screen Description

### Screen STC642 — Teacher Textbook Requisition Inquiry
*(green-screen title: 'Teacher Textbook Requisition Inquiry')*

**Header fields:** Membership Number (input), Membership Type (display), Member Name (display)

**Subfile columns:** Sel | SKU | Description | Model | Unit-Net-Price | Request# | Receipt# | Loc | Dest

**Commands:** Cmd 01 = End, Cmd 03 = Membership Search (MKT605), I = POS Inquiry, S = Seminar Detail, Roll Keys

---

## 5. Validation Rules

| Rule | Condition | Failure |
|------|-----------|---------|
| Authority check | EDU user level C | Module exits |
| Membership must exist | Membership Number | Error shown |
| Selection must be blank, I, or S | Sel column | Non-I/S values cleared |

---

## 6. Error Messages

| Message | When Shown |
|---------|-----------|
| Membership# invalid ! | Member number not found in member master |

---

## 7. External Interfaces

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check |
| MKT605 | Member search helper (Cmd 03) |
| POS526 | POS receipt inquiry (I selection) |
| STC638 | Seminar stock inquiry (S selection) |
| Seminar Requisition Header logical (STCSRHL2) | Lists requisitions by member |
| Seminar Requisition Detail (STCSRD) | SKU-level purchase details |
| Member Master (MKTCIR) | Member name and type |
| Inventory Master (INVMST) | SKU description and model |
| POS Sales Header logical (POSHDRL1) | POS receipt data |
| Store/Location Reference (TBLSTR) | Location name |
| Accounts Receivable Cashier (ARCSHR) | Cashier name for POS receipt |

---

## 8. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|------|-----------------------------|
| Read-only module | No data is modified. Changes to requisitions/purchases require dedicated maintenance modules. |
| POS receipt drill-down | "I" selection is only meaningful for rows that have a receipt number. For rows without a receipt, the POS inquiry will find no data. |
| Complex subfile logic | The subfile is populated by looping through two nested files (requisition header + requisition detail). This requires both files to be consistent. |

---

*End of Business Rules Wiki — STC642 Teacher Past Textbook Purchase*
