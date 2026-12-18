/*********************************************************************/
/** Program Name : GTO506CL                                         **/
/** Created On   : 21/07/2008                                       **/
/** Created By   : Chua Ee Shan                                     **/
/** Description  : CLP to Schedule GTO FTP Processing               **/
/*********************************************************************/
/** Modified On  : 24/08/2009                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to get job schedule entry name from gtoctl &     **/
/**              : environment library from glcntl everytime this   **/
/**              : job being scheduled/re-scheduled                 **/
/*********************************************************************/
/** Modified On  : 11/11/2010                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to get process program name from gtoctx          **/
/*********************************************************************/
             PGM        PARM(&MACHID &JSCDNM &SCHDMY &SCHTIM)

             /**************************/
             /** to declare variables **/
             /**************************/
             DCL        VAR(&MACHID) TYPE(*CHAR) LEN(20)
             DCL        VAR(&JSCDNM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&SCHDMY) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&SCHTIM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&SCHDMY_C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&SCHTIM_C) TYPE(*CHAR) LEN(6)
             DCL        VAR(&CTLLIB) TYPE(*CHAR) LEN(8)
             DCL        VAR(&PRCPGM) TYPE(*CHAR) LEN(10)

             /********************************************/
             /** to remove job schedule entry if exists **/
             /********************************************/
             RMVJOBSCDE JOB(&JSCDNM)
             MONMSG     MSGID(CPF1628 CPF1629 CPF1630)

             /************************************************/
             /** to get job schedule entry name from gtoctl **/
             /** & environment library for jobd from glcntl **/
             /************************************************/
             CALL       PGM(GTO520) PARM(&MACHID &JSCDNM &CTLLIB +
                          &PRCPGM)

             /***********************************************/
             /** to add job schedule entry to ftp gto file **/
             /***********************************************/
             CHGVAR     VAR(&SCHDMY_C) VALUE(&SCHDMY)
             CHGVAR     VAR(&SCHTIM_C) VALUE(&SCHTIM)

             ADDJOBSCDE JOB(&JSCDNM) CMD(CALL PGM(&PRCPGM) +
                          PARM(&MACHID &JSCDNM)) FRQ(*ONCE) +
                          SCDDATE(&SCHDMY_C) SCDTIME(&SCHTIM_C) +
                          SAVE(*NO) JOBD(&CTLLIB/JDAJOBD) +
                          JOBQ(QGPL/QBATCH)

             ENDPGM
