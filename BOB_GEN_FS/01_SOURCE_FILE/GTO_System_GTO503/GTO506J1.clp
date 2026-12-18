/*********************************************************************/
/** Program Name : GTO506J1                                         **/
/** Created On   : 11/11/2010                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : JQ to put GTO file to Source Folder ONLY - MS    **/
/*********************************************************************/
             PGM        PARM(&MACHID &JSCDNM)
             DCL        VAR(&MACHID) TYPE(*CHAR) LEN(20)
             DCL        VAR(&JSCDNM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&TXNFIL) TYPE(*CHAR) LEN(80)
             DCL        VAR(&HDRCNT) TYPE(*DEC) LEN(2 0)
             DCL        VAR(&NXTSCD) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&NXTSCT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&MEMBER) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBRTXT) TYPE(*CHAR) LEN(50)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(80)
             DCL        VAR(&BKPFLR) TYPE(*CHAR) LEN(80)

             CHGVAR     VAR(&MBRTXT) VALUE('GTO FTP Processing - ' || &MACHID)
             CALL       PGM(GTOGET) PARM(&MEMBER)
             RMVM       FILE(WORKFILE) MBR(&MEMBER)
             MONMSG     MSGID(CPF5815 CPF7310)
             ADDPFM     FILE(WORKFILE) MBR(&MEMBER) TEXT(&MBRTXT)
             OVRDBF     FILE(WORKFILE) MBR(&MEMBER)

             CALL       PGM(GTO521) PARM(&MACHID &TXNFIL &HDRCNT &MEMBER &NXTSCD &NXTSCT)

             IF         COND(&HDRCNT *EQ 0) THEN(GOTO CMDLBL(SCHNXT))

             CPYTOIMPF  FROMFILE(WORKFILE &MEMBER) TOSTMF(&TXNFIL) +
                          MBROPT(*REPLACE) STMFCODPAG(*PCASCII) +
                          RCDDLM(*CRLF) DTAFMT(*DLM) STRDLM(' ') +
                          RMVBLANK(*TRAILING)
             CHGAUT     OBJ(&TXNFIL) USER(MSYMS) DTAAUT(*RWX) OBJAUT(*ALL)

             CHGVAR     VAR(&CTLQS) VALUE(0194)
             CALL       PGM(MENU55) PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&BKPFLR) VALUE(&CTLQAL)
             CPY        OBJ(&TXNFIL) TODIR(&BKPFLR) REPLACE(*YES)
             MONMSG     MSGID(CPFA083 CPFA09C)

 SCHNXT:
             CALL       PGM(GTO506CL) PARM(&MACHID &JSCDNM &NXTSCD &NXTSCT)
             DLTOVR     FILE(*ALL)
             RMVM       FILE(WORKFILE) MBR(&MEMBER)
             ENDPGM
