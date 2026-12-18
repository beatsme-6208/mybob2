# Functional Specification — Teacher Seminar Master Inquiry (STC637)

**Module:** Teacher Seminar Master Inquiry  
**Program Group:** STC637CL → STC637  
**Menu Reference:** S No 372 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Seminars  
**Document Version:** 1.0 | **Generated:** December 2026  
**AS/400 Files Downloaded:** None | **Prepared By:** Bob (AI-assisted reverse engineering)

---

## 1. Module Overview

**Teacher Seminar Master Inquiry** is a read-only view of the seminar master. Users can enter or search for a seminar number and view all its attributes on the detail screen. From the detail screen, a Cmd 03 drill-down opens STC638 to view the associated textbook requisition records. No data is modified.

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 372 | STC637CL |

---

## 3. User Interface

### Screen STC637 — Teacher Seminar Inquiry (Entry)
*(green-screen title: 'Teacher Seminar Inquiry')*

| Field | Type | Description |
|-------|------|-------------|
| Seminar Number | Input | Enter known or use Cmd 03 |
| Description | Display | Auto-populated |

**Commands:** Cmd 01 = Return, Cmd 03 = Seminar Search, Cmd 07 = Accept (open detail)

### Screen STC637-2 — Teacher Seminar Master (Detail)
*(green-screen title: 'Teacher Seminar Master')*

All fields display-only: Description, Requestor + Name, Speaker + Name, Location + Name, Course + Name, Start Date, End Date, Created By, Updated By.

**Commands:** Cmd 01 = Return to entry, Cmd 03 = Detail Inquiry (STC638)

---

## 4. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 372]) --> B[STC637CL\nGETUSR EDU/C]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC637\nSeminar Inquiry Entry]
    C -->|Cmd 03| D[STC630\nSeminar Search]
    D -->|Selected| C
    C -->|Cmd 07 Valid seminar| E[STC637-2\nSeminar Detail]
    E -->|Cmd 03| F[STC638\nSeminar Stock Inquiry]
    F -->|Return| E
    E -->|Cmd 01| C
    C -->|Cmd 01| G([Exit])
```

*Diagram placeholder: diagrams\fig2_STC637_ScreenFlow.jpg*

---

## 5. Business Rules

| Rule ID | Description |
|---------|-------------|
| BR-001 | GETUSR EDU/C authority check |
| BR-002 | Seminar must not be zero and must exist |
| BR-003 | Any seminar status is viewable |
| BR-004 | Detail view shows all seminar attributes (read-only) |
| BR-005 | Cmd 03 on detail opens STC638 for stock inquiry drill-down |

---

## 6. Error Messages

| Message | Trigger |
|---------|---------|
| The Seminar number can not be zero. | Zero seminar number |
| The requested record is not available. | Seminar not found |

---

## 7. External Dependencies

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check |
| STC630 | Seminar search |
| STC638 | Stock inquiry drill-down |
| Seminar Master (STCSEM) | Read-only source |
| Teacher Master (STCMST) | Requestor/speaker names |
| Location Reference (TBLSTR) | Location name |
| Course Code Table (SGMCCT) | Course name |

---

## 8. Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Read-only | Maintenance via STC628. |
| Any status viewable | No status restriction for inquiry. |

---

*End of Functional Specification — STC637 Teacher Seminar Master Inquiry*
