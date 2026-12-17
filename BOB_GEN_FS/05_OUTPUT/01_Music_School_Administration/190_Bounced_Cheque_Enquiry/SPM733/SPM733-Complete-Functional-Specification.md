# SPM733 Complete Functional Specification
## Bounced Cheque Enquiry

**Program:** SPM733CL / SPM733  
**Domain:** Refund and Payment Management  
**Module S No:** S190  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Bounced Cheque Enquiry (SPM733) provides visibility into cheque payment records returned by the bank. Used in conjunction with S131 (Update Bounced Cheque) which performs the actual payment reversal. SGM580 authentication required.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Bounced Cheque Enquiry |
| Primary Program | SPM733 |
| Controller CLP | SPM733CL |
| S No | S190 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Displays cheque payment records returned by the bank |
| BR-002 | SGM580 auth: SCH, level 1 |
| BR-003 | Shows bank return reason code per bounced record |
| BR-004 | Provides context for the reversal process handled by S131 |
| BR-005 | Read-only enquiry |

---

## 4. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPMPYH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
