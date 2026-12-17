# _SUBPROGRAMS -- Shared Sub-program Source Repository
## Purpose
This folder holds source members for sub-programs called by multiple primary RPG programs.
Sub-programs are saved here (not duplicated into each primary's folder) to avoid redundancy.

## Status Key
- SAVED  = Full source text saved as local file
- LIVE   = Exists in BIBASSRC (confirmed); read live from IBM i during doc generation
- MMSRC  = Source in BIBASSRC/MMSRC (not SCSRC)
- CTLSRC = Source in BIBASSRC/CTLSRC (utility)
- MISSING = Not found in any BIBASSRC source file

## Sub-program Inventory

### SGM503 family (Reason Table)
| Program | File | Status | Description |
|---|---|---|---|
| SGM504 | SGM504.rpg + SGM504FM.dspf | SAVED | Reason Table search (params: XRSNAM, XRSNUM) |
| SGM505 | SGM505.rpg | SAVED | Reason Table batch print (uses REPORT inline printer) |

### SGM544 family (Closing Hours)
| Program | File | Status | Description |
|---|---|---|---|
| SGM549 | SGM549.rpg + SGM549FM.dspf | SAVED | Closing Hours Header search subfile |
| SGM550 | SGM550.rpg + SGM550FM.dspf | SAVED | Closing Hours Details search subfile |
| SGM545 | SGM545.rpg + SGM545RP.prtf | SAVED | Closing Hours batch print |

### SGM570/SGM571 family (Student Discount)
| Program | File | Status | Description |
|---|---|---|---|
| SGM572 | SGM572.rpg + SGM572FM.dspf | SAVED | Discount Master search subfile (opens SGMDSH; also CALLs SGM573, TBLF04) |
| SGM573 | SGM573.rpg + SGM573FM.dspf | SAVED | Discount Details search subfile (opens SGMDSH, SGMDSD; CALLs TBLF04, DAT507) |
| SGM574 | SGM574.rpg + SGM574RP.prtf | SAVED | Discount print (uses EDUUSR/HRDUSR) |
| SGM574CL | SGM574CL.clp | SAVED | CL controller for SGM574 (batch print -- calls GETQJ, MENU16, MSGJOBQ, SBMJOB SGM574) |
| SGM574FM | (not in BIBASSRC) | MISSING | DSPF for SGM574 -- searched all BIBASSRC source files, not found anywhere |

### SGM607 family (School Operation Hours)
| Program | File | Status | Description |
|---|---|---|---|
| SGM612 | SGM612.rpg + SGM612FM.dspf | SAVED | School Op Hours search subfile |
| SGM613 | SGM613.rpg + SGM613RP.prtf + SGM613R2.prtf | SAVED | School Op Hours print (opening+closing) |
| SGM613CL | SGM613CL.clp | SAVED | Print controller (OVRPRTF CPI=15) |

### SEN515 family (Enrolment Age Group)
| Program | File | Status | Description |
|---|---|---|---|
| SEN517 | SEN517.rpg + SEN517FM.dspf | SAVED | Enrolment Age Group search subfile (opens SENAGT, MENUCTL; calls DATE10) |
| SEN516 | SEN516.rpg + SEN516RP.prtf | SAVED | Enrolment Age Group batch print |

### SST611 family (Student Movement Control)
| Program | File | Status | Description |
|---|---|---|---|
| SST612 | SST612.rpg + SST612FM.dspf | SAVED | Movement txn code search subfile |

### SGM599 family (Teacher Payroll Dates)
| Program | File | Status | Description |
|---|---|---|---|
| SGM585 | SGM585.rpg + SGM585FM.dspf | SAVED | E-Commerce Course Unit search subfile |
| SGM502 | SGM502.rpg + SGM502RP.prtf | SAVED | Teacher Payroll batch print |

### SPM008 family (Special Refund Authorisation)
| Program | File | Status | Description |
|---|---|---|---|
| SST501 | SST501.rpg + SST501FM.dspf | SAVED | Common Student Search (last updated 2024) |
| SST604 | SST604.rpg + SST604FM.dspf | SAVED | Student Class Enquiry |
| SPM033 | SPM033.rpg + SPM033FM.dspf | SAVED | Refund Authorisation (High Authority) |

### SGM528 / SGM530 / SGM664 family (Course Unit Fee / Master / Referral)
| Program | File | Status | Description |
|---|---|---|---|
| SGM526 | SGM526.rpg + SGM526FM.dspf | SAVED | Authorised school number search |
| SGM527 | SGM527.rpg | SAVED | Check authorised school access authority |
| SGM531 | SGM531.rpg + SGM531FM.dspf | SAVED | Course Unit Fee search subfile |
| SGM533 | SGM533.rpg | SAVED | Validate correct Base (no DSPF -- pure validation) |
| SGM552 | SGM552.rpg + SGM552RP.prtf | SAVED | Course Unit Fee listing print |
| SGM564 | SGM564.rpg | SAVED | Course Fee maintenance detail screen |
| SGM646 | SGM646.rpg + SGM646FM.dspf | SAVED | Copy Course Fee |
| SGM647 | SGM647.rpg + SGM647FM.dspf | SAVED | Copy Course Fee input screen |
| SGM665 | SGM665.rpg + SGM665FM.dspf | SAVED | Course Referral detail screen |
| SGM666 | SGM666.rpg + SGM666FM.dspf | SAVED | Course Referral search subfile |

### SGM530 / SGM638 family (Course Unit Master / Extension)
| Program | File | Status | Description |
|---|---|---|---|
| SGM577 | SGM577.rpg + SGM577FM.dspf | SAVED | On Demand Course Unit Maintenance |
| SGM588 | SGM588.rpg + SGM588FM.dspf | SAVED | Course Unit Conversion search |
| SGM592 | SGM592.rpg + SGM592FM.dspf | SAVED | Course Unit Subject search |
| SGM593 | SGM593.rpg + SGM593FM.dspf | SAVED | Subject Master search |

### SGM589 / SGM596 family (Subject)
| Program | File | Status | Description |
|---|---|---|---|
| SGM592 | (see above) | SAVED | Course Unit Subject search |
| SGM593 | (see above) | SAVED | Subject Master search |

### SGM648 family (Course Unit Book)
| Program | File | Status | Description |
|---|---|---|---|
| SGM649 | SGM649.rpg + SGM649FM.dspf | SAVED | Course Unit Books/Materials maintenance |

### SGM680 / SGM528 family (Suspend Course Unit / Course Fee)
| Program | File | Status | Description |
|---|---|---|---|
| SGM684 | SGM684.rpg + SGM684FM.dspf | SAVED | Invalid Suspend Course Unit screen |
| SGM686 | SGM686.rpg + SGM686FM.dspf | SAVED | Add new suspended course unit by school |

### Shared utilities (SST/SPM/STC/SGM)
| Program | File | Status | Description |
|---|---|---|---|
| SST508 | SST508.rpg | SAVED | Concatenate name into 40-char string (no files, no DSPF) |
| SST510 | SST510.rpg | SAVED | Validate year range (uses OPTIONS file) |
| STC501 | STC501.rpg + STC501FM.dspf | SAVED | Common Teacher Search subfile (toggle: name/num/tel/pager) -- called by SST930 |
| SGM580 | SGM580.rpg + SGM580FM.dspf | SAVED | School user authority level check -- auth gate for all SCH programs (149L RPG, 176L DSPF) |

### CTLSRC utilities
| Program | File | Status | Description |
|---|---|---|---|
| CHG001 | CHG001.rpg | SAVED | Write file changes to CHGLOG (JDA utility) |
| DAT512 | DAT512.rpg | SAVED | Date YYMMDD/YYYYMMDD conversion |
| DATGET | DATGET.clp | SAVED | Retrieve system date QDATE (6-digit CLP) |
| DATCHG | DATCHG.rpg | SAVED | Date format conversion MDY/YMD/DMY/SYS |
| MBRGET | MBRGET.rpg | SAVED | Get next available work-file member roll name (returns MBRNM 10A) |
| ADDMBR | ADDMBR.clp | SAVED | Add member to physical file with retry logic (JDA/CTLSRC) |
| ADDLFMBR | ADDLFMBR.clp | SAVED | Add member to logical file with retry logic (called by SST931CL) |
| ZAPMBR | ZAPMBR.clp | SAVED | Remove member from file with retry logic (JDA/CTLSRC) |

### MMSRC utilities
| Program | File | Status | Description |
|---|---|---|---|
| INV002 | INV002.rpg + INV002FM.dspf | SAVED | SKU search (JDA 1988) |
| TBL009 | TBL009.rpg + TBL009FM.dspf | SAVED | Store search (JDA 1990) |

### SGM564 dependency (not yet separately saved)
| Program | File | Status | Description |
|---|---|---|---|
| SGM564FM | SGM564FM.dspf | LIVE | BIBASSRC/SCSRC/SGM564FM.DSPF |
| SGM638FM | SGM638FM.dspf | LIVE | BIBASSRC/SCSRC/SGM638FM.DSPF -- missing from SGM638 folder |

### KSC502 family (Kiosk Course Schedule Upload)
| Program | File | Status | Description |
|---|---|---|---|
| SPM744 | SPM744.rpg | SAVED | Get General Charge Fee (called in KSC502 CRTCSH subroutine) |
| SPM576 | SPM576.rpg | SAVED | Compute Class Last Billing Month (called in KSC502 UPDCLD loop) |

### SGM581 family (Age Group Table Maintenance)
| Program | File | Status | Description |
|---|---|---|---|
| SGM583 | SGM583.rpg + SGM583FM.dspf | SAVED | Age Group search subfile (Cmd03 from SGM581) |
| SGM597 | SGM597.rpg + SGM597FM.dspf | SAVED | Age Group detail maintenance (Cmd07/09 from SGM581) |
| SGM584 | SGM584.rpg + SGM584RP.prtf | SAVED | Age Group batch print (submitted via SBMPGM on Cmd05) |

### Not yet located (check at doc generation time)
| Program | Last Location Checked | Notes |
|---|---|---|
| AP0002 | SCSRC (not found) | Possibly in MMSRC/CTLSRC -- check at runtime |
| GETGST | SCSRC (not found) | Called by SGM564 for GST rate |
| DATE06 | CTLSRC? | Alternative date utility |
| SGM594CL | SCSRC | Called by SPM172 |
| SPM512, SPM957 | SCSRC | Called by SPM172 |

### SST205-SST218 family (Student Medical Leave / Relief Pay)
| Program | File | Status | Description |
|---|---|---|---|
| SST207 | SST207.rpg + SST207FM.dspf | SAVED | Student Leave search subfile (Cmd02 popup) |
| SST209 | SST209.rpg + SST209FM.dspf | SAVED | Student Leave detail display |
| SST211 | SST211FM.dspf | SAVED (FM only) | Student Leave print -- DSPF only; RPG not found |
| SST213 | SST213FM.dspf | SAVED (FM only) | DSPF for SST213 -- RPG not found |
| SST215 | SST215.rpg + SST215FM.dspf | SAVED | SH Authorise Payment Req (called by SST214) |
| SST217 | SST217.rpg + SST217FM.dspf | SAVED | Merge Student Relief Pay to AdjPay (called by SST216) |
| SST218 | SST218.rpg + SST218FM.dspf | SAVED | Merge to payroll subroutine (called by SST217) |

### STC542 family (Teacher Adjustment Batch)
| Program | File | Status | Description |
|---|---|---|---|
| STC543 | STC543.rpg + STC543FM.dspf | SAVED | Create Adjustment Batch Header (ADJTYP 1-7) |
| STC544 | STC544.rpg + STC544FM.dspf + STC544CL.clp | SAVED | Adjustment Batch Search |
| STC545 | STC545.rpg + STC545FM.dspf | SAVED | Adjustment Batch Detail Maintenance |
| STC546 | STC546.rpg + STC546FM.dspf + STC546CL.clp | SAVED | Adjustment Print screen (calls STPTYP-specific print programs) |
| STC739 | STC739.rpg + STC739FM.dspf | SAVED | Adjustment Batch Detail Viewer (Types 1/3/6/7 drill-down) |
| STC728 | STC728.rpg + STC728FM.dspf | SAVED | Teacher Medical Class Relief Detail viewer (called by STC739/STC861) |
| STC861 | STC861.rpg + STC861FM.dspf | SAVED | EDU (school 150) specific adjustment detail |

### SST853 family (On-Demand Course Registration)
| Program | File | Status | Description |
|---|---|---|---|
| SPM037 | SPM037.rpg + SPM037CL.clp | SAVED | Generate Invoice for On-Demand Course registration |
| SPM050 | SPM050.rpg + SPM050CL.clp + SPM050IP.prtf | SAVED | Print Class Confirmation Slip (AFPDS, overlays) |
| SEN501 | SEN501.rpg + SEN501JQ.clp | SAVED | Create school enrolment record (SCHSEN); batch submitted by SST853 |

### ECM611 / ECM615 family (Membership)
| Program | File | Status | Description |
|---|---|---|---|
| ECM611 | ECM611.rpg + ECM611CL.clp + ECM611FM.dspf | SAVED | Common Membership Search (6-toggle key search) |
| ECM615 | ECM615.rpg + ECM615CL.clp | SAVED | Reactivate Membership (updates MKTCID/ECMMBR from host) |

### CTLSRC date utilities (additional)
| Program | File | Status | Description |
|---|---|---|---|
| DATE02 | DATE02.rpg | SAVED | JDA date arithmetic (begin+end+diff); has MA and LPYR tail tables |
| DATE05 | DATE05.rpg | SAVED | JDA date backwards calculator (uses INVCAL PF) |
| DATE06 | DATE06.rpg | SAVED | JDA date subtractor (ending date - months/days = beginning date) |

### SGM601 / SGM662 (Class Info / On-Demand Course Unit Search)
| Program | File | Status | Description |
|---|---|---|---|
| SGM601 | SGM601.rpg + SGM601CL.clp + SGM601FM.dspf | SAVED | Class Info popup (uses KSCKLDL1 for KIOSK balance; calls SST605) |
| SGM662 | SGM662.rpg + SGM662CL.clp + SGM662FM.dspf | SAVED | On-Demand Course Unit Search (4-toggle: ShortName/UnitNum/CourseShortName/CourseNum) |

### MMSRC utilities (additional)
| Program | File | Status | Description |
|---|---|---|---|
| ARR004 | ARR004.rpg | SAVED | AR utility (source from BIBASSRC/FASRC) |
| GETALP | GETALP.rpg | SAVED | Alpha conversion -- strips leading zeros from numeric |

### Not yet located (updated)
| Program | Last Location Checked | Notes |
|---|---|---|
| DATE02 | CTLSRC -- SAVED | see above |
| DATE05 | CTLSRC -- SAVED | see above |
| DATE06 | CTLSRC -- SAVED | see above |
| SEN500 | SCSRC | Called by SEN501JQ; creates WRKSEN records from WRKSST |
| SCH512JQ | SCSRC | Batch job submitted by SEN501JQ for SENDET creation |
| SPM522JQ | SCSRC -- NOW SAVED | Batch job submitted by SST600CL/SST607CL (and SPM037CL) -- SPM522JQ.clp saved |
| SST735 | SCSRC | Called by SPM050CL; retrieves printer name (&PRT01, &PRT02) |
| STC796 | SCSRC | Called by STC728; check teacher fixed pay / commission type |
| SGM731 | SCSRC | Called by SST215/SST218; likely teacher pay calculation |

### SGM672/SGM676/SGM677/SGM679 family (Course Product IU)
| Program | File | Status | Description |
|---|---|---|---|
| SGM675 | SGM675.rpg + SGM675FM.dspf | SAVED | Course Product IU Detail Enquiry (read-only subfile; uses SGMIUH/SGMIUD/INVMST/TBLSTU) |
| SGM678 | SGM678.rpg + SGM678RP.prtf | SAVED (RPG PLACEHOLDER) | Print IU Approval Request batch report (uses WRKCUS work file; calls DATE10/DAT507/TBLF04) |
| TBL057 | TBL057.rpg + TBL057FM.dspf | SAVED (MMSRC) | Store Use Expense Code search subfile (uses TBLSTU/TBLSTV) |
| SOE501 | SOE501.rpg | SAVED (MMSRC) | Check if expense code is active (chains TBLSTV, returns ERRFLG Y/N) |
| TBLSTU | TBLSTU.pf | SAVED (MMSRC) | Store Use Expense Codes master (key: STUCDE 2A) |
| TBLSTV | TBLSTV.pf | SAVED (MMSRC) | Store Use Expense Code Extension (key: STVCDE 2A; holds status) |
| WRKCUS | WRKCUS.pf | SAVED (MMSRC) | Multi-customer work file (key: CSNUMB + CSTYPE) -- used by SGM679CL/SGM678JQ |

### SGM698/SGM703/SGM704 family (New Course Fee Request)
| Program | File | Status | Description |
|---|---|---|---|
| SGM699 | SGM699.rpg + SGM699RP.prtf | SAVED (RPG PLACEHOLDER) | Print New Course Fee Request List (uses SGMCFF/SGMCCTJ1; calls DAT507) |
| SGM700 | SGM700.rpg | SAVED (RPG PLACEHOLDER) | Retrieve outstanding/payment data into WRKDBT (uses SPMAUDL9/WRKDBTL7) |
| SGM701 | SGM701.rpg + SGM701RP.prtf | SAVED (RPG PLACEHOLDER) | Print New Fee Request Payment/OS Listing (uses WRKDBTL5/SSTMTM/SSTMSX) |
| SGM702 | SGM702.rpg | SAVED (RPG PLACEHOLDER) | Get invoice OS amounts for new fee request (uses SPMIVHL1/SPMIVD/WRKDBTL7) |
| WRKDBT | WRKDBT.pf | SAVED | School Debtor Trx work file (keys: WCLNUM/WSNUMB/WSTYPE) |
| WRKDBTL5 | WRKDBTL5.lf | SAVED | View by Store/Tel/Class/Student |
| WRKDBTL7 | WRKDBTL7.lf | SAVED | View by Store/Student/Type/Base/StartDate/YearMth |
| SPMIVHL1 | SPMIVHL1.lf | SAVED | Invoice header logical view by Student/Class/StartDate (active only) |
| SPMIVD | SPMIVD.pf | SAVED (PLACEHOLDER) | Student Invoice Detail File |
| SPMAUDL9 | SPMAUDL9.lf | SAVED | Payment Audit logical view (9-part composite key) |
| SPMPYD | SPMPYD.pf | SAVED | Student Payment Detail File (key: SPHTRM/SPHNUM/SPDSEQ) |

### SST923/SST926/SST929 family (Process/Check/Delete Student IU Batch)
| Program | File | Status | Description |
|---|---|---|---|
| SST924 | SST924.rpg + SST924FM.dspf | SAVED (RPG PLACEHOLDER) | Display Students list for Course IU (subfile; calls DAT507; uses SSTIUH/INVMST/STCMSX) |
| SST925 | SST925.rpg + SST925FM.dspf | SAVED (RPG PLACEHOLDER) | Search Student Course IU Batch (subfile; uses SSTIUHL1/SCHUALL1) |
| SST917 | SST917.rpg + SST917RP.prtf | SAVED (RPG PLACEHOLDER) | Print Student Product IU Check List (batch; uses SSTIUDL3/STCMST/SSTMSX/SGMCLS/INVMST/SSTMTM) |
| SST927 | SST927.rpg + SST927RP.prtf | SAVED (RPG PLACEHOLDER) | Print Student IU Check List (batch; same F-specs as SST917) |
| DEL554CL | DEL554CL.clp | SAVED (MMSRC) | Cut Stock Processing CLP (calls DEL554 + DEL513JQ from MMSRC) |
| DEL555 | DEL555.rpg | SAVED (MMSRC) | Check stock availability for Course IU (uses INVBAL/FSRESV; excludes warehouse) |

### SST600/SST607 family (Student Registration/Movement)
| Program | File | Status | Description |
|---|---|---|---|
| SST608 | SST608.rpg | SAVED (RPG PLACEHOLDER) | Student Movement transaction engine (~2000L; calls DAT508/DAT507/DATE10/ECM615/SPM530/SPM754/SPM743/DEL554CL) |
| SPM522JQ | SPM522JQ.clp | SAVED | Batch job for WRKSCH audit + SCH509JQ submit (called by SST600CL/SST607CL) |


### S No 71-80 family (Student Master / Class Schedule / Membership / AR / Invoice)
| Program | File | Status | Description |
|---|---|---|---|
| SST618 | SST618.rpg | SAVED | Student registration detail helper (called from SST614) |
| SST603 | SST603.rpg | SAVED | Check student age (called from SST600/SST607) |
| SST112 | SST112.rpg | SAVED | Student household maintenance detail screen |
| SST113 | SST113.rpg | SAVED | Household member search/selection subfile |
| KSC027 | KSC027.rpg | SAVED | Kiosk student registration helper (SCSRC) |
| KSC029 | KSC029.rpg | SAVED | Kiosk class payment helper (SCSRC) |
| DAT505 | DAT505.rpg | SAVED | Date YYMMDD to DDMMYYYY conversion (CTLSRC) |
| CHKEML | CHKEML.rpg | SAVED | Email address format validation (CTLSRC) |
| ECM665 | ECM665.rpg | SAVED | Update ECM member lock flag (MMSRC) |
| SST738CL | SST738CL.clp | SAVED | CL controller for SST738 batch (SCSRC) |
| SST614CL | SST614CL.clp | SAVED | CL controller for SST614 (SCSRC) |
| SST614FM | SST614FM.dspf | SAVED | DSPF for SST614 Student Movement |
| SST614 | SST614.rpg | SAVED | Student Movement maintenance (SCSRC) |
| SGM667 | SGM667.rpg | SAVED | Class Schedule Add/Maintain (SCSRC) |
| SGM667FM | SGM667FM.dspf | SAVED | DSPF for SGM667 |
| SPM521CL | SPM521CL.clp | SAVED | CL controller for SPM521 (SCSRC) |
| SPM754FM | SPM754FM.dspf | SAVED | DSPF for SPM754 GIRO Master Selection |
| SST500FM | SST500FM.dspf | SAVED | DSPF for SST500 Student Master Maintenance |
| SYS501FM | SYS501FM.dspf | SAVED | DSPF for SYS501 Staff Number Search |
| ARR921CL | ARR921CL.clp | SAVED | CL controller for ARR921 (FASRC) |
| SST616FM | SST616FM.dspf | SAVED | DSPF for SST616 Student Discount Search |
| STC556FM | STC556FM.dspf | SAVED | DSPF for STC556 Teacher Teaching Course Search |
| SGM654FM | SGM654FM.dspf | SAVED | DSPF for SGM654 Class Schedule Change |
| SPM521 | SPM521.rpg | SAVED | Generate monthly course fee invoice (SCSRC ~758L) |
| SPM530 | SPM530.rpg | SAVED | Check/create registration fee invoice (SCSRC ~661L) |
| SPM754 | SPM754.rpg | SAVED | GIRO Master selection subfile (SCSRC ~480L) |
| SPM743 | SPM743.rpg | SAVED | Generate deposit invoice (SCSRC ~534L) |
| SST616 | SST616.rpg | SAVED | Student Discount Search subfile (SCSRC ~571L) |
| ARR830 | ARR830.rpg | SAVED | Customer alpha index search (FASRC ~398L) |
| ARR921 | ARR921.rpg | SAVED | Update ARCUST from CUSINF (FASRC ~354L) |
| MKT605 | MKT605.rpg | SAVED | Membership search subfile 9-toggle (MMSRC ~648L) |
| MKT605FM | MKT605FM.dspf | SAVED | DSPF for MKT605 Membership Search (MMSRC ~270L) |
| SYS501 | SYS501.rpg | SAVED | Staff number search subfile 2-toggle (CTLSRC ~474L) |
| STC556 | STC556.rpg | SAVED | Search Teacher teaching course subfile 2-toggle (SCSRC ~550L) |
| SST500 | SST500.rpg | SAVED | Student Master Maintenance controller 6-page (SCSRC ~877L) |
| SGM654 | SGM654.rpg | SAVED | Class Schedule Change (new studio/teacher) (SCSRC ~714L) |

### SGM656 family (Course Unit Fee Detail)
| Program | File | Status | Description |
|---|---|---|---|
| SGM656 | SGM656.rpg + SGM656FM.dspf | SAVED | Monthly Course Unit Fee Detail enquiry (read-only; uses SFCMST/SCHUSR/SGMCUF/TBLSTR/SGMCCU/SGMCCT/TBLFLD/INVDAT/OPTIONS; calls DAT508/DAT507/GETGST/TBLF03/TBLF04) |

### SST632 / SST633 / SST640 family (School & Course Unit Multi-Selection)
| Program | File | Status | Description |
|---|---|---|---|
| SST632 | SST632.rpg + SST632FM.dspf | SAVED | School Multi-Selection subfile -- writes selected stores to WRKDLC (Multi-Member); checks TBLSTX for active-school flag; calls SGM527 for auth |
| SST633 | SST633.rpg + SST633FM.dspf | SAVED | Course Unit Multi-Selection subfile -- writes to WRKDPT (Multi-Member); 3 screens: main subfile / Select By Base / View Selected; uses SGMCCTJ1/SGMCCT/SGMCCU/SGMBSE |
| SST640 | SST640.rpg + SST640FM.dspf | SAVED | Course Code Multi-Selection By Base -- writes to WRKDPT (Multi-Member); 2 screens: main subfile / Select By Base; uses SGMCCTL1/SGMCCTL3/SGMBSE |

### SGM594/SGM595 family (Print Course Unit Subject Details List)
| Program | File | Status | Description |
|---|---|---|---|
| SGM594CL | SGM594CL.clp | SAVED | CL controller for subject list print (calls GETQJ/MENU16(CTLSRC)/MSGJOBQ(CTLSRC); submits SGM595 to job queue) |
| SGM594 | SGM594.rpg | SAVED | Interactive parameter entry screen (Cmd02 = SGM591 course search; Cmd07 = accept) |
| SGM595 | SGM595.rpg | SAVED | Batch report program -- prints Course Unit Subject Details (uses SGMCCU/SGMCCUL1/SGMCUS/SGMSUB; calls DATE10/TBLF04) |

### SGM670 (Email Check Utility)
| Program | File | Status | Description |
|---|---|---|---|
| SGM670 | SGM670.rpg | SAVED | Check if logged-in user has an email address (reads GLCNTL for company#, MENUPRF for staff#, SYSEMP for EMPMAL; returns MAILYN=Y/N) |

### WRKDPT / WRKDLC (SRM Work Files -- MMSRC)
| Program | File | Status | Description |
|---|---|---|---|
| WRKDPT | WRKDPT.pf | SAVED (MMSRC) | Vendor/Dept/Sub-Dept work file (REF INVMST; 6-part key: ASNUM/IDEPT/ISDEPT/ICLAS/ISCLAS/INUMBR) -- used by SRM515/SRM537 course unit selection |
| WRKDLC | WRKDLC.pf | SAVED (MMSRC) | Delivery Charge work file (UNIQUE; key: WSTORE+WDEPT) -- used by SRM515/SRM531/SRM537 school selection |

