# SPM704 Complete Functional Specification
## School Payment Receipt Enquiry

**Program:** SPM704CL / SPM704  
**Domain:** Refund and Payment Management  
**Module S No:** S189  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The School Payment Receipt Enquiry (SPM704) allows authorised school users to query school payment receipt records. The program uses SGM580 authentication. Per batch 6 source notes, SGM704 (possibly related to this module) uses special authority logic via SCHPAL key 'SGM704A' and SCHUALL1 for cutoff-date override — verify if this applies to SPM704.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | School Payment Receipt Enquiry |
| Primary Program | SPM704 |
| Controller CLP | SPM704CL |
| S No | S189 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Displays school payment receipt records |
| BR-002 | SGM580 auth: SCH, level 1 |
| BR-003 | SCHPAL key 'SGM704A' may apply for cutoff-date override (verify) |
| BR-004 | Filter by receipt reference or student number |
| BR-005 | Read-only enquiry |

---

## 4. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPMPYH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
