# SPM115 Business Rules Wiki
## Cheque Pending For EOD Process Enquiry

**Program:** SPM115 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S159  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Cheque Pending For EOD Process Enquiry (SPM115) is a read-only enquiry program that displays cheque refund records currently pending end-of-day (EOD) batch processing. This allows school administrators to review which cheques are queued before the EOD run executes.

This module is duplicated at S183 in the menu structure.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Business Rules

### BR-001: Pending EOD Records Only
Only cheque refund records with an EOD-pending status are displayed. Processed, void, or cancelled records are excluded.

### BR-002: Enquiry Only
SPM115 is read-only. No cheque refund records are created or modified.

### BR-003: EOD Processing Context
The EOD (End-of-Day) batch run processes all pending cheque refund records. This enquiry provides visibility into the queue before the batch runs.

### BR-004: No Authentication
Called directly without CLP; access via IBM i menu authority.

### BR-005: Screen Header from MENUCTL
School name and date displayed from MENUCTL chain key=1.

---

## 4. Data Files

| File | Role |
|---|---|
| SPMCHQ | Cheque Refund Record (EOD-pending records) |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 5. Process Flow

```
1. SPM115 called directly from menu
2. Chain MENUCTL for screen header
3. Read SPMCHQ for EOD-pending records
4. Load subfile with pending cheques
5. User reviews; exits with F3/F12
```

---

## 6. Integration Points

| File | Purpose | Availability |
|---|---|---|
| SPMCHQ | Cheque Refund Record | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |
| MENUPRF | User profile | Available (BIBASSRC/CTLSRC) |

---

## 7. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S160 | Cheque Refund Enquiry By Cheque# | View by cheque number |
| S161 | Cheque Refund Enquiry By Student | View by student |
| S183 | Cheque Pending EOD Process Enq (dup) | Duplicate menu entry |

---

## 8. Source Download Status

None. All source files already staged locally.
