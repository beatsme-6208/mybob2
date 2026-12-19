   /******************************************************************/
   /*  YAMAHA MUSIC (ASIA) PTE LTD, INFORMATION TECHNOLOGY DIVISION  */
   /*----------------------------------------------------------------*/
   /*  PROGRAM NAME  :  SVC575CL                                     */
   /*  DESCRIPTION   :  CL to Print Multiple D/I for a specified     */
   /*                   date.                                        */
   /*  DATE WRITTEN  :  9 July 1996                                  */
   /*  WRITTEN BY    :  Lee Lay Eng                                  */
   /******************************************************************/
   /*  Modified On   :  22/02/2007                                   */
   /*  Modified By   :  Chua Ee Shan                                 */
   /*  Modification  :  to allow multiple selection of DI/Job no.    */
   /******************************************************************/
             PGM

             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(6)
             DCL        VAR(&PKDAT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XDINUM) TYPE(*CHAR) LEN(8)
             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)
             DCL        VAR(&PGMNAM) TYPE(*CHAR) LEN(10)
             DCL        VAR(&QUE) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBD) TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELFLG) TYPE(*CHAR) LEN(1)

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKSAG' &MBR)
             OVRDBF     FILE(WRKSAG) MBR(&MBR)

  /*=================================================================*/
  /*  Select a particular date to print DI                           */
  /*=================================================================*/
             CALL       PGM(SVC575) PARM(&CANCOD &PKDAT &XDINUM +
                                         &XRUNDT &XRUNTM &SELFLG)

             IF         COND(&CANCOD *EQ 'CANCEL') THEN(DO)
             CALL       PGM(ZAPMBR) PARM('WRKSAG' &MBR)
             GOTO       CMDLBL(END)
             ENDDO

             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

             CALL       PGM(GETQJ) PARM(&QUE &JOBD &JOBQ &PGMNAM)

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(SVC575JQ) +
                          PARM(&PKDAT &XDINUM &MBR &SELFLG)) +
                          JOB(SVC_DI_PRT) JOBD(&JOBD) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))

             ELSE       CMD(SBMJOB CMD(CALL PGM(SVC575JQ) +
                          PARM(&PKDAT &XDINUM &MBR &SELFLG)) +
                          JOB(SVC_DI_PRT) JOBD(&JOBD) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('SVC_DI_PRT')

 END:        ENDPGM
