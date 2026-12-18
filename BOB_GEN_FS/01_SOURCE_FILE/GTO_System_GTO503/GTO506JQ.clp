/*********************************************************************/
/** Program Name : GTO506JQ                                         **/
/** Created On   : 18/07/2008                                       **/
/** Description  : JQ to Schedule GTO FTP Processing                **/
/*********************************************************************/
/** Modified On  : 02/03/2009 - to remove calling of program GTO514 **/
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
             DCL        VAR(&SUCESS) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MEMBER) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MEMBER1) TYPE(*CHAR) LEN(8)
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

             CALL       PGM(GTO508) PARM(&MACHID &SRCFLR &TXNYMD +
                          &TXNFNM &FTPETI &FTPINT &FTPSCH &FTPCMD +
                          &NXTSCD &NXTSCT &FTPURL)

             IF         COND(&TXNYMD *EQ 0) THEN(GOTO CMDLBL(SCHNXT))

             CPYTOIMPF  FROMFILE(WORKFILE &MEMBER) TOSTMF(&SRCFLR) +
                          MBROPT(*REPLACE) STMFCODPAG(*PCASCII) +
                          RCDDLM(*CRLF) DTAFMT(*DLM) STRDLM(' ') +
                          RMVBLANK(*TRAILING)

             CALL       PGM(GTOGET) PARM(&MEMBER1)
             RMVM       FILE(WORKFILE) MBR(&MEMBER1)
             MONMSG     MSGID(CPF5815 CPF7310)
             ADDPFM     FILE(WORKFILE) MBR(&MEMBER1) TEXT(&MBRTXT)
             OVRDBF     FILE(WORKFILE) MBR(&MEMBER1)

             OVRDBF     FILE(INPUT) TOFILE(LIMITS) MBR(&MEMBER)
             OVRDBF     FILE(OUTPUT) TOFILE(WORKFILE) MBR(&MEMBER1)
             FTP        RMTSYS(&FTPURL)

             OVRDBF     FILE(WORKFILE) MBR(&MEMBER1)
             CALL       PGM(GTO509) PARM(&MACHID &TXNYMD &FTPETI +
                          &FTPINT &FTPSCH &FTPCMD &MEMBER1 &NXTSCD +
                          &NXTSCT &SUCESS &FTPURL)

             IF         COND(&SUCESS *EQ 'N') THEN(DEL OBJLNK(&SRCFLR))

 SCHNXT:
             CALL       PGM(GTO506CL) PARM(&MACHID &JSCDNM &NXTSCD &NXTSCT)

             DLTOVR     FILE(*ALL)
             RMVM       FILE(LIMITS) MBR(&MEMBER)
             RMVM       FILE(WORKFILE) MBR(&MEMBER)

             ENDPGM
