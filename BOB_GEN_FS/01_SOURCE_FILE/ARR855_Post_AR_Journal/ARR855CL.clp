/*********************************************************************/
/*****  PROGRAM NAME :  ARR855CL                                 *****/
/*****  DESCRIPTION  :  A/R JOURNAL POSTING TO G/L               *****/
/*********************************************************************/
/* Modified On  : 12 Dec 94                                          */
/* Modified By  : Lee Lay Eng                                        */
/* Modification : Add in a new prg ARR820 to update Period & Year to */
/*                GLHEAD.                                            */
/*********************************************************************/
/* Modified On  : 26/04/2005                                         */
/* Modified By  : Chua Ee Shan                                       */
/* Modification : to cater foreign amount                            */
/*********************************************************************/
             PGM

             DCL        VAR(&JEM) TYPE(*CHAR) LEN(8)
/*           DCL        VAR(&REP) TYPE(*CHAR) LEN(8)                */
             DCL        VAR(&DATA) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INDATE) TYPE(*DEC) LEN(6)
             DCL        VAR(&VENTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FWSID) TYPE(*CHAR) LEN(10)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             CALL       PGM(AP0502) PARM(&VENTYP &FWSID &COMCOD)
             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END1))

/*===================================================================*/
/* 1. Get the next G/L Batch Number                                  */
/* 2. Set up GLJENT                                                  */
/* 3. Set up GLRECP (COMMENTED ON 27/8/93)                           */
/*===================================================================*/
             IF         COND(&VENTYP *EQ 'L') THEN(DO)
             CALL       PGM(GLGET) PARM('DJ' &JEM)
             CALL       PGM(ADDMBR) PARM('GLJENT' &JEM)
             OVRDBF     FILE(GLJENT) MBR(&JEM)
             ENDDO
             ELSE       CMD(DO)
             CALL       PGM(GLGET) PARM('FD' &JEM)
             CALL       PGM(ADDMBR) PARM('GLJENT' &JEM)
             OVRDBF     FILE(GLJENT) MBR(&JEM)
             CALL       PGM(ADDMBR) PARM('GLJENX' &JEM)
             OVRDBF     FILE(GLJENX) MBR(&JEM)
             ENDDO

 /*          CALL       PGM(MBRGET) PARM(&REP)                       */
 /*          CALL       PGM(ADDMBR) PARM('GLRECP' &REP)              */
 /*          OVRDBF     FILE(GLRECP) MBR(&REP)                       */

/*===================================================================*/
/*   Create JE entries from ARJRNL records                           */
/*===================================================================*/
             CHGVAR     VAR(&DATA) VALUE('N')
             CALL       PGM(ARR855) PARM(&DATA &JEM &INDATE &VENTYP)

             IF         COND(&DATA *EQ 'N') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('GLJENT' &JEM)
             IF         COND(&VENTYP *EQ 'F') THEN(CALL PGM(ZAPMBR) +
                          PARM('GLJENX' &JEM))
             GOTO       CMDLBL(END)
             ENDDO

/*===================================================================*/
/*  Create a new G/L Suspended Batch on GLHEAD                       */
/*===================================================================*/
             IF         COND(&VENTYP *EQ 'F') THEN(CALL PGM(GL0012) +
                          PARM(&JEM 'ACCOUNTS RECEIVABLE JOURNAL' +
                          'ARR855CL' 'F.D.'))
             ELSE       CMD(CALL PGM(GL0012) PARM(&JEM 'ACCOUNTS +
                          RECEIVABLE JOURNAL' 'ARR855CL' 'D.J.'))

/*===================================================================*/
/*  To update the Period and Year to GLHEAD                          */
/*===================================================================*/
             CALL       PGM(ARR820) PARM(&JEM &INDATE)

/*===================================================================*/
/*  Summaries the JE entries created above & print report            */
/*===================================================================*/
    /*       CALL       PGM(GL0136) PARM(&JEM &INDATE)         */

/*===================================================================*/
/*  Clean up                                                         */
/*===================================================================*/
 END:        DLTOVR     FILE(GLJENT)
             IF         COND(&VENTYP *EQ 'F') THEN(DLTOVR FILE(GLJENX))
   /*        DLTOVR     FILE(GLRECP)                          */
   /*        CALL       PGM(ZAPMBR) PARM('GLRECP' &REP)       */

 END1:       ENDPGM
