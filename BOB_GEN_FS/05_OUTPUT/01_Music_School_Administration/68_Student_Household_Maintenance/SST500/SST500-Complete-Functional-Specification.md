# SST500 — Student/Household Maintenance: Complete Functional Specification

**Document Version:** 1.0  
**Standard:** v2 Business View  
**Module:** Student/Household Maintenance  
**Primary Program:** SST500  
**Generated:** 2026-12-16

---

## Section 1: Executive Summary

The Student/Household Maintenance module is the central data entry and maintenance screen for student and household records in the music school system. It manages a multi-page form covering student demographics, household information, and related attributes. The module enforces several access controls: an external membership system block (members with status 'I' or 'J' cannot be viewed or maintained), and a staff self-maintenance block (staff cannot maintain their own student record). The module supports both standalone access and integration with the class registration flow. Pages 2 and 4 were removed from active use in November 2022.

| Source File | Type | Purpose |
|---|---|---|
| SST500CL.clp | CL | Entry controller — authenticates user; passes control flags |
| SST500.rpg | RPG | Multi-page student/household maintenance screen |
| SST500FM.dspf | DDS | Display file — multi-page form |
| SST513.rpg | RPG | Referral screen (linked from SST500) |
| SST513FM.dspf | DDS | Display file — referral screen |

---

## Section 2: Program Overview

| Attribute | SST500CL | SST500 |
|---|---|---|
| Program Type | CL | RPG (OPM) |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | — | — |
| Last Modified | Apr 2026 | Apr 2026 |
| Author | — | — |
| Purpose | Authenticate user (SGM580, SCH min level 1); pass CTLFLG, ADDFLG, STD#, XMEM# | Multi-page student/household maintenance |
| Entry Parameters | CTLFLG (control flow flag), ADDFLG (add flag), STD# (student number), XMEM# (member number) | CTLFLG, ADDFLG, STD#, XMEM# |
| Files Accessed | — | SSTMST, SSTHHYL1, MKTCIDL1, ECMMBR, ECMLCK (update), SSTLCK (update), SYSEMP, GLCNTL, OPTIONS |
| External Calls | SGM580, SST500 | SST513 |

---

## Section 3: Functional Specification

### 3.1 CL Entry and Authentication (SST500CL)

| Field | Description |
|---|---|
| Function Name | Entry Controller |
| Trigger | Menu selection or class registration flow call |
| Processing | 1. Receives CTLFLG (control flow flag), ADDFLG (add flag), STD# (student number), and XMEM# (member number). 2. Calls SGM580 to authenticate the user (application SCH, minimum level 1, program name SST500). 3. If authentication passes, calls SST500 with the four parameters. |
| Programs Called | SGM580, SST500 |

### 3.2 Access Block — External Membership Status (SST500)

| Field | Description |
|---|---|
| Function Name | Membership Status Block |
| Trigger | Program entry — before displaying any screen page |
| Processing | Reads ECMMBR for the member record. If ECMMBR status is 'I' (inactive) or 'J' (blocked), the program refuses access — cannot view or maintain the record. Introduced July 2022. |
| Files Used | ECMMBR (read) |

### 3.3 Access Block — Staff Self-Maintenance (SST500)

| Field | Description |
|---|---|
| Function Name | Staff Self-Maintenance Block |
| Trigger | Program entry — user identity from SYSEMP checked against student record |
| Processing | Reads SYSEMP to identify the current user. If the student number being accessed belongs to the current staff member, access is refused — staff cannot maintain their own student record. Introduced April 2026. |
| Files Used | SYSEMP (read) |

### 3.4 Multi-Page Form Navigation (SST500)

| Field | Description |
|---|---|
| Function Name | Multi-Page Student/Household Data Entry |
| Trigger | Access passes all blocks |
| Processing | 1. Presents pages 1, 3, 5, and 6 sequentially (pages 2 and 4 removed November 2022). 2. Page 1: core student demographics (name, date of birth, gender, age validation from OPTIONS key 8220, company number from GLCNTL). 3. Page 3: household information (from SSTHHYL1 and MKTCIDL1). 4. Pages 5 and 6: additional student attributes. 5. Record locking: ECMLCK is updated on entry to prevent concurrent edits; SSTLCK provides student-level locking. 6. ADDFLG controls whether the program is in add mode (new student) or update mode. 7. CTLFLG indicates whether the program was called from the class registration flow. |
| Files Used | SSTMST (read/write), SSTHHYL1 (read), MKTCIDL1 (read), ECMLCK (update), SSTLCK (update), GLCNTL (read), OPTIONS (read) |

### 3.5 Referral Screen (SST513)

| Field | Description |
|---|---|
| Function Name | Referral Data Entry |
| Trigger | Called from SST500 when referral processing is required |
| Processing | SST513 displays a referral screen for the student. Data entered is linked to the student record. |
| Programs Called | SST513 |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Entry Controller | Authenticate user; route control | CTLFLG, ADDFLG, STD#, XMEM# | — | SGM580, SST500 |
| Access Guard | Block blocked members and self-maintenance | ECMMBR status, SYSEMP employee identity | Block or proceed | ECMMBR, SYSEMP |
| Multi-Page Form | Display and update student/household data | Student/household data, page navigation | SSTMST updated | SSTMST, SSTHHYL1, MKTCIDL1, ECMLCK, SSTLCK, GLCNTL, OPTIONS |
| Referral Screen | Capture referral data for student | Student number | Referral record | SST513 |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Caller passes CTLFLG ADDFLG STD# XMEM#] --> B[SST500CL: Authenticate via SGM580]
    B --> C{Authorised}
    C -- No --> Z[Exit to caller]
    C -- Yes --> D[SST500: Check ECMMBR status]
    D --> E{ECMMBR status I or J}
    E -- Yes --> Z
    E -- No --> F[Check staff self-maintenance via SYSEMP]
    F --> G{Staff accessing own record}
    G -- Yes --> Z
    G -- No --> H[Lock record via ECMLCK and SSTLCK]
    H --> I[Display Page 1 - Student Demographics]
    I --> J[Display Page 3 - Household Info]
    J --> K[Display Page 5 - Additional Attributes]
    K --> L[Display Page 6 - Additional Attributes]
    L --> M{Save or Cancel}
    M -- Save --> N[Update SSTMST]
    N --> O{Referral required}
    O -- Yes --> P[Call SST513 Referral Screen]
    P --> Z
    O -- No --> Z
    M -- Cancel --> Q[Release locks via ECMLCK and SSTLCK]
    Q --> Z
```

### Numbered Workflow

1. The caller passes CTLFLG, ADDFLG, STD#, and XMEM# to SST500CL.
2. SGM580 authenticates the user (application: SCH, minimum level 1). If rejected, the program exits.
3. ECMMBR is checked for the member: if status is 'I' or 'J', access is blocked and the program exits.
4. SYSEMP is read to verify the current user is not attempting to maintain their own student record. If matched, access is blocked.
5. ECMLCK and SSTLCK are updated to lock the record against concurrent edits.
6. The multi-page form is presented: pages 1, 3, 5, and 6 (pages 2 and 4 removed November 2022).
7. Page 1: student demographics. Age limit is read from OPTIONS key 8220. Company number is from GLCNTL.
8. Page 3: household data from SSTHHYL1 and marketing contact from MKTCIDL1.
9. Pages 5 and 6: additional student attributes.
10. On save: SSTMST is updated. If referral is required, SST513 is called.
11. On cancel: locks are released.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| SGM580 rejects user | Program exits — no screen shown |
| ECMMBR status = 'I' or 'J' | Access refused — cannot view or maintain |
| Current user's employee record matches student number | Access refused — staff self-maintenance blocked |
| ADDFLG = add mode | New student record created |
| ADDFLG = update mode | Existing student record updated |
| CTLFLG = class registration flow | Return to registration flow after save |
| Referral required | SST513 called after save |
| Cancel | Locks released; no updates made |
| Student age exceeds limit from OPTIONS key 8220 | Age validation fails (confirmed from source) |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| Record lock | Unlocked | Before entry | ECMLCK / SSTLCK locked on entry |
| Record lock | Locked | During edit | Released on save or cancel |
| Form mode | Add | ADDFLG = add | New record creation flow |
| Form mode | Update | ADDFLG = update | Existing record update flow |
| Page number | 1 | Entry | Pages 1 → 3 → 5 → 6 (sequential) |

---

## Section 8: Business Rules

| ID | Rule | Source Location |
|---|---|---|
| BR-001 | Only users authenticated to application SCH at minimum level 1 may access student maintenance. | SST500CL — SGM580 |
| BR-002 | Members with ECMMBR status 'I' (inactive) or 'J' (blocked) cannot be viewed or maintained — this prevents any screen display. Introduced July 2022. | SST500 — ECMMBR status check |
| BR-003 | Staff members cannot maintain their own student record — the system compares the current user's employee identity from SYSEMP against the student being accessed. Introduced April 2026. | SST500 — SYSEMP check |
| BR-004 | The student age limit for data entry is configured in system options (OPTIONS key 8220) rather than hard-coded. | SST500 — OPTIONS read |
| BR-005 | The company number assigned to new student records is retrieved from the general ledger control record (GLCNTL) rather than hard-coded. | SST500 — GLCNTL read |
| BR-006 | Pages 2 and 4 of the student maintenance form were removed from active use in November 2022. Only pages 1, 3, 5, and 6 are active. | SST500 — page navigation |
| BR-007 | Record locking via ECMLCK and SSTLCK prevents concurrent edits to the same student record. | SST500 — lock logic |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User authorisation | SGM580 returns rejection | Program exits |
| Membership status | ECMMBR status 'I' or 'J' | Access blocked |
| Staff self-maintenance | Current user = student's employee record | Access blocked |
| Student age | Age from date of birth exceeds limit in OPTIONS key 8220 | Validation error on Page 1 |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files |
|---|---|---|---|
| Student | Student enrolled in the music school | Student number, member number, name, date of birth, gender, status, company number | SSTMST |
| Household | Household grouping for a student | Member number, household name, address, contact | SSTHHYL1 |
| Marketing Contact | Marketing campaign linkage for the household | Contact ID, source code, campaign | MKTCIDL1 |
| External Member | Linked membership system record | Member number, status ('I'/'J' block) | ECMMBR |
| Employee | Current system user (staff member) | Employee ID, login ID | SYSEMP |
| Company | School company number | Company number, company name | GLCNTL |
| System Options | Configurable system parameters | Option key (8220 = age limit) | OPTIONS |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SSTMST | PF | Yes | Yes | Yes | No | Student master record — primary data file |
| SSTHHYL1 | LF | Yes | No | No | No | Household logical view |
| MKTCIDL1 | LF | Yes | No | No | No | Marketing contact logical view |
| ECMMBR | PF | Yes | No | No | No | External membership status check |
| ECMLCK | PF | No | No | Yes | No | Membership record lock |
| SSTLCK | PF | No | No | Yes | No | Student record lock |
| SYSEMP | PF | Yes | No | No | No | Employee / current user identity |
| GLCNTL | PF | Yes | No | No | No | General ledger control — company number |
| OPTIONS | PF | Yes | No | No | No | System options — age limit key 8220 |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Caller | SST500CL | CTLFLG, ADDFLG, STD#, XMEM# |
| 2 | SST500CL | SGM580 | Application (SCH), level (1), program (SST500) |
| 3 | SGM580 | SST500CL | Authorisation result |
| 4 | SST500CL | SST500 | CTLFLG, ADDFLG, STD#, XMEM# |
| 5 | ECMMBR | SST500 | Member status ('I'/'J' block) |
| 6 | SYSEMP | SST500 | Current user employee identity |
| 7 | OPTIONS | SST500 | Age limit (key 8220) |
| 8 | GLCNTL | SST500 | Company number |
| 9 | SSTMST | SST500 | Existing student data for update mode |
| 10 | SSTHHYL1 | SST500 | Household data for Page 3 |
| 11 | MKTCIDL1 | SST500 | Marketing contact data for Page 3 |
| 12 | ECMLCK / SSTLCK | SST500 | Record lock set on entry |
| 13 | SST500 | SSTMST | Updated student record on save |
| 14 | SST500 | SST513 | Student number for referral (if required) |

---

## Section 13: User Interface Analysis

### Multi-Page Form (SST500FM — green-screen title: 'STUDENT/HOUSEHOLD MAINTENANCE')

**Active Pages:**
| Page | Content |
|---|---|
| Page 1 | Student demographics: name, date of birth, gender, company, age validation |
| Page 3 | Household information: address, contact, marketing data |
| Page 5 | Additional student attributes |
| Page 6 | Additional student attributes |

**Removed Pages:**
| Page | Status |
|---|---|
| Page 2 | Removed November 2022 |
| Page 4 | Removed November 2022 |

**Function Keys:**
| Key | Function |
|---|---|
| F3 | Exit — cancel and release locks |
| F12 | Return to previous page |
| Enter | Save page and proceed to next |

---

## Section 14: Reports

No printer files or printed reports are produced by this module.

---

## Section 15: External Interfaces

**Program Calls:**
| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SST500CL | User authentication | Application (SCH), level (1), program (SST500) |
| SST500 | SST500CL | Main maintenance screen | CTLFLG, ADDFLG, STD#, XMEM# |
| SST513 | SST500 | Referral data entry | Student number |

**Display Files:**
| Display File | Used By | Purpose |
|---|---|---|
| SST500FM | SST500 | Multi-page student/household form |
| SST513FM | SST513 | Referral screen |

---

## Section 16: Error Handling

No explicit MONITOR blocks identified. Access blocks (membership status, self-maintenance) cause silent exits. Record lock contention is managed via ECMLCK and SSTLCK update operations.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User authentication | SGM580 | Minimum level 1 required for application SCH |
| Membership block | ECMMBR status check | Status 'I' or 'J' prevents any access (July 2022) |
| Staff self-maintenance | SYSEMP identity check | Staff may not maintain their own student record (April 2026) |
| Record lock | ECMLCK, SSTLCK | Prevents concurrent edits |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu / class reg flow | — | SST500CL |
| 1 | SST500CL | Menu | SGM580, SST500 |
| 2 | SST500 | SST500CL | SST513 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU[Calling Menu] --> SST500CL
    SST500CL --> SGM580[SGM580 Auth]
    SST500CL --> SST500[SST500 Maintenance]
    SST500 --> SSTMST[(SSTMST Student)]
    SST500 --> SSTHHYL1[(SSTHHYL1 Household)]
    SST500 --> MKTCIDL1[(MKTCIDL1 Marketing)]
    SST500 --> ECMMBR[(ECMMBR Membership)]
    SST500 --> ECMLCK[(ECMLCK Lock)]
    SST500 --> SSTLCK[(SSTLCK Lock)]
    SST500 --> SYSEMP[(SYSEMP Employee)]
    SST500 --> GLCNTL[(GLCNTL Company)]
    SST500 --> OPTIONS[(OPTIONS Sys Opts)]
    SST500 --> SST513[SST513 Referral]
```

**Component Dependency Table:**
| Component | Depends On |
|---|---|
| SST500CL | SGM580, SST500 |
| SST500 | SSTMST, SSTHHYL1, MKTCIDL1, ECMMBR, ECMLCK, SSTLCK, SYSEMP, GLCNTL, OPTIONS, SST513 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SST500FM, SST513FM | Multi-page form and referral screen |
| Business Logic | SST500, SST513 | Multi-page navigation; data validation; mode detection (add/update) |
| Security | SGM580, ECMMBR, SYSEMP checks | Authentication; membership block; self-maintenance block |
| Data Access | SSTMST, SSTHHYL1, MKTCIDL1, ECMMBR, ECMLCK, SSTLCK, SYSEMP, GLCNTL, OPTIONS | Read/write student, household, and reference data |
| Database | BIBASSRC/SCSRC | IBM i physical and logical files |

---

## Section 21: Mermaid Diagrams

| Figure | Description |
|---|---|
| Fig 1 | Process flow — Section 5 |
| Fig 2 | Component dependency graph — Section 19 |
| Fig 3 | Entity relationship diagram — SST500-ERD.md |

---

## Section 22: Technical Observations

**Code Complexity:**
| Metric | Value | Assessment |
|---|---|---|
| Active pages | 4 of 6 | Moderate — two pages removed |
| Modification entries | 20+ spanning 2000–2026 | High churn — business rules evolved significantly |
| Security layers | 3 (auth + membership block + self-maintenance block) | High relative to typical enquiry programs |

**Hard-coded Values:**
- Authentication application 'SCH', level '1'
- OPTIONS key 8220 for age limit
- Membership block statuses 'I' and 'J'

**Obsolete Techniques:**
- OPM RPG fixed-format source
- Indicator-driven multi-page navigation

---

## Appendix A: Dependency Inventory

### A.1 Database Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SSTMST | PF | Available | Student master |
| SSTHHYL1 | LF | Available | Household logical view |
| MKTCIDL1 | LF | Available | Marketing contact logical view |
| ECMMBR | PF | Available | External membership status |
| ECMLCK | PF | Available | Membership record lock |
| SSTLCK | PF | Available | Student record lock |
| SYSEMP | PF | Available | Employee / user identity |
| GLCNTL | PF | Available | General ledger control |
| OPTIONS | PF | Available | System options |

### A.2 Programs
| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | CL/RPG | Available (CTLSRC) | User authentication |
| SST500 | RPG | Available | Main maintenance screen |
| SST513 | RPG | Available | Referral screen |

### A.3 Display Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SST500FM | DSPF | Available | Multi-page maintenance form |
| SST513FM | DSPF | Available | Referral screen |

### A.6 Summary
| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 9 | 9 | 0 |
| Programs | 3 | 3 | 0 |
| Display Files | 2 | 2 | 0 |
| Printer Files | 0 | 0 | 0 |
