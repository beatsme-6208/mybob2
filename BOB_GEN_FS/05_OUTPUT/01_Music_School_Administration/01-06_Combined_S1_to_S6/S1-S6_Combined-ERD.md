# S No 1-6 Combined Entity-Relationship Diagram (ERD)

**Project:** Yamaha Music (Asia) AS/400 Reverse Engineering -- Music School Administration
**Document:** 3 of 4 -- `S1-S6_Combined-ERD.md`
**Created:** 2026-12-17
**Programs covered:**

| S No | Program | Function |
|---|---|---|
| 1 | SGM534CL / SGM534 | Opening Hour Code Maintenance (header) |
| 2 | SGM535CL / SGM535 | Opening Hour Information (time-slot details) |
| 3 | KSC502CL / KSC502 | Upload KIOSK Course Schedule (batch) |
| 4 | SGM570CL / SGM570 | Discount Master Maintenance |
| 5 | SGM571CL / SGM571 | Discount Details Maintenance |
| 6 | SGM607CL / SGM607 | School Operation Hours Maintenance |

**Content source:** the four source analyses in `_analysis\` (SGM534_535.md, KSC502.md,
SGM570_571.md, SGM607.md), sections 10 (Database Analysis) and 18 (ERD Entities and
Relationships) of each, plus the staged source inventory in `CHECKPOINT.md` Section 3.
No existing 05_OUTPUT documents were used for content.

**Conventions:**

- Entity names in this document and in the mermaid diagram are BUSINESS terms. Physical
  file/field names appear in parentheses or in the "Physical Field" column only.
- Fields/types marked "(inferred)" were derived from RPG F-specs, DDS usage, or calling
  conventions because the physical file definition was not available to the analysis.
  Where a definition was subsequently located in the staging area during assembly, this is
  noted explicitly (Section 7).
- "Unable to determine from source code." is used wherever the analyses state it.
- ASCII only. No diagram images were rendered; the mermaid block below is the diagram.

---

## 1. Purpose and Scope

This document presents ONE unified entity-relationship picture across all six programs of
S No 1-6. Although the programs serve three different business functions, they share
several master entities:

- **Opening hours function (SGM534/SGM535):** maintains Opening Hours Header and Opening
  Hours Detail (time slots), validated against Day Code and Opening Hour Type code tables.
- **School operation hours (SGM607):** maintains School Operation Hour records that
  reference the SAME Opening Hours Header (plus a Closing Hour Header) maintained in the
  opening-hours function.
- **Discounts (SGM570/SGM571):** maintains Discount Master and Discount Detail records,
  gated by operator user-group membership (EDU/HRD).
- **Kiosk schedule upload (KSC502):** a non-interactive batch program that wipes and
  rebuilds two upload files (Kiosk Schedule Header/Detail) from the Kiosk Course Schedule
  master, reading Course, Class, Course Control, Fee Term, Course Unit Fee and Charge
  reference data.

Shared entities reused across programs (Section 6): School User, Menu User Profile, Menu
Control, Opening Hours Header, Fee Term, School.

Scope limits: only entities actually touched by the six programs (and their directly
called helpers SGM536, SGM547, SGM548, SGM549, SGM572, SGM573, SPM576, SPM744, SGM580)
are included. Consumers of the kiosk upload files, the SGM574CL/SGM613CL print programs,
and callers of KSC502CL are outside the staged source; Unable to determine from source code.

---

## 2. Business Glossary of Entities

Physical names are shown in parentheses for traceability only; they are NOT the entity
names used in the diagram.

| # | Business Entity | Physical File | Domain | Definition Status | What It Is |
|---|---|---|---|---|---|
| 1 | Opening Hours Header | SGMOPH | Opening hours | Confirmed -- PF staged | A named set of opening hours, identified by a 3-character code, with description and audit trail |
| 2 | Opening Hours Detail | SGMOPD | Opening hours | Confirmed -- PF staged | One day/time slot of an opening-hours code: day, start time, end time, type. No audit fields |
| 3 | Day Code Table | SZDAYC via TBLF03/TBLF04 | Opening hours | Not staged -- inferred | Reference table of valid day-of-week codes with description and active flag |
| 4 | Opening Hour Type Table | SOPTYP via TBLF03/TBLF04 | Opening hours | Not staged -- inferred | Reference table of valid opening-hour type codes with description and active flag |
| 5 | School Operation Hour | SGMOPN | Operation hours | Confirmed -- PF staged | A school's operating period (start date, optional end date) with an opening-hour and a closing-hour code |
| 6 | Closing Hour Header | SGMCLH | Operation hours | Definition located in `_SUBPROGRAMS\` during assembly; analysis D field table matches it | A named set of closing hours, identified by a 3-character code, with description and audit trail. Maintenance program is outside this document set |
| 7 | School | TBLSTR | Operation hours | Definition located in `_SUBPROGRAMS\` during assembly; analysis D field table matches it | Store/school master; source of the school name |
| 8 | School User | SCHUSR | Shared / security | Confirmed -- PF staged | JDA school user (operator): number, name, password, audit. Source of audit user names and of the SGM580 authority check |
| 9 | EDU User Group Membership | EDUUSR | Discounts / security | Not staged in module folder -- inferred per analysis C; definition located in `_SUBPROGRAMS\` during assembly | Membership list of operators in the EDU user group |
| 10 | HRD User Group Membership | HRDUSR | Discounts / security | Not staged in module folder -- inferred per analysis C; definition located in `_SUBPROGRAMS\` during assembly | Membership list of operators in the HRD user group (with supervisor flag) |
| 11 | Discount Master | SGMDSH | Discounts | Not staged in module folder -- inferred per analysis C; definition located in `_SUBPROGRAMS\` during assembly | A discount definition: code, description, short name, student type, authorised user group, audit |
| 12 | Discount Detail | SGMDSD | Discounts | Not staged in module folder -- inferred per analysis C; definition located in `_SUBPROGRAMS\` during assembly | A level-range line of a discount: level from, level to, rate |
| 13 | Discount Master Short Name Index | SGMDSHL1 | Discounts | Not staged in module folder -- inferred per analysis C; definition located in `_SUBPROGRAMS\` during assembly | Logical view of Discount Master keyed on Short Name; enforces short-name uniqueness. Same data as entity 11 -- shown as an access path, not a separate node |
| 14 | Student Type Code Table | SDSSTY via TBLF03/TBLF04 | Discounts | Not staged -- inferred | Reference table of valid student-type codes with description and active flag |
| 15 | User Group Code Table | SDSUSR via TBLF03/TBLF04 | Discounts | Not staged -- inferred | Reference table of valid authorised-user-group codes with description and active flag |
| 16 | Kiosk Course Schedule | KSCKLD (PF) + KSCKLDL2 (LF, active-only view) | Kiosk upload | Confirmed -- PF and LF staged | A course slot published for the kiosk: store, course, unit, publish/remove dates, day, times, capacity, status |
| 17 | Kiosk Schedule Header | KSCKSH | Kiosk upload | Confirmed -- PF staged | Upload output: one row per store+course group with the group's birth-date range and course description. Wiped and rebuilt each run |
| 18 | Kiosk Schedule Detail | KSCKSD | Kiosk upload | Confirmed -- PF staged | Upload output: one row per uploaded class slot with fees, GST, counts and birth-date range. Wiped and rebuilt each run |
| 19 | Class | SGMCLS | Kiosk upload | Not staged in module folder -- inferred per analysis B; definition located in `_SUBPROGRAMS\` during assembly | The taught class a schedule row points to: status, actual start date, last billing month, reserved count, fee term code |
| 20 | Course | SGMCCA | Kiosk upload | Not staged in module folder -- inferred per analysis B; definition located in `_SUBPROGRAMS\` during assembly | Course master entry carrying the student age range (age from / age to) |
| 21 | Course Control | SGMCCTL1 | Kiosk upload | Not staged in module folder -- inferred per analysis B; LF definition located in `_SUBPROGRAMS\` during assembly | Course-level control: course number, fee term code, course description |
| 22 | Fee Term | SGMFTM | Kiosk upload / shared | Not staged in module folder per analysis B; PF located in `04_School_Fee_Term_Table\` and `_SUBPROGRAMS\` during assembly | Billing term: fee term code, months to charge, charges indicator, starting month |
| 23 | Course Unit Fee | SGMCUF | Kiosk upload | Not staged in module folder -- inferred per analysis B; definition located in `_SUBPROGRAMS\` during assembly | Effective-dated fee table per course unit / store / peak flag: tuition plus three add-on fees |
| 24 | Charge | SGMCHG | Kiosk upload | Not staged -- inferred per analysis B; no definition located during assembly | Charge amount table used for the deposit lookup: charge number, store, base, course, effective dates, amount |
| 25 | Course Base | SGMCCT | Kiosk upload | Not staged in module folder -- inferred per analysis B; definition located in `_SUBPROGRAMS\` during assembly | Course-to-base mapping used by SPM744 charge lookup (not exercised from KSC502, which passes course 0) |
| 26 | School Option | OPTIONS | Kiosk upload | Not staged in module folder -- inferred per analysis B; definition located in `_SUBPROGRAMS\` during assembly | System option values: GST codes, registration fee, deposit charge number (codes 7503, 8202, 8252, 9396) |
| 27 | Menu User Profile | MENUPRF | Shared / security | Definition located in `_SUBPROGRAMS\` during assembly; analysis D field table matches it | Maps an AS/400 user profile to a JDA user number; source of audit user values in SGM607 and KSC502 |
| 28 | Menu Control | MENUCTL | Shared / display | Definition located in `_SUBPROGRAMS\` during assembly; analysis D field table matches it | Menu/system control record chained on key 1 by every program for banner text (system name, screen name). Display only -- not modelled as a data-relationship node |
| 29 | Run Date | INVDAT (overridden to NEXTDATE) | Kiosk upload | INVDAT definition located in staging (SST930 folder); NEXTDATE not located -- inferred per analysis B | Current-date file read via DAT508; supplies the run date for all KSC502 comparisons |

---

## 3. Unified Mermaid erDiagram

Legend: solid line = relationship confirmed by staged code (key usage, CHAIN/SETLL keys,
cascade delete, validated foreign keys). Dotted line = inferred, indirect, or audit-only
relationship. Attribute comments use business field names; no parentheses and no question
marks appear inside the block.

```mermaid
erDiagram
    "Opening Hours Header" {
        string SOPCOD PK "Opening Hour Code"
        string SOPDSC "Description"
        int SOHCDT "Created Date YMD"
        int SOHCTI "Created Time"
        int SOHCID FK "Created By school user number"
        int SOHUDT "Updated Date YMD"
        int SOHUTI "Updated Time"
        int SOHUID FK "Updated By school user number"
    }
    "Opening Hours Detail" {
        string SOPCOD PK "Opening Hour Code"
        string SOPDAY PK "Day Code"
        int SOPSTI PK "Start Time HHMM"
        int SOPETI "End Time HHMM"
        string SOPTYP "Opening Hour Type"
    }
    "Day Code Table" {
        string DayCode PK "Valid day code, table SZDAYC"
        string DayDescription "Day description"
        string ActiveFlag "Valid and active flag, inferred"
    }
    "Opening Hour Type Table" {
        string TypeCode PK "Valid type code, table SOPTYP"
        string TypeDescription "Type description"
        string ActiveFlag "Valid and active flag, inferred"
    }
    "School Operation Hour" {
        int STRNUM PK "School Number"
        int STREDT PK "Operation Start Date YMD"
        int STRNDT "Operation End Date YMD, zero means open ended"
        string SOPCOD FK "Opening Hour Code"
        string SCLCOD FK "Closing Hour Code"
        int SOPCDT "Created Date"
        int SOPCTI "Created Time"
        int SOPCID FK "Created By JDA user number"
        int SOPUDT "Updated Date"
        int SOPUTI "Updated Time"
        int SOPUID FK "Updated By JDA user number"
    }
    "Closing Hour Header" {
        string SCLCOD PK "Closing Hour Code"
        string SCLDSC "Description"
        int SLHCDT "Created Date"
        int SLHCID FK "Created By"
        int SLHUDT "Updated Date"
        int SLHUID FK "Updated By"
    }
    "School" {
        int STRNUM PK "Store or School Number"
        string STRNAM "School Name"
    }
    "School User" {
        int SCHNUM PK "User Number"
        string SCHNAM "User Name"
        string SCHPAS "User Password"
    }
    "EDU User Group Membership" {
        int UserNumber PK "User Number, name and type inferred per analysis"
        string UserName "User Name"
    }
    "HRD User Group Membership" {
        int UserNumber PK "User Number, name and type inferred per analysis"
        string UserName "User Name"
        string SupervisorFlag "Staff, Supervisor or Manager level"
    }
    "Discount Master" {
        int SDSCDE PK "Discount Code"
        string SDSDSC "Description"
        string SDSHRT UK "Short Name, unique via short name index"
        string SDSSTY FK "Student Type"
        string SDSUSR FK "Authorised User Group, E or H"
        int SDSCDT "Created Date"
        int SDSCID FK "Created By school user number"
        int SDSUDT "Updated Date"
        int SDSUID FK "Updated By school user number"
    }
    "Discount Detail" {
        int SDSCDE PK "Discount Code"
        int SDSLVF PK "Discount Level From, zero allowed"
        int SDSLVT "Discount Level To"
        decimal SDSRAT "Discount Rate"
    }
    "Student Type Code Table" {
        string StudentType PK "Valid student type code, table SDSSTY"
        string Description "Type description"
        string ActiveFlag "Valid and active flag, inferred"
    }
    "User Group Code Table" {
        string UserGroup PK "Valid user group code, table SDSUSR"
        string Description "Group description"
        string ActiveFlag "Valid and active flag, inferred"
    }
    "Kiosk Course Schedule" {
        string KSCSTR PK "Store Code"
        string KSCSTD PK "Publish Date"
        string KSCRVD PK "Remove Date"
        string KSCCSN PK "Course Code"
        string KSCCSU PK "Course Unit"
        int KSCCRU FK "Course Unit Number"
        string KSCPEK "Peak Flag"
        int KSCPYP "Payment Period"
        string KSCCTY "Course Type, I or G"
        string KSCDTE "Schedule Date"
        string KSCDAY "Day of Week"
        int KSCSTM "Start Time"
        int KSCETM "End Time"
        int KSCCLS FK "Class Number"
        int KSCALC "Allocated Count"
        int KSCRGC "Registered Count"
        int KSCBLC "Balance Count"
        string KSCSTS "Record Status, A active or I inactive"
    }
    "Kiosk Schedule Header" {
        string KSHTRN PK "Store Number"
        string KSHCSN PK "Course Code"
        string KSHBDF PK "Birth Date From, group minimum"
        string KSHBDT "Birth Date To, group maximum"
        string KSHCDS "Course Description"
        int KSHCCM FK "Creation By user value"
    }
    "Kiosk Schedule Detail" {
        string KSDTRN PK "Store Number"
        string KSDCSN PK "Course Code"
        string KSDDCD PK "Day Code"
        int KSDSTH PK "Start Time"
        int KSDENH PK "End Time"
        string KSDSDT PK "Schedule Date"
        string KSDCSU "Course Unit"
        int KSDCLS "Class Number, not in primary key"
        int KSDBLC "Available Count"
        decimal KSDCSA "Course Fee without GST"
        decimal KSDCGS "Course Fee GST"
        decimal KSDRGA "Registration Fee without GST"
        decimal KSDDPA "Deposit without GST"
        string KSDBDF "Birth Date From"
        string KSDBDT "Birth Date To"
        int KSDCCM FK "Creation By user value"
    }
    "Class" {
        int ClassNumber PK "Class Number, key field name not stated in analysis"
        string ClassStatus "A active"
        string ClassActualStartDate "YYYYMMDD"
        int LastBillingMonth "YYYYMM"
        int ReservedCount "Released when a schedule is ended"
        string FeeTermCode FK "Passed to billing month computation"
    }
    "Course" {
        int CourseUnitNumber PK "Course Unit Number, key field name not stated in analysis"
        int AgeFrom "Age range lower bound"
        int AgeTo "Age range upper bound"
    }
    "Course Control" {
        int SGCNUM PK "Course Number"
        string SGCFTM FK "Fee Term Code"
        string SGCDSC "Course Description"
    }
    "Fee Term" {
        int SFTCHC PK "Fee Term Code"
        int SFTMNU "Number of Months Charge"
        string SFTIND "Charges Indicator, C continue or O once in comments only"
        string SFTSTN "Starting Month"
    }
    "Course Unit Fee" {
        int CourseUnitNumber PK "Course Unit Number, key field name not stated in analysis"
        int StoreNumber PK "Store Number, zero means all-store row"
        string PeakFlag PK "Peak Flag, key field name not stated in analysis"
        string SCFSDT "Fee Start Date, zero means open"
        string SCFEDT "Fee End Date, zero treated as 99999999"
        decimal SCFTUT "Tuition Fee"
        decimal SCFFAC "Additional Fee 1"
        decimal SCFMSC "Additional Fee 2"
        decimal SCFASF "Additional Fee 3"
    }
    "Charge" {
        int SHGNUM PK "Charge Number"
        int SHTRNM PK "Store Number, zero means all-store row"
        int SHBSNM PK "Base Number"
        int SHGCNM PK "Course Number"
        decimal SHAMTA "Charge Amount"
        string SHGSDT "Effective Start Date"
        string SHGEDT "Effective End Date, zero treated as 99999999"
    }
    "Course Base" {
        int CourseNumber PK "Course Number, key field name not stated in analysis"
        int SGBNUM "Base Number"
    }
    "School Option" {
        int OptionCode PK "Question or Option Number, key field name not stated in analysis"
        string CTLQAL "Alpha Value, GST codes"
        int CTLQNV "Numeric Value, registration fee and deposit charge number"
    }
    "Menu User Profile" {
        string MENPRF PK "AS/400 User Profile"
        int MENUSR "JDA User Number, source of audit user value"
    }
    "Opening Hours Header" ||--o{ "Opening Hours Detail" : "code owns many day time slots"
    "Opening Hours Detail" }o--|| "Day Code Table" : "day code validated active"
    "Opening Hours Detail" }o--|| "Opening Hour Type Table" : "type code validated active"
    "Opening Hours Header" }o--|| "School User" : "created and updated by school user"
    "School Operation Hour" }o--|| "Opening Hours Header" : "references opening hour code"
    "School Operation Hour" }o--|| "Closing Hour Header" : "references closing hour code"
    "School Operation Hour" }o--|| "School" : "school number validated"
    "School Operation Hour" }o..|| "Menu User Profile" : "audit user number from profile"
    "Discount Master" ||--o{ "Discount Detail" : "code owns non overlapping level ranges"
    "Discount Master" }o--|| "School User" : "updated by school user"
    "Discount Master" }o--|| "Student Type Code Table" : "student type validated"
    "Discount Master" }o--|| "User Group Code Table" : "authorised user group validated"
    "Discount Master" }o..o{ "EDU User Group Membership" : "group E records gated to EDU members"
    "Discount Master" }o..o{ "HRD User Group Membership" : "group H records gated to HRD members"
    "Kiosk Course Schedule" ||--o| "Kiosk Schedule Detail" : "active in window row uploads at most one detail"
    "Kiosk Schedule Header" ||--o{ "Kiosk Schedule Detail" : "store and course group"
    "Kiosk Course Schedule" }o--|| "Class" : "class number"
    "Kiosk Course Schedule" }o--|| "Course" : "course unit number"
    "Kiosk Course Schedule" }o--|| "Course Control" : "course code gate"
    "Kiosk Course Schedule" }o--|| "Course Unit Fee" : "fee effective on schedule date, store row then all store row"
    "Course" ||--o{ "Course Unit Fee" : "fee rows per course unit, inferred"
    "Course Control" }o--|| "Fee Term" : "fee term code gate"
    "Class" }o--|| "Fee Term" : "fee term code for billing month"
    "Kiosk Schedule Detail" }o..|| "Charge" : "deposit amount via option 8252 charge number"
    "Course Base" }o..|| "Charge" : "base lookup support, not exercised from KSC502"
    "Kiosk Schedule Detail" }o..|| "School Option" : "fee, GST and deposit parameters sourced at run time"
    "Kiosk Schedule Header" }o..|| "Menu User Profile" : "audit user value derived at run time"
```

---

## 4. Entity Field Tables

Format per the analysis standard: Business Field Name | Physical Field | Type | Key | Notes.
Entities whose PF was not staged for the analysis are marked; "(inferred)" types were
derived from RPG/DDS usage per the analyses.

### 4.1 Opening Hours Domain (SGM534 / SGM535)

**Opening Hours Header (SGMOPH) -- confirmed, PF staged**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Opening Hour Code | SOPCOD | 3A | Yes (K) | File key; unique |
| Description | SOPDSC | 40A | No | |
| Created Date | SOHCDT | P 8 0 | No | Stored YMD (YYYYMMDD) -- DAT507 converts screen DMY to YMD before storage |
| Created Time | SOHCTI | P 6 0 | No | HHMMSS (from TIME) |
| Created By | SOHCID | P 5 0 | No | School user number |
| Updated Date | SOHUDT | P 8 0 | No | Stored YMD; converted to DMY for display |
| Updated Time | SOHUTI | P 6 0 | No | HHMMSS |
| Updated By | SOHUID | P 5 0 | No | School user number; CHAINed to SCHUSR.SCHNUM for name display |

**Opening Hours Detail (SGMOPD) -- confirmed, PF staged; UNIQUE key**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Opening Hour Code | SOPCOD | 3A | Yes (K, 1st) | References Opening Hours Header.SOPCOD |
| Day Code | SOPDAY | 1A | Yes (K, 2nd) | Valid values from Day Code Table (SZDAYC) |
| Start Time | SOPSTI | P 4 0 | Yes (K, 3rd) | HHMM; validated 0800-2100 in SGM535 |
| End Time | SOPETI | P 4 0 | No | HHMM; validated 0800-2200 and >= start in SGM535 |
| Opening Hour Type | SOPTYP | 1A | No | Valid values from Opening Hour Type Table (SOPTYP) |
| (no audit fields) | n/a | n/a | n/a | File has no created/updated date-time-user fields; no audit trail is written |

**Day Code Table (SZDAYC) -- NOT staged; fields inferred from TBLF03/TBLF04 calling conventions**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Day Code | TBLVAL | (inferred) 6A | Yes | Table name 'SZDAYC'; '?' entry resolves to first valid value via TBLF03 |
| Day Description | TBLDSC | (inferred) 35A | No | Shown on screens and reports |
| Active Flag | TBLYN | (inferred) 1A | No | 'Y' = valid and active (TBLF04); field not found in the staged generic table file definition -- see Section 7 |

**Opening Hour Type Table (SOPTYP) -- NOT staged; fields inferred**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Type Code | TBLVAL | (inferred) 6A | Yes | Table name 'SOPTYP' |
| Type Description | TBLDSC | (inferred) 35A | No | Shown on screens and reports |
| Active Flag | TBLYN | (inferred) 1A | No | 'Y' = valid and active |

### 4.2 School Operation Hours Domain (SGM607)

**School Operation Hour (SGMOPN) -- confirmed, PF staged; key STRNUM + STREDT**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNUM | P 3 0 | Yes (K, 1st) | Validated against School (TBLSTR) |
| Operation Hr Start Date | STREDT | P 8 0 | Yes (K, 2nd) | YMD |
| Operation Hr End Date | STRNDT | P 8 0 | No | YMD; 0 = open-ended; must be >= start date |
| Opening Hr Code | SOPCOD | 3A | No | FK to Opening Hours Header.SOPCOD |
| Closing Hr Code | SCLCOD | 3A | No | FK to Closing Hour Header.SCLCOD |
| Created Date | SOPCDT | P 8 0 | No | YMD |
| Created Time | SOPCTI | P 6 0 | No | HHMMSS |
| Created By | SOPCID | P 5 0 | No | JDA user number (Menu User Profile.MENUSR; 0 if no profile) |
| Updated Date | SOPUDT | P 8 0 | No | YMD |
| Updated Time | SOPUTI | P 6 0 | No | HHMMSS |
| Updated By | SOPUID | P 5 0 | No | JDA user number |

**Closing Hour Header (SGMCLH) -- analysis D field table; definition located in `_SUBPROGRAMS\` during assembly (matches analysis)**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Closing Hr Code | SCLCOD | 3A | Yes (K) | |
| Description | SCLDSC | 40A | No | |
| Created Date | SLHCDT | P 8 0 | No | |
| Created Time | SLHCTI | P 6 0 | No | |
| Created By | SLHCID | P 5 0 | No | |
| Updated Date | SLHUDT | P 8 0 | No | |
| Updated Time | SLHUTI | P 6 0 | No | |
| Updated By | SLHUID | P 5 0 | No | |

**School (TBLSTR) -- analysis D field table; definition located in `_SUBPROGRAMS\` during assembly (matches analysis)**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store/School Number | STRNUM | P 3 0 | Yes (K) | |
| Store/School Name | STRNAM | 30A | No | Displayed as the school name in SGM607 |
| (other ~48 fields) | STADD1..STWILL | various | No | Not referenced by SGM607 |

### 4.3 Shared Security and Operator Entities

**School User (SCHUSR) -- confirmed, PF staged**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | P 5 0 | Yes (K) | Matches audit fields (SOHCID/SOHUID, SDSCID/SDSUID) and SGM580 output |
| User Name | SCHNAM | 30A | No | Displayed as Last Updated By in SGM534 and SGM570; NOT resolved in SGM607 (always blank -- see Section 7) |
| User Password | SCHPAS | 12A | No | Referenced by SGM580 (staged) |
| Created Date | SCHCDT | P 8 0 | No | |
| Created Time | SCHCTI | P 6 0 | No | |
| Created By | SCHCID | P 5 0 | No | |
| Updated Date | SCHUDT | P 8 0 | No | |
| Updated Time | SCHUTI | P 6 0 | No | |
| Updated By | SCHUID | P 5 0 | No | |

Note: SGM580 also reads user access level (SCHUAL) and program access level (SCHPAL)
during the authority check; field definitions beyond those named in analysis A were not
reproduced here.

**EDU User Group Membership (EDUUSR) -- NOT staged in module folder; inferred per analysis C (key name not staged, 50-char inferred from PARM). Definition located in `_SUBPROGRAMS\` during assembly confirms EDUNUM packed 5 0 as key**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | EDUNUM | P 5 0 | Yes (K) | CHAIN by the school user number (INNUMB/INNUMA); found = operator is an EDU user. Key field name and type inferred per analysis; `_SUBPROGRAMS` definition confirms EDUNUM |
| User Name | EDUNAM | 30A | No | Not referenced by SGM570/SGM571; from `_SUBPROGRAMS` definition |
| User Password | EDUPAS | 12A | No | Not referenced by SGM570/SGM571; from `_SUBPROGRAMS` definition |
| Audit fields | EDUCDT, EDUCTI, EDUCID, EDUUDT, EDUUTI, EDUUID | 8/6/5 | No | From `_SUBPROGRAMS` definition; not referenced by the analysed programs |

**HRD User Group Membership (HRDUSR) -- NOT staged in module folder; inferred per analysis C; definition located in `_SUBPROGRAMS\` during assembly confirms HRDNUM packed 5 0 as key**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | HRDNUM | P 5 0 | Yes (K) | CHAIN by the school user number; found = operator is an HRD user. Inferred per analysis; `_SUBPROGRAMS` definition confirms HRDNUM |
| User Name | HRDNAM | 30A | No | Not referenced by SGM570/SGM571 |
| Supervisor Flag | HRDUPR | 1A | No | 'C' staff, 'S' supervisor, 'M' manager (per definition comments); not referenced by the analysed programs |
| Audit fields | HRDCDT, HRDCTI, HRDCID, HRDUDT, HRDUTI, HRDUID | 8/6/5 | No | Not referenced by the analysed programs |

**Menu User Profile (MENUPRF) -- analysis D field table; definition located in `_SUBPROGRAMS\` during assembly (matches analysis)**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile (AS/400 ID) | MENPRF | 10A | Yes (K) | Chained by the job USERID in SGM607 and KSC502; also used by SGM580 |
| Default Menu | MENDEF | 6A | No | |
| Default Job Desc | MENJBD | 10A | No | |
| Override OutQ | MENPRQ | 10A | No | |
| User Override JobQ | MENUJQ | 10A | No | |
| Default G/L Company | MENCMP | P 3 0 | No | |
| User Number | MENUSR | P 5 0 | No | Source of the audit user number (INUSR#) in SGM607; in KSC502 used only when the profile is MISSING (see Section 7 finding) |

**Menu Control (MENUCTL) -- display only; analysis D field table; definition located in `_SUBPROGRAMS\` during assembly (matches analysis). Analyses A and C did not have the definition and marked the key as not staged**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name | CTLNAM | 40A | Inferred (key chained on literal '1'; no K spec visible in analysis D excerpt) | Meaning of key value '1': Unable to determine from source code |
| System Name Centered | CTLCTR | 40A | No | Banner text on screens |
| Short Name | CTLSHT | 10A | No | |
| Screen Name | CTLSCR | 78A | No | Footer screen id |
| Fastpath User 01-05 | CTLUS1..CTLUS5 | 10A each | No | |

Usage note: every one of the six programs chains MENUCTL on key 1 at start-up and does
NOT test the not-found result (KSC502 chains it but uses no fields).

### 4.4 Discount Domain (SGM570 / SGM571)

All discount PFs were NOT staged in the module folder; analysis C derived the fields below
from RPG F-specs/DDS usage and marked types inferred. During assembly, PF definitions for
SGMDSH, SGMDSD and SGMDSHL1 were located in `_SUBPROGRAMS\` and they corroborate every
inferred type below (see Section 7).

**Discount Master (SGMDSH) -- inferred per analysis C; corroborated by `_SUBPROGRAMS` definition**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Discount Code | SDSCDE | Numeric (2,0; inferred) | Yes (primary K) | CHAIN/SETLL/SETGT/READ/READP key; allocated as highest existing + 1 (or 1 if empty) |
| Discount Description | SDSDSC | Alphanumeric (40; inferred) | No | Mandatory |
| Short Name | SDSHRT | Alphanumeric (4; inferred) | Logical key of SGMDSHL1 | Uniqueness enforced by CHAIN on the short-name index; mandatory |
| Student Type | SDSSTY | Alphanumeric (2; inferred) | No | Code table 'SDSSTY'; '?' resolves to first valid code |
| Authorised User Group | SDSUSR | Alphanumeric (1; inferred) | No | Code table 'SDSUSR'; 'E' = EDU only, 'H' = HRD only; drives ERR,11/12/13 gates |
| Created Date | SDSCDT | Numeric date YYYYMMDD (8,0; inferred) | No | Set at create |
| Created Time | SDSCTI | Numeric time HHMMSS (6,0; inferred) | No | Set at create |
| Created By | SDSCID | Numeric (5,0; inferred) | No | School user number |
| Last Updated Date | SDSUDT | Numeric date YYYYMMDD (8,0; inferred) | No | Set at update |
| Last Updated Time | SDSUTI | Numeric time HHMMSS (6,0; inferred) | No | Set at update |
| Last Updated By | SDSUID | Numeric (5,0; inferred) | No | School user number; CHAINed to SCHUSR for name display |

**Discount Detail (SGMDSD) -- inferred per analysis C; corroborated by `_SUBPROGRAMS` definition; UNIQUE key SDSCDE + SDSLVF**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Discount Code | SDSCDE | Numeric (2,0; inferred) | Yes (key part 1) | References Discount Master.SDSCDE; cascade-deleted with the master |
| Discount Level From | SDSLVF | Numeric (2,0; inferred) | Yes (key part 2) | May be 0 since change 090910; not editable on SCRN2 |
| Discount Level To | SDSLVT | Numeric (2,0; inferred) | No | Must be >= Level From; ranges must not overlap for the same code |
| Discount Rate | SDSRAT | Numeric (5,2; inferred) | No | Must be > 0 and <= 100 |
| (no audit fields) | n/a | n/a | n/a | Per analysis C field usage; no audit columns are referenced |

**Discount Master Short Name Index (SGMDSHL1) -- inferred per analysis C; definition located in `_SUBPROGRAMS\` during assembly**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Short Name | SDSHRT | Alphanumeric (4) | Yes (logical key) | CHAIN by short name for the uniqueness check (ERR,5) |
| (full master record) | all SGMDSH fields via record format RSGMDSH | as SGMDSH | No | RSGMDSH is used for UPDAT and DELET; WRITER/DELET also performed directly on SGMDSH |

**Student Type Code Table (SDSSTY) -- NOT staged; inferred**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Type Code | TBLVAL | (inferred) | Yes | Table name 'SDSSTY'; '?' resolves to first valid code via TBLF03 |
| Description | TBLDSC | (inferred) | No | |
| Active Flag | TBLYN | (inferred) | No | 'Y' = valid; TBLYN not found in the staged generic table file definition -- see Section 7 |

**User Group Code Table (SDSUSR) -- NOT staged; inferred**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Group Code | TBLVAL | (inferred) | Yes | Table name 'SDSUSR'; known values 'E' (EDU) and 'H' (HRD) |
| Description | TBLDSC | (inferred) | No | |
| Active Flag | TBLYN | (inferred) | No | 'Y' = valid |

### 4.5 Kiosk Schedule Upload Domain (KSC502)

**Kiosk Course Schedule (KSCKLD) -- confirmed, PF staged; key KSCSTR + KSCSTD + KSCRVD + KSCCSN + KSCCSU**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School/Store Code | KSCSTR | Char(3) | Yes | Source of KSDTRN/KSHTRN |
| KIOSK Publish Date | KSCSTD | Char(8) | Yes | YYYYMMDD; must be <= run date to upload |
| KIOSK Remove Date | KSCRVD | Char(8) | Yes | YYYYMMDD; must be > run date; forced to run date when the schedule is ended |
| Course Code | KSCCSN | Char(8) | Yes | Chained to Course Control |
| Course Unit | KSCCSU | Char(8) | Yes | Copied to KSDCSU |
| Course Unit Number | KSCCRU | Num(6,0) | No | Chained to Course; fee lookup key part |
| Peak/Non Peak Flag | KSCPEK | Char(1) | No | Fee lookup key part |
| Payment Period | KSCPYP | Num(2,0) | No | 1 drives Period Type label |
| Course Type | KSCCTY | Char(1) | No | 'I' Individual, 'G' Group (per comment) |
| Schedule Date | KSCDTE | Char(8) | No | Fee effective-date test; copied to KSDSDT |
| Day of Week | KSCDAY | Char(1) | No | Copied to KSDDCD; part of the active-only logical view key |
| Start Time | KSCSTM | Num(4,0) | No | Copied to KSDSTH |
| End Time | KSCETM | Num(4,0) | No | Copied to KSDENH |
| Monthly Fee w/o GST | KSCFEE | Num(7,2) | No | Not referenced in staged RPG (fee re-computed via GETFEE) |
| Birth Date From | KSCBDF | Char(8) | No | Overridden by CMPBFD result |
| Birth Date To | KSCBDT | Char(8) | No | Overridden by CMPBFD result |
| Class Number | KSCCLS | Num(8,0) | No | Chained to Class |
| Allocated Count | KSCALC | Num(3,0) | No | Balance = allocated - registered |
| Registered Count | KSCRGC | Num(3,0) | No | |
| Balance Count | KSCBLC | Num(3,0) | No | DDS colhdg verbatim: 'Balance count' (sic); zeroed when schedule ended; released to Class reserved count |
| Record Status | KSCSTS | Char(1) | No | 'A' active, 'I' inactive |
| Created Date | KSCCDT | Char(8) | No | Not updated by KSC502 |
| Created Time | KSCCTI | Num(6,0) | No | Not updated by KSC502 |
| Created By | KSCCID | Num(5,0) | No | Not updated by KSC502 |
| Updated Date | KSCUDT | Char(8) | No | Set to run date when ended |
| Updated Time | KSCUTI | Num(6,0) | No | Set to run time when ended |
| Updated By | KSCUID | Num(5,0) | No | Set to the audit user value when ended |

The active-only logical view (KSCKLDL2) selects KSCSTS = 'A' and is keyed
KSCSTR + KSCCSN + KSCCSU + KSCDAY + KSCSTM + KSCDTE; it is an access path over the same
data, not a separate entity.

**Kiosk Schedule Header (KSCKSH) -- confirmed, PF staged; key KSHTRN + KSHCSN + KSHBDF**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | KSHTRN | Char(3) | Yes | = store code |
| Course Code | KSHCSN | Char(8) | Yes | = KSCCSN |
| Course Description | KSHCDS | Char(40) | No | = Course Control description when the chain is found |
| Birth Date From | KSHBDF | Char(8) | Yes | Group minimum of detail birth-date-from values |
| Birth Date To | KSHBDT | Char(8) | No | Group maximum of detail birth-date-to values |
| Creation Date | KSHCCD | Char(8) | No | Run date |
| Creation Time | KSHCCH | Num(6,0) | No | Run time |
| Creation By | KSHCCM | Num(5,0) | No | Audit user value (INUSR#) |

**Kiosk Schedule Detail (KSCKSD) -- confirmed, PF staged; key KSDTRN + KSDCSN + KSDDCD + KSDSTH + KSDENH + KSDSDT**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | KSDTRN | Char(3) | Yes | = KSCSTR |
| Course Code | KSDCSN | Char(8) | Yes | = KSCCSN |
| Course Unit | KSDCSU | Char(8) | No | = KSCCSU |
| Day Code | KSDDCD | Char(1) | Yes | = KSCDAY |
| Start Time | KSDSTH | Num(4,0) | Yes | = KSCSTM |
| End Time | KSDENH | Num(4,0) | Yes | = KSCETM |
| Payment Period | KSDPYP | Num(2,0) | No | = Fee Term months |
| Period Type | KSDTYP | Char(5) | No | Label slot 1 (payment period = 1) or slot 2; exact DSC layout: Unable to determine from source code |
| Course Type | KSDCTY | Char(10) | No | Label slot 3 ('I') or slot 4 ('G') |
| Schedule Date | KSDSDT | Char(8) | Yes | = KSCDTE |
| Class Number | KSDCLS | Num(8,0) | No | = KSCCLS; NOT in the primary key (see Section 7) |
| Allocated Count | KSDALC | Num(3,0) | No | = KSCALC |
| Registered Count | KSDRGC | Num(3,0) | No | = KSCRGC |
| Reserve Count | KSDRSC | Num(3,0) | No | Written as 0 |
| Available Count | KSDBLC | Num(3,0) | No | KSCALC - KSCRGC |
| GST Rate | KSDGRT | Num(5,2) | No | Rate for the School Option 7503 GST code |
| Course Fee w/o GST | KSDCSA | Num(7,2) | No | Course Unit Fee total x payment period |
| Course Fee GST | KSDCGS | Num(7,2) | No | Fee GST x payment period |
| Registration Fee w/o GST | KSDRGA | Num(7,2) | No | = School Option 8202 value |
| Registration Fee GST | KSDRGS | Num(7,2) | No | reg fee x course GST rate / 100 |
| Deposit w/o GST | KSDDPA | Num(7,2) | No | Charge lookup result for the charge number in School Option 8252 |
| Deposit GST | KSDDGS | Num(7,2) | No | deposit x deposit GST rate (School Option 9396) / 100 |
| Birth Date From | KSDBDF | Char(8) | No | CMPBFD result |
| Birth Date To | KSDBDT | Char(8) | No | CMPBFD result |
| Creation Date | KSDCCD | Char(8) | No | Run date |
| Creation Time | KSDCCH | Num(6,0) | No | Run time |
| Creation By | KSDCCM | Num(5,0) | No | Audit user value (INUSR#) |
| Updated Date | KSDCUD | Char(8) | No | Run date (stamped same as creation) |
| Updated Time | KSDCUH | Num(6,0) | No | Run time |
| Updated By | KSDCUM | Num(5,0) | No | Audit user value (INUSR#) |

### 4.6 Kiosk Reference Entities (all inferred per analysis B from RPG usage; not staged in the module folder)

**Class (SGMCLS)**

| Business Field Name | Physical Field | Type (inferred) | Key (as used) | Notes |
|---|---|---|---|---|
| Class Number | (key field name not stated in analysis) | Numeric | KSCCLS | Chained by KSC502 UPDCLD and CMPBFD |
| Class Status | SCLSTS | Char(1) | | 'A' active; missing or inactive ends the schedule |
| Class Actual Start Date | SCLASD | Char(8) | | YYYYMMDD; /100 = start year-month |
| Last Billing Month | SCLLST | Num(6,0) | | YYYYMM; re-computed via SPM576 when 0 or before start YM |
| Reserved Count | SCLRES | Num | | Reduced by the balance count when a schedule is ended |
| Fee Term Code | SCTCHC | Char(2) | | Passed to SPM576 |
| Update audit | SCLUDT, SCLUTI, SCLUID | | | Stamped on reserved release |

**Course (SGMCCA)**

| Business Field Name | Physical Field | Type (inferred) | Key (as used) | Notes |
|---|---|---|---|---|
| Course Unit Number | (key field name not stated in analysis) | Numeric | KSCCRU | Chained in CMPBFD |
| Age From | SGAAFR | Num | | Age range lower bound |
| Age To | SGAATO | Num | | Age range upper bound; >= 13 removes the birth-date lower bound |

**Course Control (SGMCCTL1)**

| Business Field Name | Physical Field | Type (inferred) | Key (as used) | Notes |
|---|---|---|---|---|
| Course Number | SGCNUM | Num(6,0) | KSCCSN | Upload gate: missing course skips the record |
| Fee Term Code | SGCFTM | Char(2) | | Chained to Fee Term; missing fee term skips the record |
| Course Description | SGCDSC | Char(40) | | Copied to KSHCDS |

**Fee Term (SGMFTM) -- PF located in `04_School_Fee_Term_Table\` during assembly; fields below per analysis B, corroborated by that definition**

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Fee Term Code | SFTCHC | Char(2) / P 2 0 | Yes (K) | Chained by SGCFTM / SCTCHC |
| Fee Term Months | SFTMNU | Num(2,0) | No | Payment period (WMTH); DDS colhdg 'No. Of Month Charge' |
| Billing Indicator | SFTIND | Char(1) | No | 'C' continue / 'O' once (only in SPM576 comments; branches commented out) |
| Fee Term Starting Month | SFTSTN | Num(2,0) | No | DDS colhdg 'Starting Month'; only referenced in commented-out SPM576 logic |
| Fee Term Description | SFTDSC | Char(40) | No | From the located definition; not referenced by KSC502 |

**Course Unit Fee (SGMCUF)**

| Business Field Name | Physical Field | Type (inferred) | Key (as used) | Notes |
|---|---|---|---|---|
| Course Unit Number | (key part; field name not stated in analysis) | | part 1 of fee key | KEYFEE = course unit + store + peak |
| Store Number | (key part; field name not stated in analysis) | | part 2 | 0 = all-store fallback row |
| Peak Flag | (key part; field name not stated in analysis) | | part 3 | |
| Fee Start Date | SCFSDT | Char(8) | | 0 = open |
| Fee End Date | SCFEDT | Char(8) | | 0 treated as 99999999 |
| Tuition Fee | SCFTUT | Num(7,2) | | Summed into the fee total |
| Additional Fee 1 | SCFFAC | Num(7,2) | | Summed into the fee total |
| Additional Fee 2 | SCFMSC | Num(7,2) | | Summed into the fee total |
| Additional Fee 3 | SCFASF | Num(7,2) | | Summed into the fee total |

**Charge (SGMCHG) -- NOT staged; no definition located during assembly; inferred per analysis B**

| Business Field Name | Physical Field | Type (inferred) | Key (as used) | Notes |
|---|---|---|---|---|
| Charge Number | SHGNUM | | part 1 | 0 = no amount returned |
| Store Number | SHTRNM | | part 2 | 0 = all-store row |
| Base Number | SHBSNM | | part 3 | |
| Course Number | SHGCNM | | part 4 | |
| Charge Amount | SHAMTA | Num(7,2) | | Returned as the deposit amount |
| Effective Start Date | SHGSDT | Char(8) | | 0 treated as open |
| Effective End Date | SHGEDT | Char(8) | | 0 treated as 99999999 |

**Course Base (SGMCCT)**

| Business Field Name | Physical Field | Type (inferred) | Key (as used) | Notes |
|---|---|---|---|---|
| Course Number | (key field name not stated in analysis) | | course # | Base lookup in SPM744; not exercised from KSC502 (course 0 passed) |
| Base Number | SGBNUM | | | |

**School Option (OPTIONS)**

| Business Field Name | Physical Field | Type (inferred) | Key (as used) | Notes |
|---|---|---|---|---|
| Option Code | CTLQS# per located definition; analysis B did not name the key field | Num | 7503, 8202, 8252, 9396 | Meanings inferred from context only; no staged options documentation |
| Option Alpha Value | CTLQAL | Char(2) | | GST codes for 7503 and 9396 |
| Option Numeric Value | CTLQNV | Packed | | Registration fee (8202); deposit charge number (8252) |

**Run Date (INVDAT / NEXTDATE)**

| Business Field Name | Physical Field | Type (inferred) | Key (as used) | Notes |
|---|---|---|---|---|
| Current Date | DATCUR | Num(6,0) | Key 1 | Read by DAT508 after the CL overrides INVDAT with NEXTDATE; INVDAT.pf located in the SST930 staging folder during assembly (DATCUR 6 0, DATCEN 1 0); NEXTDATE definition not located -- Unable to determine from source code |

---

## 5. Relationships

### 5.1 Confirmed relationships (evidenced by staged source keys, CHAIN/SETLL usage, or enforced deletes)

| # | Relationship | Cardinality | Via | Evidence (program) |
|---|---|---|---|---|
| R1 | Opening Hours Header -> Opening Hours Detail | 1:N | SOPCOD | SGM535 header-existence check; SGM534 cascade delete (SETLL/READE/DELET loop) |
| R2 | Opening Hours Detail -> Day Code Table | N:1 | SOPDAY = SZDAYC code | SGM535 TBLF04 validation (must be active); '?' resolution via TBLF03 |
| R3 | Opening Hours Detail -> Opening Hour Type Table | N:1 | SOPTYP = SOPTYP code | SGM535 TBLF04 validation (must be active) |
| R4 | Opening Hours Header -> School User | N:1 | SOHCID / SOHUID = SCHNUM | SGM534 writes the school user number as audit; CHAIN SCHUSR for the updated-by name |
| R5 | School Operation Hour -> Opening Hours Header | N:1 | SOPCOD = SGMOPH.SOPCOD | SGM607 validates and displays the description; SGM534's disabled pre-delete usage check was based on this |
| R6 | School Operation Hour -> Closing Hour Header | N:1 | SCLCOD = SGMCLH.SCLCOD | SGM607 validates and displays the description |
| R7 | School Operation Hour -> School | N:1 | STRNUM = TBLSTR.STRNUM | SGM607 validates the school code and displays the name |
| R8 | Discount Master -> Discount Detail | 1:N | SDSCDE | SGM570 Cmd 24 cascade-deletes all details; SGM571 overlap validation scans details per code |
| R9 | Discount Master -> School User | N:1 | SDSUID = SCHNUM | SGM570 writes the school user number as audit; CHAIN SCHUSR for the updated-by name |
| R10 | Discount Master -> Student Type Code Table | N:1 | SDSSTY = SDSSTY code | SGM570 TBLF04 validation; SGM571 description display |
| R11 | Discount Master -> User Group Code Table | N:1 | SDSUSR = SDSUSR code | SGM570 TBLF04 validation; 'E'/'H' values drive the group gates |
| R12 | Kiosk Course Schedule -> Kiosk Schedule Detail | 1:0..1 (as processed) | store + course + unit + day + times + schedule date | KSC502 main loop: each active, in-window master row produces at most one detail row |
| R13 | Kiosk Schedule Header -> Kiosk Schedule Detail | 1:N | store number + course code | KSC502 CRTCSH writes one header per store+course group; details accumulate under it |
| R14 | Kiosk Course Schedule -> Class | N:1 | KSCCLS = class number | KSC502 UPDCLD/CMPBFD CHAIN SGMCLS |
| R15 | Kiosk Course Schedule -> Course | N:1 | KSCCRU = course unit number | KSC502 CMPBFD CHAIN SGMCCA |
| R16 | Kiosk Course Schedule -> Course Control | N:1 | KSCCSN = course number | KSC502 upload gate; missing course skips the record |
| R17 | Kiosk Course Schedule -> Course Unit Fee | N:1 (effective-dated) | course unit + store + peak | KSC502 GETFEE SETLL/READE: store row first, then all-store row (store 0) |
| R18 | Course Control -> Fee Term | N:1 | SGCFTM = fee term code | KSC502 upload gate; missing fee term skips the record |
| R19 | Class -> Fee Term | N:1 | SCTCHC = fee term code | KSC502 UPDCLD passes the code to SPM576 |
| R20 | School Operation Hour / Kiosk audit user -> Menu User Profile | N:1 (audit, non-key) | MENUPRF.MENUSR = SOPCID/SOPUID | SGM607 CHAIN MENUPRF by USERID; KSC502 CHAIN MENUPRF by USERID for INUSR# |

### 5.2 Inferred / logical / indirect relationships (not enforced by database keys in staged source)

| # | Relationship | Cardinality | Via | Basis and caveats |
|---|---|---|---|---|
| I1 | Discount Master -> EDU User Group Membership | logical N:M gate | SDSUSR = 'E' and operator membership in EDUUSR | SGM570 ERR,11/ERR,13 gate record access and value entry; enforced in RPG logic, not by keys |
| I2 | Discount Master -> HRD User Group Membership | logical N:M gate | SDSUSR = 'H' and operator membership in HRDUSR | Same pattern as I1; SGM571 imposes NO group restriction of its own |
| I3 | Kiosk Schedule Detail -> Charge | N:1 (indirect, constant per run) | deposit charge number from School Option 8252 matched to Charge (store 0, base 0, course 0) | SPM744 lookup; the link runs through the School Option value, not a stored key on the detail row |
| I4 | Course Base -> Charge | N:1 lookup support | course # to base # in SPM744 | Not exercised from KSC502, which passes course 0 |
| I5 | Course -> Course Unit Fee | 1:N | course unit number (+ store and peak per fee row) | Implied by the GETFEE key structure; analysis B lists it as inferred |
| I6 | Kiosk Schedule Detail -> School Option | parameter sourcing at run time | OPTIONS 7503/8202/8252/9396 | Fee, GST and deposit amounts are computed and stamped at run time; no stored FK |
| I7 | Kiosk Schedule Header/Detail audit user -> Menu User Profile | audit, non-key | INUSR# derivation | KSC502 logic: when the MENUPRF profile IS found INUSR# = 0; when NOT found a value derived from MENUSR is used (see Section 7 finding -- inverted relative to SGM607) |
| I8 | Menu Control -> all programs | display only | key '1' chain | Banner text only; result never tested; not a data relationship. Meaning of key value '1': Unable to determine from source code |

---

## 6. Shared / Reused Entities

| Entity | Reused by | How |
|---|---|---|
| Opening Hours Header | SGM534 (maintain), SGM535 (read: validation + description), SGM607 (read: validation + description), SGM547 search (called by SGM534 Cmd 03, SGM535 Cmd 02, SGM607 Cmd 02), SGM536 batch print | The same physical file serves both the opening-hours module and school-operation-hours validation |
| Opening Hours Detail | SGM535 (maintain), SGM534 (cascade delete on header delete), SGM548 search (called by SGM535 Cmd 03 and SGM547 'I' enquiry), SGM536 batch print | Time slots are only maintained in SGM535 |
| School User | SGM534 (updated-by name), SGM570 (updated-by name), SGM580 (authority check behind SGM534CL, SGM570CL, SGM571CL) | Operator identity and audit-name resolution |
| Menu User Profile | SGM607 (INUSR# audit value), KSC502 (INUSR# audit value), SGM580 (400-user-to-school-user mapping) | Bridge between AS/400 profile and JDA user number |
| Menu Control | All six programs (SGM534, SGM535, KSC502, SGM570, SGM571, SGM607) | Chained on key 1 at start-up for banner/control text; result never tested; KSC502 uses no fields |
| Fee Term | KSC502 (upload gate + payment period WMTH), SPM576 (billing-month computation), indirectly Class and Course Control via their fee-term codes | The only entity staged outside the KSC502 module folder (`04_School_Fee_Term_Table\`) |
| School | SGM607 (name validation/lookup via TBLSTR); KSC502 uses the store code as a plain value but does NOT chain TBLSTR | Store identity in operation hours vs kiosk schedules |
| Run Date | KSC502 only (via DAT508 reading INVDAT overridden to NEXTDATE) | Single source of the run date for all comparisons |
| Code tables via TBLF03/TBLF04 | SGM535 (SZDAYC, SOPTYP), SGM570/SGM571 (SDSSTY, SDSUSR), SGM536/SGM548/SGM572/SGM573 (descriptions) | Generic table-lookup programs over per-table code files |
| DEV500 lock prompt | SGM535 (SGMOPD), SGM570 (SGMDSH), SGM571 (SGMDSD), SGM607 (SGMOPN) | Record-in-use audit prompt; DEV504CL (lock-holder lookup) not staged |

---

## 7. Data Quality Findings and Gaps

### 7.1 Staging gaps and assembly-time verification

The checkpoint (Section 3) lists the following PFs as NOT staged in the module folders.
During assembly of this ERD, the staging area was re-checked; results:

| File | Checkpoint status | Assembly-time finding |
|---|---|---|
| SGMDSH, SGMDSD, SGMDSHL1 | Not staged (discount module) | PF/LF definitions FOUND in `01_SOURCE_FILE_LOCAL\_SUBPROGRAMS\`; they corroborate every field type analysis C inferred. Fields above remain marked "inferred per analysis C" for traceability |
| EDUUSR, HRDUSR | Not staged (discount module) | Definitions FOUND in `_SUBPROGRAMS\`. Note: analysis C inferred a 50-char key from the RPG parameter; the definitions show packed 5 0 keys (EDUNUM / HRDNUM) |
| SGMCLH, TBLSTR, MENUCTL, MENUPRF | Not staged (SGM607 module) | Definitions FOUND in `_SUBPROGRAMS\`; analysis D already used them (its field tables match). Treated as confirmed |
| SGMCLS, SGMCCA, SGMCCTL1, SGMFTM, SGMCUF, SGMCCT, OPTIONS | Not staged in the KSC502 module folder (analysis B) | Definitions FOUND in `_SUBPROGRAMS\` (SGMFTM also in `04_School_Fee_Term_Table\`). Fields above remain as analysis B inferred them from RPG usage |
| SGMCHG (Charge) | Not staged | No definition located anywhere in staging -- fields remain fully inferred |
| INVDAT / NEXTDATE | Not staged | INVDAT.pf located in the SST930 staging folder (DATCUR 6 0); NEXTDATE not located -- Unable to determine from source code |
| Code table files SZDAYC, SOPTYP, SDSSTY, SDSUSR | Not staged | Not located in staging. Only the generic table file TBLFLD.pf was found (TBLNAM 6, TBLVAL 6, TBLDSC 35, TBLDEF 1). IMPORTANT: the staged TBLFLD definition has TBLDEF ('Y IF DEFAULT') and does NOT contain the TBLYN active flag that TBLF04 is called with -- the active-flag semantics are inferred from the calling convention only |
| KSC502 DSPF | N/A | Correctly absent -- KSC502 is a non-interactive batch/upload program (confirmed by analysis B) |
| SGM613CL (SGM607 print), SGM574CL (discount print), SBMPGM | Placeholder or not staged | Report layouts and submission mechanics not verifiable -- Unable to determine from source code |
| Caller of KSC502CL; consumer of KSCKSH/KSCKSD | Not staged | Unable to determine from source code |

### 7.2 Data-quality findings visible in the entity model

| # | Finding | Impact |
|---|---|---|
| DQ-01 | Opening Hours Detail (SGMOPD) and Discount Detail (SGMDSD) carry NO audit fields (no created/updated date-time-user) | No traceability of who created or changed a time slot or a discount level range; the header records carry the audit only |
| DQ-02 | SGM607 never resolves the updated-by NAME (no SCHUSR lookup); the WOPUIT display field is always blank, unlike SGM534/SGM570 which do resolve it | Inconsistent operator display across the two modules that share audit conventions |
| DQ-03 | KSC502 audit logic is inverted relative to SGM607: when the MENUPRF profile IS found, INUSR# = 0; when it is NOT found, a value derived from MENUSR is used | Audit user values on KSCKSH/KSCKSD/KSCKLD/SGMCLS may be 0 for known users and derived values for unknown ones |
| DQ-04 | Kiosk Schedule Detail (KSCKSD) primary key omits Class Number, but the class number is written as a data field; two classes on the same store+course+day+times+schedule date would collide on the unforced WRITER | Unhandled file record-check error would abort the run (analysis B E-001) |
| DQ-05 | SPM576 billing-month computation is entirely commented out in staged source; KSC502 re-calls it in a loop while the returned month is before the class start YM | Potential infinite loop in the deactivation branch when the class last billing month is 0 or below class start YM (analysis B E-004) |
| DQ-06 | SGM534's pre-delete check that an opening hour code is not used in School Operation Hours exists only as a DISABLED source block; error message 04 ("Opening hour code exist in sch operation hour table.") is unreachable | A header can be deleted (with cascade delete of its details) while a School Operation Hour still references its code -- referential integrity relies on convention only |
| DQ-07 | KSC502.rpg has NO D-spec section in staged source; IF/ENDIF imbalance in the main loop and CMPBFD | Staged file appears incomplete or altered; field definitions and the DSC label layout are not verifiable -- Unable to determine from source code |
| DQ-08 | Every program chains MENUCTL on key '1' without testing the not-found indicator; the discount programs additionally never populate the CTLCTR/CTLSCR display fields from the RPG source | A missing control record degrades silently; banner behaviour for SGM570/SGM571 depends on code outside the analysed sources |
| DQ-09 | Course Unit Fee and Charge lookups silently produce zero amounts when no effective-dated row matches (KSDCSA/KSDCGS = 0; deposit = 0) | Fee/deposit data-quality risk with no error surfaced (KSC502 has no error handling at all) |
| DQ-10 | Code-table active flag (TBLYN) does not exist in the only staged generic table file definition (TBLFLD has TBLDEF instead) | Validation semantics of TBLF04 rest on the calling convention; table contents and exact flag semantics not verifiable |
| DQ-11 | Audit date convention differs by domain: opening-hours/discount/operation-hours files store YMD dates converted via DAT507, while KSCKLD/KSCKSH/KSCKSD store Char(8) YYYYMMDD values stamped from SYSDAT | Cross-domain date joins require format awareness |
| DQ-12 | Menus/libraries are unqualified throughout: library of all programs and files is not stated in staged source | Unable to determine from source code |

### 7.3 Items that remain "Unable to determine from source code."

- Meaning of MENUCTL key value '1' (analysis D).
- Exact DSC label values at positions 1-4 for Period Type / Course Type in KSCKSD (only the trailing comment is visible: 01 Month, 02 Mths, 03 Individual, 04 Group).
- Meanings of School Option codes 7503/8202/8252/9396 beyond the inferred use (GST code, registration fee, deposit charge number, deposit GST code).
- Class (SGMCLS), Course (SGMCCA), Course Control (SGMCCTL1) and Course Unit Fee (SGMCUF) primary-key FIELD names as used by KSC502 (analysis B did not name them; chained by value).
- Library names for all programs and files.
- NEXTDATE file definition and the caller/scheduler of KSC502CL; the kiosk-side consumer of KSCKSH/KSCKSD.
- Exact permitted day-code value range in SZDAYC (error message says "between 1 to 7" but validation is against the not-staged table).