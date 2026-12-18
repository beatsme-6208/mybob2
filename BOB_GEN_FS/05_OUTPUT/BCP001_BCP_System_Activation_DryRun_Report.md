# BCP System - Dry Run Report
## Document Generation Plan for "BCP System - Menu and Programs.csv"

**Report Generated:** 2026-12-18  
**Purpose:** Staging verification and document generation plan for the BCP (Business Continuity Plan) System Activation module.  
**Source Library:** BIBASSRC/FASRC  
**Staging Folder:** 01_SOURCE_FILE\BCP001_BCP_System_Activation\

---

## 1. AS/400 Files Downloaded This Run

All source was downloaded fresh from BIBASSRC/FASRC (none were previously staged).

| File | Type | Lines | Status |
|---|---|---|---|
| BCP001.rpg | OPM RPG | 374 | Downloaded - ASCII clean |
| BCP001FM.dspf | DSPF | 79 | Downloaded - ASCII clean |
| BCP002.rpg | OPM RPG | 244 | Downloaded - ASCII clean |
| BCP002FM.dspf | DSPF | 112 | Downloaded - ASCII clean |
| BCP003.rpg | OPM RPG | 455 | Downloaded - ASCII clean |
| BCP003FM.dspf | DSPF | 85 | Downloaded - ASCII clean |
| BCP004CL.clp | CLP | 20 | Downloaded - ASCII clean |
| BCP004.rpg | OPM RPG | 146 | Downloaded - ASCII clean |
| BCP004FM.dspf | DSPF | 87 | Downloaded - ASCII clean |
| BCP005.rpg | OPM RPG | 86 | Downloaded - ASCII clean |
| BCP005FM.dspf | DSPF | 54 | Downloaded - ASCII clean |
| BCP006.rpg | OPM RPG | 148 | Downloaded - ASCII clean |
| BCP006FM.dspf | DSPF | 64 | Downloaded - ASCII clean |
| BCPLST.pf | Physical File | 19 | Downloaded - ASCII clean |
| BCPHDR.pf | Physical File | 33 | Downloaded - ASCII clean |
| BCPDTL.pf | Physical File | 16 | Downloaded - ASCII clean |

**Total: 16 files downloaded, all clean ASCII, 0 EBCDIC files.**

---

## 2. CSV Program Mapping

| Option | Menu Text | Called Program | Primary Program | Staged |
|---|---|---|---|---|
| 1 | BCP Sys Activation Contact List | BCP001 | BCP001.rpg | YES |
| 3 | BCP System Activation Batch Maint. | BCP002 | BCP002.rpg | YES |
| 5 | BCP System Activation Batch Inq | BCP004CL | BCP004CL.clp -> BCP004.rpg | YES |

**Note:** BCP002 internally calls BCP003 (Select Contacts) and BCP004 (Batch Search).  
BCP004CL calls BCP004, which calls BCP005 (Batch Inquiry Detail), which calls BCP006 (Selected Contacts).  
All 6 programs (BCP001-BCP006) and 3 physical files (BCPLST, BCPHDR, BCPDTL) have been staged.

---

## 3. Module Analysis

### Module: BCP System Activation

**Business Context:**  
The BCP (Business Continuity Plan) System Activation module manages the process of sending SMS notifications to designated staff/teacher contacts during a business continuity event. It allows administrators to maintain a contact list, create activation batches with scheduled SMS messages, select recipients from the contact list, and trigger the SMS sending via the marketing SMS engine (MKTSMH/MKTSMD).

**Programs in Scope:**

| Program | Description | Screen Records | Key Files |
|---|---|---|---|
| BCP001 | Contact List Maintenance | SCRN1 (SFL ctrl), SCRN2 (SFL), SCRN3 (cmds) | BCPLST, SYSEMP, SYSEMX, MKTCIRLF, STCMST |
| BCP002 | Batch Maintenance | SCRN1 (batch search), SCRN2 (batch detail) | BCPHDR |
| BCP003 | Select Contacts for Batch | SCRN1 (SFL ctrl), SCRN2 (SFL), SCRN3 (cmds) | BCPDTL, BCPHDR, BCPLST, MKTSMH, MKTSMD |
| BCP004 | Batch Search/Inquiry | SCRN1 (SFL ctrl), SCRN2 (SFL), SCRN3 (cmds) | BCPHDR |
| BCP005 | Batch Inquiry Detail | SCRN1 (detail view) | BCPHDR |
| BCP006 | Inquiry - Selected Contacts | SCRN1 (SFL ctrl), SCRN2 (SFL), SCRN3 (cmds) | BCPDTL, BCPHDR, BCPLST, SYSEMX, MKTCIRLF |

**Data Files:**

| File | Business Name | Purpose | Key |
|---|---|---|---|
| BCPLST | BCP Contact List | Master list of staff/teachers authorised as BCP contacts with mobile numbers | BCLSTF (Staff No.) |
| BCPHDR | BCP Activation Batch Header | One record per SMS activation batch - stores activation date/time, SMS text, status | BCHBCH (Batch No.) |
| BCPDTL | BCP Activation Batch Detail | Staff selected for a specific batch | BCDBCH + BCDSTF |
| MKTSMH | SMS Message Header | Marketing SMS send batch header - written when batch is accepted | Auto-keyed |
| MKTSMD | SMS Message Detail | Individual SMS send records per contact | SMDBCH + SMDSEQ |

**Call Hierarchy:**
```
BCP001 (Contact List Maint)
  +-- SYS501 (Staff Search)

BCP002 (Batch Maint)
  +-- BCP004 (Batch Search, mode='S')
  +-- BCP003 (Select Contacts)

BCP004CL -> BCP004 (Batch Inquiry, mode='I')
  +-- BCP005 (Batch Inquiry Detail)
        +-- BCP006 (Selected Contacts Inquiry)
```

---

## 4. Document Generation Plan

### Module: BCP System Activation
**Output Folder:** 05_OUTPUT\02_BCP_System_Activation\BCP001_BCP_System_Activation\

---

### Document 1: Business Rules Wiki

**File:** BCP001_BCP_System_Activation-Business-Rules-Wiki.md  
**Also:** BCP001_BCP_System_Activation_Business_Rules_Wiki.docx  
**Estimated Duration:** 25-30 minutes

**Sections:**
1. Module Overview
2. Business Rules - Contact List Management (BCP001)
3. Business Rules - Batch Maintenance (BCP002)
4. Business Rules - Contact Selection and SMS Dispatch (BCP003)
5. Business Rules - Batch Search and Inquiry (BCP004/BCP005/BCP006)
6. Data Validation Rules
7. Status Lifecycle
8. Integration Rules (SMS Engine)
9. Modification History

**Key Business Rules to Document:**
- BR-BCP-001: Staff No. and Mobile Phone No. must both be entered together (neither alone is valid)
- BR-BCP-002: Mobile number must be validated via CHKMBL utility
- BR-BCP-003: If mobile starts with '+', first 3 characters must be '+65' (Singapore country code)
- BR-BCP-004: Duplicate staff numbers are not permitted in the contact list
- BR-BCP-005: Resigned staff (STQDAT not zero and <= current date) cannot be added as contacts
- BR-BCP-006: Invalid staff numbers (not in STCMST as teacher, nor in SYSEMP as employee) are rejected
- BR-BCP-007: Batch Activation Date must be >= current date
- BR-BCP-008: Batch Activation Time must be a valid HH:MM (hours <= 24, minutes <= 59)
- BR-BCP-009: SMS Text is mandatory
- BR-BCP-010: A batch in Completed status cannot be modified
- BR-BCP-011: At least 1 contact must be selected before accepting or saving a batch
- BR-BCP-012: On Accept (Cmd 07), batch status changes to 'C' (Completed); on Save (Cmd 10) to 'S' (Saved)
- BR-BCP-013: SMS expiry time is set to activation time + 60 minutes
- BR-BCP-014: Mobile numbers with '+65' prefix are stripped to 8-digit local format for SMS delivery
- BR-BCP-015: Accepting a batch writes records to MKTSMH (header) and MKTSMD (per-contact detail)
- BR-BCP-016: MKTSMH status is set to 'A' (Active) after all MKTSMD records are written
- BR-BCP-017: Batch sequence numbers auto-increment from last BCPHDR record
- BR-BCP-018: Contact list (BCPLST) is fully replaced on each Accept -- old records are deleted first

**Diagram Placeholder - Process Flow:**
```
[PLACEHOLDER: fig1_process_flow.jpg]
Mermaid source for Process Flow Diagram:

flowchart TD
    A[Start - BCP Menu] --> B{Option Selected}
    B -->|Option 1| C[BCP001 - Contact List Maint]
    B -->|Option 3| D[BCP002 - Batch Maintenance]
    B -->|Option 5| E[BCP004CL - Batch Inquiry]
    C --> C1{Cmd 07 Accept}
    C1 -->|Yes| C2[Delete all BCPLST records]
    C2 --> C3[Write new BCPLST records]
    C3 --> C4[Return to Menu]
    D --> D1{Cmd 09 Add New Batch}
    D1 -->|Yes| D2[Create BCPHDR record - Status N]
    D2 --> D3[Enter Activation Date, Time, SMS Text]
    D3 --> D4{Cmd 07 Accept}
    D4 -->|Yes| D5[Update BCPHDR]
    D5 --> D6[BCP003 - Select Contacts]
    D6 --> D7{Cmd 07 Send SMS}
    D7 -->|Yes| D8[Update BCPHDR Status to C]
    D8 --> D9[Write BCPDTL records]
    D9 --> D10[Write MKTSMH record - Status N]
    D10 --> D11[Write MKTSMD records per contact]
    D11 --> D12[Update MKTSMH Status to A]
    D12 --> D13[Return to Menu]
    E --> E1[BCP004 - Batch List]
    E1 --> E2{Select I - Inquiry}
    E2 -->|Yes| E3[BCP005 - Batch Detail]
    E3 --> E4{Cmd 07 Selected Contacts}
    E4 -->|Yes| E5[BCP006 - Selected Contacts List]
    E5 --> E6[Return]
```

**Diagram Placeholder - Component Diagram:**
```
[PLACEHOLDER: fig2_component_diagram.jpg]
Mermaid source for Component Diagram:

graph LR
    subgraph BCP_System["BCP System Activation"]
        BCP001["BCP001 - Contact List Maint"]
        BCP002["BCP002 - Batch Maintenance"]
        BCP003["BCP003 - Select Contacts"]
        BCP004CL["BCP004CL - Inquiry CLP"]
        BCP004["BCP004 - Batch Search/Inquiry"]
        BCP005["BCP005 - Batch Inquiry Detail"]
        BCP006["BCP006 - Selected Contacts Inq"]
    end
    subgraph Data_Files["Data Files"]
        BCPLST["BCPLST - Contact List"]
        BCPHDR["BCPHDR - Batch Header"]
        BCPDTL["BCPDTL - Batch Detail"]
    end
    subgraph SMS_Engine["SMS Engine"]
        MKTSMH["MKTSMH - SMS Batch Header"]
        MKTSMD["MKTSMD - SMS Detail"]
    end
    subgraph Shared["Shared Files"]
        SYSEMP["SYSEMP - Employee Master"]
        SYSEMX["SYSEMX - Employee Extended"]
        STCMST["STCMST - Teacher Master"]
        MKTCIRLF["MKTCIRLF - Customer Info"]
    end
    BCP001 --> BCPLST
    BCP001 --> SYSEMP
    BCP001 --> SYSEMX
    BCP001 --> STCMST
    BCP001 --> MKTCIRLF
    BCP002 --> BCPHDR
    BCP002 --> BCP003
    BCP002 --> BCP004
    BCP003 --> BCPDTL
    BCP003 --> BCPHDR
    BCP003 --> BCPLST
    BCP003 --> MKTSMH
    BCP003 --> MKTSMD
    BCP003 --> SYSEMX
    BCP003 --> MKTCIRLF
    BCP004CL --> BCP004
    BCP004 --> BCPHDR
    BCP004 --> BCP005
    BCP005 --> BCPHDR
    BCP005 --> BCP006
    BCP006 --> BCPDTL
    BCP006 --> BCPHDR
    BCP006 --> BCPLST
    BCP006 --> SYSEMX
    BCP006 --> MKTCIRLF
```

---

### Document 2: User Stories

**File:** BCP001_BCP_System_Activation_User_Stories.docx  
**Estimated Duration:** 15-20 minutes

**User Roles:**
- **BCP Administrator** - maintains the contact list and creates/manages batches
- **System User** - reads inquiry screens

**User Stories:**

**US-BCP-001:** As a BCP Administrator, I want to maintain the list of staff/teacher contacts with their mobile phone numbers, so that I always have an up-to-date list of people to notify during a BCP event.
- Acceptance Criteria: Can add/remove staff entries; mobile number format is validated (must include '+65' country code if + prefix used); duplicate staff not allowed; resigned staff not allowed.

**US-BCP-002:** As a BCP Administrator, I want to search for a staff member by number to auto-populate their name on the contact list, so that I do not have to type names manually.
- Acceptance Criteria: Cmd 03 (Staff Search) calls SYS501 and returns staff number; name is populated from SYSEMX/MKTCIRLF.

**US-BCP-003:** As a BCP Administrator, I want to create a new BCP activation batch with a scheduled activation date, time, and SMS message text, so that I can prepare a notification in advance.
- Acceptance Criteria: Batch is auto-numbered; activation date must be >= today; time must be valid HH:MM; SMS text is mandatory; batch is created with status 'N' (Newly Created).

**US-BCP-004:** As a BCP Administrator, I want to select specific contacts from the contact list to include in a batch, so that I can target the notification to the right people.
- Acceptance Criteria: All contacts from BCPLST are shown; individual 'X' or 'Select All' (Cmd 06) selection is supported; at least 1 must be selected before saving or sending.

**US-BCP-005:** As a BCP Administrator, I want to save a batch without sending it, so that I can review it before final dispatch.
- Acceptance Criteria: Cmd 10 (Save) sets batch status to 'S'; selected contacts are recorded in BCPDTL; batch can be re-opened and modified.

**US-BCP-006:** As a BCP Administrator, I want to send the SMS batch, so that all selected contacts receive the activation notification at the scheduled time.
- Acceptance Criteria: Cmd 07 (Send SMS/Accept) sets batch status to 'C'; MKTSMH record is written with scheduled send date/time and expiry (+60 mins); MKTSMD records are written per contact; '+65' prefix is stripped from mobile numbers before writing to MKTSMD; MKTSMH status is set to 'A' (Active).

**US-BCP-007:** As a System User, I want to inquire on existing BCP activation batches and view their details and selected contacts, so that I can audit past activations.
- Acceptance Criteria: BCP004CL opens batch list; 'I' selection drills into BCP005 (batch detail); Cmd 07 from BCP005 shows BCP006 (selected contacts with mobile numbers).

**US-BCP-008:** As a BCP Administrator, I want to search for an existing batch by batch number, so that I can quickly navigate to a specific activation record.
- Acceptance Criteria: BCP004 search mode ('S') allows entering a starting batch number; selecting 'X' returns the batch number to the caller (BCP002).

---

### Document 3: ERD

**File:** BCP001_BCP_System_Activation_ERD.docx  
**Also:** BCP001_BCP_System_Activation_ERD.md  
**Estimated Duration:** 15 minutes

**Entity Name Mapping (Business Terms):**

| Physical File | Business Entity Name |
|---|---|
| BCPLST | BCP Contact List |
| BCPHDR | BCP Activation Batch |
| BCPDTL | BCP Batch Selected Contact |
| MKTSMH | SMS Send Batch |
| MKTSMD | SMS Send Recipient |
| STCMST | Teacher Master |
| SYSEMP | Employee Record |
| SYSEMX | Employee Extended Info |
| MKTCIRLF | Customer/Member Info |
| MENUCTL | Menu Control |
| MENUPRF | Menu User Profile |
| GLCNTL | Company Control |

**ERD Diagram Placeholder:**
```
[PLACEHOLDER: fig4_erd.jpg]
Mermaid source for ERD:

erDiagram
    BCP_ACTIVATION_BATCH {
        num    Batch_Number PK
        num    Activation_Date
        num    Activation_Time
        char   SMS_Message_Text
        char   Status
        num    Created_By
        num    Created_Date
        num    Created_Time
        num    Updated_By
        num    Updated_Date
        num    Updated_Time
    }
    BCP_CONTACT_LIST {
        num    Staff_Number PK
        char   Mobile_Phone_Number
        num    Updated_By
        num    Updated_Date
        num    Updated_Time
    }
    BCP_BATCH_SELECTED_CONTACT {
        num    Batch_Number PK_FK
        num    Staff_Number PK_FK
        char   Mobile_Phone_Number
    }
    SMS_SEND_BATCH {
        num    SMS_Batch_Number PK
        char   Message_Type
        char   Source_Type
        num    Created_Date
        num    Created_Time
        num    Created_By
        num    Scheduled_Send_Date
        num    Scheduled_Send_Time
        num    Expiry_Send_Date
        num    Expiry_Send_Time
        char   Message_Text
        char   Send_Status
    }
    SMS_SEND_RECIPIENT {
        num    SMS_Batch_Number PK_FK
        num    Sequence_Number PK
        char   Source_Type
        num    Member_Reference_Number
        char   Send_To_Phone_Number
        num    Send_Date
        num    Send_Time
        char   Send_Status
    }
    TEACHER_MASTER {
        num    Teacher_Number PK
        char   Resignation_Date
    }
    EMPLOYEE_EXTENDED_INFO {
        num    Company_Number PK_FK
        num    Staff_Number PK_FK
        num    Termination_Date
    }
    BCP_ACTIVATION_BATCH ||--o{ BCP_BATCH_SELECTED_CONTACT : "has selected"
    BCP_CONTACT_LIST ||--o{ BCP_BATCH_SELECTED_CONTACT : "is included in"
    BCP_ACTIVATION_BATCH ||--o| SMS_SEND_BATCH : "triggers on accept"
    SMS_SEND_BATCH ||--o{ SMS_SEND_RECIPIENT : "has recipients"
    BCP_BATCH_SELECTED_CONTACT }o--|| SMS_SEND_RECIPIENT : "generates"
    BCP_CONTACT_LIST }o--o| TEACHER_MASTER : "references"
    BCP_CONTACT_LIST }o--o| EMPLOYEE_EXTENDED_INFO : "references"
```

---

### Document 4: Complete Functional Specification

**File:** BCP001_BCP_System_Activation_Complete_Functional_Specification.docx  
**Estimated Duration:** 45-60 minutes (last - after Business Rules and User Stories are complete)

**Sections (with inserted content):**

1. **Document Control**
   - Version history, authors, approval

2. **Executive Summary**
   - Business context, purpose of BCP System Activation

3. **Module Overview**
   - Menu entry points (Options 1, 3, 5)
   - Program inventory
   - Diagram placeholder: Component Diagram (fig2)

4. **Process Flow**
   - Diagram placeholder: Process Flow (fig1)
   - Narrative walkthrough of each process path

5. **User Stories** *(inserted from User Stories document)*
   - US-BCP-001 through US-BCP-008 as defined above

6. **Program Specifications**
   - 6.1 BCP001 - Contact List Maintenance
     - Screen layout description (SCRN1/SCRN2/SCRN3)
     - Command key actions
     - Processing logic
   - 6.2 BCP002 - Batch Maintenance
     - Screen layout (SCRN1/SCRN2)
     - Command key actions
     - Processing logic
   - 6.3 BCP003 - Select Contacts
     - Screen layout
     - SMS expiry time calculation logic
     - MKTSMH/MKTSMD write sequence
   - 6.4 BCP004/BCP004CL - Batch Search/Inquiry
     - Dual-mode operation (S=Search, I=Inquiry)
   - 6.5 BCP005 - Batch Inquiry Detail
     - Status display logic
   - 6.6 BCP006 - Selected Contacts Inquiry
     - Mobile number display: completed batch shows BCPDTL.BCDTEL, pending shows BCPLST.BCLTEL

7. **Business Rules** *(inserted from Business Rules Wiki)*
   - BR-BCP-001 through BR-BCP-018 as defined above

8. **Data Dictionary**
   - BCPLST, BCPHDR, BCPDTL field definitions (from PF source)
   - Diagram placeholder: ERD (fig4)

9. **Integration Points**
   - MKTSMH/MKTSMD (SMS Engine)
   - SYSEMP/SYSEMX (Employee Master)
   - STCMST (Teacher Master)
   - MKTCIRLF (Customer Info)
   - SYS501 (Staff Search utility)
   - DATE10, DAT507, DAT505, DAT506, DAT514, DATCHG, DATE02 (Date utilities)
   - MENUCTL, MENUPRF, GLCNTL (System control files)
   - CHKMBL (Mobile number validation utility)

10. **Appendix A - Program Dependencies**

| Program | Calls | Called By |
|---|---|---|
| BCP001 | SYS501, DATE10, DAT507, CHKMBL | Menu (Option 1) |
| BCP002 | BCP003, BCP004, DATE10, DAT507 | Menu (Option 3) |
| BCP003 | DATE10, DAT507, DAT505, DATCHG, DATE02 | BCP002 |
| BCP004CL | BCP004 | Menu (Option 5) |
| BCP004 | BCP005, DATE10, DAT507 | BCP002, BCP004CL |
| BCP005 | BCP006, DATE10, DAT507 | BCP004 |
| BCP006 | DATE10 | BCP005 |

11. **Appendix B - Modification History**

| Date | Program | Author | Description |
|---|---|---|---|
| 17/08/2021 | BCP001-BCP006, BCPLST, BCPHDR, BCPDTL | Chua Ee Shan | Initial creation |
| 16/07/2026 | BCP003 | Chua Ee Shan | Use activation date and time as SMS schedule send date and time |

---

## 5. Duration Summary

| Document | Estimated Duration |
|---|---|
| Business Rules Wiki (.md + .docx) | 25-30 minutes |
| User Stories (.docx) | 15-20 minutes |
| ERD (.docx + .md) | 15 minutes |
| Complete Functional Specification (.docx) | 45-60 minutes |
| **TOTAL** | **100-125 minutes** |

---

## 6. Notes and Observations

1. **Single Module:** All 3 CSV entries (BCP001, BCP002, BCP004CL) are part of one cohesive BCP System Activation module. They should be documented as a single module, not separately.

2. **Supporting Programs Not in CSV:** BCP003, BCP005, BCP006 are sub-programs called internally. They have been staged and must be included in the functional specification but do not have direct menu entries.

3. **Last Modified 2026:** BCP003 was modified on 16/07/2026 (most recent in this codebase). The modification changes SMS scheduling to use the batch activation date/time rather than a computed date. This is a significant behavioral change and must be highlighted in the Modification History section.

4. **Singapore-specific:** The mobile number validation enforces '+65' country code for internationally-formatted numbers. This is a Singapore-specific constraint.

5. **SMS Integration:** This module writes to MKTSMH/MKTSMD which are part of the Marketing SMS Engine. The actual SMS dispatch is handled externally by that engine once MKTSMH status is 'A' (Active). The BCP module only schedules the send.

6. **No CLP for BCP001/BCP002:** BCP001 and BCP002 are called directly from the menu without a CLP wrapper. Only BCP004 has a CLP (BCP004CL) which simply sets the mode to 'I' (Inquiry) and calls BCP004.

7. **Diagram Images:** Per dry run rules, no diagram images are rendered. Mermaid blocks are included as placeholders in all documents. Diagrams to be rendered separately before final document assembly.
