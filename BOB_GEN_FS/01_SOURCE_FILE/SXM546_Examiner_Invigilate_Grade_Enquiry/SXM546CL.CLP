/*  Program     : SXM546CL                                          */
/*  Created By  : Janice Tay                                         */
/*  Created Date: 12/08/03                                           */
/*  Modified   :                                                     */
/*  Date    By    Description                                        */
/*===================================================================*/
             PGM
             DCL        VAR(&EXM)  TYPE(*DEC) LEN(8 0) VALUE(99999999)
             DCL        VAR(&GRD) TYPE(*DEC) LEN(6 0)
/*===================================================================*/

             CALL       PGM(SXM546) PARM(&EXM &GRD)

 END:        ENDPGM
