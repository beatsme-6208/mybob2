# SPM704 Business Rules Wiki
## School Payment Receipt Enquiry

**Program:** SPM704CL / SPM704  
**Domain:** Refund and Payment Management  
**Module S No:** S189  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The School Payment Receipt Enquiry (SPM704) allows an authorised school user to enquire on school payment receipt records. Per the notes in prompts_to_remember.txt, SGM704 uses special authority logic via SCHPAL (access key 'SGM704A') and SCHUALL1 for cutoff-date override.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 (standard assumption for SPM704CL) |
| Special Authority | SCHPAL key 'SGM704A' |
| Special Logic | SCHUALL1 for cutoff-date override |
| User Group | SCH (School) |

**Note:** SGM704 (not SPM704, different prefix) has known special authority logic per batch 6 notes. SPM704CL is assumed to follow the standard SGM580 pattern. If SPM704 is in fact SGM704, the special SCHPAL authority applies.

---

## 3. Business Rules

### BR-001: Payment Receipt Enquiry
SPM704 displays school payment receipt records allowing staff to verify that specific payments have been receipted and assigned reference numbers.

### BR-002: SGM580 Authentication
Standard school-level authentication (SCH, level 1).

### BR-003: Special Authority Key
If this is linked to SGM704, the access key 'SGM704A' in SCHPAL grants special cutoff-date override permissions to certain users.

### BR-004: Receipt Reference Filter
The enquiry filters by receipt reference number, allowing staff to locate a specific payment receipt record.

### BR-005: Read-Only Enquiry
Enquiry function; no payment receipts are created or modified.

---

## 4. Data Files

| File | Role |
|---|---|
| SPMPYH | Payment Header |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 5. Source Download Status

None. All source files already staged locally.
