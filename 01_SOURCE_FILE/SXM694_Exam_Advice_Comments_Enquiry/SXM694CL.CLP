 /********************************************************************/
 /*****  PROGRAM NAME :  SXM694CL                                *****/
 /*****  DESCRIPTION  :  CLP to Exam Advise Comments             *****/
 /*****  DATE WRITTEN :  04/01/2022                              *****/
 /*****  WRITTEN BY   :  TAYLH                                   *****/
 /********************************************************************/
             PGM

             DCL        VAR(&QXCEX#) TYPE(*DEC) LEN(6) VALUE(0)
             DCL        VAR(&QXCMM#) TYPE(*DEC) LEN(6) VALUE(0)
 /*==================================================================*/

             CALL       PGM(SXM694) PARM(&QXCEX# &QXCMM#)

END:         ENDPGM
