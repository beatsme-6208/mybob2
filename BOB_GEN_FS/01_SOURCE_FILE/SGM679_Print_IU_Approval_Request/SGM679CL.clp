 /************************************************************* +
    PROGRAM NAME: SGM679CL                                      +
    WRITTEN ON  : 8 APR 2012                                    +
    PROGRAMMER  : Janice Tay                                    +
    NOTES       : CL for SGM679                                 +
    .                                                           +
    Date   Name   Description                                   +
 /**************************************************************/
             PGM
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKCUS' &MBR1)
             OVRDBF     FILE(WRKCUS) MBR(&MBR1)

             CALL       PGM(SGM679) PARM(&CANCOD)

             IF         COND(&CANCOD = 'KA') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WRKCUS  ' &MBR1)
             GOTO       END1
             ENDDO

/*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)

             SBMJOB     CMD(CALL PGM(SGM678JQ) PARM(&MBR1)) JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('SGM678JQ  ')

END1:        DLTOVR     FILE(*ALL)

ENDALL:      ENDPGM
