 /********************************************************************/
 /*****  PROGRAM NAME :  SGM593CL                                *****/
 /*****  DESCRIPTION  :  Subject master enquiry CLP              *****/
 /*****  DATE WRITTEN :  25/10/2013                              *****/
 /*****  WRITTEN BY   :  Janice Tay                              *****/
 /********************************************************************/
             PGM

             DCL        VAR(&XFLAG) TYPE(*CHAR) LEN(1) VALUE('I')
             DCL        VAR(&XGSSNM) TYPE(*CHAR) LEN(8)
             DCL        VAR(&XGSNUM) TYPE(*DEC) LEN(6 0)

 /*==================================================================*/
 /*  PROMPT THE USER FOR REPORT SELECTIONS                           */
 /*==================================================================*/

             CALL       PGM(SGM593) PARM(&XGSNUM &XGSSNM &XFLAG)


END:         ENDPGM
