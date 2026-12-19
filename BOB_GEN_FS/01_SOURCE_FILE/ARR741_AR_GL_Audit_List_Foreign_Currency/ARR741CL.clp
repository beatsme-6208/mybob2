/*********************************************************************/
/** Program Name : ARR741CL                                         **/
/** Created On   : 29/03/2005                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : Listing Prior to AR to GL - Foreign Currency     **/
/**              : Transactions CL                                  **/
/*********************************************************************/
/** Amended On   : 21/04/2005                                       **/
/** Amended By   : Janice Tay                                       **/
/** Description  : Add foreign currency code                        **/
/*********************************************************************/
             PGM

             /**********************************/
             /** to declare program variables **/
             /**********************************/
             DCL        VAR(&CURCD)  TYPE(*CHAR) LEN(3)
             DCL        VAR(&STRDAT) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&STRDTE) TYPE(*CHAR) LEN(7)
             DCL        VAR(&ENDDAT) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&ENDDTE) TYPE(*CHAR) LEN(7)
             DCL        VAR(&COMCOD) TYPE(*CHAR) LEN(2)

             /**************************************/
             /** to prompt for listing date range **/
             /**************************************/
             CALL       PGM(ARR741) PARM(&CURCD &STRDAT &ENDDAT +
                          &COMCOD)

             IF         COND(&COMCOD *EQ 'KA') THEN(GOTO CMDLBL(END))

             /************************/
             /** to process listing **/
             /************************/
             CHGVAR     VAR(&STRDTE) VALUE(&STRDAT)
             CHGVAR     VAR(&ENDDTE) VALUE(&ENDDAT)

             CALL       PGM(SBM003) PARM('ARR741JQ' &CURCD &STRDTE +
                          &ENDDTE)
             CALL       PGM(MSGJOBQ) PARM('FC_GL_LIST')

 END:        ENDPGM
