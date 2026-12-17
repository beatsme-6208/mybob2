/*  Program     : SXM545CL                                          */
/*  Created By  : Janice Tay                                         */
/*  Created Date: 13/08/03                                           */
/*  Modified   :                                                     */
/*  Date    By    Description                                        */
/* 160805   TAYLH  Add member for working file                       */
/*===================================================================*/
             PGM
/*                                                                   */
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
             DCL        VAR(&EXMR)  TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&GRD)  TYPE(*DEC) LEN(6) VALUE(0)
/*===================================================================*/
             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR1)
             OVRDBF     FILE(WRKDPT)   MBR(&MBR1)

             CALL       PGM(SXM545) PARM(&EXMR &GRD)

             DLTOVR     FILE(WRKDPT)
             CALL       ZAPMBR ('WRKDPT' &MBR1)

 END:        ENDPGM
