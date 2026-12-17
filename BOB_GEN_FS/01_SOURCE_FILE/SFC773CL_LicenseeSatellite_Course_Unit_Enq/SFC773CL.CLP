/*  Program     : SFC773CL                                          */
/*  Created By  : Janice Tay                                         */
/*  Created Date: 12/02/15                                           */
/*  Modified   :                                                     */
/*  Date    By    Description                                        */
/*===================================================================*/
             PGM
             DCL        VAR(&FID)  TYPE(*DEC)  LEN(3) VALUE(999)
             DCL        VAR(&CRSE) TYPE(*CHAR) LEN(8) VALUE(' ')
/*===================================================================*/

             CALL       PGM(SFC773) PARM(&FID &CRSE)

 END:        ENDPGM
