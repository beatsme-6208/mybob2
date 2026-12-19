# Build Instructions -- S501 to S600 Documentation Batch (md only)

This file is the binding task spec for the S501-S600 batch (100 modules, 20 subagent
batches of 5, plus 5 duplicate S Nos handled by the S586-S590 batch agent).

Sections 1-8 of `S401_S450_DOC_BUILD_INSTRUCTIONS.md` are the SHARED STANDARD and bind
this batch exactly as before (document structures, Business View v2, mermaid rules,
auth rules, ASCII-only, "Unable to determine from source code." rule, ERD UPPER_SNAKE
business-term entities, build-log START/DONE lines, section 8 report format).
FS section 9A MUST embed the FULL ERD (entity overview, erDiagram, entity definitions,
relationships, key design notes) -- never a summary pointer.

BATCH PROHIBITIONS (hard): no image rendering, no mermaid.ink calls, no .docx output,
no AS/400 live connection, no guessing, ASCII-only text. Mermaid source blocks inside
the .md files are required (flowchart TD + erDiagram, no `?` in labels, no `( )` labels).

## 9. Module list (S501-S600)

Format: `S<No> | <Menu Name> | called program | {PROG} (inner folder) | staged source folder(s) | OUTPUT FOLDER`

All sources under `01_SOURCE_FILE\`. All 100 manifest rows Staged=Y. Companion
members (JQ/RPG/PRTF/CLP) inside the same staged folder belong to the module (rule 10.3)
-- read them and document the full module behaviour.

Batches 1-12:
- S501 | View/Print Individual Tchr Payroll | STC676CL | STC676 | STC676_View_Print_Individual_Teacher_Payroll | 501_View_Print_Individual_Tchr_Payroll
- S502 | Studio/Model Availability Listing | SXM535CL | SXM535 | SXM535_Studio_Model_Availability_Listing | 502_Studio_Model_Availability_Listing
- S503 | Exam Candidate Application Listing | SXM538CL | SXM538 | SXM538_Exam_Candidate_Application_Listing (companion SXM539 + SXM539RP) | 503_Exam_Candidate_Application_Listing
- S504 | Pre_Exam Preparation Report | SXM574CL | SXM574 | SXM574_Pre_Exam_Preparation_Report (companions SXM575RP, SXM576RP, SXM574JQ) | 504_Pre_Exam_Preparation_Report
- S505 | Print Exam Schedule Listing | SXM555CL | SXM555 | SXM555_Print_Exam_Schedule_Listing (companions SXM556, SXM556CL, SXM556RP) | 505_Print_Exam_Schedule_Listing
- S506 | Print YMA Lower Grade Exam Notice | SXM597CL | SXM597 | SXM597_Print_YMA_Lower_Grade_Exam_Notice | 506_Print_YMA_Lower_Grade_Exam_Notice
- S507 | Print YMA Higher Grade Exam Notice | SXM595CL | SXM595 | SXM595_Print_YMA_Higher_Grade_Exam_Notice | 507_Print_YMA_Higher_Grade_Exam_Notice
- S508 | Print Fundamental Exam Notice | SXM623CL | SXM623 | SXM623_Print_Fundamental_Exam_Notice (companions SXM618, SXM618IP, SXM618JQ) | 508_Print_Fundamental_Exam_Notice
- S509 | Exam Result Analysis Report | SXM561CL | SXM561 | SXM561_Exam_Result_Analysis_Report (companions SXM562, SXM569, SXM570, SXM573 + RP/PRTF, SXM561JQ) | 509_Exam_Result_Analysis_Report
- S510 | Print Certificate Collection List | SXM559CL | SXM559 | SXM559_Print_Certificate_Collection_List (companion SXM560, SXM560RP) | 510_Print_Certificate_Collection_List
- S511 | HG Grade Exam Result Notice Letter | SXM599CL | SXM599 | SXM599_HG_Grade_Exam_Result_Notice_Letter | 511_HG_Grade_Exam_Result_Notice_Letter
- S512 | Exam Certificates Printing | SXM590CL | SXM590 | SXM590_Exam_Certificates_Printing (companions SXM590IP, SXM590RP) | 512_Exam_Certificates_Printing

Batches 13-17:
- S513 | Prt Licencee Cert Collection List | SFC734CL | SFC734 | SFC734_Prt_Licencee_Cert_Collection_List (companions SFC735, SFC735RP) | 513_Prt_Licencee_Cert_Collection_List
- S514 | Examination Fee Table Listing | SXM568CL | SXM568 | SXM568_Examination_Fee_Table_Listing (companions SXM512, SXM512JQ, SXM512RP) | 514_Examination_Fee_Table_Listing
- S515 | Exam Payment By Sch/Period/Grade | SXM683CL | SXM683 | SXM683_Exam_Payment_By_Sch_Period_Grade (companions SXM684, SXM684JQ, SXM684R2, SXM684RP) | 515_Exam_Payment_By_Sch_Period_Grade
- S516 | Exam History Records Entry | SXM580CL | SXM580 | SXM580_Exam_History_Records_Entry | 516_Exam_History_Records_Entry -- **COPY+ADAPT from `05_OUTPUT\01_Music_School_Administration\477_Exam_History_Records_Entry\SXM580` (update S-No 477->516 metadata + version-history provenance line; keep FS sec 9A; spot-check facts)**
- S517 | Course Income Listing | SPM806CL | SPM806 | SPM806_Course_Income_Listing (companions SPM807, SPM807JQ) | 517_Course_Income_Listing
- S518 | Course Income Extract & Download | SPM854CL | SPM854 | SPM854_Course_Income_Extract | 518_Course_Income_Extract_And_Download
- S519 | Course Income Download By Sch/Base | SPM165CL | SPM165 | SPM165_Course_Income_Download_By_Sch_Base (companions SPM166, SPM166JQ) | 519_Course_Income_Download_By_Sch_Base
- S520 | CI Download By Sch/Base/Course | SPM202CL | SPM202 | SPM202_CI_Download_By_Sch_Base_Course (companions SPM203, SPM203JQ) | 520_CI_Download_By_Sch_Base_Course
- S521 | Maint School Transaction Code | SCH500 (NO CLP staged -- no-CLP-wrapper rule) | SCH500 | SCH500_Maint_School_Transaction_Code | 521_Maint_School_Transaction_Code
- S522 | Maint G/L Interface Number | SCH504 (NO CLP) | SCH504 | SCH504_Maint_GL_Interface_Number | 522_Maint_GL_Interface_Number **ALSO WRITE S525 (see 10.1)**
- S523 | Post SCH Transactions to G/L | SCH506CL | SCH506 | SCH506_Post_SCH_Transactions_to_GL (companion SCH506JQ) | 523_Post_SCH_Transactions_to_GL
- S524 | Course Income Analysis Inquiry | SCI500CL | SCI500 | SCI500_Course_Income_Analysis_Inquiry | 524_Course_Income_Analysis_Inquiry
- S525 | Maint G/L Interface Number | SCH504 (NO CLP) | SCH504 | -- handled by S521-S525 agent (same batch as S522) -- COPY+ADAPT of the S522 set (see 10.1)

Batches 16-20:
- S526 | Enrolment Data Extract & Download | SEN506CL | SEN506 | SEN506_Enrolment_Data_Extract_Download (companion SEN506JQ) | 526_Enrolment_Data_Extract_Download
- S527 | Enrolment/Budget Download By Sch | SEN522CL | SEN522 | SEN522_Enrolment_Budget_Download_By_Sch (companions SEN523, SEN523JQ) | 527_Enrolment_Budget_Download_By_Sch
- S528 | Enrolment/Budget Download By Crse | SEN530CL | SEN530 | SEN530_Enrolment_Budget_Download_By_Crse (companions SEN531, SEN531JQ) | 528_Enrolment_Budget_Download_By_Crse
- S529 | Active Student Extract & Download | SST888CL | SST888 | SST888_Active_Student_Extract_Download (companions SST889, SST889JQ, SST889J2) | 529_Active_Student_Extract_Download
- S530 | Extract Students Recs By PostalDis | SST555CL | SST555 | TWO staged folders exist: `SST555_Extract_Students_By_PostalDist` (uppercase exts, primary) and `SST555_Extract_Students_Recs_By_PostalDis` (lowercase exts, near-identical). Use the PRIMARY uppercase folder; note the second folder in Technical Observations | 530_Extract_Students_Recs_By_PostalDis
- S531 | Extract TRM Students With Exit Rsn | SST100CL | SST100 | SST100_Extract_TRM_Students_With_Exit_Rsn (companions SST101, SST101JQ) | 531_Extract_TRM_Students_With_Exit_Rsn
- S532 | Extract Data For YCJ Cnt By Class# | SST200CL | SST200 | SST200_Extract_Data_For_YCJ_Cnt_By_Class (companions SST201, SST201JQ) | 532_Extract_Data_For_YCJ_Cnt_By_Class
- S533 | Act Student Exist/Init Cls DwnLoad | SST985CL | SST985 | SST985_Act_Student_Exist_Init_Cls_DwnLoad (companion SST986, SST986JQ) | 533_Act_Student_Exist_Init_Cls_DwnLoad
- S534 | Term Course Enrolment Download | SST996CL | SST996 | SST996_Term_Course_Enrolment_Download (companions SST998, SST998JQ) | 534_Term_Course_Enrolment_Download
- S535 | School Enrolment Download (3 Yrs) | SEN525CL | SEN525 | SEN525_School_Enrolment_Download_3Yrs (companion SEN525JQ) | 535_School_Enrolment_Download_3Yrs
- S536 | Enrol Download By Sel Course(3Yrs) | SEN533CL | SEN533 | SEN533_Enrol_Download_By_Sel_Course_3Yrs (companion SEN533JQ) | 536_Enrol_Download_By_Sel_Course_3Yrs
- S537 | Enrolment Generate Date Enquiry | SGM632C2 | SGM632 | SGM632_Pymt_Statement_Generation_Date_Enq (shared folder: SGM632.RPG + SGM632CL.clp + SGM632C2.CLP + SGM632C3.CLP + SGM632FM.DSPF). S537 is the C2 CONTROLLER entry -- document what SGM632C2 does (and SGM632C3 if reachable); S561 documents the CLP entry. Do not duplicate each other's controller detail; cross-reference | 537_Enrolment_Generate_Date_Enquiry
- S538 | Enrolment Student/Class Count | SST643CL | SST643 | SST643_Enrolment_Student_Class_Count (companions SST641, SST641JQ, SST641R2/R3/R4/RP PRTF) | 538_Enrolment_Student_Class_Count
- S539 | Age Group Distribution & Dropout | SST644CL | SST644 | SST644_Age_Group_Distribution_Dropout (companions SST642, SST642JQ, SST642R2/RP PRTF) | 539_Age_Group_Distribution_Dropout
- S540 | Enrolment By Course Unit Book | SST720CL | SST720 | SST720_Enrolment_By_Course_Unit_Book (companions SST721, SST721JQ) | 540_Enrolment_By_Course_Unit_Book
- S541 | Student Cnt By Age Grp/Lvl/Cls Typ | SST761CL | SST761 | SST761_Student_Cnt_By_Age_Grp_Lvl_Cls (companions SST762, SST762JQ, SST762RP) | 541_Student_Cnt_By_Age_Grp_Lvl_Cls
- S542 | Retention and Dropout Report | SST626CL | SST626 | SST626_Retention_and_Dropout_Report (companions SST627, SST627JQ) | 542_Retention_and_Dropout_Report
- S543 | Retention To Extension Crses | SST693CL | SST693 | SST693_Retention_To_Extension_Crses (companions SST694, SST694JQ) | 543_Retention_To_Extension_Crses
- S544 | Active Student By Sch/Base/Course | SST912CL | SST912 | SST912_Active_Student_By_Sch_Base_Course (companions SST913, SST913JQ, SST913R2/RP PRTF) | 544_Active_Student_By_Sch_Base_Course
- S545 | Retention To Extension By Teacher | SST777CL | SST777 | SST777_Retention_To_Extension_By_Teacher (companions SST778, SST778JQ) | 545_Retention_To_Extension_By_Teacher
- S546 | Enrolment & Dropout By Comm. Month | SST783CL | SST783 | SST783_Enrolment_Dropout_By_Comm_Month (companions SST784, SST784JQ) | 546_Enrolment_Dropout_By_Comm_Month
- S547 | Dropout Report | SST972CL | SST972 | SST972_Dropout_Report (companions SST973, SST973JQ) | 547_Dropout_Report
- S548 | Enrolment & Dropout By Active Mth | SST787CL | SST787 | SST787_Enrolment_Dropout_By_Active_Mth (companions SST788, SST788JQ) | 548_Enrolment_Dropout_By_Active_Mth
- S549 | Intake/Rejoin Report By Teacher | SST792CL | SST792 | SST792_Intake_Rejoin_Report_By_Teacher (companions SST793, SST793JQ) | 549_Intake_Rejoin_Report_By_Teacher
- S550 | Retention To Extension By End Mth | SST820CL | SST820 | SST820_Retention_To_Extension_By_End_Mth (companion SST821JQ) | 550_Retention_To_Extension_By_End_Mth
- S551 | New Intake Report Fr Student Class | SST867CL | SST867 | SST867_New_Intake_Report_Fr_Student_Class (companions SST868, SST868JQ) | 551_New_Intake_Report_Fr_Student_Class
- S552 | Intake Rpt By Student Cls Crt Date | SST567CL | SST567 | SST567_Intake_Rpt_By_Student_Cls_Crt_Date (companions SST568, SST568JQ) | 552_Intake_Rpt_By_Student_Cls_Crt_Date
- S553 | Intake Rpt By StudentCls Comm.Mth | SST965CL | SST965 | SST965_Intake_Rpt_By_StudentCls_Comm_Mth (companions SST966, SST966JQ) | 553_Intake_Rpt_By_StudentCls_Comm_Mth
- S554 | Music School Enquiry | SGM685 (NO CLP) | SGM685 | SGM685_Music_School_Enquiry | 554_Music_School_Enquiry
- S555 | Licenses/Satellite School Enquiry | SFC667CL | SFC667 | SFC667CL_LicensesSatellite_School_Enquiry | 555_Licenses_Satellite_School_Enquiry
- S556 | School Operation Hours Enquiry | SGM669 (NO CLP) | SGM669 | SGM669_School_Operation_Hours_Enquiry | 556_School_Operation_Hours_Enquiry
- S557 | School SMS Store Enquiry | SST903CL | SST903 | SST903CL_School_SMS_Store_Enquiry | 557_School_SMS_Store_Enquiry
- S558 | Common Address Enquiry | MKT686CL | MKT686 | MKT686CL_Common_Address_Enquiry | 558_Common_Address_Enquiry
- S559 | GIRO Deduction Dates Enquiry | SPM791CL | SPM791 | SPM791_GIRO_Deduction_Dates_Enquiry | 559_GIRO_Deduction_Dates_Enquiry
- S560 | GIRO eDDA NETs Terminal ID Enquiry | SGM710 (NO CLP) | SGM710 | SGM710_GIRO_eDDA_NETs_Terminal_ID_Enquiry | 560_GIRO_eDDA_NETs_Terminal_ID_Enquiry
- S561 | Pymt Statement Generation Date Enq | SGM632CL | SGM632 | SGM632_Pymt_Statement_Generation_Date_Enq (shared with S537 -- see S537 note) | 561_Pymt_Statement_Generation_Date_Enq
- S562 | Admin. Charge Generation Date Enq | SGM609CL | SGM609 | SGM609_Admin_Charge_Generation_Date_Enq | 562_Admin_Charge_Generation_Date_Enq
- S563 | Tchr Payroll/Royalty Dates Enquiry | SGM585CL | SGM585 | SGM585_Teacher_Payroll_Royalty_Dates_Enquiry | 563_Tchr_Payroll_Royalty_Dates_Enquiry
- S564 | GIRO eDDA Confirmed A/C Enquiry | SPM227CL | SPM227 | SPM227_GIRO_eDDA_Confirmed_AC_Enquiry | 564_GIRO_eDDA_Confirmed_A_C_Enquiry
- S565 | Exam Fee Enquiry | SXM517CL | SXM517 | SXM517_Exam_Fee_Enquiry | 565_Exam_Fee_Enquiry
- S566 | Exam Grade Enquiry | SXM508CL | SXM508 | SXM508_Exam_Grade_Enquiry | 566_Exam_Grade_Enquiry
- S567 | Studio Charges Enquiry | SRM509CL | SRM509 | SRM509_Studio_Occupancy_Enquiry (companions SRM510, SRM510FM, SGMSRD.pf, SGMSRDL1.lf, SGMSRH.pf -- physical defs ARE staged here, use them) | 567_Studio_Charges_Enquiry
- S568 | Course Fee Enquiry By School | SGM682CL | SGM682 | SGM682_Course_Fee_By_School | 568_Course_Fee_Enquiry_By_School
- S569 | Course Fee Enquiry | SGM513CL | SGM513 | SGM513_Course_Unit_Fee_Enquiry | 569_Course_Fee_Enquiry
- S570 | Course Base Enquiry | SGM539CL | SGM539 | SGM539_Course_Base_Search | 570_Course_Base_Enquiry
- S571 | Course Code Enquiry | SGM507CL | SGM507 | SGM507_Course_Search | 571_Course_Code_Enquiry
- S572 | Course Unit Enquiry | SGM551CL | SGM551 | SGM551_Course_Unit_Search | 572_Course_Unit_Enquiry
- S573 | Course Unit Conversion Enquiry | SGM588CL | SGM588 | SGM588CL_Course_Unit_Conversion_Enquiry | 573_Course_Unit_Conversion_Enquiry
- S574 | Subject Master Enquiry | SGM593CL | SGM593 | SGM593CL_Subject_Master_Enquiry | 574_Subject_Master_Enquiry
- S575 | Age Group Enquiry | SGM583CL | SGM583 | SGM583CL_Age_Group_Enquiry | 575_Age_Group_Enquiry
- S576 | Movement Txn Code Enquiry | SST612CL | SST612 | SST612CL_Movement_Txn_Code_Enquiry | 576_Movement_Txn_Code_Enquiry
- S577 | LMS Course Unit ID Maintenance | SGM732CL | SGM732 | SGM732CL_LMS_Course_Unit_ID_Maintenance | 577_LMS_Course_Unit_ID_Maintenance
- S578 | LMS Course Unit Book Maintenance | SGM736CL | SGM736 | SGM736CL_LMS_Course_Unit_Book_Maintenance | 578_LMS_Course_Unit_Book_Maintenance
- S579 | Create Teacher LMS User Record | SLM302 (NO CLP) | SLM302 | SLM302_Create_Teacher_LMS_User_Record | 579_Create_Teacher_LMS_User_Record
- S580 | Create Staff LMS User Record | SLM303 (NO CLP) | SLM303 | SLM303_Create_Staff_LMS_User_Record | 580_Create_Staff_LMS_User_Record
- S581 | LMS Course Unit ID Enquiry | SGM733CL | SGM733 | SGM733CL_LMS_Course_Unit_ID_Enquiry | 581_LMS_Course_Unit_ID_Enquiry
- S582 | LMS Course Unit Book Enquiry | SGM735CL | SGM735 | SGM735CL_LMS_Course_Unit_Book_Enquiry | 582_LMS_Course_Unit_Book_Enquiry
- S583 | LMS Active Student Listing | SLM500CL | SLM500 | SLM500CL_LMS_Active_Student_Listing | 583_LMS_Active_Student_Listing
- S584 | Print LMS Course Unit List | SBMPGM (Parameter 1 = SGM734) | SGM734 | SGM734_Print_LMS_Course_Unit_List (SGM734.rpg only -- no CLP; SBMPGM driver staged in 01_SOURCE_FILE\_SUBPROGRAMS). {PROG} = SGM734. Document the SBMPGM batch-print driver behaviour + SGM734 selection/report logic | 584_Print_LMS_Course_Unit_List
- S585 | Print LMS Course Unit Book List | SBMPGM (Parameter 1 = SGM737) | SGM737 | SGM737_Print_LMS_Course_Unit_Book_List (SGM737.rpg only -- no CLP). {PROG} = SGM737. Same driver notes as S584; do NOT copy+adapt S584 -- SGM737 has its own (different) source | 585_Print_LMS_Course_Unit_Book_List
- S586 | SMS To Non YMS Student | SST938CL | SST938 | SST938CL_SMS_To_Non_YMS_Student | 586_SMS_To_Non_YMS_Student **ALSO WRITE S596 (see 10.1)**
- S587 | To Tchr On Urgent Matters -SchBase | SST575CL | SST575 | SST575CL_To_Tchr_On_Urgent_Matters_SchBase | 587_To_Tchr_On_Urgent_Matters_SchBase **ALSO WRITE S597 (see 10.1)**
- S588 | GIRO Student On Urgent Matters-Sch | SST576CL | SST576 | SST576CL_GIRO_Student_On_Urgent_MattersSch | 588_GIRO_Student_On_Urgent_Matters_Sch **ALSO WRITE S598 (see 10.1)**
- S589 | Urgent SMS-By Sch (Incl Inactive) | SST590CL | SST590 | SST590CL_Urgent_SMSBy_Sch_Incl_Inactive | 589_Urgent_SMS_By_Sch_Incl_Inactive **ALSO WRITE S599 (see 10.1)**
- S590 | To Inform Urgent Matters - By Sch | SST571CL | SST571 | SST571CL_To_Inform_Urgent_Matters_By_Sch | 590_To_Inform_Urgent_Matters_By_Sch **ALSO WRITE S600 (see 10.1)**
- S591 | To Inform Urgent Matters - By Cls | SST572CL | SST572 | SST572CL_To_Inform_Urgent_Matters_By_Cls | 591_To_Inform_Urgent_Matters_By_Cls
- S592 | To inform Urgent Matters By Tchr# | SST580CL | SST580 | SST580CL_To_inform_Urgent_Matters_By_Tchr | 592_To_Inform_Urgent_Matters_By_Tchr
- S593 | SMS Store Maintenance | SST902 (NO CLP) | SST902 | SST902_SMS_Store_Maintenance | 593_SMS_Store_Maintenance
- S594 | Inform Lesson Delay By Sch/Course | SST582CL | SST582 | SST582CL_Inform_Lesson_Delay_By_SchCourse | 594_Inform_Lesson_Delay_By_Sch_Course
- S595 | School SMS Enquiry | SST864CL | SST864 | SST864CL_School_SMS_Enquiry | 595_School_SMS_Enquiry
- S596 | SMS To Non YMS Student | SST938CL | SST938 | -- handled by batch S586-S590 agent -- SKIP (see 10.1)
- S597 | To Tchr On Urgent Matters -SchBase | SST575CL | SST575 | -- handled by batch S586-S590 agent -- SKIP (see 10.1)
- S598 | GIRO Student On Urgent Matters-Sch | SST576CL | SST576 | -- handled by batch S586-S590 agent -- SKIP (see 10.1)
- S599 | Urgent SMS-By Sch (Incl Inactive) | SST590CL | SST590 | -- handled by batch S586-S590 agent -- SKIP (see 10.1)
- S600 | To Inform Urgent Matters - By Sch | SST571CL | SST571 | -- handled by batch S586-S590 agent -- SKIP (see 10.1)

## 10. Batch-specific rules

### 10.1 Internal duplicate pairs (SAME program under two S Nos in this batch)
S522/S525 (SCH504), S586/S596 (SST938), S587/S597 (SST575), S588/S598 (SST576),
S589/S599 (SST590), S590/S600 (SST571).
The LOWER S No is written fresh; the HIGHER S No is a copy+adapt of the lower set:
copy all 4 files into `{HIGHER}_{Same_Folder_Name}\{PROG}\`, then update S-No
metadata in each file, add a version-history provenance line ("copied+adapted from
S{lower} set"), and verify the FS still contains `## 9A`. Log each copy+adapt write
with START/DONE (duration "copy+adapt").

### 10.2 Copy+adapt from existing complete sets
- S516 (SXM580) <- `05_OUTPUT\01_Music_School_Administration\477_Exam_History_Records_Entry\SXM580\`
  (S-No 477 -> 516; keep `## 9A`; spot-check key facts against the staged source).

### 10.3 Report/batch programs with companion members
Most S501-S560 report/download modules stage companion JQ (query), print RPG and
PRTF members in the SAME folder (see per-module notes in section 9). Read the
companions and document the full module behaviour (selection screen -> JQ extraction
-> PRTF/print layout where traceable). Where a companion's logic is not fully
traceable, use "Unable to determine from source code."

### 10.4 No-CLP-wrapper modules
S521 (SCH500), S522/S525 (SCH504), S554 (SGM685), S556 (SGM669), S560 (SGM710),
S579 (SLM302), S580 (SLM303), S584 (SGM734 via SBMPGM), S585 (SGM737 via SBMPGM),
S593 (SST902), S537 (SGM632C2 -- controller .CLP staged, document it).
Document that no SGM580/GETUSR auth call exists in the staged entry point and that
access is enforced by the calling menu and IBM i object authority. Do NOT assume an
auth program that is not in source.

### 10.5 Missing sources
If a called program or physical file definition is not staged, mark it "Not found"
and write "Unable to determine from source code." for unprovable behaviour.
Known-available shared utilities (CTLSRC/MMSRC/_SUBPROGRAMS): SGM580, DATE10,
DAT507, DAT508, DEV500, SBMPGM, MENUCTL, MENUPRF, GETQJ, MSGJOBQ, TBLF03/04, TBLFLD,
TBLSTR, GETGST, SST508.

## 11. Batch logs
Each batch writes START/DONE lines around EVERY write to
`05_OUTPUT\_BUILDLOG_S5xx_S5yy.md` (one log per 5-module batch, 20 logs), then ends
with the section 8 report (per-module table with file sizes + auth + top findings +
not-found deps, per-document durations from the log, batch total, missing-source
summary).