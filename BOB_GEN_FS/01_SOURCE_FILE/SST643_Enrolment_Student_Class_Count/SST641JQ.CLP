/*===================================================================*/
/*  Date     Name     Description                                    */
/* 160712    TAYLH    Add new program all school by course/level     */
/*                    Chg report width to 80 char to include course  */
/*                    level 10,11,12                                 */
/*===================================================================*/
 START:      PGM        PARM(&YYMMC)

             DCL        VAR(&YYMM)   TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&SYSYM)  TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CINVDT_DMY) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CINVDT_YMD) TYPE(*DEC) LEN(8 0)

             DCL        VAR(&INFO) TYPE(*CHAR) LEN(100)

             /*******************************/
             /** to get next inventory day **/
             /*******************************/

             CALL       PGM(DAT508) PARM(&CINVDT_DMY)  /** ddmmyyyy **/
             CALL       PGM(DAT507) PARM(&CINVDT_DMY 'DMY' 'YMD' +
                          &CINVDT_YMD)
             CHGVAR     VAR(&SYSYM)  VALUE(&CINVDT_YMD / 100)

             IF         COND((&YYMMC *EQ '  ')) +
                        THEN(DO)
             CHGVAR     VAR(&YYMM)  VALUE(&SYSYM)
             CHGVAR     VAR(&YYMMC) VALUE(&SYSYM)
             ENDDO

             CHGVAR     VAR(&YYMM) VALUE(&YYMMC)
             IF         COND((&YYMM *GE &SYSYM)) +
                        THEN(DO)
             CALL       PGM(SEN505CL)
             ENDDO

             /*******************************/
             /** to override database file **/
             /*******************************/
             OVRDBF     FILE(SENENR) SHARE(*YES)

             /***********************************/
             /** to set the selection criteria **/
             /***********************************/
             CHGVAR     VAR(&INFO) VALUE('(SFEYMN *EQ (' || &YYMMC +
                          || ')) & (SFESTS *EQ "ACT") & (SFEAGC *EQ +
                          " " )')

/***         OPNQRYF    FILE((SENENR)) QRYSLT(&INFO) KEYFLD((SFELID) +
                        (SFEBSE) (SFECSN) (SFELVL) (SFETYP))       **/
             OPNQRYF    FILE((SENENR *FIRST *ONLY)) QRYSLT(&INFO) +
                          KEYFLD((SFELID *ASCEND *N) (SFEBSE +
                          *ASCEND *N) (SFECSN *ASCEND *N) (SFELVL +
                          *ASCEND *N) (SFETYP *ASCEND *N)) OPNID(SEN01)

             /********************************************************/
             /** to print Enrolment Active Counts by Sch/Crse/Lvl   **/
             /********************************************************/
             OVRPRTF    FILE(SST641RP) PAGESIZE(*N 180) CPI(12)
             OVRPRTF    FILE(SST641R2) PAGESIZE(*N 180) CPI(12)
             OVRPRTF    FILE(SST641R3) PAGESIZE(*N 180) CPI(12)
             OVRPRTF    FILE(SST641R4) PAGESIZE(*N 180) CPI(12)

             CALL       PGM(SST641) PARM(&YYMM)

             CLOF       OPNID(SEN01)

             /********************************************************/
             /** 16/07/2012                                         **/
             /** to print Enrolment Active Counts by Crse/Lvl       **/
             /********************************************************/
             OPNQRYF    FILE((SENENR *FIRST *ONLY)) QRYSLT(&INFO) +
                          KEYFLD((SFEBSE *ASCEND *N) (SFECSN +
                          *ASCEND *N) (SFELVL *ASCEND *N) (SFETYP +
                          *ASCEND *N)) OPNID(SEN02)

             OVRPRTF    FILE(SST954RP) PAGESIZE(*N 180) CPI(12)
             OVRPRTF    FILE(SST954R2) PAGESIZE(*N 180) CPI(12)

             CALL       PGM(SST954) PARM(&YYMM)

             CLOF       OPNID(SEN02)

             ENDPGM
