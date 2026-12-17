# SPM115 Complete Functional Specification
## Cheque Pending For EOD Process Enquiry

**Program:** SPM115 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S159  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Cheque Pending For EOD Process Enquiry (SPM115) is a read-only enquiry displaying all cheque refund records currently queued for end-of-day (EOD) batch processing. Called directly (no CLP, no authentication), the program provides school administrators with pre-EOD visibility into the cheque processing queue. This module is duplicated at S183.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Cheque Pending For EOD Process Enquiry |
| Primary Program | SPM115 |
| Controller CLP | None (direct call) |
| S No | S159 |
| Duplicated At | S183 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No (this is the primary) |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM115 | RPG OPM | Main enquiry -- reads EOD-pending SPMCHQ records |
| SPM115FM | DDS DSPF | Display file (WORKSTN) |
| SPMCHQ | DDS PF | Cheque Refund Record |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |

---

## 4. Authentication and Security

No authentication. Called directly from menu.

---

## 5. User Interface

Subfile displaying EOD-pending cheque refund records:
- Cheque number
- Student number
- Amount
- Request date
- Status

| Key | Action |
|---|---|
| Roll Up/Down | Scroll |
| F3/F12 | Exit |

---

## 6. Process Flow

```
Entry: User selects "Cheque Pending For EOD Process Enquiry"
  |
  v
SPM115 called directly
Chain MENUCTL key=1 for header
Read SPMCHQ where status = EOD-pending
  |-- None --> Message; F3 to exit
  |-- Found --> Display subfile
User reviews; exits
```

---

## 7. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Only EOD-pending cheque records displayed |
| BR-002 | Read-only enquiry |
| BR-003 | No authentication; IBM i menu authority |
| BR-004 | No data modification possible |
| BR-005 | Screen header from MENUCTL |

---

## 8. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
