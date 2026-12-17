/*********************************************************************/
/** Program Name : SPM204CL                                         **/
/** Created On   : 10/12/2020                                       **/
/** Created By   : Janice Tay                                       **/
/** Description  : Upload Return GIRO Return File  CLP              **/
/** Modified On  : 21/08/2019                                       **/
/** Modification : return file changed to CSV format                **/
/** Modified On  : 13/07/2022                                       **/
/** Modification : chg SPM208RP to duplex                           **/
/*********************************************************************/
/** Date    Name   Description                                      **/
/** 220925  TAYLH  Recompile due to GIRO Detail Acc# 11 --> 31      **/
/** 290926  TAYLH  Recompile due to SPM208 add Report 2             **/
/*********************************************************************/
             PGM        PARM(&BATCH &FILE &CHKUPD &EXIST)

             /**********************************/
             /** to declare program variables **/
             /**********************************/
             DCL        VAR(&BATCH) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&BATCH_C) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FILE) TYPE(*CHAR) LEN(23)
             DCL        VAR(&CHKUPD) TYPE(*CHAR) LEN(6)
             DCL        VAR(&EXIST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&RTNPATH) TYPE(*CHAR) LEN(100)
             DCL        VAR(&RTNPATH1) TYPE(*CHAR) LEN(100)
             DCL        VAR(&ERR) TYPE(*CHAR) LEN(60)
             DCL        VAR(&JOBNUM) TYPE(*CHAR) LEN(6)
             DCL        VAR(&USER) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBNAME) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&FILNAM) TYPE(*CHAR) LEN(20)
             DCL        VAR(&ERRYN) TYPE(*CHAR) LEN(1)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)


             CHGVAR     VAR(&BATCH_C) VALUE(&BATCH)
             /*****************************************************/
             /** to import return giro batch from bank           **/
             /*****************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8443)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RTNPATH) VALUE(&CTLQDS)
             CHGVAR     VAR(&RTNPATH1) VALUE(&CTLQDS)
             CHGVAR     VAR(&RTNPATH) VALUE(&RTNPATH |< &FILE)

             IF         COND(&CHKUPD *EQ 'CHECK ') THEN(DO)
             DSPLNK     OBJ(&RTNPATH) OUTPUT(*PRINT)
             MONMSG     MSGID(CPFA0A9) EXEC(DO)
             CHGVAR     VAR(&EXIST) VALUE('N')
             GOTO       CMDLBL(END)
             ENDDO

             RTVJOBA    JOB(&JOBNAME) USER(&USER) NBR(&JOBNUM)
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKSP1' &MBR)
             OVRDBF     FILE(WRKSP1) MBR(&MBR) SECURE(*YES) SHARE(*YES)
             CPYSPLF    FILE(QSYSPRT) TOFILE(WRKSP1) +
                          JOB(&JOBNUM/&USER/&JOBNAME) SPLNBR(*LAST) +
                          CRTDATE(*LAST) TOMBR(&MBR) +
                          MBROPT(*REPLACE) CTLCHAR(*NONE)
             DLTSPLF    FILE(QSYSPRT) JOB(&JOBNUM/&USER/&JOBNAME) +
                          SPLNBR(*LAST) SELECT(*CURRENT *ALL *ALL +
                          DSPLNK)
             CALL       PGM(SPM205) PARM(&FILNAM)
             IF         COND(&FILNAM *EQ 'NO') THEN(CHGVAR +
                          VAR(&EXIST) VALUE('N'))
             ELSE       CMD(CHGVAR VAR(&EXIST) VALUE('Y'))
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKSP1' &MBR)
             GOTO       CMDLBL(END)
             ENDDO      /** &chkupd = 'check' **/

             DSPLNK     OBJ(&RTNPATH) OUTPUT(*PRINT)
             RTVJOBA    JOB(&JOBNAME) USER(&USER) NBR(&JOBNUM)
             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKSP1' &MBR)
             OVRDBF     FILE(WRKSP1) MBR(&MBR) SECURE(*YES) SHARE(*YES)
             CPYSPLF    FILE(QSYSPRT) TOFILE(WRKSP1) +
                          JOB(&JOBNUM/&USER/&JOBNAME) SPLNBR(*LAST) +
                          CRTDATE(*LAST) TOMBR(&MBR) +
                          MBROPT(*REPLACE) CTLCHAR(*NONE)
             DLTSPLF    FILE(QSYSPRT) JOB(&JOBNUM/&USER/&JOBNAME) +
                          SPLNBR(*LAST) SELECT(*CURRENT *ALL *ALL +
                          DSPLNK)
             CALL       PGM(SPM205) PARM(&FILNAM)
             CHGVAR     VAR(&RTNPATH1) VALUE(&RTNPATH1 |< &FILNAM)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKSP1' &MBR)

             CLRPFM     FILE(SPMGRR)
             CPYFRMIMPF FROMSTMF(&RTNPATH1) TOFILE(SPMGRR) +
                          MBROPT(*ADD) RCDDLM(*CRLF) FROMRCD(2) +
                          RPLNULLVAL(*FLDDFT) RMVCOLNAM(*YES)

             MONMSG     MSGID(CPF2817)
             MONMSG     MSGID(CPF0001) EXEC(DO)
             CHGVAR     VAR(&ERR) VALUE('Upload GIRO Refund Return +
                          File Not Found/Unsuccessful, pls check.')
             GOTO       CMDLBL(END)
             ENDDO

             CALL       PGM(SPM206) PARM(&BATCH)

             /******************************************************/
             /** to check for discrepancy between SPMGRD & SPMGRR **/
             /******************************************************/
             OVRPRTF    FILE(SPM207RP) DUPLEX(*YES) SPOOL(*YES) +
                          MAXRCDS(*NOMAX) SAVE(*YES)
             OVRPRTF    FILE(SPM207R2) DUPLEX(*YES) SPOOL(*YES) +
                          MAXRCDS(*NOMAX) SAVE(*YES)

             CALL       PGM(SPM207) PARM(&BATCH &ERRYN )

             IF         COND(&ERRYN  *EQ 'Y') THEN(DO)
                        CHGVAR VAR(&EXIST) VALUE('N')
             GOTO       CMDLBL(END)
             ENDDO
             IF         COND(&ERRYN  *EQ 'N') THEN(DO)

             OVRPRTF    FILE(SPM208RP) DUPLEX(*YES) SPOOL(*YES) +
                          MAXRCDS(*NOMAX) SAVE(*YES)

             CALL       PGM(SPM208) PARM(&BATCH &ERRYN )

             IF         COND(&ERRYN  *EQ 'N') THEN(   +
                        CHGVAR VAR(&EXIST) VALUE('Y'))
             ELSE       CMD(CHGVAR VAR(&EXIST) VALUE('N'))
             ENDDO

 END:        ENDPGM
