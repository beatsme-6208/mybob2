# Functional Specification — Teacher Textbook Req Approval Report (STC647)

**Module:** Teacher Textbook Req Approval Report  
**Program Group:** STC647 (no CL controller — called directly)  
**Menu Reference:** S No 375 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0 | **Generated:** December 2026  
**AS/400 Files Downloaded:** None | **Prepared By:** Bob (AI-assisted reverse engineering)

---

## 1. Module Overview

**Teacher Textbook Req Approval Report** (STC647) is a print prompt module. The user enters a seminar number in Pending status, reviews the seminar's course, trainer, and location, optionally drills into the stock inquiry, then presses Cmd 07 to generate the approval report via STC648. No CL controller; no programmatic authority check.

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 375 | STC647 (no CL) |

---

## 3. User Interface

### Screen STC647 — Printing Of Teacher Purchase Approval Rpt
*(green-screen title: 'Printing Of Teacher Purchase Approval Rpt')*

| Field | Type | Description |
|-------|------|-------------|
| Seminar Number | Input | Enter known or use Cmd 03 |
| Course Number + Name | Display | Resolved from course table |
| Trainer Number + Name | Display | Resolved from teacher master |
| Location Number + Name | Display | Resolved from location reference |

**Commands:** Cmd 01 = Return, Cmd 03 = Seminar Search (STC630, Pending filter), Cmd 05 = Seminar Detail (STC638), Cmd 07 = Print (STC648)

---

## 4. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 375]) --> B[STC647\nNo CL / No Auth Check]
    B --> C[STC647 Screen\nPrinting Of Teacher Purchase Approval Rpt]
    C -->|Cmd 03| D[STC630\nSeminar Search P status]
    D -->|Selected| C
    C -->|Cmd 05| E[STC638\nSeminar Stock Inquiry]
    E -->|Return| C
    C -->|Cmd 07 Valid| F[STC648\nGenerate Approval Report]
    F --> C
    C -->|Cmd 01| G([Exit])
```

*Diagram placeholder: diagrams\fig2_STC647_ScreenFlow.jpg*

---

## 5. Business Rules

| Rule ID | Description |
|---------|-------------|
| BR-001 | No authority check — menu security only |
| BR-002 | Seminar must be in Pending (P) status |
| BR-003 | Seminar course/trainer/location resolved and shown |
| BR-004 | Cmd 05 opens STC638 for requisition review |
| BR-005 | Cmd 07 calls STC648 to print the report |

---

## 6. Error Messages

| Message | Trigger |
|---------|---------|
| Invalid Seminar Number ! | Seminar not found |
| Seminar is not in pending status ! | Status is not P |

---

## 7. External Dependencies

| Program or File | Purpose |
|-----------------|---------|
| STC630 | Seminar search (Pending filter) |
| STC638 | Seminar stock inquiry drill-down |
| STC648 | Report generation |
| Seminar Master (STCSEM) | Seminar header data |
| Course Code Table (SGMCCT) | Course name |
| Teacher Master (STCMST) | Trainer name |
| Location Reference (TBLSTR) | Location name |

---

## 8. Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| No authority check | No programmatic access control. Business should add one. |
| No CL controller | No wrapping CL for error handling. |
| Pending status only | Business should document what transitions a seminar to Pending. |

---

*End of Functional Specification — STC647 Teacher Textbook Req Approval Report*
