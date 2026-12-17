/*********************************************************************/
/** Program Name  :  STC622JQ                                       **/
/** Created On    :  09th Oct 2003                                  **/
/** Created By    :  Tee Chong Hong                                 **/
/** Description   :  to submit Teacher Payroll Report               **/
/*********************************************************************/
             PGM        PARM(&YYMMC)

             /** to declare program variables **/
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MSTR) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)

             /** to call Report programs **/
             CHGVAR     VAR(&YYMM) VALUE(&YYMMC)

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKSRS' &MBR)
             CALL       PGM(ADDMBR) PARM('WRKDBT' &MBR)

             OVRDBF     FILE(WRKSRS) MBR(&MBR)
             OVRDBF     FILE(WRKDBT) MBR(&MBR)


             CALL       PGM(ADDLFMBR) PARM('WRKSRSL4' 'WRKSRS' &MBR)
             OVRDBF     FILE(WRKSRSL4) MBR(&MBR)

             CALL       PGM(ADDLFMBR) PARM('WRKDBTL4' 'WRKDBT' &MBR)
             OVRDBF     FILE(WRKDBTL4) MBR(&MBR)

             CALL       PGM(STC623) PARM(&YYMM)
             CALL       PGM(STC624) PARM(&YYMM)
             CALL       PGM(STC625) PARM(&YYMM)

             DLTOVR     FILE(WRKSRS)

             CALL       PGM(ZAPMBR) PARM('WRKSRSL4' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKSRS' &MBR)

             DLTOVR     FILE(WRKDBT)
             CALL       PGM(ZAPMBR) PARM('WRKDBTL4' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKDBT' &MBR)

             ENDPGM
