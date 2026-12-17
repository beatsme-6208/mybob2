     /************************************************************* +
        PROGRAM NAME: SRM531CL                                      +
        WRITTEN ON  : 25 Feb 2020                                   +
        PROGRAMMER  : Janice Tay                                    +
     /**************************************************************/
             PGM
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CANCO2) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&RPYM)   TYPE(*DEC) LEN(6 0)
             DCL        VAR(&RPYMC)  TYPE(*CHAR) LEN(6)
             DCL        VAR(&STR)    TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STRC)   TYPE(*CHAR) LEN(3)
             DCL        VAR(&RUNC) TYPE(*CHAR) LEN(1) VALUE('N')
             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)

             CALL       PGM(SRM531) PARM(&RPYM  +
                           &CANCOD)

             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             GOTO       END
             ENDDO

             CHGVAR     VAR(&CTLQS) VALUE(9322)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&RPYMC)  VALUE(&RPYM)

NXTSTR:      CALL       PGM(SRM532) PARM(&STR &CANCO2)

             IF         COND(&CANCO2 = 'CANCEL  ') THEN(DO)
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
             GOTO       END
             ENDDO

             CHGVAR     VAR(&RUNC)  VALUE('Y')
             CHGVAR     VAR(&STRC)  VALUE(&STR)
 SCREEN1:    SBMJOB     CMD(CALL PGM(SRM533JQ) PARM(&RPYMC &STRC)) +
                          JOB(Studio_Lst) +
                          JOBQ(&RUNQ)
             GOTO       CMDLBL(NXTSTR)

END:         IF         COND(&RUNC = 'Y') THEN(DO)
             CALL       PGM(MSGJOBQ) PARM('Studio_Lst')
             ENDDO
             ENDPGM
