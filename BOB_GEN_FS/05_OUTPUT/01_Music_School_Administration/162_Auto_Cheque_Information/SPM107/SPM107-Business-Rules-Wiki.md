# SPM107 Business Rules Wiki
## Auto-Cheque Information

**Program:** SPM107 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S162  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Auto-Cheque Information enquiry (SPM107) provides a read-only view of auto-cheque records — the system-generated batch cheques produced by the auto-cheque processing function (SPM074/SPM088). Users can review auto-cheque batch details and status.

This module is duplicated at S186 in the menu structure.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Business Rules

### BR-001: Auto-Cheque Records Only
SPM107 displays records from the auto-cheque register (SPMCHQ or related auto-cheque file), which are populated by the auto-cheque batch generation programs (SPM074, SPM088).

### BR-002: Enquiry Only
Read-only; no data modification.

### BR-003: No Authentication
Called directly without CLP; IBM i menu authority.

### BR-004: Batch and Cheque Range Information
The auto-cheque enquiry shows batch-level information: first cheque number, last cheque number, batch date, and status.

### BR-005: Status Tracking
Auto-cheque records progress through statuses (generated, printed, issued, void). SPM107 shows the current status for each auto-cheque batch or individual cheque.

### BR-006: Screen Header from MENUCTL
School name and date from MENUCTL chain key=1.

---

## 4. Data Files

| File | Role |
|---|---|
| SPMCHQ | Cheque Refund Record (auto-cheque records) |
| MENUCTL | Screen Header Control |

---

## 5. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S178 | Produce Auto-Cheque Register and Listing | Generates the auto-cheque register |
| S179 | Print School Auto-Cheque | Prints the actual auto-cheques |
| S180 | Update Cheque Refund Sent Date | Updates dispatch date |
| S186 | Auto-Cheque Information (dup) | Duplicate menu entry |

---

## 6. Source Download Status

None. All source files already staged locally.
