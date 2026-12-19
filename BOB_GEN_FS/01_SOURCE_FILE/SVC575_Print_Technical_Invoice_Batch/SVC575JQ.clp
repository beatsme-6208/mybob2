   /******************************************************************/
   /*  YAMAHA MUSIC (ASIA) PTE LTD, INFORMATION TECHNOLOGY DIVISION  */
   /*----------------------------------------------------------------*/
   /*  Program Name  :  SVC575JQ                                     */
   /*  Description   :  Print Technical DI within a selected date    */
   /*  Written On    :  9 July 1996                                  */
   /*  Written By    :  Lee Lay Eng                                  */
   /******************************************************************/
   /*  Modified On   :  22/02/2007                                   */
   /*  Modified By   :  Chua Ee Shan                                 */
   /*  Modification  :  to allow multiple selection of DI/Job no.    */
   /******************************************************************/
             PGM        PARM(&XPKDAT &XDINUM &MBR &SELFLG)

             DCL        VAR(&XPKDAT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XDINUM) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELFLG) TYPE(*CHAR) LEN(1)

             DCL        VAR(&PRTPK) TYPE(*CHAR) LEN(1)
             DCL        VAR(&PRTDN) TYPE(*CHAR) LEN(1)

/*********   CALL       PGM(MBRGET) PARM(&MBR)**********/
             CALL       PGM(ADDMBR) PARM('LIMITS' &MBR)
             OVRDBF     FILE(LIMITS) MBR(&MBR)
             OVRDBF     FILE(WRKSAG) MBR(&MBR)

             IF         COND(&SELFLG *NE 'M') THEN(CALL PGM(SVC576) +
                          PARM(&XPKDAT &XDINUM))
             ELSE       CMD(CALL PGM(SVC527))

/*******     CALL       DEL515*********/
             CALL       PGM(DEL547) PARM(&PRTPK &PRTDN)

             DLTOVR     FILE(LIMITS)
             CALL       PGM(ZAPMBR) PARM('LIMITS' &MBR)
             DLTOVR     FILE(WRKSAG)
             CALL       PGM(ZAPMBR) PARM('WRKSAG' &MBR)

             ENDPGM
