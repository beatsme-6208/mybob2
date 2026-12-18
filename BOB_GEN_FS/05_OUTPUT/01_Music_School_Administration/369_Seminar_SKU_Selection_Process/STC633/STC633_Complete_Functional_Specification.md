# Functional Specification — Seminar Stock Requisition (STC633)

**Module:** Seminar Stock Requisition  
**Program Group:** STC633CL → STC633  
**Menu Reference:** S No 369 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Seminars  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)  
**Prepared By:** Bob (AI-assisted reverse engineering)  

---

## 1. Module Overview

The **Seminar Stock Requisition** module (STC633) allows authorised Education (EDU) group users to initiate a textbook/stock requisition for a seminar. The seminar must already be in Work status and have teacher assignments. The user enters a purchase expiry date, and upon acceptance (Cmd 07), the downstream STC634CL program is called to create the actual requisition records.

**Note:** The detail screen (SCRN2) reuses the same DDS format record as STC628, displayed with screen ID 'STC628-2'. This is a shared layout between the seminar creation and requisition modules.

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 369 | STC633CL |

---

## 3. User Interface Description

### Screen STC633-1 — Seminar Stock Requisition (Entry)
*(green-screen title: 'Seminar Stock Requisition')*

| Field | Type | Description |
|-------|------|-------------|
| Seminar Number | Input | Enter known number or Cmd 03 to search |
| Description | Display | Auto-populated from seminar master |
| Purchase Expiry Date | Input | DD/MM/YYYY; mandatory; must be a future date |

**Commands:** Cmd 01 = Return, Cmd 03 = Seminar Search, Cmd 07 = Accept

### Screen STC628-2 (shared) — Seminar Detail
*(screen ID shown as 'STC628-2')*

Shows full seminar detail: Description, Requestor, Speaker, Location, Course, Start/End Dates, Created/Updated By.  
**Commands:** Cmd 01 = Return, Cmd 03 = Store Search, Cmd 04 = Requestor Srch, Cmd 05 = Speaker Srch, Cmd 06 = Course Srch, Cmd 07 = Accept

---

## 4. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 369]) --> B[STC633CL\nGETUSR EDU/C]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC633-1\nSeminar Stock Requisition]
    C -->|Cmd 03| D[STC630\nSeminar Search]
    D -->|Selected| C
    C -->|Valid seminar + assignments + date| E[STC634CL\nCreate Requisition]
    E --> F([Exit])
    C -->|Cmd 01| G([Exit])
```

*Diagram placeholder: diagrams\fig2_STC633_ScreenFlow.jpg*

---

## 5. Business Rules Summary

| Rule ID | Description | Impact if Violated |
|---------|-------------|-------------------|
| BR-001 | GETUSR — EDU group, level C | Module exits |
| BR-002 | Seminar must exist and be in Work status | Error shown |
| BR-003 | Seminar must have teacher assignments | Error shown |
| BR-004 | Purchase Expiry Date must be entered | Error shown |
| BR-005 | Date must be valid | Error shown |
| BR-006 | Date must be in the future | Error shown |
| BR-007 | Cmd 07 calls STC634CL to create requisition | Requisition created |

---

## 6. Error Messages

| Message | Trigger |
|---------|---------|
| The Seminar number can not be zero. | Seminar number is zero |
| The requested record is not available. | Seminar not found |
| The Seminar must be Work Status ! | Seminar not in Work status |
| Please assign Teacher to the seminar first ! | No assignments exist |
| Purchase Expiry Date must be entered ! | Expiry date is zero |
| Invalid Purchase Expiry Date entered ! | Invalid calendar date |
| Purchase Expiry Date must be greater than current date ! | Date is not future |

---

## 7. External Program and File Dependencies

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check — EDU group, level C |
| STC630 | Seminar search helper |
| STC634CL | Stock requisition creator — called on Cmd 07 |
| IDATE | Date validity check |
| DATCHG | Date format conversion |
| DAT505 | Date century extraction |
| Seminar Master (STCSEM) | Validates seminar |
| Seminar Session Assignments (STCSES) | Checks for assignments |
| Education User Master (EDUUSR) | EDU user number lookup |

---

## 8. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|------|-----------------------------|
| Shared screen format | SCRN2 is shared with STC628. Changes to STC628FM.DSPF affect both modules. |
| Work-status dependency | Seminar must be in Work status. Full lifecycle needed. |
| Sequential prerequisite | Teachers must be assigned (STC631) before requisition (STC633) can be created. |

---

*End of Functional Specification — STC633 Seminar Stock Requisition*
