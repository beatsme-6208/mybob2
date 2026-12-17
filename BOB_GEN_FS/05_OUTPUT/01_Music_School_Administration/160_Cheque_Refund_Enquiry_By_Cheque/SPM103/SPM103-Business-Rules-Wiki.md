# SPM103 Business Rules Wiki
## Cheque Refund Enquiry By Cheque Number

**Program:** SPM103 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S160  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Cheque Refund Enquiry By Cheque Number (SPM103) is a read-only enquiry program that allows users to retrieve cheque refund records by their cheque number. This is useful for locating a specific cheque record when only the physical cheque number is known.

This module is duplicated at S184 and S197 in the menu structure.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Business Rules

### BR-001: Cheque Number as Search Key
The user enters a cheque number; the program reads SPMCHQ keyed by cheque number to retrieve the matching refund record.

### BR-002: Enquiry Only
Read-only; no data modification.

### BR-003: No Authentication
Called directly without CLP; access via IBM i menu authority.

### BR-004: One Record Per Cheque Number
Each cheque number uniquely identifies a single cheque refund record. The result is typically a single-record display rather than a multi-record subfile.

### BR-005: All Statuses Visible
The enquiry shows the cheque record regardless of status (pending, issued, void, cancelled, processed) to provide full visibility for investigation.

### BR-006: Screen Header from MENUCTL
School name and date from MENUCTL.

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
| S159 | Cheque Pending EOD Process Enq | EOD queue view |
| S161 | Cheque Refund Enquiry By Student | Student-level view |
| S184 | Cheque Refund By Cheque# (dup) | Duplicate menu entry |
| S197 | Cheque Refund By Cheque# (dup2) | Second duplicate menu entry |

---

## 6. Source Download Status

None. All source files already staged locally.
