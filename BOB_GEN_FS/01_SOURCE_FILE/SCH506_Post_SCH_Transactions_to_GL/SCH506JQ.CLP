/*********************************************************************/
/** Program Name  :  SCH506JQ                                       **/
/** Created On    :  23rd October 2001                              **/
/** Created By    :  Chua Ee Shan                                   **/
/** Description   :  to post school transactions to g/l jq          **/
/*********************************************************************/
             PGM        PARM(&XXWAVE &XFDATE &XTDATE)

             /** to declare program variables **/
             DCL        VAR(&XXWAVE) TYPE(*CHAR) LEN(2)
             DCL        VAR(&XFDATE) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XTDATE) TYPE(*CHAR) LEN(6)

             DCL        VAR(&XWAVE) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&XFRDAT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XTODAT) TYPE(*DEC) LEN(6 0)

             /** to convert variables from char to dec **/
             CHGVAR     VAR(&XWAVE) VALUE(&XXWAVE)
             CHGVAR     VAR(&XFRDAT) VALUE(&XFDATE)
             CHGVAR     VAR(&XTODAT) VALUE(&XTDATE)

             /** to create a gljent member for each wave **/
             CALL       PGM(SCH507) PARM(&XWAVE &XFRDAT &XTODAT)

             ENDPGM
