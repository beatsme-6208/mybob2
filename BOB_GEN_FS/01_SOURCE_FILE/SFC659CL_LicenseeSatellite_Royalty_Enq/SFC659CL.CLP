/*  Program     : SFC659CL                                          */
/*  Created By  : Janice Tay                                         */
/*  Created Date: 14/07/17                                           */
/*  Modified   :                                                     */
/*  Date    By    Description                                        */
/*===================================================================*/
             PGM
             DCL        VAR(&FID)  TYPE(*DEC)  LEN(3 0) VALUE(999)
             DCL        VAR(&CRSU) TYPE(*CHAR) LEN(8)
             DCL        VAR(&STRD) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)
/*===================================================================*/

             CALL       PGM(SFC659) PARM(&FID &CRSU &STRD &CMDKEY)

 END:        ENDPGM
