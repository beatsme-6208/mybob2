/* Date     Name    Description                                      */
/*===================================================================*/
             PGM

             DCL        VAR(&FLG)   TYPE(*CHAR) LEN(1) VALUE('I')
             DCL        VAR(&GRD#) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&OGRD#) TYPE(*DEC)  LEN(6 0)
/*                                                                   */

             CALL       PGM(SXM686) PARM(&GRD# &OGRD# &FLG)

 END:        ENDPGM
