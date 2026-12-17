# SPM689C2 Business Rules Wiki
## Student AR Enquiry

**Program:** SPM689C2 (CLP) / SPM689 family  
**Domain:** Refund and Payment Management  
**Module S No:** S194  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Student AR Enquiry (SPM689C2) is a very simple CL program that invokes the SPM689 family (Student Accounts Receivable) with specific student parameters. The 'C2' suffix indicates this is the second calling variant of the SPM689 family.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None documented (passed-in parameters) |
| Access Control | IBM i menu authority; parameters pre-populated by calling context |

---

## 3. CL Structure

SPM689C2 is a very simple CLP:
1. Declares STNUM (8,0) — student number
2. Declares STTYP (1A) — student type
3. Calls SPM689CL with STNUM and STTYP parameters

---

## 4. Business Rules

### BR-001: Student AR View
SPM689C2 invokes the Student AR enquiry (SPM689CL) for a specific student number and type. AR (Accounts Receivable) covers outstanding balances, invoice history, and payment history for the student.

### BR-002: C2 Calling Variant
The C2 suffix indicates this is the second calling mode of the SPM689 family. The first variant (SPM689CL) may be called with different or additional parameters. SPM689C2 passes only STNUM and STTYP.

### BR-003: Parameters Define the View
The student number (STNUM) and type (STTYP) together identify the AR account to display. STTYP distinguishes between different student account types (e.g., regular student, corporate student).

### BR-004: Read-Only AR Enquiry
The SPM689 family in enquiry mode is read-only. No AR records are created or modified.

### BR-005: Pass-Through Pattern
SPM689C2 itself does no processing — it is purely a parameter-declaration and call wrapper. All business logic resides in SPM689CL and its called programs.

---

## 5. Data Files

| File | Role |
|---|---|
| (AR files accessed by SPM689CL) | Student accounts receivable |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 6. Source Download Status

None. All source files already staged locally.
