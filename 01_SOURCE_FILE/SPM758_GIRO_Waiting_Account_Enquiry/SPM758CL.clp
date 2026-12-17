/*  Program     : SPM758CL                                          */
/*  Created By  : Janice Tay                                         */
/*  Created Date: 30/04/04                                           */
/*  Modified   :                                                     */
/*  Date    By    Description                                        */
/*===================================================================*/
             PGM
             DCL        VAR(&YTNUMB) TYPE(*DEC) LEN(8) VALUE(99999999)
             DCL        VAR(&YTTYPE) TYPE(*CHAR) LEN(1) VALUE('1')
             DCL        VAR(&YWBNUM) TYPE(*DEC) LEN(8 0) VALUE(0)
/*===================================================================*/

             CALL       PGM(SPM758) PARM(&YTNUMB &YTTYPE &YWBNUM)

 END:        ENDPGM
