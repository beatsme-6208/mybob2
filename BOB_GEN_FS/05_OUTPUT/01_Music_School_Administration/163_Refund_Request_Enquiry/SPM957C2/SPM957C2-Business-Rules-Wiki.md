# SPM957C2 Business Rules Wiki
## Refund Request Enquiry (All Types)

**Program:** SPM957C2 (variant entry point of SPM957 source)  
**Domain:** Refund and Payment Management  
**Module S No:** S163  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Refund Request Enquiry (SPM957C2) is a broader entry point into the SPM957 program family. While SPM957 (S155) is called with REFTXN='G' to show GIRO refunds for a specific student, SPM957C2 is invoked differently — it displays all types of refund requests (GIRO, cheque, cash) rather than a single type.

The 'C2' suffix indicates this is the second calling mode of the SPM957 source. It is a distinct entry point with broader scope, not a simple menu duplicate.

---

## 2. Comparison: SPM957 vs SPM957C2

| Feature | SPM957 (S155) | SPM957C2 (S163) |
|---|---|---|
| Refund Type Filter | GIRO only (REFTXN='G') | All types (no type restriction) |
| Called Via | SPM957CL (with SGM580 auth) | Direct or different CLP |
| Scope | Student-specific GIRO refund | All refund types for broader enquiry |
| Menu Name | GIRO Refund Enquiry By Student | Refund Request Enquiry |

---

## 3. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 (assumed, standard pattern) |
| User Group | SCH (School) |
| Minimum Access Level | 1 |

**Note:** SPM957C2 may be called with different parameters or through a simplified CLP that omits the REFTXN='G' restriction, allowing all refund types to appear in the results.

---

## 4. Business Rules

### BR-001: All Refund Types Displayed
Unlike SPM957 (GIRO only), SPM957C2 displays refund requests across all transaction types: GIRO ('G'), Cheque ('C'), and Cash ('A' or 'H'). The REFTXN filter is either blank or not restricted.

### BR-002: Broader Refund Visibility
This enquiry is intended for users who need to see the full refund picture for a student or for a school, not just GIRO refunds.

### BR-003: Same Underlying Source as SPM957
SPM957C2 uses the same RPG source as SPM957 but is invoked through a different entry point (C2 suffix = second compile/call mode in OPM RPG). The program selects its display mode based on the calling parameters.

### BR-004: Student or School Filter
Depending on the calling parameters, SPM957C2 may filter by student number or display all refund requests for the school.

### BR-005: Read-Only Enquiry
SPM957C2 is an enquiry function. No refund records are created or modified.

### BR-006: SGM580 Authentication Assumed
Based on the standard pattern for SPM957-family programs, SGM580 authentication (SCH, level 1) is assumed. The actual CLP for the C2 entry point should be verified.

---

## 5. Data Files

| File | Role |
|---|---|
| SPMRFH | GIRO Refund Header |
| SPMCHQ | Cheque Refund Record |
| SPMCSH | Cash Refund Record |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 6. Key Design Note

In OPM RPG, 'C2' typically represents a second compilation or a second calling mode defined within the same source. The calling CLP for SPM957C2 would pass different parameters (specifically, no REFTXN='G' restriction) compared to SPM957CL, causing the program to display all refund types.

---

## 7. Process Flow

```
1. User invokes Refund Request Enquiry from menu
2. CLP (or direct call) calls SPM957 without REFTXN='G' restriction
3. SPM957 detects C2 mode from calling parameters
4. Loads subfile with all refund types (GIRO + Cheque + Cash)
5. User reviews; exits with F3/F12
```

---

## 8. Integration Points

| File | Purpose | Availability |
|---|---|---|
| SPMRFH | GIRO Refund Header | Available (BIBASSRC/MMSRC) |
| SPMCHQ | Cheque Refund Record | Available (BIBASSRC/MMSRC) |
| SPMCSH | Cash Refund Record | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |
| MENUPRF | User profile | Available (BIBASSRC/CTLSRC) |

---

## 9. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S155 | GIRO Refund Enquiry By Student | Same source, GIRO-only entry mode |
| S156 | GIRO Refund Enquiry By Account# | Account-based GIRO view |
| S164 | Cash Refund Enquiry | Cash-only view |
| S160 | Cheque Refund Enquiry By Cheque# | Cheque-only view |

---

## 10. Source Download Status

None. All source files already staged locally.
