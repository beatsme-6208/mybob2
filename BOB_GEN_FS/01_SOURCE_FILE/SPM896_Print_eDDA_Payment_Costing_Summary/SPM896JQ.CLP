/*********************************************************************/
/** Program Name  :  SPM612JQ                                       **/
/** Created On    :  08th November 2001                             **/
/** Created By    :  Tee Chong Hong                                 **/
/** Description   :  to submit Debtor Report                        **/
/*********************************************************************/
             PGM        PARM(&FRDATC &TODATC)

             /** to declare program variables **/
             DCL        VAR(&FRDATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TODATC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKTRM' &MBR)

             OVRDBF     FILE(WRKTRM) MBR(&MBR)


             /** to call eDDA report */
             CALL       PGM(SPM897) PARM(&FRDATC &TODATC)

             DLTOVR     FILE(WRKTRM)
             CALL       PGM(ZAPMBR) PARM('WRKTRM' &MBR)

             ENDPGM
