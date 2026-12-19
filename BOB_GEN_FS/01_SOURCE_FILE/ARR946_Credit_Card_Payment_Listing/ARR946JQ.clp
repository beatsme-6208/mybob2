/**-----------------------------------------------------------------**/
/** Program Name :  ARR946JQ                                        **/
/** Created On   :  17/09/1999                                      **/
/** Created By   :  Chua Ee Shan                                    **/
/** Notes        :  print credit card payment listing jq            **/
/**-----------------------------------------------------------------**/

             PGM        PARM(&XFCSHC_D &XFCSHD_D &XTCSHC_D &XTCSHD_D)

             /** to declare variables **/
             DCL        VAR(&XFCSHC_D) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&XFCSHD_D) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XTCSHC_D) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&XTCSHD_D) TYPE(*DEC) LEN(6 0)

             DCL        VAR(&XFCSHC_C) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XFCSHD_C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XTCSHC_C) TYPE(*CHAR) LEN(1)
             DCL        VAR(&XTCSHD_C) TYPE(*CHAR) LEN(6)

             DCL        VAR(&XFRDAT) TYPE(*CHAR) LEN(7)
             DCL        VAR(&XTODAT) TYPE(*CHAR) LEN(7)

             DCL        VAR(&QUOTE) TYPE(*CHAR) LEN(1) VALUE('''')

             /** to change variables from dec to char **/
             CHGVAR     VAR(&XFCSHC_C) VALUE(&XFCSHC_D)
             CHGVAR     VAR(&XFCSHD_C) VALUE(&XFCSHD_D)
             CHGVAR     VAR(&XTCSHC_C) VALUE(&XTCSHC_D)
             CHGVAR     VAR(&XTCSHD_C) VALUE(&XTCSHD_D)

             /** to include century codes to from & to dates **/
             CHGVAR     VAR(&XFRDAT) VALUE(&XFCSHC_C || &XFCSHD_C)
             CHGVAR     VAR(&XTODAT) VALUE(&XTCSHC_C || &XTCSHD_C)

             OVRDBF     FILE(ARCUST) SHARE(*YES)
             OVRDBF     FILE(ARTEND) SHARE(*YES)

             /** only retrieve records that meet selection criteria **/
             OPNQRYF    FILE((ARTEND) (ARCUST)) FORMAT(ARTEND) +
                          QRYSLT('((((TDCENT * 1000000) + TDDATE) +
                          *EQ %RANGE(' || &XFRDAT || ' ' || +
                          &XTODAT || ')) *AND CSTYPE *EQ ' || +
                          &QUOTE || CRE || &QUOTE || ')') +
                          KEYFLD((TDCENT) (TDDATE) (TDCUST) +
                          (TDCONT)) JFLD((ARTEND/TDCUST ARCUST/CSNUMB))

             CALL       PGM(ARR947) PARM(&XFCSHD_D &XTCSHD_D)

             CLOF       OPNID(ARTEND)
             DLTOVR     FILE(*ALL)

             ENDPGM
