/*===================================================================*/
/*  Program     :  SPM188CL                                          */
/*  Created By  :  Janice Tay                                        */
/*  Created Date:  11/09/2020                                        */
/*                                                                   */
/*  Date    By     Description                                       */
/*===================================================================*/
             PGM

             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&QPWQDT) TYPE(*DEC) LEN(8 0) VALUE(0)
             DCL        VAR(&CPWQDT) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

   START:      CALL       PGM(MBRGET) PARM(&MBR1)

               CALL       PGM(ADDMBR) PARM('WRKLBL' &MBR1)
             OVRDBF     FILE(WRKLBL) MBR(&MBR1) SHARE(*YES)

             CALL       PGM(SPM188) PARM(&QPWQDT &CANCOD)
/*                                                                   */
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO +
                          CMDLBL(END))
/*                                                                   */
             CHGVAR     VAR(&CPWQDT) VALUE(&QPWQDT)

             SBMJOB     CMD(CALL PGM(SPM189JQ) PARM(&CPWQDT &MBR1))
             GOTO       ENDALL
 END:
             DLTOVR     FILE(WRKLBL)
             CALL       ZAPMBR ('WRKLBL' &MBR1)

 ENDALL:     ENDPGM
