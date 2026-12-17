     /************************************************************* +
        PROGRAM NAME: SPM807JQ                                      +
        WRITTEN ON  : 2 Aug 2004                                    +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       :                                               +
                                                                    +
      Date    Name   Description                                    +
      060406  TAYLH  Add Flg MTRNUM to indicate multi sch selected  +
                     or blank for all schools (N-All, Y-multi sel)  +
                     Add Flg MCRSCD to indicate multi crs selected  +
                     or blank for all course  (N-All, Y-multi sel)  +
      160811  TAYLH  Add New report format Report 5 -Request by AFD +
      181011  TAYLH  Change input Report YM to Report Date From/To  +
                     Add workfile WRKBSE                            +
      050214  TAYLH  Recompile to change SPM086R2 to 240 15cpi      +
      011217  TAYLH  Chg WRKDP to Share(*YES)                       +
     /**************************************************************/
/*  START:   PGM        PARM(&REPYMC &REP1 &REP2 &REP3 &REP4 &REP5 +
                          &MTRNUM &MCRSCD &MBR1)                   **/

 START:      PGM        PARM(&REP1 &REP2 &REP3 &REP4 &REP5 +
                          &REPFRC &REPTOC &MTRNUM &MCRSCD &MBR1)

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&REPYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&REPYMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&REPFR)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&REPFRC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&REPTO)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&REPTOC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RYM8)  TYPE(*DEC) LEN(8 0)
             DCL        VAR(&RYM6)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&RYM4)  TYPE(*DEC) LEN(4 0)
             DCL        VAR(&RYM2)  TYPE(*DEC) LEN(2 0)
             DCL        VAR(&REP1)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP2)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP3)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP4)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&REP5)  TYPE(*CHAR) LEN(1)
             DCL        VAR(&MTRNUM) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MCRSCD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FRDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&ENDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FRDATC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ENDATC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&SELCON) TYPE(*CHAR) LEN(100)

             CALL       PGM(ADDMBR) PARM('WRKSCH' &MBR1)
             CALL       PGM(ADDMBR) PARM('WRKBSE' &MBR1)
             OVRDBF     FILE(WRKSCH) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKBSE) MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDP)  MBR(&MBR1) SHARE(*YES)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1) SHARE(*YES)

 /**         CHGVAR     VAR(&REPYM)  VALUE(&REPYMC)           **/
             CHGVAR     VAR(&REPFR)  VALUE(&REPFRC)
             CHGVAR     VAR(&REPTO)  VALUE(&REPTOC)

 /*          CHGVAR     VAR(&RYM2)  VALUE(&REPYM /10000)             */
 /*          CHGVAR     VAR(&RYM6)  VALUE(&RYM2 * 10000)             */
 /*          CHGVAR     VAR(&RYM4)  VALUE(&REPYM - &RYM6)            */
 /*          CHGVAR     VAR(&FRDATE) VALUE((&RYM4  * 100) + 01)      */
 /*          CHGVAR     VAR(&ENDATE) VALUE((&RYM4  * 100) + 31)      */
 /*          CHGVAR     VAR(&FRDATC) VALUE(&FRDATE)                  */
 /*          CHGVAR     VAR(&ENDATC) VALUE(&ENDATE)                  */
 /**/
             CHGVAR     VAR(&RYM2)  VALUE(&REPFR /1000000)
             CHGVAR     VAR(&RYM8)  VALUE(&RYM2 * 1000000)
             CHGVAR     VAR(&FRDATE) VALUE(&REPFR - &RYM8)
             CHGVAR     VAR(&FRDATC) VALUE(&FRDATE)
    /**/
             CHGVAR     VAR(&RYM2)  VALUE(&REPTO /1000000)
             CHGVAR     VAR(&RYM8)  VALUE(&RYM2 * 1000000)
             CHGVAR     VAR(&ENDATE) VALUE(&REPTO - &RYM8)
             CHGVAR     VAR(&ENDATC) VALUE(&ENDATE)
    /**/
             CHGVAR     VAR(&SELCON) VALUE('(STRCEN *EQ 1) *AND +
                          (STXDAT *GE (' || &FRDATC || ')) *AND +
                          (STXDAT *LE (' || &ENDATC || ')) ')

 /*                                                                 */
             OVRDBF     FILE(SCHAUD) SHARE(*YES)
             OPNQRYF    FILE((SCHAUD)) QRYSLT(&SELCON) +
                          MAPFLD((STXDAT 'SCHAUD/STXDAT') (STRCEN +
                          'SCHAUD/STRCEN'))
             CLRPFM     FILE(WRKSCH) MBR(&MBR1)
             CALL       PGM(SPM807) PARM(&MTRNUM &MCRSCD)
             DLTOVR     FILE(SCHAUD)
             CLOF       OPNID(SCHAUD)
     /*                                                            */
     /*  Report 1 : Detail Rpt Sch/Base/Course/Cours unit          */

             IF         COND(&REP1 = 'X') THEN(DO)

             OPNQRYF    FILE((WRKSCH)) KEYFLD((STRLOC) (SGBNUM) +
                          (STRREF)(STITEM)) OPNID(WRKSCH1)

     /*      CALL       PGM(SPM808) PARM(&REPYM)               */
             CALL       PGM(SPM808) PARM(&REPFR &REPTO)

             CLOF       OPNID(WRKSCH1)
             ENDDO

     /*                                                            */
     /*  Report 2 : Summary Sch/Base/Sub-Base/Course               */

             IF         COND(&REP2 = 'X') THEN(DO)

             OPNQRYF    FILE((WRKSCH)) KEYFLD((STRLOC) (SGBNUM) +
                          (SGBSBS) (SGBCAT) (SGBSCT) (STRREF) +
                          (STITEM)) OPNID(WRKSCH2)

     /*      CALL       PGM(SPM809) PARM(&REPYM)                  */
             CALL       PGM(SPM809) PARM(&REPFR &REPTO)

             CLOF       OPNID(WRKSCH2)
             ENDDO
     /*                                                            */
     /*  Report 3 : Summary Base/Sub-Base/Course                   */

             IF         COND(&REP3 = 'X') THEN(DO)

             OPNQRYF    FILE((WRKSCH)) KEYFLD((SGBNUM) +
                          (SGBSBS) (SGBCAT) (SGBSCT) (STRREF) +
                          (STITEM)) OPNID(WRKSCH3)

   /*        CALL       PGM(SPM810) PARM(&REPYM)                  */
             CALL       PGM(SPM810) PARM(&REPFR &REPTO)

             CLOF       OPNID(WRKSCH3)
             ENDDO
     /*                                                            */
     /*  Report 4 : Summary Base/Sub-Base                          */

             IF         COND(&REP4 = 'X') THEN(DO)

             OPNQRYF    FILE((WRKSCH)) KEYFLD((SGBNUM) (SGBSBS)) +
                          OPNID(WRKSCH4)

     /*      CALL       PGM(SPM811) PARM(&REPYM)                 */
             CALL       PGM(SPM811) PARM(&REPFR &REPTO)

             CLOF       OPNID(WRKSCH4)
             ENDDO
     /*                                                            */
     /*  Report 5 : Summary Base/Course/School                     */
     /*             Request by AFD SSR# 16/8/2011                  */

             IF         COND(&REP5 = 'X') THEN(DO)

             OPNQRYF    FILE((WRKSCH)) KEYFLD((STRLOC))  +
                        OPNID(WRKSCH5)

             CALL       PGM(SPM087)

             CLOF       OPNID(WRKSCH5)


             OPNQRYF    FILE((WRKSCH)) KEYFLD((SGBNUM) +
                          (SGBSBS) (SGBCAT) (SGBSCT) (STRREF) +
                          (STITEM)) OPNID(WRKSCH6)

             OVRPRTF    FILE(SPM086RP) PAGESIZE(*N 240) CPI(15)
             OVRPRTF    FILE(SPM086R2) PAGESIZE(*N 240) CPI(15)
   /*        CALL       PGM(SPM086) PARM(&REPYM)              */
             CALL       PGM(SPM086) PARM(&REPFR &REPTO)

             CLOF       OPNID(WRKSCH6)
             ENDDO

             CALL       PGM(ZAPMBR) PARM('WRKDP   ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKBSE  ' &MBR1)
             CALL       PGM(ZAPMBR) PARM('WRKSCH  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
