/*********************************************************************/
/** Program Name : ARR841C1                                         **/
/** Created On   : 25/04/2011                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : CL to call A/R Credit Note-used by Auditors ONLY **/
/*********************************************************************/
             PGM

             /**************************/
             /** to declare variables **/
             /**************************/
             DCL        VAR(&USERNO) TYPE(*DEC) LEN(5) VALUE(1)
             DCL        VAR(&CREDNO) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&CMDKEY) TYPE(*CHAR) LEN(2)

             /*********************************/
             /** to call credit note enquiry **/
             /*********************************/
             CALL       PGM(ARR841) PARM(&USERNO &CREDNO &CMDKEY)

             ENDPGM
