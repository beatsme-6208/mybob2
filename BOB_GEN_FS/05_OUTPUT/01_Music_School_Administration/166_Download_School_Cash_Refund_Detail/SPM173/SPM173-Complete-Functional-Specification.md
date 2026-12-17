# SPM173 Complete Functional Specification
## Download School Cash Refund Detail

**Program:** SPM173CL / SPM173  
**Domain:** Refund and Payment Management  
**Module S No:** S166  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Download School Cash Refund Detail (SPM173) exports cash refund records for a specific school to a flat file or IFS output for external use. The CL controller authenticates via SGM580 and passes school and date range parameters to the main RPG program.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Download School Cash Refund Detail |
| Primary Program | SPM173 |
| Controller CLP | SPM173CL |
| S No | S166 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM173CL | CLP | Controller -- auth via SGM580; school and date range params |
| SPM173 | RPG OPM | Main download/extract program |
| SPMCSH | DDS PF | Cash Refund Record |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Extract scoped to specified school (MSCH) |
| BR-002 | SGM580 authentication required |
| BR-003 | Date range parameter limits the extract period |
| BR-004 | Output is flat file or IFS stream for external use |
| BR-005 | SPMCSH is the source file |
| BR-006 | Non-interactive (batch output mode) |

---

## 5. User Stories

| Story ID | Title |
|---|---|
| US-001 | Download Cash Refund Detail to File |
| US-002 | Exit Without Downloading |

---

## 6. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPMCSH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
