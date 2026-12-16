# YAMAHA AS/400 — 52 Module Reference Guide
**System:** JDA Software Services — Yamaha Music (Asia) Pte Ltd  
**IBM i Library:** BIBASSRC (MMSRC source file — 10,870 members)  
**Menu:** YMAMN1 (JDA Development System)  
**Purpose:** Reference for Live AS/400 source extraction and reverse engineering  
**Created:** 2026-11-27  

---

## System Architecture

### Entry Point
```
YMAGUY (Signon Program)
  └── Option 01: Yamaha Music (Asia) Pte Ltd  → YMALIBL (sets library list)
        └── Library: BIYMAPGM, BIYMASRC, BIYMALIB, BIYMAWRK ...
              └── MENDRV (dynamic menu driver) → reads MENUITM database
                    └── YMAMN1 (Main Menu — 30 options)
```

### Key Libraries (built dynamically by YMALIBL for client=YMA)
| Variable | Library Name | Contents |
|---|---|---|
| PGMLIB | BIYMAPGM | Compiled programs |
| SRCLIB | BIYMASRC | Source members |
| LIBLIB | BIYMALIB | Library definitions |
| WRKLIB | BIYMAWRK | Work files |
| HSTLIB | BIYMAHST | History/archive files |
| CTLLIB | BIYMACTLL | Control files |
| SYSLIB | BIBASSYS | System-wide objects |

### Main Menu (YMAMN1) — Top Level Options
| Option | Sub-System |
|---|---|
| 1 | Merchandise Management Systems |
| 3 | Finance Application Systems |
| 5 | Sales Processing Systems |
| 7 | Yamaha Online |
| 9 | Technical Service System |
| 11 | School Administration System |
| 13 | Human Resource Menu |
| 15 | Foreign Currency System |
| 16 | GTO System |
| 17 | BCP System Activation Menu |
| 18 | e-Invoice Application for Government |
| 19 | TM Book Ordering Management System |
| 20 | Subprogram Simulation Menu |
| 22 | Postal Code / Postal Address Menu |
| 23 | SMS Blast System |
| 24 | Email Blast System |
| 25 | Birthday Email Blast System |
| 26 | Asset Rental System |
| 27 | Safety Mark/IDA Master Menu |
| 28 | Yamaha Web Services (v2005) |
| 30 | MIS System Supports Menu |

---

## 52 Modules — Full Reference

---

### 01 — Music School Administration

| # | Module Name | Primary MMSRC Families | Key Programs |
|---|---|---|---|
| 1 | Student Administration | SPM, MKT | SPM514, SPM518, SPM989, MKTCIR, MKTMBR |
| 2 | Course/Class Administration | SPM | SPM035, SPM042, SPM518, SPM522JQ, SPM572, SPM573, SPM574, SPM577CL, SPM615, SPM622, SPM641, SPM653 |
| 3 | School Inquiry, Reporting & Analysis | SLS, SAR | SLSAUD, SLSCTL, SARTRH, SARPRD |
| 4 | Teacher Administration | MKT, TBL | MKTTEA, MKTEAM, TBLSTU |
| 5 | Resource Administration | REP, TBL | REPMIS, REPWMO, TBLRSM |
| 6 | Exam Administration | ESP | ESP031, ESPHST, ESPSKU, ESPDTL, ESPDPT, ESPMST |
| 7 | Franchisee Administration | SCM | SCM501, SCMINS, SCMMST, SCMOVR, SCMPRF |
| 8 | Kiosk and Lite Kiosk | RTL | RTL097, RTLHDR, RTLPAY, RTLPSA, RTLCAT, RTLADD |
| 9 | Payment And Refund Administration | ARR, PAT, RETURN | ARR806, ARR807, ARR808, ARR809, ARR817, PAT274, RETURN |
| 10 | Learning Management System (LMS) | ECM | ECMMBR, ECMPYT, ECMUSR, ECMMST, ECMCAT, ECMPGM |

---

### 02 — Sales (Retail · Wholesale · Export · eShop)

| # | Module Name | Primary MMSRC Families | Key Programs |
|---|---|---|---|
| 11 | POS and Cashiering | POS, ARR | **POS561CL** (master orchestrator), POS561, POS562, POS561FM, POS562FM, ARR805, POS506CL, POS507, POS509CL, POS514, POS521CL, POS525, POS563, POS564, POS565, POS571, POS572, POS581, POSRELCL, POSREL, POSCUT, POSCUT1, POS511 |
| 12 | Sales Order Entry (Retail & Wholesale) | SOE | SOE001, SOE069, SOEPIH, SOESPD, SOEFOD, SOEFOH, SOEPIHL, SOESPH |
| 13 | Export / Document Switch | RPL | RPL177, RPLORD, RPLDVD, RPLPRFL, RPLSRD, RPLSWP |
| 14 | Price / Cost Change | PRC, IPRICE | PRC501, PRC503, PRC519, PRC719, PRC720, PRCHDR, PRCDTL, IPRICE, IPRICA, IPRICW, IPRICX |
| 15 | Price Tag | TIK | TIK106, TIKPCK, TIKPRI |
| 16 | Ad Event | EVN | EVN612, EVN620, EVNOP, EVNRLS, EVNRUN, EVTWKD, EVTWKS |
| 17 | Discount Control | SLS | SLSCTL, SLSDET, SLSHDR, SLSCAT, SLSSKU, SLSTOT |
| 18 | Sales Commission | SCM | SCM501, SCMINS, SCMINSL, SCMMST, SCMPRF, SCMSPF |
| 19 | Membership | MKT | MKTCIR, MKTCIRLX, MKTMBR, MKTMST, MKTPRO, MKTRNW, MKTRNWL, MKT626, MKT641CL, MKT647, MKT651, MKT652, MKT653 |
| 20 | Trade-In | VOC, RTV | VOC502, VOC503, VOC509, RTVHDR, RTVDTL, RTVHDRL |
| 21 | Sales Inquiry, Performance Reporting & Analysis | SLS, SAR, WRK | WRKSLP, WRKSLS, SLSAUD, SLSRNK, SLSVAL, SARTRH, SARTRD |
| 22 | Yamaha e-Shop Magento/JDA | RJE | RJEDAT, RJEDLS, RJEIVW, RJEMBR, RJEPDI, RJEPRM, RJESLS, RJEVAL |
| 23 | Magento - E-Service | WPI, WEB | WEBPRICE, WEBITM, WEBUSR, WPI112 |

---

### 03 — Technical & After-Sales Service

| # | Module Name | Primary MMSRC Families | Key Programs |
|---|---|---|---|
| 24 | Walk-in Service and Repair (Indoor & Outdoor) | REPAIR, SFD, SVC | SVC600CL, REPAIR, REPAIRL, REPDET, SFDCAT, SFMHDR, SFMMST |
| 25 | Free Tuning & Contract Tuning Service | FREEV | FREEVD, FREEVDJ, FREEVH, FREEVP, FREEVS, FREEVX, FREEVHL |
| 26 | Technical Cashiering — Service, Contract, Part Sales | CPD | CPD508, CPD509CL, CPD510, CPD511, CPD512, CPD513, CPDDTL, CPDHDR, CPDIEG, CPDIEGL, CPDHDRL |
| 27 | Part Order, Issue, Return, Transfer | SPO, TRF | SPO078, SPOHDR, SPODTL, SPOCUS, TRFHDR, TRFDTL, TRFREQ, TRFHDRLA-G |
| 28 | Master File Table Maintenance | TBL | TBL578, TBL589, TBLSTR, TBLCUS, TBLDEP, TBLRAT, TBLRSN, TBLSST, TBLWHS |
| 29 | Service Inquiry and Report | REP, WRK | REP052, REPMIS, REPWMO, WRKSET, WRKSAG |
| 30 | Product Warranty | GUR | GUR511, GUR513, GUR560, GUR560CL, GURWAF, GURWAFL, GURREG, GURDTL, GURHDRL, GURTRK |
| 31 | Yamaha Technical Service System (YTSS) & JDA Integration | SIS, DGN | SISWRK, SISWRKA, DGN040, DGNVAL |

---

### 04 — Inventory Control Management, Warehouse & Logistics

| # | Module Name | Primary MMSRC Families | Key Programs |
|---|---|---|---|
| 32 | Purchase Order / Pre-payment Tracking | POM | POM649, POMHDR, POMHDRL, POMDTL, POMDTLL, POMRCH, POMPCH, POMTRKJ, POMTRK, POMCAN |
| 33 | Merchandise Receiving | POM, ICP | POMRCD, POMRCHL, POMRAD, ICP052, ICPORD, ICPORDL, ICPREC, ICPIPOL |
| 34 | Return To Vendor | RTV | RTV127, RTVHDR, RTVHDRL, RTVDTL, RTVDTLL, RTVSLC |
| 35 | Warehouse | WHS | WHS409, WHSMVD, WHSMVDL, WHSMVH, WHSMVHL, WHSPID, WHSSKU, WHSSKUL, WHSLSK, WHSPLG, WHSSID |
| 36 | Inventory Control | INV | INV002, INV038CL, INV161, INV411, INV899, INV953, INVMST, INVMSTL, INVTRN, INVUPD, INVSTR |
| 37 | Stock Check | ICYC, CYC, STC | ICYC176, CYCDTL, CYCHDR, CYCLOG, CYCTKT, STC640, GETSTC, CHKRND, CHKGMC |
| 38 | Inventory Inquiry, Report And Analysis | WRKINQ, VALINQ, INV | WRKINQ, WRKINQL, VALINQ, VALINQL, INVHST, INVAUD, INVAUDL |
| 39 | Stock Transfer & Consignment | TRF, DST | TRF372, TRFHDR, TRFDTL, TRFREQ, TRFREQL, DSTDTL, DSTHDR |
| 40 | Merchandise Delivery | DEL | DEL386, DELREC, DELADD, DELADDL, DELREG, DELTRK, DELTRKL, DELLOG, DELAUD |
| 41 | Database & Master Files | ITM, GET | ITM118, ITMMST, ITMMSTL, ITMTRF, ITMTRK, GETCST, GETGST, GETSTC, GETPRC, GETQTY |
| 42 | YCJ Business Data Warehouse | BWH | BWH040, BWHINV, BWHSAL, BWHORD, BWHSTR, BWHCUS, BWHPOM, BWHSAD |

---

### 05 — Finance & Accounting

| # | Module Name | Primary MMSRC Families | Key Programs |
|---|---|---|---|
| 43 | Account Receivable | ARR | ARR004, ARR063, ARR066, ARR083CL, ARR085, ARR087, ARR281, ARR300, ARR731, ARR735, ARR769, ARR804, ARR805, ARR806, ARR807, ARR808, ARR809, ARR817 |
| 44 | Account Payable | OUT | OUTARD, OUTDTL, OUTHDR, OUTPAY, OUTWRK, OUTLOG, OUTEND |
| 45 | Cashiering | CSH, ARR, POS | CSH002, ARR808, ARR809, ARR817, POS514, POS521CL, POSEND |
| 46 | Bank Reconciliation | PAT | PAT274, PATCST, PATDPT, PATLSA, PATHRC |
| 47 | General Ledger | GTO | GTO069, GTOHDR, GTOHDRL, GTODTL, GTODTX, GTOLOG, GTOLOGL, GTOGET, GTOSAF |
| 48 | Fixed Asset | MGT | MGT054, MGTDQT, MGTMDI, MGTNJV, MGTOST, MGTQAL, MGTSTK |
| 49 | GIRO Management | DDL | DDL018, DDLDTL, DDLDTLL, DDLHST, DDLHSTL, DDLWRK, DDLFIX |
| 50 | Purchase Requisition Management | ORD | ORD014, ORDHDR, ORDHDRL, ORDDTL, ORDDTLL |
| 51 | Financial Reports And Budgeting | VAT, ROY | VAT007, VATREP, VATSUM, VATSAV, ROY119, ROYHDR, ROYHDRL, ROYDTL, ROYSBM |

---

### 06 — Data Administration

| # | Module Name | Primary MMSRC Families | Key Programs |
|---|---|---|---|
| 52 | Menu & Access Control Management | PASW, CTLSRC | PASW036, CTLSRC.MENDRV, CTLSRC.MENU02FM, CTLSRC.MENU51 |

---

## POS561CL — Master POS Orchestrator Call Chain

This is the **central program** that drives the entire POS and Cashiering flow (Module 11):

```
POS561CL (Master Orchestrator)
  ├── ARR805          — Cashier sign-on, terminal & printer setup
  ├── POS561          — POS Header Entry (store, cashier, drawer, transaction type)
  ├── POS562          — POS Item Entry (SKU/UPC, pricing, returns, FOC, SIS, GST)
  │
  ├── [KF] SOE Balance flow:
  │     └── ARR806    — Invoice/customer matching prompt
  │
  ├── [KL] Teacher Purchase flow → POS item entry
  ├── [KR] PTC Renewal flow → POS item entry
  │
  ├── [KG] Payment Accept flow:
  │     ├── ARR808    — Payment tendering screen
  │     ├── ARR809    — Receipt printing
  │     ├── GUR513    — Serial number / warranty tracking
  │     ├── CPD512    — CPD/IEG stats update
  │     ├── CPD513    — CPD void (KV key)
  │     ├── POS572    — STCSRH/STCSRD stats update
  │     ├── POS563    — WAF update for return items
  │     ├── MKT653    — PTC renewal MKTRNW/MKTCIR update
  │     ├── POS511    — Cash drawer activation
  │     ├── GUR560CL  — Warranty card print (domestic)
  │     └── POS507    — Refund receipt print
  │
  ├── TRANTY=31 (Course Payment):
  │     ├── SPM518    — Course payment prompt
  │     ├── ARR808    — Payment screen
  │     ├── SPM989    — School audit update
  │     ├── SPM573    — Void school payment
  │     ├── SPM574    — Print void receipt
  │     ├── SPM522JQ  — Background school update (SBMJOB)
  │     └── ARR809    — Receipt print
  │
  ├── TRANTY=36 (On-Demand Course Payment):
  │     ├── SPM035    — On-demand course prompt
  │     ├── SPM042    — On-demand payment update
  │     └── SPM522JQ  — Background update
  │
  ├── TRANTY=35 (School Refund):
  │     ├── SPM615    — School refund entry
  │     └── SPM622    — Cash refund processing
  │
  ├── TRANTY=32/33/34 (Misc Payment):
  │     ├── SPM572    — Misc payment prompt
  │     └── SPM514    — Misc payment update
  │
  ├── TRANTY=08 (Petty Cash):
  │     └── ARR817    — Petty cash entry
  │
  ├── TRANTY=02/03 (AR Invoice/Exchange):
  │     └── ARR807    — Invoice/customer matching
  │
  └── [CAL521CL] Drawer Close:
        ├── SPM577CL  — Pre-close validation
        ├── POS521CL  — Auto POS batch update
        └── POS566    — Post-close processing
```

---

## Live AS/400 — Useful Commands for Source Extraction

```cl
/* Display all objects in Yamaha program library */
WRKOBJPDM LIB(BIYMAPGM) OBJTYPE(*PGM)

/* Display all source members in MMSRC */
WRKMBRPDM FILE(BIBASSRC/MMSRC)

/* Filter by prefix — e.g. all POS programs */
WRKMBRPDM FILE(BIBASSRC/MMSRC) MBR(POS*)

/* Display program call references */
DSPPGMREF PGM(BIYMAPGM/POS561CL) OUTPUT(*PRINT)

/* Display program attributes */
DSPPGM PGM(BIYMAPGM/POS561) DETAIL(*MODULE)

/* Copy source member to IFS for extraction */
CPYTOSTMF FROMMBR('/QSYS.LIB/BIBASSRC.LIB/MMSRC.FILE/POS561.MBR') +
           TOSTMF('/home/extract/POS561.rpgle') STMFOPT(*REPLACE)

/* Query menu items for a specific menu */
RUNQRY *NONE QRYSLT('MENNAM = ''YMAMN5''') QRYFILE((MENUITM))

/* Display active jobs */
WRKACTJOB
```

---

## Source File Structure in BIBASSRC

| Source File | Members | Description |
|---|---|---|
| MMSRC | 10,870 | Main application source (RPG IV, CL, DDS, JQ) |
| FASRC | 6,231 | Finance/Accounts source |
| SCSRC | 6,912 | Secondary source file |
| CTLSRC | 994 | Control/system utilities (MENDRV, YMALIBL, etc.) |
| REDSRC | 1,469 | Reporting/data source |
| CMDSRC | 79 | CL command definitions |
| PASS400 | 89 | PASS400 utilities |
| **TOTAL** | **~26,700** | Full system source library |

---

## MMSRC Program Family Summary (All 52 Modules)

| Prefix | Count | Module Coverage |
|---|---|---|
| ARR | 18 | Modules 9, 11, 43, 45 |
| BWH | 40 | Module 42 |
| CPD | 31 | Module 26 |
| CSH | 2 | Module 45 |
| CYC/ICYC | 176 | Module 37 |
| DAY | 15 | Day-end processing |
| DDL | 18 | Module 49 |
| DEL | 386 | Module 40 |
| DGN | 40 | Module 31 |
| ECM | 353 | Module 10 |
| ESP | 31 | Module 6 |
| EVN | 273 | Module 16 |
| FREEV | 9 | Module 25 |
| GTO | 69 | Module 47 |
| GUR | 178 | Module 30 |
| ICP | 52 | Module 33 |
| INV | 1,058 | Module 36, 38 |
| ITM | 118 | Module 41 |
| MGT | 54 | Module 48 |
| MKT | 477 | Modules 1, 19 |
| MQM | 66 | Messaging queue |
| ORD | 14 | Module 50 |
| OUT | 7 | Module 44 |
| PASW | 36 | Module 52 |
| PAT | 274 | Module 46 |
| POM | 649 | Modules 32, 33 |
| POS | 123 | Module 11 |
| PRC | 243 | Module 14 |
| REP | 52 | Modules 5, 29 |
| REPAIR | 7 | Module 24 |
| RJE | 11 | Module 22 |
| ROY | 119 | Module 51 |
| RPL | 177 | Module 13 |
| RTL | 97 | Module 8 |
| RTV | 127 | Module 34 |
| SAR | 62 | Modules 3, 21 |
| SCM | 56 | Modules 7, 18 |
| SFD | 7 | Module 24 |
| SIS | 23 | Module 31 |
| SLS | 553 | Modules 17, 21 |
| SOE | 990 | Module 12 |
| SPM | 14 | Modules 1, 2, 9 |
| SPO | 78 | Module 27 |
| STC | 1 | Module 37 |
| TBL | 291 | Module 28 |
| TIK | 106 | Module 15 |
| TRF | 372 | Modules 27, 39 |
| VAT | 7 | Module 51 |
| VOC | 3 | Module 20 |
| WHS | 409 | Module 35 |
| WPI | 112 | Module 23 |

---

## Notes
- **Fixed-format RPG rules apply** — columns 1-80 have specific meanings. Do not reformat source.
- **`*INxx` indicators** are used extensively — trace set/reset points when reverse engineering.
- **Menu items are data-driven** — stored in `MENUITM` database table, not in source code.
- **BIBASSRC** is the source library name on the live system (not a folder).
- **03 SOURCE_FILE** folder contains the 91 pre-extracted files for initial analysis.
- All source file names follow pattern: `SOURCEFILE.MEMBERNAME` (e.g. `MMSRC.POS561`).
