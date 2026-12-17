/*===================================================================*/
/* Name :   Janice Tay                                               */
/* Date :   14th Jan 2003                                            */
/*===================================================================*/
             PGM

             DCL        VAR(&TCHR#) TYPE(*DEC)  LEN(5) VALUE(0)
             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1) VALUE(' ')
/*                                                                   */
             CALL       PGM(SFC576) PARM(&TCHR# &FLAG)
 END:        ENDPGM
