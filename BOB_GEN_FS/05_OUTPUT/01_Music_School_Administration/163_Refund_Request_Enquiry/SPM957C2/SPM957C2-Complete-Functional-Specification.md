# SPM957C2 Complete Functional Specification
## Refund Request Enquiry (All Types)

**Program:** SPM957C2 (variant entry point of SPM957 source)  
**Domain:** Refund and Payment Management  
**Module S No:** S163  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## Table of Contents

1. Executive Summary
2. Module Identity
3. Source Files Inventory
4. Authentication and Security
5. User Interface
6. Process Flow
7. Data Model
8. Business Rules
9. User Stories
10. Error Handling
11. Integration Points
12. Comparison with SPM957 (S155)
13. Modification History
14. Known Gaps and Risks
15. Appendix A: Dependency Matrix

---

## 1. Executive Summary

The Refund Request Enquiry (SPM957C2) is the second calling mode of the SPM957 program source. Where SPM957 (called from SPM957CL with REFTXN='G') displays only GIRO refunds for a specific student, SPM957C2 is a broader entry mode that displays refund requests across all types (GIRO, cheque, and cash).

The 'C2' suffix in OPM RPG nomenclature indicates this is a second compile/calling mode within the same source member. The CL that calls SPM957C2 passes different parameters (no REFTXN type restriction), causing the program to enter its broader display path.

**This is NOT a simple duplicate of S155.** It is a distinct entry point with different scope and functionality.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Refund Request Enquiry |
| Primary Program | SPM957C2 (second mode of SPM957) |
| Controller CLP | Separate CLP (not SPM957CL) |
| Green-Screen Title | (not confirmed from staged source) |
| S No | S163 |
| Is Duplicate | No (distinct from S155 SPM957) |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM957 | RPG OPM | Shared source; C2 mode invoked via different calling parameters |
| SPM957FM | DDS DSPF | Display file (shared with SPM957) |
| SPMRFH | DDS PF | GIRO Refund Header |
| SPMCHQ | DDS PF | Cheque Refund Record |
| SPMCSH | DDS PF | Cash Refund Record |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |

---

## 4. Authentication and Security

SGM580 authentication is assumed based on the standard SPM957 family pattern (SCH, level 1). The specific CLP for the C2 entry point should be verified to confirm the exact authentication call.

---

## 5. User Interface

### 5.1 Initial Screen
User may enter:
- Student number (optional filter)
- Date range (optional)

### 5.2 Results Subfile
Displays refund requests for all types:
- Refund type (GIRO / Cheque / Cash)
- Student number
- Amount
- Request date
- Status

### 5.3 Available Commands

| Key | Action |
|---|---|
| Enter | Submit filter / refresh |
| Roll Up/Down | Scroll results |
| F3/F12 | Exit |

---

## 6. Process Flow

```
Entry: User selects "Refund Request Enquiry" from menu
  |
  v
CLP (C2 entry) calls SGM580 auth (assumed)
CLP calls SPM957 without REFTXN type restriction
  |
  v
SPM957 detects C2 mode (no type filter)
Reads SPMRFH (GIRO) + SPMCHQ (Cheque) + SPMCSH (Cash)
  |
  v
Merged subfile displays all types
User reviews; exits
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 7. Data Model

| File | Role | Key Fields |
|---|---|---|
| SPMRFH | GIRO Refund Header | RFTTXN (PK), RFTSTID, RFTSTUS, RFTTYP='G' |
| SPMCHQ | Cheque Refund Record | CHQNUM (PK), CHQSTID, CHQSTUS |
| SPMCSH | Cash Refund Record | CSHREF (PK), CSHSTID, CSHSTUS |
| MENUCTL | Screen header | Key=1 singleton |
| MENUPRF | User profile | User ID |

---

## 8. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | All refund types shown: GIRO, cheque, cash |
| BR-002 | Broader visibility than SPM957 (which shows GIRO only) |
| BR-003 | Same underlying RPG source as SPM957; invoked via C2 calling mode |
| BR-004 | Student or school filter may apply depending on calling parameters |
| BR-005 | Read-only enquiry |
| BR-006 | SGM580 authentication assumed (standard pattern) |

---

## 9. User Stories

| Story ID | Title |
|---|---|
| US-001 | View All Refund Requests for a Student |
| US-002 | Distinguish Refund Types |
| US-003 | Exit |

---

## 10. Error Handling

| Condition | Response |
|---|---|
| No refund records | Informational message; F3 to exit |
| Authentication failure | CL exits |

---

## 11. Integration Points

| Program / File | Availability | Purpose |
|---|---|---|
| SGM580 | Available (BIBASSRC/SCSRC) | Authentication (assumed) |
| SPMRFH | Available (BIBASSRC/MMSRC) | GIRO refund records |
| SPMCHQ | Available (BIBASSRC/MMSRC) | Cheque refund records |
| SPMCSH | Available (BIBASSRC/MMSRC) | Cash refund records |
| MENUCTL | Available (BIBASSRC/CTLSRC) | Screen header |
| MENUPRF | Available (BIBASSRC/CTLSRC) | User profile |

---

## 12. Comparison with SPM957 (S155)

| Feature | SPM957 (S155) | SPM957C2 (S163) |
|---|---|---|
| Refund Type | GIRO only | All types (GIRO, Cheque, Cash) |
| Called Via | SPM957CL (REFTXN='G') | Separate CLP (no type restriction) |
| Primary Use | Student GIRO refund history | Full refund history across all types |
| Menu Name | GIRO Refund Enquiry By Student | Refund Request Enquiry |

---

## 13. Modification History

| Date | Author | Description |
|---|---|---|
| Original | TAYLH | Initial creation |

---

## 14. Known Gaps and Risks

| Item | Risk | Description |
|---|---|---|
| Exact C2 CLP not confirmed staged | Medium | Calling parameters need verification |
| Authentication pattern assumed | Low | May not use SGM580 |

---

## 15. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPMRFH | BIBASSRC/MMSRC | Available |
| SPMCHQ | BIBASSRC/MMSRC | Available |
| SPMCSH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
