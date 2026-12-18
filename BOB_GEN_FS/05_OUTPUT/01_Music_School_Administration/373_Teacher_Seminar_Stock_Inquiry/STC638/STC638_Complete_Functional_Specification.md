# Functional Specification — Teacher Seminar Stock Inquiry (STC638)

**Module:** Teacher Seminar Stock Inquiry  
**Program Group:** STC638CL → STC638  
**Menu Reference:** S No 373 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Textbook Requisitions  
**Document Version:** 1.0 | **Generated:** December 2026  
**AS/400 Files Downloaded:** None | **Prepared By:** Bob (AI-assisted reverse engineering)

---

## 1. Module Overview

**Teacher Seminar Stock Inquiry** (STC638) displays all textbook requisition records associated with a seminar. It operates in two modes: standalone enquiry (from menu, flag='N') and inquiry-only (called from STC637/STC647, flag='Y'). In inquiry mode, only "I" for detail is available; in standalone mode, "X" for selection is also available.

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 373 | STC638CL |

Also called by: STC637 (Cmd 03), STC647 (Cmd 05)

---

## 3. User Interface

### Screen STC638 — Teacher Seminar Textbook Request Inquiry
*(green-screen title: 'Teacher Seminar Textbook Request Inquiry')*

**Header fields:** Seminar Number, Course (number + name), Requestor (number + name), Trainer (number + name), Location (number + name)

**Subfile columns:** Sel | Member# | Name | Type | Start Date | Expiry Date | Request# | Status

**Commands:** Cmd 01 = End, Cmd 03 = Seminar Search (not in inquiry mode), I = Detail (STC639), X = Select (not in inquiry mode)

---

## 4. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 373]) --> B[STC638CL\nGETUSR EDU/C]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC638\nSeminar Stock Inquiry]
    C -->|Cmd 03\nnot inquiry mode| D[STC630\nSeminar Search]
    D -->|Selected| C
    C -->|I selection| E[STC639\nRequisition Detail]
    E -->|Return| C
    C -->|X selection\nnot inquiry mode| F[Return to Caller]
    C -->|Cmd 01| G([Exit])
```

*Diagram placeholder: diagrams\fig2_STC638_ScreenFlow.jpg*

---

## 5. Business Rules

| Rule ID | Description |
|---------|-------------|
| BR-001 | GETUSR EDU/C authority check |
| BR-002 | Seminar must be valid |
| BR-003 | Subfile shows all requisitions per member |
| BR-004 | "I" opens STC639 for detail |
| BR-005 | "X" returns record (selection mode only) |
| BR-006 | Inquiry mode suppresses "X" and Cmd 03 |
| BR-007 | Cmd 03 opens seminar search (non-inquiry mode) |

---

## 6. Error Messages

| Message | Trigger |
|---------|---------|
| Serminar# is not valid. | Seminar not found (note: "Serminar" is a verbatim source typo) |

---

## 7. External Dependencies

| Program or File | Purpose |
|-----------------|---------|
| GETUSR | Authority check |
| STC630 | Seminar search (non-inquiry mode) |
| STC639 | Requisition detail inquiry |
| Seminar Master (STCSEM) | Header data |
| Seminar Requisition logical (STCSRHL1) | Subfile rows by seminar |
| Member Master (MKTCIR) | Member names |
| Course Code Table (SGMCCT) | Course name |
| Location Reference (TBLSTR) | Location name |
| Teacher Master (STCMST) | Requestor and trainer names |

---

## 8. Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Typo in error message | "Serminar# is not valid." is a verbatim source typo. |
| Dual-mode design | Inquiry vs selection mode controlled by calling flag. Changes affect all callers. |

---

*End of Functional Specification — STC638 Teacher Seminar Stock Inquiry*
