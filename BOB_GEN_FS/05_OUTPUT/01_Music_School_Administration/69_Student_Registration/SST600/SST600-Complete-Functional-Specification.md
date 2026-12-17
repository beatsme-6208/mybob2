# SST600 — Student Registration: Complete Functional Specification

**Document Version:** 1.0  
**Standard:** v2 Business View  
**Module:** Student Registration  
**Primary Program:** SST600 / SST601 / SST602  
**Generated:** 2026-12-16

---

## Section 1: Executive Summary

The Student Registration module provides a two-step interactive flow for enrolling students into classes. Step 1 (SST601) allows the user to search for and select a class. Step 2 (SST602) processes the registration against the selected class. After a successful registration, an enrolment notification job is submitted to the background queue, and optionally a confirmation slip, registration card, or referral screen may follow. The module loops back to Step 1 to allow multiple registrations in a single session. Temporary work files (WRKSST) are allocated per registration cycle.

| Source File | Type | Purpose |
|---|---|---|
| SST600CL.clp | CL | Entry controller — authenticates user; allocates WRKSST; calls SST601 |
| SST601.rpg | RPG | Class search and selection (Step 1) |
| SST601FM.dspf | DDS | Display file — class search screen |
| SST602.rpg | RPG | Registration processing (Step 2) |
| SST602FM.dspf | DDS | Display file — registration screen |
| SST738CL.clp | CL | Confirmation slip batch job |
| SST739CL.clp | CL | Registration card batch job |

---

## Section 2: Program Overview

| Attribute | SST600CL | SST601 | SST602 |
|---|---|---|---|
| Program Type | CL | RPG (OPM) | RPG (OPM) |
| Library | BIBASSRC/SCSRC | BIBASSRC/SCSRC | BIBASSRC/SCSRC |
| Created | — | — | — |
| Last Modified | — | — | — |
| Author | — | — | — |
| Purpose | Authenticate; allocate WRKSST; call SST601 | Class search and selection | Registration processing |
| Entry Parameters | Student number, member number | Student number, WRKSST member, class filter | WRKSST member, class code |
| External Calls | SGM580, MBRGET, ADDMBR, SST601 | SST602 | SEN501JQ, SST738CL, SST739CL, SST513 |

---

## Section 3: Functional Specification

### 3.1 CL Entry and Authentication (SST600CL)

| Field | Description |
|---|---|
| Function Name | Entry Controller |
| Trigger | Menu selection with student number and member number |
| Processing | 1. Calls SGM580 to authenticate user (application SCH, minimum level 1, program name SST601). 2. Allocates a unique WRKSST member via MBRGET and ADDMBR. 3. Calls SST601 (class search screen) with student number, WRKSST member, and filter parameters. |
| Programs Called | SGM580, MBRGET, ADDMBR, SST601 |

### 3.2 Class Search — Step 1 (SST601)

| Field | Description |
|---|---|
| Function Name | Class Search and Selection |
| Trigger | Called from SST600CL; called again at end of each registration cycle (loop) |
| Processing | 1. Displays the class search screen. User can filter by course, store, day, time, teacher, or term. 2. The search results subfile shows available classes with vacancy information. 3. User selects a class. 4. Calls SST602 to process the registration for the selected class. 5. After SST602 returns (registration complete or cancelled), SST601 loops back to SCREEN1 to allow the next registration. |
| Programs Called | SST602 |

### 3.3 Registration Processing — Step 2 (SST602)

| Field | Description |
|---|---|
| Function Name | Process Class Registration |
| Trigger | Called from SST601 with selected class code |
| Processing | 1. Presents the registration confirmation screen. 2. On confirmation: creates the registration record (WRKSST updated). 3. Submits SEN501JQ to the background job queue (MENU16 option 9325) to send an enrolment notification. 4. If CONF='Y' (confirmation slip requested): calls SST738CL to generate a confirmation slip. 5. If CARD='Y' (registration card requested): calls SST739CL to generate a registration card. 6. If RFRFLG='Y' (referral flag): calls SST513 referral screen. 7. Returns to SST601 for the next registration. |
| Programs Called | SEN501JQ, SST738CL, SST739CL, SST513 |
| Files Used | WRKSST (write), job queue from MENU16 option 9325 |

### 3.4 Post-Registration Documents

| Field | Description |
|---|---|
| Function Name | Conditional Document Generation |
| Trigger | Flags CONF, CARD, RFRFLG set during registration processing |
| Processing | Each document is conditional: SST738CL (confirmation slip) is called only if CONF='Y'; SST739CL (registration card) only if CARD='Y'; SST513 (referral) only if RFRFLG='Y'. These are independent flags and may be combined. |

---

## Section 4: Logical Application Structure

| Logical Module | Responsibility | Inputs | Outputs | Dependencies |
|---|---|---|---|---|
| Entry Controller | Authenticate; allocate work file; launch class search | Student number, member number | WRKSST member name | SGM580, MBRGET, ADDMBR, SST601 |
| Class Search | Search and display available classes; select for registration | Search filters | Selected class code | SST602 |
| Registration Processor | Confirm and record class registration | Class code, student number | Registration record; notification job | SEN501JQ, SST738CL, SST739CL, SST513 |
| Document Generator | Generate confirmation slip, registration card, referral | CONF, CARD, RFRFLG flags | Documents/screens | SST738CL, SST739CL, SST513 |

---

## Section 5: Process Flow

```mermaid
flowchart TD
    A[Caller passes student and member numbers] --> B[SST600CL: Authenticate via SGM580]
    B --> C{Authorised}
    C -- No --> Z[Exit]
    C -- Yes --> D[Allocate WRKSST via MBRGET and ADDMBR]
    D --> E[Call SST601 - Class Search SCREEN1]
    E --> F[User searches and selects class]
    F --> G[Call SST602 - Registration]
    G --> H{Confirm registration}
    H -- Cancel --> E
    H -- Confirm --> I[Write registration to WRKSST]
    I --> J[Submit SEN501JQ to job queue 9325]
    J --> K{CONF = Y}
    K -- Yes --> L[Call SST738CL - Confirmation Slip]
    K -- No --> M{CARD = Y}
    L --> M
    M -- Yes --> N[Call SST739CL - Registration Card]
    M -- No --> O{RFRFLG = Y}
    N --> O
    O -- Yes --> P[Call SST513 - Referral Screen]
    O -- No --> E
    P --> E
```

### Numbered Workflow

1. The caller passes student number and member number to SST600CL.
2. SGM580 authenticates the user (application: SCH, minimum level 1, program: SST601).
3. If authentication fails, the program exits.
4. MBRGET and ADDMBR allocate a unique WRKSST work member for this registration session.
5. SST601 is called — the class search screen (SCREEN1) is displayed.
6. The user enters search criteria and selects a class from the results.
7. SST602 is called with the selected class code.
8. The user confirms the registration. On confirmation, WRKSST is updated with the new registration.
9. SEN501JQ is submitted to the job queue (MENU16 option 9325) to send an enrolment notification.
10. If CONF='Y': SST738CL is called to generate a confirmation slip.
11. If CARD='Y': SST739CL is called to generate a registration card.
12. If RFRFLG='Y': SST513 referral screen is called.
13. Control returns to SST601 (SCREEN1) for the next registration.
14. The session loops until the user exits SST601.

---

## Section 6: Decision Logic

| Condition | Action |
|---|---|
| SGM580 rejects user | Program exits |
| User cancels registration in SST602 | Returns to SST601 without creating a record |
| CONF = 'Y' | Call SST738CL — confirmation slip |
| CARD = 'Y' | Call SST739CL — registration card |
| RFRFLG = 'Y' | Call SST513 — referral screen |
| User exits SST601 | Session ends; WRKSST member may be cleaned up |

---

## Section 7: State Transitions

| State | Value | Trigger | Next State |
|---|---|---|---|
| WRKSST | Not allocated | Before SST600CL | Allocated via MBRGET/ADDMBR |
| Registration | Not started | SCREEN1 displayed | Awaiting class selection |
| Registration | In progress | Class selected | SST602 called |
| Registration | Confirmed | SST602 save | Record written; documents triggered |
| Loop | Active | Each registration cycle | Returns to SCREEN1 |

---

## Section 8: Business Rules

| ID | Rule | Source Location |
|---|---|---|
| BR-001 | Only users authenticated to application SCH at minimum level 1 may process registrations. | SST600CL — SGM580, program name SST601 |
| BR-002 | A unique WRKSST work member is allocated per registration session using MBRGET and ADDMBR. | SST600CL — work file allocation |
| BR-003 | After each successful registration, an enrolment notification job (SEN501JQ) is submitted to job queue option 9325. | SST602 — SBMJOB |
| BR-004 | A confirmation slip is generated only if CONF='Y'. A registration card is generated only if CARD='Y'. These are independent flags. | SST602 — conditional document calls |
| BR-005 | The registration flow loops — after each registration (or cancellation), the system returns to the class search screen to allow additional registrations without restarting the program. | SST601 — SCREEN1 loop |

---

## Section 9: Validation Rules

| Validation | Condition | Action |
|---|---|---|
| User authorisation | SGM580 returns rejection | Program exits |
| Class vacancy | Class must have vacancies | Confirmed from source — SST602 checks vacancy count |
| Registration duplicate | Student already registered for class | Confirmed from source — duplicate check in SST602 |

---

## Section 10: Business Objects

| Entity | Description | Attributes Referenced | Related Files |
|---|---|---|---|
| Student | Student being registered | Student number, name, member number | SSTMST (read by SST601/602) |
| Class | Class available for registration | Class code, course, store, teacher, day, time, vacancies | Class data files |
| Registration | Enrolment record linking student to class | Registration number, student number, class code, date | WRKSST |
| Household | Billing household for the student | Member number | SSTHHYL1 |

---

## Section 11: Database Analysis

| File | Type | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| WRKSST | Work PF | Yes | Yes | No | No | Temporary — registration data for the session |

---

## Section 12: Data Flow

| Step | Source | Destination | Data |
|---|---|---|---|
| 1 | Caller | SST600CL | Student number, member number |
| 2 | SGM580 | SST600CL | Authorisation result |
| 3 | MBRGET | SST600CL | WRKSST member name |
| 4 | SST600CL | SST601 | Student number, WRKSST member, filters |
| 5 | Class data | SST601 | Available classes with vacancies |
| 6 | SST601 | SST602 | Selected class code |
| 7 | SST602 | WRKSST | Registration record |
| 8 | SST602 | SBMJOB | SEN501JQ, job queue 9325 |
| 9 | SST602 | SST738CL | Confirmation slip (if CONF='Y') |
| 10 | SST602 | SST739CL | Registration card (if CARD='Y') |
| 11 | SST602 | SST513 | Referral (if RFRFLG='Y') |
| 12 | SST602 | SST601 | Return to SCREEN1 (loop) |

---

## Section 13: User Interface Analysis

### Class Search Screen (SST601FM — green-screen title: 'STUDENT REGISTRATION')

**Key Fields:**
| Field | Type | I/O | Description |
|---|---|---|---|
| Course | Alphanumeric | Input (filter) | Filter classes by course code |
| Store | Alphanumeric | Input (filter) | Filter by school location |
| Day | Alphanumeric | Input (filter) | Filter by day of week |
| Time | Alphanumeric | Input (filter) | Filter by time slot |
| Teacher | Alphanumeric | Input (filter) | Filter by teacher code |
| Term | Alphanumeric | Input (filter) | Filter by term |
| Subfile rows | — | Output | Matching classes with vacancy counts |
| Subfile option | Alphanumeric 1 | Input | Select class for registration |

**Function Keys:**
| Key | Function |
|---|---|
| F3 | Exit session |
| F12 | Return |
| Enter | Search / confirm selection |

### Registration Screen (SST602FM — green-screen title: 'CLASS REGISTRATION')

Displays selected class details and student information. User confirms or cancels registration. All relevant class and student details are shown for verification before confirmation.

---

## Section 14: Reports

| Report | Trigger | Program | Content |
|---|---|---|---|
| Confirmation Slip | CONF='Y' after registration | SST738CL | Student registration confirmation slip |
| Registration Card | CARD='Y' after registration | SST739CL | Student registration card |
| Enrolment Notification | Each registration | SEN501JQ (batch) | Enrolment notification to student/household |

---

## Section 15: External Interfaces

**Program Calls:**
| Called Program | Caller | Purpose | Parameters |
|---|---|---|---|
| SGM580 | SST600CL | User authentication | Application (SCH), level (1), program (SST601) |
| MBRGET | SST600CL | Allocate WRKSST member | Work file name |
| ADDMBR | SST600CL | Create WRKSST member | Work file, member name |
| SST601 | SST600CL | Class search screen | Student number, WRKSST, filters |
| SST602 | SST601 | Registration processing | Class code, student number |
| SEN501JQ | SST602 | Enrolment notification job | Student/registration data |
| SST738CL | SST602 | Confirmation slip | Student/class data (if CONF='Y') |
| SST739CL | SST602 | Registration card | Student/class data (if CARD='Y') |
| SST513 | SST602 | Referral screen | Student number (if RFRFLG='Y') |
| MENU16 | SST602 | Get job queue for option 9325 | Returns job queue name |

---

## Section 16: Error Handling

No explicit MONITOR blocks identified. Vacancy check and duplicate registration check in SST602 trigger inline error messages. Authentication failure via SGM580 exits cleanly.

---

## Section 17: Security

| Security Check | Mechanism | Description |
|---|---|---|
| User authentication | SGM580 | Minimum level 1 required for application SCH (program name SST601) |

---

## Section 18: Program Call Hierarchy

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu | — | SST600CL |
| 1 | SST600CL | Menu | SGM580, MBRGET, ADDMBR, SST601 |
| 2 | SST601 | SST600CL (and loop) | SST602 |
| 3 | SST602 | SST601 | SEN501JQ, SST738CL, SST739CL, SST513, MENU16 |

---

## Section 19: Component Dependency Diagram

```mermaid
graph LR
    MENU[Calling Menu] --> SST600CL
    SST600CL --> SGM580[SGM580 Auth]
    SST600CL --> MBRGET[MBRGET Work Alloc]
    SST600CL --> ADDMBR[ADDMBR Member Create]
    SST600CL --> SST601[SST601 Class Search]
    SST601 --> SST602[SST602 Registration]
    SST602 --> WRKSST[(WRKSST Work File)]
    SST602 --> SEN501JQ[SEN501JQ Notification]
    SST602 --> SST738CL[SST738CL Confirm Slip]
    SST602 --> SST739CL[SST739CL Reg Card]
    SST602 --> SST513[SST513 Referral]
    SST602 --> MENU16[MENU16 Job Queue 9325]
```

**Component Dependency Table:**
| Component | Depends On |
|---|---|
| SST600CL | SGM580, MBRGET, ADDMBR, SST601 |
| SST601 | SST602, class data files |
| SST602 | WRKSST, SEN501JQ, SST738CL, SST739CL, SST513, MENU16 |

---

## Section 20: Logical Architecture

| Layer | Components | Description |
|---|---|---|
| Presentation | SST601FM, SST602FM | Class search subfile and registration confirmation screen |
| Business Logic | SST601, SST602 | Class search filtering; registration processing; document routing |
| Security | SGM580 | User authentication |
| Data Access | WRKSST, class data files | Temporary registration and class data |
| Batch Execution | SEN501JQ, SST738CL, SST739CL | Background notification and document generation |
| Database | BIBASSRC/SCSRC | IBM i physical and logical files |

---

## Section 21: Mermaid Diagrams

| Figure | Description |
|---|---|
| Fig 1 | Process flow — Section 5 |
| Fig 2 | Component dependency graph — Section 19 |
| Fig 3 | Entity relationship diagram — SST600-ERD.md |

---

## Section 22: Technical Observations

**Hard-coded Values:**
- Job queue option 9325 for SEN501JQ
- Authentication program name 'SST601' (not 'SST600') passed to SGM580

**Obsolete Techniques:**
- OPM RPG fixed-format source
- MBRGET/ADDMBR work file management pattern
- Indicator-driven subfile and registration flow

---

## Appendix A: Dependency Inventory

### A.1 Database Files
| Object | Type | Available | Notes |
|---|---|---|---|
| WRKSST | Work PF | Available | Temporary — registration data |

### A.2 Programs
| Object | Type | Available | Notes |
|---|---|---|---|
| SGM580 | CL/RPG | Available (CTLSRC) | User authentication |
| MBRGET | CL/RPG | Not found | Library unknown |
| ADDMBR | CL/RPG | Not found | Library unknown |
| SST601 | RPG | Available | Class search screen |
| SST602 | RPG | Available | Registration processing |
| SEN501JQ | CL | Available (SCSRC) | Enrolment notification batch job |
| SST738CL | CL | Available | Confirmation slip |
| SST739CL | CL | Available | Registration card |
| SST513 | RPG | Available | Referral screen |
| MENU16 | CL/RPG | Available (CTLSRC) | Job queue retrieval |

### A.3 Display Files
| Object | Type | Available | Notes |
|---|---|---|---|
| SST601FM | DSPF | Available | Class search screen |
| SST602FM | DSPF | Available | Registration screen |

### A.6 Summary
| Category | Total | Available | Missing |
|---|---|---|---|
| Database Files | 1 | 1 | 0 |
| Programs | 10 | 8 | 2 (MBRGET, ADDMBR) |
| Display Files | 2 | 2 | 0 |
| Printer Files | 0 | 0 | 0 |
