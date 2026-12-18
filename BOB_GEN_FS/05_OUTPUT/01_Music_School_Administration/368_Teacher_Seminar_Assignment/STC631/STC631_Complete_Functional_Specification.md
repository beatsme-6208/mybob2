# Functional Specification — Teacher Seminar Assignment (STC631)

**Module:** Teacher Seminar Assignment  
**Program Group:** STC631CL → STC631  
**Menu Reference:** S No 368 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Seminars  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)  
**Prepared By:** Bob (AI-assisted reverse engineering)  

---

## 1. Module Overview

The **Teacher Seminar Assignment** module allows authorised Education (EDU) group users to assign YMS member teachers to a seminar. Users load a seminar (which must be in Work status), then manage the assignment list by adding members via a search helper, marking unwanted assignments for deletion, and saving changes via Cmd 07. The module validates that assigned members are of an appropriate teacher type (YMT or TEA).

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 368 | STC631CL |

---

## 3. User Interface Description

### Screen STC631-1 — Seminar Teacher Assignment (Entry)
*(green-screen title: 'Seminar Teacher Assignment')*

| Field | Type | Description |
|-------|------|-------------|
| Seminar Number | Input | Enter known number or use Cmd 03 to search |
| Description | Display | Auto-populated after valid seminar loaded |

**Commands:** Cmd 01 = Return, Cmd 03 = Seminar Search, Cmd 05 = Print List, Cmd 07 = Accept

---

### Screen STC631-2 — Seminar Teacher Assignment (List)
*(green-screen title: 'Seminar Teacher Aasignment')*

| Field | Type | Description |
|-------|------|-------------|
| Seminar Number | Display | Loaded seminar number |
| Description | Display | Seminar description |
| Sel | Input | 'D' = delete; Blank = no action |
| Member Number | Input | Teacher member number |
| Member Name | Display | Resolved from member master |
| Member Type | Display | Type code (YMT, TEA, or error text if invalid) |

**Commands:** Cmd 01 = End, Cmd 03 = Member Search, Cmd 07 = Accept, 'D' = Delete, Roll Keys

---

## 4. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 368]) --> B[STC631CL\nGETUSR EDU/C]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC631-1\nSeminar Teacher Assignment]
    C -->|Cmd 03| D[STC630\nSeminar Search]
    D -->|Selected| C
    C -->|Cmd 05| E[STC632CL\nPrint List]
    C -->|Valid seminar loaded| F[STC631-2\nAssignment List]
    F -->|Cmd 03| G[MKT605\nMember Search]
    G -->|Member added| F
    F -->|Cmd 07 Valid| H[Save Assignments\nReturn to STC631-1]
    F -->|Cmd 07 Invalid type| I[Show Error\nRemain on STC631-2]
    F -->|Cmd 01| C
    C -->|Cmd 01| J([Exit])
```

*Diagram placeholder: diagrams\fig2_STC631_ScreenFlow.jpg*

---

## 5. Business Rules Summary

| Rule ID | Description | Impact if Violated |
|---------|-------------|-------------------|
| BR-001 | GETUSR — EDU group, level C | Module exits |
| BR-002 | Seminar number must exist | Error shown |
| BR-003 | Seminar must be Work status | Error shown |
| BR-004 | Assignment list shows all current assignments | Empty if no assignments |
| BR-005 | Member type must be YMT or TEA | Error text in name field; Cmd 07 blocked |
| BR-006 | Cmd 03 on assignment screen opens member search | New row added on selection |
| BR-007 | "D" marks row for deletion | Deleted on Cmd 07 |
| BR-008 | Cmd 07 saves valid additions/deletions | Returns to entry screen |
| BR-009 | Cmd 05 prints assignment list | Print job submitted |

---

## 6. Error Messages

| Message | Trigger |
|---------|---------|
| The seminar number is not valid. | Seminar number not found |
| The seminar is not in WORK staus. | Seminar not in Work status (note: "staus" is a verbatim source typo) |
| * Deleted * | Row marked with "D" |
| * Invalid Menber* | Member number not found (note: "Menber" is a verbatim source typo) |
| * Invalid Type  * | Member type is not YMT or TEA |

---

## 7. External Program and File Dependencies

| Program or File | Type | Purpose |
|-----------------|------|---------|
| GETUSR | Called program | Authority check — EDU group, level C |
| STC630 | Called program | Seminar search helper |
| MKT605 | Called program | Member search helper (search mode) |
| STC632CL | Called program | Print seminar assignment list |
| Seminar Session Records (STCSES) | File (update) | Stores member assignments per seminar |
| Seminar Master (STCSEM) | File | Validates seminar number and status |
| Member Master (MKTCIR) | File | Validates member number; provides name and type |
| Menu Control | File | School/centre code and screen heading |

---

## 8. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Stories |
|------|-----------------------------|-----------------|
| Work-status dependency | Only Work-status seminars can be assigned. Full lifecycle needed. | US-002, US-006 |
| Member type restriction | Only YMT and TEA allowed. Business should confirm scope. | US-003, US-004 |
| Typos in error messages | "WORK staus" and "Invalid Menber" are displayed verbatim to users. | US-002, US-004 |

---

## 9. Considerations for Modernisation

1. Fix the typos in error messages.
2. Implement a full seminar lifecycle.
3. Add confirmation before deleting assignments.
4. Extend member type support if needed.

---

*End of Functional Specification — STC631 Teacher Seminar Assignment*
