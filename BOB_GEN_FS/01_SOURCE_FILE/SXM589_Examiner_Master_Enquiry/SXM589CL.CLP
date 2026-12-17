/*  Program     : SXM589CL                                          */
/*  Created By  : Janice Tay                                         */
/*  Created Date: 25/09/03                                           */
/*  Modified   :                                                     */
/*  Date    By    Description                                        */
/*===================================================================*/
             PGM
             DCL        VAR(&EXM)  TYPE(*DEC) LEN(8) VALUE(99999999)
             DCL        VAR(&MBR1)   TYPE(*CHAR) LEN(8)
/*===================================================================*/
 START:      CALL       PGM(MBRGET) PARM(&MBR1)
/*                                                                   */
             CALL       PGM(ADDMBR) PARM('WRKPAS' &MBR1)
             CALL       PGM(ADDLFMBR) PARM('WRKPASL1' 'WRKPAS' &MBR1)
             OVRDBF     FILE(WRKPAS)   MBR(&MBR1)
             OVRDBF     FILE(WRKPASL1) MBR(&MBR1)

             CALL       PGM(SXM543) PARM(&EXM)

             DLTOVR     FILE(*ALL)
             CALL       ZAPMBR ('WRKPASL1' &MBR1)
             CALL       ZAPMBR ('WRKPAS' &MBR1)
 END:        ENDPGM
