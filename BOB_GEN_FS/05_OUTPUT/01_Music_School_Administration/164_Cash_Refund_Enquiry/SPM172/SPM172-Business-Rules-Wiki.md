# SPM172 Business Rules Wiki
## Cash Refund Enquiry

**Program:** SPM172 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S164  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Cash Refund Enquiry (SPM172) is a read-only enquiry displaying cash refund records for students. Cash refunds occur when a student is owed money back and the refund is paid in cash rather than by cheque or GIRO transfer.

This module is duplicated at S195 in the menu structure.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Source Facts

| Item | Value |
|---|---|
| Source Files | SPM172.rpg, SPM172FM.dspf |
| Primary Data File | SPMCSH (Cash Refund Record) |

---

## 4. Business Rules

### BR-001: Cash Refund Records Only
SPM172 accesses SPMCSH (Cash Refund Record), which stores cash refund transactions. GIRO and cheque refunds are handled by separate enquiry programs.

### BR-002: Enquiry Only
Read-only; no data modification.

### BR-003: No Authentication
Called directly without CLP; IBM i menu authority.

### BR-004: Student Filter
The user enters a student number to filter the display. All cash refund records for that student are shown.

### BR-005: Status Visibility
All cash refund statuses are shown regardless of processing state, providing full visibility.

### BR-006: Screen Header from MENUCTL
School name and date from MENUCTL chain key=1.

---

## 5. Data Files

| File | Role |
|---|---|
| SPM172FM | WORKSTN display file |
| SPMCSH | Cash Refund Record |
| MENUCTL | Screen Header Control |

---

## 6. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S165 | Cash Refund List With Selected Reason | Filtered batch report of cash refunds |
| S166 | Download School Cash Refund Detail | Export of cash refund data |
| S195 | Cash Refund Enquiry (dup) | Duplicate menu entry |

---

## 7. Source Download Status

None. All source files already staged locally.
