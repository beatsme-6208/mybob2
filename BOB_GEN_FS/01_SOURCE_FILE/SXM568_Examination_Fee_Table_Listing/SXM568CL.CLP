     /************************************************************* +
        PROGRAM NAME: SXM568CL                                      +
        WRITTEN ON  : 27 Aug 2003                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       :                                               +
     /**************************************************************/
             PGM
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&WXESTS) TYPE(*CHAR) LEN(1)
             DCL        VAR(&WXECDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&WXECDTC) TYPE(*CHAR) LEN(8)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)


             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
             OVRDBF     FILE(WRKDPT) MBR(&MBR1)

             CALL       PGM(SXM568) PARM(&WXESTS &WXECDT +
                        &CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR1)
             GOTO       END
             ENDDO

     /*      GOTO INTERACT       */

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&WXECDTC) VALUE(&WXECDT)

             SBMJOB     CMD(CALL PGM(SXM512JQ) PARM(&WXESTS &WXECDTC +
                        &MBR1)) JOB(SXM512JQ) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SXM512JQ  ')

END:         DLTOVR     FILE(*ALL)
             ENDPGM
