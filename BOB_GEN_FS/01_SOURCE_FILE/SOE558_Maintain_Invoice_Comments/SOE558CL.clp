    /****************************************************************/
    /* YAMAHA MUSIC (ASIA) PTE LTD, INFORMATION TECHNOLOGY DIVISION */
    /*--------------------------------------------------------------*/
    /*  Program Name : SOE558CL                                     */
    /*  Description  : Comments Entry Maintanence CLP               */
    /*  Written On   : 17/09/97                                     */
    /*  Written By   : LIM SWEE ANN                                 */
    /****************************************************************/
             PGM

             DCL        VAR(&SANUM) TYPE(*DEC) LEN(8) VALUE(0)

             CALL       PGM(SOE558) PARM(&SANUM)
             ENDPGM
