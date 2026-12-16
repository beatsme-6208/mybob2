/*  Program     : SXM545C2                                          */
/*  Created By  : Janice Tay                                         */
/*  Created Date: 22/09/16                                           */
/*  Modified   :                                                     */
/*  Date    By    Description                                        */
/*===================================================================*/
             PGM        PARM(&EXMR &GRD)
/*                                                                   */
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&EXMR)  TYPE(*DEC) LEN(8)
             DCL        VAR(&GRD)  TYPE(*DEC) LEN(6)
/*===================================================================*/
             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1)

             CALL       PGM(SXM545) PARM(&EXMR &GRD)

             DLTOVR     FILE(WRKDPT)
             CALL       ZAPMBR ('WRKDPT' &MBR1)

 END:        ENDPGM
