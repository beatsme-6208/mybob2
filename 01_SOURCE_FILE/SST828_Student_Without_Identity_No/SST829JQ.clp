/*********************************************************************/
/** Program Name  :  SST829JQ                                       **/
/** Created On    :  18th May 2007                                  **/
/** Created By    :  Tee Chong Hong                                 **/
/** Description   :  to submit Student Master Listing               **/
/*********************************************************************/
             PGM        PARM(&INNBRC &STR#C)

             /** to declare program variables **/
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&STR#) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&STR#C) TYPE(*CHAR) LEN(3)

             /** to call Student Outstanding Program **/
             CALL       PGM(SST829CL) PARM(&INNBRC &STR#C)

             ENDPGM
