# SPM849 Business Rules Wiki
## Authorise Deposit Refund

**Program:** SPM849CL / SPM849  
**Domain:** Refund and Payment Management  
**Module S No:** S153  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The Authorise Deposit Refund function allows an authorised user to approve deposit refund requests that have been raised against student accounts. Unlike most other refund programs in this family, SPM849CL does NOT use SGM580 for authentication. Instead, it uses work files managed via MBRGET, ADDMBR, and ADDLFMBR patterns, then calls SPM849 directly.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no SGM580 call) |
| Auth Method | Work file member management (MBRGET / ADDMBR pattern) |
| Access Control | IBM i job-level security and menu authority |

**Note:** SPM849CL does not call SGM580. Access control relies on the IBM i menu structure and job profile. This is atypical compared to other SPM modules in the same domain.

---

## 3. CL Controller Pattern

SPM849CL uses a work file member pattern:

1. Calls MBRGET to obtain a unique work file member name
2. Calls ADDMBR to add the member to WRKPAY physical file
3. Calls ADDLFMBR to add the member to WRKPAYL1 logical view
4. Calls SPM849 (RPG) for interactive processing
5. After SPM849 returns, cleans up work file members (ZAPMBR or equivalent)

---

## 4. Business Rules

### BR-001: Work File Member Isolation
Each user session receives a unique member name in WRKPAY via MBRGET. This prevents concurrency conflicts when multiple users are authorising deposit refunds simultaneously.

### BR-002: Deposit Refund Scope
This function handles refunds of initial deposits (registration deposits, instrument deposits) collected from students. These are distinct from GIRO or cheque refunds managed by other programs.

### BR-003: No SGM580 Authentication
The CL controller does not invoke SGM580. Access security must be enforced by the calling menu's IBM i object authority. This is a known design difference from SPM935CL and SPM588CL.

### BR-004: Work File Cleanup
After SPM849 completes (normal exit or error), the CL must delete the work file members added in steps 2 and 3. Failure to do so would cause orphan members in WRKPAY.

### BR-005: Authorisation Status Update
On authorisation, the deposit refund record status is updated to 'A' (Authorised), enabling downstream processing.

### BR-006: Logical View Linkage
WRKPAYL1 (a logical view on WRKPAY) is added as a member alongside the physical file member. This allows the RPG program to access the work file data via the logical view for keyed reads.

### BR-007: Concurrent User Protection
The unique member name from MBRGET ensures that two users running SPM849CL simultaneously write to separate members, preventing data corruption.

---

## 5. Data Files

| File | Role |
|---|---|
| WRKPAY | Work Payment file (physical) |
| WRKPAYL1 | Work Payment logical view |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 6. Process Flow

```
1. MBRGET generates unique member name
2. ADDMBR adds member to WRKPAY
3. ADDLFMBR adds member to WRKPAYL1
4. SPM849 called for interactive authorisation screen
5. User reviews deposit refund details
6. User authorises: status updated to 'A'
7. Control returns to CL; work file members cleaned up
8. Return to menu
```

---

## 7. Error Conditions

| Condition | Handling |
|---|---|
| MBRGET failure | CL exits; no interactive program called |
| Record already authorised | SPM849 displays current status; prevents re-authorisation |
| User exits without authorising | Work files cleaned up; no status change |

---

## 8. Integration Points

| Program / File | Purpose | Availability |
|---|---|---|
| MBRGET | Work file member name generation | Library UNKNOWN (not confirmed in BIBASSRC) |
| ADDMBR | Add member to physical file | Library UNKNOWN |
| ADDLFMBR | Add member to logical file | Not standard BIBASSRC utility |
| WRKPAY | Work payment file | BIBASSRC/MMSRC |
| WRKPAYL1 | Logical view on WRKPAY | BIBASSRC/MMSRC |

---

## 9. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S152 | Authorise InterSchool Refund | Same authorisation domain; different refund type |
| S150 | CHQ/GIRO Refund Request Maintenance | General refund request creation |

---

## 10. Source Download Status

None. All source files already staged locally.
