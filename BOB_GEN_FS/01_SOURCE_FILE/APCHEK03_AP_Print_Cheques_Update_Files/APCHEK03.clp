/*******************************************************************/
/****** MODIFIED ON  : 30/09/93                                *****/
/****** MODIFIED BY  : CATHERINE KONG C K                      *****/
/****** MODIFICATION : Modified program logic to remove Pre    *****/
/******                Cheque Run from option and split Print  *****/
/******                Cheques & Update Files to two options.  *****/
/******                (Note: If user are running Auto Cheque  *****/
/******                 they must perform both Print Cheques   *****/
/******                 and Update Files; if not they will     *****/
/******                 only need to perform Update Files.)    *****/
/*******************************************************************/
/*-----------------------------------------------------------*/
/* Modified On  : 6 July 95                                  */
/* Modified By  : Lee Lay Eng                                */
/* Modification : - To pass the 3rd parameter as 'X' instead */
/*                  of ' ' when calling AP0041               */
/*                - call AP0039 to set the control flag to   */
/*                  'YYY' if cheque update is selected       */
/*-----------------------------------------------------------*/
/* Modified On  : 4 Sept 95                                  */
/* Modified By  : Lee Lay Eng                                */
/* Modification : To add an additional paramter as an error  */
/*                control flag to indicate duplication of    */
/*                cheque number.                             */
/*-----------------------------------------------------------*/
/*** Modified On  : 25 June 96                            ***/
/*** Modified By  : Lee Lay Eng                           ***/
/*** Modification : To monitor message CPF3130 while      ***/
/***                clearing records.                     ***/
/***------------------------------------------------------***/
/*** Modified On  : 28/10/1999                            ***/
/*** Modified By  : Chua Ee Shan                          ***/
/*** Modification : to display dates in dd/mm/yyyy format ***/
/***------------------------------------------------------***/
/*** Modified On  : 24/01/2000                            ***/
/*** Modified By  : Chua Ee Shan                          ***/
/*** Modification : to call AP0500 (verify a/p supervisor ***/
/***              : password) when update files selection ***/
/***              : is made                               ***/
/***------------------------------------------------------***/
/*** Modified On  : 08/01/2002                            ***/
/*** Modified By  : Chua Ee Shan                          ***/
/*** Modification : to call AP0530 instead of AP0032      ***/
/***              : -- for the new cheque format & advice;***/
/***              : to add cheque format option for user  ***/
/***              : to print either old or new format     ***/
/***------------------------------------------------------***/
/*** Modified On  : 26/06/2002                            ***/
/*** Modified By  : Chua Ee Shan                          ***/
/*** Modification : to remove cheque format option        ***/
/***------------------------------------------------------***/
/*** Modified On  : 25/10/2002                            ***/
/*** Modified By  : Chua Ee Shan                          ***/
/*** Modification : to add WRKOPN file & program AP0532   ***/
/***              : (to combine split invoices into 1     ***/
/***              : main invoice)                         ***/
/***------------------------------------------------------***/
/*** Modified On  : 22/04/2005                            ***/
/*** Modified By  : Chua Ee Shan                          ***/
/*** Modification : to clear apchex file                  ***/
/***---------------------------------------------------------------***/
/*** Modified On  : 04/01/2008                                     ***/
/*** Modified By  : Chua Ee Shan                                   ***/
/*** Modification : to call AP0533 to print cheque in new format   ***/
/***              : (INFOPRINT); program AP0535 is created for     ***/
/***              : printing both old (AP0530) & new (AP0533)      ***/
/***              : cheque format occurred in one cheque selection ***/
/***              : batch; option 9547 is to keep the last cheque  ***/
/***              : no. of old cheque form format                  ***/
/***---------------------------------------------------------------***/
/*** Modified On  : 12/02/2008                                     ***/
/*** Modified By  : Chua Ee Shan                                   ***/
/*** Modification : to create new logical file WRKOPNL2 to print   ***/
/***              : new cheque format with bigger cheque no. first ***/
/***---------------------------------------------------------------***/
/*** Modified On  : 26/05/2008                                     ***/
/*** Modified By  : Chua Ee Shan                                   ***/
/*** Modification : to check if cheque update process is allowed   ***/
/***              : (by calling AP0508 to check Cheque Date <=     ***/
/***              :  Current Date)                                 ***/
/***---------------------------------------------------------------***/
/*** Modified On  : 13/01/2010                                     ***/
/*** Modified By  : Chua Ee Shan                                   ***/
/*** Modification : to check if cheque date cycle not equal to     ***/
/***              : current cycle, do not allow cheque update      ***/
/***---------------------------------------------------------------***/
/*** Modified On  : 31/10/2014                                     ***/
/*** Modified By  : Chua Ee Shan                                   ***/
/*** Modification : to call AP0510 to update OPTIONS to indicate   ***/
/***              : Auto Cheques printed                           ***/
/***---------------------------------------------------------------***/
/*** Modified On  : 25/10/2017                                     ***/
/*** Modified By  : Chua Ee Shan                                   ***/
/*** Modification : to create new logical file WRKOPNL5 to print   ***/
/***              : new cheque format with smaller cheque no. first***/
/***---------------------------------------------------------------***/
/*** Modified On  : 10/01/2018                                     ***/
/*** Modified By  : Chua Ee Shan                                   ***/
/*** Modification : to use WRKOPNL2 to print cheque with bigger    ***/
/***              : cheque no. first                               ***/
/***---------------------------------------------------------------***/
/*===================================================================*/
/*  APCHEK03 - RUN THE CHEQUES AND UPDATE THE FILES                  */
/*===================================================================*/
             PGM
             DCL        VAR(&ERROR) TYPE(*CHAR) LEN(3)
             DCL        VAR(&CTLQS#) TYPE(*DEC) LEN(4) VALUE(0)
             DCL        VAR(&DUM) TYPE(*DEC) LEN(10) VALUE(3)
             DCL        VAR(&OUTQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FORMTYPE) TYPE(*CHAR) LEN(10)
             DCL        VAR(&QUE) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOB) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBD) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&USR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&ACTION) TYPE(*CHAR) LEN(1) VALUE('U')
             DCL        VAR(&OKFLAG) TYPE(*CHAR) LEN(1)

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DRAWER) TYPE(*DEC) LEN(1 0) VALUE(5)
             DCL        VAR(&ERRFLG) TYPE(*CHAR) LEN(1)

             DCLF       FILE(AP0041FM)

             DCL        VAR(&SYSDAT) TYPE(*DEC) LEN(8 0)
             CALL       PGM(DATE10) PARM(&SYSDAT)

/*===================================================================*/
/*  MAKE SURE ALL THE STEPS HAVE BEEN CARRIED OUT FIRST              */
/*===================================================================*/
             OVRDBF     FILE(WORKFILE) MBR(CHEQUES)
             CALL       PGM(AP0041) PARM('X' 'X' 'X' 'X' &ERROR)
             IF         COND(&ERROR = 'YES') THEN(GOTO CMDLBL(END))

/*===================================================================*/
/*  PROMPT THE USER FOR 1 = PRINT CHEQUES & 2 = UPDATE FILES         */
/*===================================================================*/
             CALL       PGM(MENU13) PARM(&CTLCTR &CTLSCR)
 SCR3:       SNDRCVF    RCDFMT(SCRN3)
/********    CHGVAR     VAR(&IN20) VALUE('0') ********/
/********    CHGVAR     VAR(&ERRMSG) VALUE('                      ')**/
             CHGVAR     VAR(&ERRMSG) +
                          VALUE('                                     -
                            ')

             IF         COND(&IN91 *EQ '1') THEN(GOTO CMDLBL(END))

             IF         COND((&SELECT *NE '1') *AND (&SELECT *NE +
                          '2')) THEN(DO)
             CHGVAR     VAR(&SELECT) VALUE(' ')
             GOTO       CMDLBL(SCR3)
             ENDDO

/********    IF         COND((&CHQFMT *NE 'O') *AND (&CHQFMT *NE +
                          'N')) THEN(DO)+
             CHGVAR     VAR(&IN20) VALUE('1')+
             CHGVAR     VAR(&ERRMSG) VALUE('Invalid Cheque Format.')+
             GOTO       CMDLBL(SCR3)+
             ENDDO                  *********/

/*===================================================================*/
/*  if "2" then check if cheque date <= current date before proceed  */
/*===================================================================*/
             CHGVAR     VAR(&ERRFLG) VALUE('N')
             IF         COND(&SELECT *EQ '2') THEN(CALL PGM(AP0508) +
                          PARM(&ERRFLG))
             IF         COND(&ERRFLG *EQ 'Y') THEN(DO)
             CHGVAR     VAR(&ERRMSG) VALUE(' Cheque Update not +
                          allowed, Cheque Date must be <= Current +
                          Date. ')
             GOTO       CMDLBL(SCR3)
             ENDDO      /** &errflg = 'y' **/

             IF         COND(&ERRFLG *EQ 'X') THEN(DO)
             CHGVAR     VAR(&ERRMSG) VALUE('Cheque Update not +
                          allowed, Cheque Date Cycle not = Current +
                          Cycle.')
             GOTO       CMDLBL(SCR3)
             ENDDO      /** &errflg = 'x' **/

/*===================================================================*/
/*  if "2" then prompt for a/p supervisor password                   */
/*===================================================================*/
             IF         COND(&SELECT *EQ '2') THEN(CALL PGM(AP0500) +
                          PARM(&COMCOD))
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(SCR3))

/*===================================================================*/
/*  IF "1" THEN SUBMIT THE PRE CHEQUE PROGRAM - not applicable       */
/*===================================================================*/
         /*  IF         COND(&SELECT *EQ '1') THEN(DO)  */
         /*  CALL       PGM(SBMPGM) PARM('AP0066CL')    */
         /*  GOTO       CMDLBL(END)                     */
         /*  ENDDO                                      */

/*===================================================================*/
/*  WHAT IS THE DEFAULT OUTQ FOR THE CHEQUES?                        */
/*===================================================================*/
             CHGVAR     VAR(&CTLQS#) VALUE(2008)
             CALL       PGM(MENU16) PARM(&CTLQS# 'X' 'X' 'X' &DUM +
                          &OUTQ)

             CHKOBJ     OBJ(&OUTQ) OBJTYPE(*OUTQ)
             MONMSG     MSGID(CPF9801) EXEC(CHGVAR VAR(&OUTQ) +
                          VALUE('QPRINT'))

/*===================================================================*/
/*  CALL SUB-PROGRAM TO GET THE CHEQUE TYPE FROM BANK TABLE FILE     */
/*===================================================================*/
             CALL       PGM(AP0110) PARM(&FORMTYPE)

             IF         COND(&OUTQ = ' ') THEN(CHGVAR VAR(&OUTQ) +
                          VALUE('QPRINT'))

/*===================================================================*/
/*  OVERRIDE THE REPORT FILE TO THE CHEQUE PRINT FORMAT              */
/*  NOTE - THIS IS ALWAYS MODIFIED FOR EACH CUSTOMER                 */
/*===================================================================*/
/* ck        OVRPRTF    FILE(REPORT) PAGESIZE(42 132) LPI(6) CPI(10) */
/* ck                     OVRFLW(42) ALIGN(*YES) PRTQLTY(*NLQ) +     */
/* ck                     OUTQ(&OUTQ) FORMTYPE(&FORMTYPE) +          */
/* ck                     SCHEDULE(*IMMED) HOLD(*YES) SAVE(*YES)     */

/******     IF         COND(&CHQFMT *EQ 'O') THEN(DO)+
             OVRPRTF    FILE(REPORT) PAGESIZE(22 132) LPI(6) CPI(10) +
                          OVRFLW(22) ALIGN(*YES) PRTQLTY(*NLQ) +
                          OUTQ(&OUTQ) FORMTYPE(&FORMTYPE) +
                          SCHEDULE(*IMMED) HOLD(*YES) SAVE(*YES)+
             OVRPRTF    FILE(REPORT1) FORMTYPE(CHK_ATTCH) HOLD(*YES) +
                          SAVE(*YES)+
             ENDDO                  *********/

/********    IF         COND(&CHQFMT *EQ 'N') THEN(DO) *******/
             OVRPRTF    FILE(AP0530RP) ALIGN(*YES) PRTQLTY(*NLQ) +
                          OUTQ(&OUTQ) FORMTYPE(&FORMTYPE) +
                          SCHEDULE(*IMMED) HOLD(*YES) SAVE(*YES)
             OVRPRTF    FILE(AP0530R2) FORMTYPE(CHK_ATTCH) HOLD(*YES) +
                          SAVE(*YES)
/********    ENDDO *********/

/*===================================================================*/
/*  IF "1" THEN SUBMIT THE PRINT CHEQUE PROGRAM                      */
/*===================================================================*/
             IF         COND(&SELECT *EQ '1') THEN(DO)
             CHGJOB     SWS(1XXXXXXX)
LOOP1:       CLRPFM     FILE(APCHK#)
             MONMSG     MSGID(CPF3130) EXEC(GOTO CMDLBL(LOOP1))

             OVRDBF     FILE(APCHEKL2) TOFILE(APCHEKL3)

/**********  IF    COND(&CHQFMT *EQ 'O') THEN(CALL PGM(AP0032)) + ****/
                          /* PRINT THE CHEQUES */

/**********  IF    COND(&CHQFMT *EQ 'N') THEN(CALL PGM(AP0530)) + ****/
                          /* PRINT THE CHEQUES */

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKOPN' &MBR)
             OVRDBF     FILE(WRKOPN) MBR(&MBR)
             CALL       PGM(ADDLFMBR) PARM('WRKOPNL1' 'WRKOPN' &MBR)
             OVRDBF     FILE(WRKOPNL1) MBR(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKSKM' &MBR)
             OVRDBF     FILE(WRKSKM) MBR(&MBR)

             CALL       PGM(AP0532)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKOPN' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKOPNL1' 'WRKOPN' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKOPNL2' 'WRKOPN' &MBR1)
/***         CALL       PGM(ADDLFMBR) PARM('WRKOPNL5' 'WRKOPN' &MBR1)*/

             /***************************************************/
             /** (1) copy all invoices to wrkopn mbr1          **/
             /** (2) with flag='L' (only records with cheque#  **/
             /**     <= last cheque# in option 9547 wanted)    **/
             /**     passed to AP0535, program will delete all **/
             /**     other records with cheque# > last cheque# **/
             /** (3) AP0530 will print all records left in     **/
             /**     wrkopn (cheque# <= last cheque#) in old   **/
             /**     format                                    **/
             /***************************************************/
             OPNQRYF    FILE((WRKOPN &MBR)) FORMAT(WRKOPN) OPNID(OPN01)
             OVRDBF     FILE(WRKOPN) MBR(&MBR1)
             OVRDBF     FILE(WRKOPNL1) MBR(&MBR1)
             CPYFRMQRYF FROMOPNID(OPN01) TOFILE(WRKOPN) TOMBR(&MBR1) +
                          MBROPT(*ADD) FMTOPT(*MAP *DROP)
             CHGVAR     VAR(&FLAG) VALUE('L') /** <= last cheque # **/
             CALL       PGM(AP0535) PARM(&FLAG)

             /********************************/
             /** to print old cheque format **/
             /********************************/
             OVRDBF     FILE(WRKOPN) MBR(&MBR1)
             OVRDBF     FILE(WRKOPNL1) MBR(&MBR1)
             CALL       PGM(AP0530)
             CLOF       OPNID(OPN01)

             /****************************************************/
             /** (1) copy all invoices to wrkopn mbr1 again     **/
             /** (2) with flag='G' (only records with cheque#   **/
             /**     > last cheque# in option 9547 wanted)      **/
             /**     passed to AP0535, program will delete all  **/
             /**     other records with cheque# <= last cheque# **/
             /** (3) AP0533 will print all records left in      **/
             /**     wrkopn (cheque# > last cheque#) in new     **/
             /**     format                                     **/
             /****************************************************/
             OVRDBF     FILE(WRKOPN) MBR(&MBR)
             OPNQRYF    FILE((WRKOPN &MBR)) FORMAT(WRKOPN) OPNID(OPN02)
             OVRDBF     FILE(WRKOPN) MBR(&MBR1)
             OVRDBF     FILE(WRKOPNL1) MBR(&MBR1)
             CPYFRMQRYF FROMOPNID(OPN02) TOFILE(WRKOPN) TOMBR(&MBR1) +
                          MBROPT(*ADD) FMTOPT(*MAP *DROP)
             CHGVAR     VAR(&FLAG) VALUE('G') /** > last cheque # **/
             CALL       PGM(AP0535) PARM(&FLAG)

             /********************************/
             /** to print new cheque format **/
             /********************************/
             OVRDBF     FILE(WRKOPN) MBR(&MBR1)
             OVRDBF     FILE(WRKOPNL1) MBR(&MBR1)
             OVRDBF     FILE(WRKOPNL2) MBR(&MBR1)
/***         OVRDBF     FILE(WRKOPNL5) MBR(&MBR1) ***/
             OVRPRTF    FILE(AP0533IP) DRAWER(&DRAWER) +
                          FORMTYPE(&FORMTYPE) HOLD(*YES) SAVE(*YES)
             OVRPRTF    FILE(AP0533I2) HOLD(*YES) SAVE(*YES)
             CALL       PGM(AP0533)
             CLOF       OPNID(OPN02)

             /********************************************************/
             /** to update options to indicate auto cheques printed **/
             /********************************************************/
             CALL       PGM(AP0510) PARM(&ACTION &OKFLAG)

             /********************************************/
             /** to close all files & delete work files **/
             /********************************************/
/********    DLTOVR     FILE(WRKOPN)********/
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKOPNL1' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKOPN  ' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKOPNL1' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKOPNL2' &MBR1)
/***         CALL       PGM(ZAPMBR) PARM('WRKOPNL5' &MBR1) ***/
             CALL       PGM(ZAPMBR) PARM('WRKOPN  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKSKM  ' &MBR)

             GOTO       CMDLBL(END)
             ENDDO      /** &select *eq '1' **/

/*===================================================================*/
/*  IF "2" THEN ASK USER WHETHER WANT TO UPDATE THE FILE             */
/*===================================================================*/
 MENU:       SNDRCVF    RCDFMT(SCRN2)
             IF         COND(&CANCOD = 'CANCEL ') THEN(GOTO +
                          CMDLBL(CLEAR))

         /*  ELSE       CMD(IF COND(&CANCOD = 'CONTINUE') THEN(GOTO +
                          CMDLBL(PRINT))) */
             IF         COND(&CANCOD = 'CONTINUE') THEN(GOTO +
                          CMDLBL(UPDATE))
             GOTO       CMDLBL(MENU)

/*===================================================================*/
/*  IF CANCEL; CLEAR ALL WORKFILES                                   */
/*===================================================================*/
 CLEAR:      CLRPFM     APCHEK
             MONMSG     MSGID(CPF3130) EXEC(GOTO CMDLBL(CLEAR))

 LOOP6:      CLRPFM     APCHEX
             MONMSG     MSGID(CPF3130) EXEC(GOTO CMDLBL(LOOP6))

 LOOP2:      CLRPFM     APCHKW
             MONMSG     MSGID(CPF3130) EXEC(GOTO CMDLBL(LOOP2))

 LOOP3:      CLRPFM     APCRED
             MONMSG     MSGID(CPF3130) EXEC(GOTO CMDLBL(LOOP3))

 LOOP4:      CLRPFM     APCHK#
             MONMSG     MSGID(CPF3130) EXEC(GOTO CMDLBL(LOOP4))

             RCLRSC
 LOOP5:      CLRPFM     FILE(WORKFILE) MBR(CHEQUES)
             MONMSG     MSGID(CPF3130) EXEC(GOTO CMDLBL(LOOP5))

             GOTO       CMDLBL(END)

/*===================================================================*/
/*  NOW SUBMIT APCHEK04 TO UPDATE THE FILES & PRODUCE GL BATCH       */
/*===================================================================*/
 UPDATE:     CALL       AP0039 'YYY '           /* CONTROL FLAGS */
             DLTOVR     FILE(*ALL)
             RTVJOBA    JOB(&JOB) USER(&USR)
             CHGMSGQ    MSGQ(&JOB) DLVRY(*NOTIFY) PGM(MENU36)
             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ ' ')
             CHGJOB     OUTQ(&QUE)
             RCLRSC

             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('CHEQ_UPDAT')
             CALL       PGM(SBMPGM) PARM('APCHEK04')
             CALL       PGM(MSGJOBQ) PARM('CHEQ_UPDAT')
             CHGDTAARA  DTAARA(*LDA (501 10)) VALUE('          ')
             GOTO       CMDLBL(END)

 END:        ENDPGM
