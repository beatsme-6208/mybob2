/*  Program     : SFC667CL                                          */
/*  Created By  : Janice Tay                                         */
/*  Created Date: 11/10/06                                           */
/*  Modified   :                                                     */
/*  Date    By    Description                                        */
/*===================================================================*/
             PGM
             DCL        VAR(&FID)   TYPE(*DEC) LEN(3) VALUE(999)
             DCL        VAR(&FLOC)  TYPE(*DEC) LEN(3) VALUE(999)
/*===================================================================*/

             CALL       PGM(SFC667) PARM(&FID &FLOC)

 END:        ENDPGM
