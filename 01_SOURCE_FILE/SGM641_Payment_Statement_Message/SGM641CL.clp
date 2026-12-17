/** Program Name : SGM641CL                                         **/
/** Created On   : 27/04/2005                                       **/
/** Created By   : Janice Tay                                       **/
/** Description  : Program to call Payment statement msg mtd prog   **/
/*********************************************************************/
             PGM
             DCL        VAR(&PRTCT) TYPE(*CHAR) LEN(1) VALUE('N')

             CALL       PGM(SGM641) PARM(&PRTCT)

 END:        ENDPGM