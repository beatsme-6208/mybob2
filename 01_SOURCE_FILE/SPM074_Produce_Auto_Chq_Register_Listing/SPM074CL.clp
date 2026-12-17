/*===================================================================*/
/*  Program     :  SPM074CL                                          */
/*  Created By  :  Janice Tay                                        */
/*  Created Date:  14/09/2011                                        */
/*                                                                   */
/*  Date    By     Description                                       */
/*===================================================================*/
             PGM

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&QPWQDT) TYPE(*DEC) LEN(8 0) VALUE(0)
             DCL        VAR(&QPWCHQ) TYPE(*DEC) LEN(6 0) VALUE(0)
             DCL        VAR(&QAPBK#) TYPE(*DEC) LEN(10 0) VALUE(0)
             DCL        VAR(&CPWQDT) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CPWCHQ) TYPE(*CHAR) LEN(6)
             DCL        VAR(&CAPBK#) TYPE(*CHAR) LEN(10)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

   START:      CALL       PGM(MBRGET) PARM(&MBR1)

               CALL       PGM(ADDMBR) PARM('WRKLBL' &MBR1)
             OVRDBF     FILE(WRKLBL) MBR(&MBR1) SHARE(*YES)

             CALL       PGM(SPM074) PARM(&QPWQDT &QPWCHQ &QAPBK# +
                          &CANCOD)
/*                                                                   */
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(END))
/*                                                                   */
             CHGVAR     VAR(&CPWCHQ) VALUE(&QPWCHQ)
             CHGVAR     VAR(&CPWQDT) VALUE(&QPWQDT)
             CHGVAR     VAR(&CAPBK#) VALUE(&QAPBK#)

             SBMJOB     CMD(CALL PGM(SPM093JQ) PARM(&CPWQDT &CPWCHQ +
                        &CAPBK# &MBR1))
             GOTO       ENDALL
 END:
             DLTOVR     FILE(WRKLBL)
             CALL       ZAPMBR ('WRKLBL' &MBR1)

 ENDALL:     ENDPGM
