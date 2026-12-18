/*********************************************************************/
/** Program Name : GTO506J3                                         **/
/** Created On   : 15/01/2019                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : JQ to Schedule GTO FTP Processing - TM/WG/PZ     **/
/*********************************************************************/
             PGM        PARM(&MACHID &JSCDNM)
             DCL        VAR(&MACHID) TYPE(*CHAR) LEN(20)
             DCL        VAR(&JSCDNM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&SRCFLR) TYPE(*CHAR) LEN(80)
             DCL        VAR(&TXNYMD) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TXNFNM) TYPE(*CHAR) LEN(20)
             DCL        VAR(&FTPETI) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FTPINT) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FTPSCH) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FTPCMD) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&NXTSCD) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&NXTSCT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&FTPURL) TYPE(*CHAR) LEN(80)
             DCL        VAR(&MEMBER) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBRTXT) TYPE(*CHAR) LEN(50)

             CHGVAR     VAR(&MBRTXT) VALUE('GTO FTP Processing - ' || &MACHID)
             CALL       PGM(GTOGET) PARM(&MEMBER)
             RMVM       FILE(LIMITS) MBR(&MEMBER)
             MONMSG     MSGID(CPF5815 CPF7310)
             ADDPFM     FILE(LIMITS) MBR(&MEMBER) TEXT(&MBRTXT)
             OVRDBF     FILE(LIMITS) MBR(&MEMBER)
             RMVM       FILE(WORKFILE) MBR(&MEMBER)
             MONMSG     MSGID(CPF5815 CPF7310)
             ADDPFM     FILE(WORKFILE) MBR(&MEMBER) TEXT(&MBRTXT)
             OVRDBF     FILE(WORKFILE) MBR(&MEMBER)

             CALL       PGM(GTO531) PARM(&MACHID &SRCFLR &TXNYMD +
                          &TXNFNM &FTPETI &FTPINT &FTPSCH &FTPCMD +
                          &NXTSCD &NXTSCT &FTPURL)

             IF         COND(&TXNYMD *EQ 0) THEN(GOTO CMDLBL(SCHNXT))

             CPYTOIMPF  FROMFILE(WORKFILE &MEMBER) TOSTMF(&SRCFLR) +
                          MBROPT(*REPLACE) STMFCODPAG(*PCASCII) +
                          RCDDLM(*CRLF) DTAFMT(*DLM) STRDLM(' ') +
                          RMVBLANK(*TRAILING)
             CHGAUT     OBJ(&SRCFLR) USER(CES96016) DTAAUT(*RWX) OBJAUT(*ALL)
             MONMSG     MSGID(CPFA0B1)

             CALL       PGM(GTO530) PARM(&MACHID &TXNYMD &FTPETI +
                          &FTPINT &FTPSCH &FTPCMD &NXTSCD &NXTSCT &FTPURL)

 SCHNXT:
             CALL       PGM(GTO506CL) PARM(&MACHID &JSCDNM &NXTSCD &NXTSCT)
             DLTOVR     FILE(*ALL)
             RMVM       FILE(LIMITS) MBR(&MEMBER)
             RMVM       FILE(WORKFILE) MBR(&MEMBER)
             ENDPGM
