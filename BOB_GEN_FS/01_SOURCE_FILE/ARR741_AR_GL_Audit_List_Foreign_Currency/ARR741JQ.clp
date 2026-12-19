/*********************************************************************/
/** Program Name : ARR741JQ                                         **/
/** Created On   : 25/04/2005                                       **/
/** Created By   : Janice Tay                                       **/
/** Description  : Listing Prior to AR to GL - Foreign Currency     **/
/**              : Transactions JQ                                  **/
/*********************************************************************/
/** Amended On   : 09/05/2005                                       **/
/** Amended By   : Janice Tay                                       **/
/** Description  : Add tender type 71                               **/
/*********************************************************************/
/** Amended On   : 21/06/2005                                       **/
/** Amended By   : Janice Tay                                       **/
/** Description  : Add tender type 88                               **/
/*********************************************************************/
/** Amended On   : 31/08/2005                                       **/
/** Amended By   : Janice Tay                                       **/
/** Description  : Add tender type 89 (Cash USD)                    **/
/*********************************************************************/
/** Amended On   : 27/10/2005                                       **/
/** Amended By   : Janice Tay                                       **/
/** Description  : Add tender type 90 (br/tt DBS USD)               **/
/*********************************************************************/
/** Modified On  : 10/07/2007                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to extend tender type field length               **/
/*********************************************************************/
/** Modified On  : 20/06/2024                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to add tender 2000 (bank charges TT)             **/
/*********************************************************************/
             PGM        PARM(&CURCD &STRDAT &ENDDAT)

             /**********************************/
             /** to declare program variables **/
             /**********************************/
             DCL        VAR(&CURCD)  TYPE(*CHAR) LEN(3)
             DCL        VAR(&STRDAT) TYPE(*CHAR) LEN(7)
/*******     DCL        VAR(&STRDTE) TYPE(*DEC) LEN(7 0)********/
             DCL        VAR(&ENDDAT) TYPE(*CHAR) LEN(7)
/*******     DCL        VAR(&ENDDTE) TYPE(*DEC) LEN(7 0)*********/

             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELECT) TYPE(*CHAR) LEN(1000)
             DCL        VAR(&QUOTE) TYPE(*CHAR) LEN(1) VALUE('''')
             DCL        VAR(&BLANK) TYPE(*CHAR) LEN(1) VALUE(' ')

             /***********************************/
             /** to get member for WRKATH file **/
             /***********************************/
             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKATH' &MBR1)
             OVRDBF     FILE(WRKATH) MBR(&MBR1)

             /***************************************************/
             /** to generate listing from daily artenx records **/
             /***************************************************/
             OVRDBF     FILE(ARTENX) SHARE(*YES)

             IF         COND(&CURCD *EQ ' ') THEN(DO)

             CHGVAR     VAR(&SELECT) VALUE('(((ATXTEN *EQ 71) *OR +
                          (ATXTEN *EQ 74) *OR (ATXTEN *EQ 75) *OR +
                          (ATXTEN *EQ 76) *OR (ATXTEN *EQ 77) *OR +
                          (ATXTEN *EQ 78) *OR (ATXTEN *EQ 79) *OR +
                          (ATXTEN *EQ 87) *OR (ATXTEN *EQ 88) *OR +
                          (ATXTEN *EQ 89) *OR (ATXTEN *EQ 90) *OR +
                          (ATXTEN *EQ 2000)) *AND (((ATXCNT * +
                          1000000) + ATXDAT) *EQ %RANGE(' || +
                          &STRDAT || ' ' || &ENDDAT || ')) *AND +
                          (ATXSTS *EQ ' || &QUOTE || &BLANK || +
                          &QUOTE || '))')

             OPNQRYF    FILE((ARTENX)) OPTION(*INP *UPD) +
                          QRYSLT(&SELECT) KEYFLD((ATXCUR)) +
                          OPNID(ARTENX1)
             CALL       PGM(ARR759)
             CLOF       OPNID(ARTENX1)
             ENDDO

             CALL       PGM(ARR760) PARM(&CURCD &STRDAT &ENDDAT)

 END:        DLTOVR     FILE(*ALL)

             CALL       PGM(ZAPMBR) PARM('WRKATH' &MBR1)

             ENDPGM
