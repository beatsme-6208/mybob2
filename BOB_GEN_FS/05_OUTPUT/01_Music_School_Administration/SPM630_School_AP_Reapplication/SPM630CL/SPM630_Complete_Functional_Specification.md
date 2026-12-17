# SPM630 -- Complete Functional Specification

**Module:** School AP Re-application Request
**Primary Program:** SPM630CL / SPM630
**Display File:** SPM630FM
**Menu Description:** School AP Re-application
**Source Library:** BIBASSRC/SCSRC

---

## 1. Overview

SPM630 is an interactive OPM RPG program that allows an authorised school user to re-apply an
existing Advance Payment (AP) credit balance held for a student against a new purpose. The three
supported application targets are:

1. A specific course class fee (by class number and student start date)
2. A deposit obligation (section 2 -- full payment required)
3. Registration fee, administration fee, or GIRO surcharge (section 3)

The program presents a single-screen request form (SCRN1). After all validations pass and the user
presses Cmd 07 (Accept), the program acquires a record lock on the student and calls SPM631CL to
display the confirmation screen. No data is committed in SPM630 itself.

---

## 2. Source Information

| Item | Value |
|---|---|
| Program | SPM630 |
| Controller | SPM630CL |
| Display file | SPM630FM |
| Source file | BIBASSRC/SCSRC |
| Original author | TEECH |
| Original date | 19 Oct 2001 |
| Last modified | 27 Oct 2015 (TAYLH -- cross-school AP authorisation) |

---

## 3. Modification History

| Date | Author | Description |
|---|---|---|
| Oct 2001 | TEECH | Initial creation |
| Nov 2004 | TEECH | Allow deposit re-application to course fee or new deposit payment |
| Jan 2005 | TEECH | Allow AP of deposit by any school (not just authorised school) |
| May 2006 | TEECH | Block re-application when GIRO payment is in progress |
| Mar 2008 | TEECH | Re-compile for additional SPMGOD fields (SGINUM, SGISEQ); cater for re-application to deposit where AR was recognised previously |
| May 2009 | TEECH | Allow application to Reg Fee, Admin Surcharge, GIRO Admin (must be full amount); check both ECMLCK and SSTLCK for record locking |
| Aug 2012 | TEECH | Discount calculation changed from percentage to amount-based |
| Oct 2015 (271015) | TAYLH | Allow re-apply if applying school is authorised (cross-school AP check via SPMRAH/SPMRADL1) |
| Mar 2020 (060320) | TAYLH | Allow re-apply if AP status is Waiting (W) and balance > 0 |

---

## 4. Program Entry and Parameters

**CLP Controller (SPM630CL):**

```
CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
```

- Authenticates the user at minimum access level 1 for program SPM630.
- If authentication fails (CANCOD <> 'OK'), the program ends without calling SPM630.
- On success, calls SPM630 passing school number (&INNBR).

**RPG Entry (SPM630):**

```
*ENTRY PLIST: INNUMB (5,0) -- school number passed from CLP
```

---

## 5. Files Used

| File | Type | Key | Usage |
|---|---|---|---|
| SPM630FM | Workstn | -- | Display file (SCRN1) |
| MENUCTL | Input | Key 1 | Company number |
| SSTMSX | Input | Student# | Student name lookup |
| SPMRPHL1 | Input LF | Student#, Type | AP record scan |
| SSTMTM | Input | Student#, Class#, StartDate | Student class enrolment |
| SCHUAL | Input | School# | School authorisation |
| SGMCLS | Input | Class# | Class to course unit mapping |
| SGMCCU | Input | CourseUnitNum | Course short name |
| SGMCUF | Input | CourseUnit, School, PeakPeriod | Course unit fee schedule |
| SPMIVHL1 | Input LF | Student#, Type | Deposit invoice header scan |
| SPMAUDL4 | Input LF | Student#, Type, Class#, StartDate, BillingMonth | Audit payment scan |
| SPMGODL4 | Input LF | Student#, Class#, StartDate | GIRO outstanding detail scan |
| SPMGOH | Input | BatchNumber | GIRO batch header |
| SPMRAH | Input LF | School# | Re-application header (from Oct 2015) |
| SPMRADL1 | Input LF | RefundNumber | Re-application detail (from Oct 2015) |
| SPMIVD | Input | InvoiceNumber | Invoice detail lines |
| ECMLCK | Update | MembershipNum | CRM membership record lock |
| SSTLCK | Update | Student# | Student record lock |
| SSTMST | Input | Student# | Student master (locked for update) |
| MKTCIDL1 | Input LF | Source, Reference | CRM membership ID map |
| OPTIONS | Update | OptionKey 8241 | Sequence counter for lock |
| SYSEMP | Input | CompanyNum, EmployeeID | Employee name for lock conflict message |
| GLCNTL | Input | -- | Company number |

---

## 6. Screen Layout

**Record Format: SCRN1** (green-screen title: 'School AP Re-application')

```
SPM630                [School Control Centre Name]           Date: dd/mm/ccyy
                     School AP Re-application                Time: hh:mm:ss

Student Number....: [________]  [Student Name_______________]

Please Select Only One Of The Below For AP Application
Total Available AP: [9,999.99]

   1. Specify Class To Apply To> [________] [Course Name___________________]

      Class Number......: [________]
      Student Start Date: [________]  (dd/mm/yyyy)

   2. Application To DEPOSIT>     (X=To Select)
      Please Mark Here..: [_]  ( Full Payment Is Needed )
      DEPOSIT Amount....: [9,999.99]

   3. Application To RegFee/AdminFee/GIROSurcharge>  (X=To Select)
      Please Mark Here..: [_]  ( Full Payment Is Needed )

[Error / Warning message line]
Cmd 01 = Return    Cmd 03 = Srch Student AP    Cmd 04 = Srch Stud Class
Cmd 05 = View Outstding   Cmd 06 = Srch Student    Cmd 07 = Accept
```

---

## 7. Program Flow

```
START:
  EXFMT SCRN1
  |
  +-- Cmd 01 (Return) --> Release ECMLCK + SSTLCK locks --> END (LR)
  |
  +-- Cmd 03 (Srch Student AP) --> CALL SPM632 --> populate STUDEN, TYPE
  |
  +-- Cmd 04 (Srch Stud Class) --> validate STUDEN not zero
  |     --> CALL SST604 --> populate CLS#, STDDTE (DMY)
  |     --> CHAIN SGMCLS for class-to-unit; CHAIN SGMCCU for course name
  |
  +-- Cmd 05 (View Outstanding) --> validate STUDEN not zero; validate STUDEN in SSTMSX
  |     --> CALL SPM938 (view outstanding)
  |
  +-- Cmd 06 (Srch Student) --> CALL SST501 --> populate STUDEN
  |
  +-- [Enter / Cmd 07 (Accept)] -->
        Validate STUDEN not zero
        Validate STUDEN in SSTMSX
        Scan SSTMTM for active class records
        Scan SPMRPHL1 for AP records (status A or W, balance > 0)
          --> For each: check SCHUAL cross-school if applicable (Oct 2015 logic)
          --> Accumulate APAMT
        Validate APAMT > 0
        [If CLS# provided]
          Validate STDDTE is valid date (CALL IDATE via DAT505)
          Validate class record active in SSTMTM
          CALL FUTURE subroutine --> read SGMCUF for monthly fee
          Apply half-fee rules (joined after 15th / class ends before 16th)
          CALL DISCNT subroutine --> CALL SST609 for discount rate/amount
          Compute CURBAL
        CALL CHKDPT subroutine --> scan SPMIVHL1/SPMIVD for deposit amounts
        Validate application target selection (DEP/OTHER exclusive, one-at-a-time)
        Check SPMGODL4/SPMGOH for Waiting GIRO (block if found)
        Validate target-specific amounts (deposit full payment, etc.)
        CALL CHKMEM subroutine:
          Lock SSTMST
          Write/update SSTLCK
          Check/write ECMLCK (CRM membership lock)
        [If NKG -- Cmd 07 not pressed] --> GOTO START
        CALL SPM631CL (confirmation screen)
        Release ECMLCK + SSTLCK
        Clear fields --> GOTO START
```

---

## 8. Business Rules

*Refer to the Business Rules Wiki document:*
[`SPM630-Business-Rules-Wiki.md`](SPM630-Business-Rules-Wiki.md)

| Rule | Summary |
|---|---|
| BR-001 | School-Level Access Required |
| BR-002 | Student Number Is Mandatory Before Any Action |
| BR-003 | Student Must Exist in the System |
| BR-004 | AP Balance Calculated from Active AP Records |
| BR-005 | Authorised Refund Must Not Be Completed |
| BR-006 | School Must Match for Cross-School Re-application |
| BR-007 | Class Number and Student Start Date Required Together |
| BR-008 | Student Start Date Must Be a Valid Calendar Date |
| BR-009 | Student Must Have an Active Class Record |
| BR-010 | Class Must Have a Payable Fee |
| BR-011 | Exactly One Application Target Must Be Selected |
| BR-012 | Deposit Application Requires Existing Deposit Record |
| BR-013 | Deposit Amount Must Be Fully Covered by AP Balance |
| BR-014 | RegFee/AdminFee/GIRO Surcharge Application Requires Outstanding Balance |
| BR-015 | Class and Deposit Cannot Be Selected Simultaneously |
| BR-016 | Re-application Blocked If GIRO Payment In Progress |
| BR-017 | Student Record Must Not Be Locked by Another User |
| BR-018 | Acceptance Passes All Details to Confirmation Screen |

---

## 9. User Stories

*Refer to the User Stories document:*
[`SPM630-User-Stories.md`](SPM630-User-Stories.md)

| Story | Summary |
|---|---|
| US-001 | Authorised School Login |
| US-002 | Identify the Student |
| US-003 | View Available Advance Payment Balance |
| US-004 | Apply AP to Course Class Fee |
| US-005 | Select Application Target and Validate |
| US-006 | Lock Student Record and Proceed to Confirmation |

---

## 10. Sub-programs Called

| Program | Location | Purpose |
|---|---|---|
| SGM580 | SCSRC | School user authentication (called from CLP) |
| SPM632 | SCSRC | Search student AP records (Cmd 03) |
| SST604 | SCSRC | Search student active classes (Cmd 04) |
| SPM938 | SCSRC | View student outstanding balances (Cmd 05) |
| SST501 | SCSRC | Search student by number (Cmd 06) |
| SPM631CL | SCSRC | AP re-application confirmation screen (on Accept) |
| SST609 | SCSRC | Student discount rate/amount lookup (DISCNT subroutine) |
| DEV500 | CTLSRC | Record lock warning screen |
| DAT508 | CTLSRC | Get system date |
| DAT507 | CTLSRC | Date format conversion (DMY <-> YMD) |
| DAT505 | CTLSRC | Date with century conversion |
| IDATE | CTLSRC | Date validation |

---

## 11. Indicators Used

| Indicator | Purpose |
|---|---|
| *IN21 | Student Number field error highlight |
| *IN22 | Class Number field error highlight |
| *IN23 | Deposit section field error highlight |
| *IN24 | Student Start Date field error highlight |
| *IN25 | Other Fees section field error highlight |
| *IN13 | No active class found for student |
| *IN56 | Class not found in SSTMTM |
| *IN68 | ECMLCK record found (for delete before exit) |
| *IN71 | ECMLCK record found (for update/write logic) |
| *IN12 | SSTLCK record not found |
| *IN95 | SSTMST record locked by another user |
| *IN98 | End of SPMRPHL1 / SPMIVHL1 scan |
| *IN99 | General chain not-found indicator |
| *INLR | End of program |
| *INKA (KA) | Cmd 01 -- Return |
| *INKB (KB) | Cmd 02 -- not shown on screen |
| *INKC (KC) | Cmd 03 -- Srch Student AP |
| *INKD (KD) | Cmd 04 -- Srch Stud Class |
| *INKE (KE) | Cmd 05 -- View Outstanding |
| *INKF (KF) | Cmd 06 -- Srch Student |
| *INKG (KG) | Cmd 07 -- Accept |
| *IN88 | Roll Up |
| *IN89 | Roll Down |

---

## 12. Error Messages

| # | Message Text | Trigger |
|---|---|---|
| 01 | Student Number must not be blank ! | Student# = zero before action |
| 02 | Student Number is not exist, please check ! | Student# not found in SSTMSX |
| 03 | Student Class record not found, please check ! | SSTMTM class record not found |
| 04 | Please key in both Student# and Class# ! | (legacy -- not triggered in current flow) |
| 05 | Class# must not be blank ! | (legacy) |
| 06 | This student does not have any AP amount for Re-Apply ! | No qualifying AP records |
| 07 | O/S for student not exist, pls contact ITD for assistance! | (legacy) |
| 08 | Please take out CLASS to Apply ! Application is for DEPOSIT! | (legacy) |
| 09 | Please mark by 'X' only ! | Invalid character in DEP or OTHER field |
| 10 | Deposit is unpaid, please re-apply AP to DEPOSIT first ! | AP < deposit amount |
| 11 | AP amt is insufficient for Deposit Payment, apply to others! | AP < deposit |
| 12 | Please select only one from 1, 2, 3 for Application ! | Multiple or no targets selected |
| 13 | There is no Deposit to apply ! Apply to class instead ! | No deposit record found |
| 14 | Please specify Student Start Date ! | Class# present but STDDTE = zero |
| 15 | Invalid Date entered. | IDATE validation failed |
| 16 | Student Class not Active, please check ! | SSMCED = SSMCSD (zero-length class) |
| 17 | No PAYMENT required for CLASS selected ! | MTHFEE <= 0 at billing month |
| 18 | GIRO payment is in PROGRESS, Re-application not allowed! | Waiting GIRO found in SPMGODL4 |
| 19 | Student current month O/S is missing, please check ! | (legacy) |
| 20 | Student has no RegFee/AdmFee/GIROSurcharge to apply ! | RGAMT + AGAMT + ADAMT = 0 |
| 21 | Student has no DEPOSIT to apply ! | DPAMT = 0 |
| 22 | Please check who is accessing student record before proceed! | SSTMST locked / SSTLCK conflict |
| 23 | Member is currently in use by [user] | ECMLCK held by different terminal |
| 24 | Authorised refund status shown 'Completed', pls check. | SPRSTF not A or W (Oct 2015 path) |
| 25 | School authorised to refund not same as class school. | WPOSTR <> 0 and STRNUM <> WPOSTR |

---

## 13. Database Files Reference

| File | Type | Physical/Logical | Business Entity |
|---|---|---|---|
| SSTMSX | PF | Physical | Student Master (name) |
| SPMRPHL1 | LF | Logical over SPMRPH | Advance Payment Record |
| SSTMTM | PF | Physical | Student Class Enrolment |
| SCHUAL | PF | Physical | School User Access Level |
| SGMCLS | PF | Physical | Course Class Master |
| SGMCCU | PF | Physical | Course Unit |
| SGMCUF | PF | Physical | Course Unit Fee Schedule |
| SPMIVHL1 | LF | Logical over SPMIVH | Invoice Header |
| SPMIVD | PF | Physical | Invoice Detail |
| SPMAUDL4 | LF | Logical over SPMAUD | Audit Payment |
| SPMGODL4 | LF | Logical over SPMGOD | GIRO Outstanding Detail |
| SPMGOH | PF | Physical | GIRO Batch Header |
| SPMRAH | LF | Logical | Re-application Header (Oct 2015) |
| SPMRADL1 | LF | Logical | Re-application Detail (Oct 2015) |
| ECMLCK | PF | Physical | CRM Membership Lock |
| SSTLCK | PF | Physical | Student Lock |
| SSTMST | PF | Physical | Student Master (lock) |
| MKTCIDL1 | LF | Logical | CRM Customer ID Map |
| OPTIONS | PF | Physical | System Control Options |
| SYSEMP | PF | Physical | Employee Master |
| GLCNTL | PF | Physical | GL Control (company number) |
| MENUCTL | PF | Physical | Menu Control |

---

## 14. Known Gaps and Limitations

| Item | Description |
|---|---|
| SPM631CL not read | The confirmation program source (SPM631CL / SPM631) has been staged but not analysed in this specification. The confirmation screen behaviour is out of scope for this document. |
| Legacy error messages | Messages 04, 05, 07, 08, 19 have no active code paths in the current source; they appear to be from an earlier version of the program. |
| Partial deposit | Full deposit payment is enforced; partial AP-to-deposit application is not supported. |
| SPMRPH physical | The underlying physical file for SPMRPHL1 (SPMRPH) was not analysed; field definitions are inferred from RPG I-specs. |

---

## 15. Security

| Item | Detail |
|---|---|
| Authentication | SGM580 called from CLP; minimum level 1 for 'SCH' group |
| Program name passed | 'SPM630' passed to SGM580 (matches actual program name) |
| Record locking | SSTLCK + ECMLCK used to prevent concurrent student updates |
| Authority object | AUT(*EXCLUDE) implied by project standard; no explicit CLP authority override |

---

## 16. Dependencies

| Program | Type | Called From | Purpose |
|---|---|---|---|
| SGM580 | CLP utility | SPM630CL | Authentication |
| SPM632 | RPG | SPM630 (Cmd 03) | Student AP search |
| SST604 | RPG | SPM630 (Cmd 04) | Student class search |
| SPM938 | RPG | SPM630 (Cmd 05) | Outstanding view |
| SST501 | RPG | SPM630 (Cmd 06) | Student search |
| SPM631CL | CLP | SPM630 (Accept) | Confirmation screen |
| SST609 | RPG | SPM630 (DISCNT) | Discount lookup |
| DEV500 | RPG | SPM630 (CHKMEM) | Lock warning |
| DAT508 | RPG | SPM630 (init) | System date |
| DAT507 | RPG | SPM630 (multiple) | Date conversion |
| DAT505 | RPG | SPM630 (date validation) | Date with century |
| IDATE | RPG | SPM630 (date validation) | Date validation |

---

## 17. Appendix A -- Source Files Downloaded for This Document

| File | Source | Downloaded |
|---|---|---|
| SPM630CL.CLP | BIBASSRC/SCSRC | YES -- today (17 Dec 2026) |
| SPM630.RPG | BIBASSRC/SCSRC | YES -- today (17 Dec 2026) |
| SPM630FM.DSPF | BIBASSRC/SCSRC | YES -- today (17 Dec 2026) |
| SPM632.RPG | BIBASSRC/SCSRC | YES -- today (17 Dec 2026) |
| SPM631CL.CLP | BIBASSRC/SCSRC | YES -- today (17 Dec 2026) |
| SPM631.RPG | BIBASSRC/SCSRC | YES -- today (17 Dec 2026) |
| SPM631FM.DSPF | BIBASSRC/SCSRC | YES -- today (17 Dec 2026) |

All other sub-programs (SGM580, SST604, SPM938, SST501, SST609, DEV500, DAT508, DAT507, DAT505,
IDATE) were already staged in 01_SOURCE_FILE\ from prior sessions.

---

## 18. Appendix B -- Dependency Availability

| Program | Source File | Availability |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPM632 | BIBASSRC/SCSRC | Available |
| SST604 | BIBASSRC/SCSRC | Available |
| SPM938 | BIBASSRC/SCSRC | Available |
| SST501 | BIBASSRC/SCSRC | Available |
| SPM631CL | BIBASSRC/SCSRC | Available |
| SST609 | BIBASSRC/SCSRC | Available |
| DEV500 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT508 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT507 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| DAT505 | BIBASSRC/CTLSRC | Available (CTLSRC) |
| IDATE | BIBASSRC/CTLSRC | Available (CTLSRC) |

---

## 19. Diagram 1 -- Process Flow

![Process Flow](diagrams/fig1_process_flow.jpg)

```mermaid
flowchart TD
    A[Start SPM630CL] --> B[SGM580 Auth Check]
    B -->|CANCOD not OK| Z[End - Not Authorised]
    B -->|CANCOD OK| C[Call SPM630 with school number]
    C --> D[Init: Read MENUCTL, GLCNTL\nGet system date via DAT508/DAT507]
    D --> E[Display SCRN1]
    E --> F{Command Key}
    F -->|Cmd 01| G[Release locks\nEnd program]
    F -->|Cmd 03| H[Call SPM632\nSearch Student AP]
    H --> E
    F -->|Cmd 04| I[Validate Student not zero\nCall SST604 Search Class]
    I --> E
    F -->|Cmd 05| J[Validate Student\nCall SPM938 View Outstanding]
    J --> E
    F -->|Cmd 06| K[Call SST501 Search Student]
    K --> E
    F -->|Cmd 07 Accept| L[Validate Student exists]
    L -->|Fail| E
    L -->|Pass| M[Scan SPMRPHL1\nCompute AP Balance]
    M -->|No AP found| E
    M -->|AP found| N{Class selected}
    N -->|Yes| O[Validate date, class active\nCompute fee via SGMCUF\nApply discount via SST609]
    N -->|No| P[Check deposit via SPMIVHL1/SPMIVD]
    O --> P
    P --> Q[Validate application target\nDEP or OTHER exclusive]
    Q -->|Invalid| E
    Q -->|Valid| R[Check GIRO waiting via SPMGODL4]
    R -->|GIRO in progress| E
    R -->|Clear| S[CHKMEM: Lock SSTMST\nWrite SSTLCK + ECMLCK]
    S -->|Locked by other| E
    S -->|Lock acquired| T[Call SPM631CL Confirmation]
    T --> U[Release SSTLCK + ECMLCK\nClear fields]
    U --> E
```

---

## 20. Diagram 2 -- Component Graph

![Component Graph](diagrams/fig2_component_graph.jpg)

```mermaid
flowchart LR
    subgraph CLP["CLP Controller"]
        SPM630CL
    end
    subgraph RPG["RPG Programs"]
        SPM630
        SPM631
        SPM632
    end
    subgraph UTILS["Shared Utilities (CTLSRC)"]
        DAT508
        DAT507
        DAT505
        IDATE
        DEV500
    end
    subgraph SEARCH["Search Programs (SCSRC)"]
        SST604
        SPM938
        SST501
        SST609
    end
    subgraph DSPF["Display Files"]
        SPM630FM
        SPM631FM
    end
    subgraph DB["Database Files"]
        SSTMSX
        SPMRPHL1
        SSTMTM
        SGMCUF
        SPMIVHL1
        SPMGODL4
        SSTLCK
        ECMLCK
        OPTIONS
    end
    subgraph AUTH["Auth"]
        SGM580
    end
    SPM630CL --> SGM580
    SPM630CL --> SPM630
    SPM630 --> SPM630FM
    SPM630 --> DAT508
    SPM630 --> DAT507
    SPM630 --> DAT505
    SPM630 --> IDATE
    SPM630 --> DEV500
    SPM630 --> SST604
    SPM630 --> SPM938
    SPM630 --> SST501
    SPM630 --> SST609
    SPM630 --> SPM632
    SPM630 --> SPM631CL
    SPM631CL --> SPM631
    SPM631 --> SPM631FM
    SPM630 --> SSTMSX
    SPM630 --> SPMRPHL1
    SPM630 --> SSTMTM
    SPM630 --> SGMCUF
    SPM630 --> SPMIVHL1
    SPM630 --> SPMGODL4
    SPM630 --> SSTLCK
    SPM630 --> ECMLCK
    SPM630 --> OPTIONS
```

---

## 21. Diagram 3 -- Call Hierarchy

![Call Hierarchy](diagrams/fig3_call_hierarchy.jpg)

```mermaid
flowchart TD
    SPM630CL --> SGM580["SGM580 (Auth)"]
    SPM630CL --> SPM630["SPM630 (Main RPG)"]
    SPM630 --> SPM632["SPM632 (Search AP - Cmd 03)"]
    SPM630 --> SST604["SST604 (Search Class - Cmd 04)"]
    SPM630 --> SPM938["SPM938 (View O/S - Cmd 05)"]
    SPM630 --> SST501["SST501 (Search Student - Cmd 06)"]
    SPM630 --> SST609["SST609 (Discount Lookup)"]
    SPM630 --> DEV500["DEV500 (Lock Warning)"]
    SPM630 --> DAT508["DAT508 (System Date)"]
    SPM630 --> DAT507["DAT507 (Date Convert)"]
    SPM630 --> DAT505["DAT505 (Date Century)"]
    SPM630 --> IDATE["IDATE (Date Validate)"]
    SPM630 --> SPM631CL["SPM631CL (Confirmation)"]
    SPM631CL --> SPM631["SPM631 (Confirmation RPG)"]
```

---

## 22. Diagram 4 -- ERD

![ERD](diagrams/fig4_erd.jpg)

*Refer to the full ERD document:* [`SPM630-ERD.md`](SPM630-ERD.md)

```mermaid
erDiagram
    Student ||--o{ AdvancePaymentRecord : "has"
    Student ||--o{ StudentClassEnrolment : "enrolled in"
    Student ||--o{ StudentLock : "locked by"
    Student ||--o{ DepositInvoiceHeader : "has"
    StudentClassEnrolment }o--|| CourseUnit : "references"
    CourseUnit ||--o{ CourseUnitFee : "has fee"
    AdvancePaymentRecord }o--|| SchoolAuthorisation : "authorised by"
    StudentClassEnrolment ||--o{ GIROOutstandingDetail : "has"
    GIROOutstandingDetail }o--|| GIROBatchHeader : "belongs to"
    DepositInvoiceHeader ||--o{ DepositInvoiceDetail : "contains"
    Student }o--|| SystemControlOptions : "generates lock seq via"
```
