# SPM102 Business Rules Wiki
## Cheque Refund Enquiry By Student

**Program:** SPM102 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S161  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Cheque Refund Enquiry By Student (SPM102) is a read-only enquiry displaying all cheque refund records for a specific student number. This provides a student-centric view of the cheque refund history.

This module is duplicated at S185 and S196 in the menu structure.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Business Rules

### BR-001: Student Number as Search Key
User enters a student number; all cheque refund records for that student are retrieved and displayed.

### BR-002: Enquiry Only
Read-only; no data modification.

### BR-003: No Authentication
Called directly without CLP; IBM i menu authority.

### BR-004: All Statuses Shown
All cheque refund records regardless of status are displayed for the student.

### BR-005: Multiple Records Per Student
A student may have multiple cheque refund records. All are shown in the subfile.

### BR-006: Screen Header from MENUCTL
School name and date from MENUCTL chain key=1.

---

## 4. Data Files

| File | Role |
|---|---|
| SPMCHQ | Cheque Refund Record |
| MENUCTL | Screen Header Control |

---

## 5. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S160 | Cheque Refund Enquiry By Cheque# | Cheque number view |
| S159 | Cheque Pending EOD Process Enq | EOD queue view |
| S185 | Cheque Refund By Student (dup) | Duplicate menu entry |
| S196 | Cheque Refund By Student (dup2) | Second duplicate menu entry |

---

## 6. Source Download Status

None. All source files already staged locally.
