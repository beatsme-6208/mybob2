/*  Program     : SPM922CL                                          */
/*  Created By  : TEECH                                              */
/*  Created Date: 23/03/2006                                         */
/*  Modified   :                                                     */
/*===================================================================*/
             PGM
             DCL        VAR(&YTNUMB) TYPE(*DEC) LEN(8) VALUE(99999999)
             DCL        VAR(&YTTYPE) TYPE(*CHAR) LEN(1) VALUE('1')
             DCL        VAR(&YWBNUM) TYPE(*DEC) LEN(8 0) VALUE(0)
/*===================================================================*/

             CALL       PGM(SPM922) PARM(&YTNUMB)

 END:        ENDPGM
