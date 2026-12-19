             PGM

             DCL        VAR(&USER) TYPE(*CHAR) LEN(10)
             DCL        VAR(&LVL) TYPE(*CHAR) LEN(1) VALUE('S')
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&VAL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&LEVEL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&TITLE) TYPE(*CHAR) LEN(40) VALUE(' ')
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&SDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&EDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&KEY) TYPE(*CHAR) LEN(2)
             DCL        VAR(&STAFF) TYPE(*DEC) LEN(5 0)

             DCL        VAR(&ONHALF) TYPE(*DEC) LEN(5 0)

 /*          DCL        VAR(&STYPE) TYPE(*CHAR) LEN(1)     */
 /*          DCL        VAR(&OVRFLG) TYPE(*CHAR) LEN(1)    */
 /*          DCL        VAR(&DISC) TYPE(*DEC) LEN(5 2)     */

             DCL        VAR(&RTYPE) TYPE(*CHAR) LEN(1) VALUE('R')
             DCL        VAR(&WTYPE) TYPE(*CHAR) LEN(1) VALUE('W')
             DCL        VAR(&OVRFLG) TYPE(*CHAR) LEN(1) VALUE('Y')
             DCL        VAR(&DISC) TYPE(*DEC) LEN(5 2) VALUE(0)

/*===================================================================*/
/*  Retrieve ARRUSR ID                                               */
/*===================================================================*/

             RTVUSRPRF  RTNUSRPRF(&USER)
             CALL       PGM(GETUSR) PARM('ARR' &USER &LVL &INNBR +
                          &LEVEL &TITLE &CANCOD)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END1))

             CALL       PGM(SOE784) PARM(&INNBR &SDATE &EDATE &KEY)
             IF         COND(&KEY *NE 'OK') THEN(GOTO CMDLBL(END1))

   /* DISCOUNT OVERRIDE FOR 8 STAFF */
   /* 2 STAFF ON MD ON BEHALF */

   /*  MD : 12004 */

             CHGVAR     &STAFF VALUE(12004)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  MD : 16045 */

             CHGVAR     &STAFF VALUE(16045)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  MD : 16099 */

             CHGVAR     &STAFF VALUE(16099)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  MD : 16163 */

             CHGVAR     &STAFF VALUE(16163)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  GM : 94206 */

             CHGVAR     &STAFF VALUE(94206)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  GM : 15022 */

             CHGVAR     &STAFF VALUE(15022)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  AGM: 4519 */

             CHGVAR     &STAFF VALUE(4519)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  AGM: 14029 */

             CHGVAR     &STAFF VALUE(14029)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  GM : 1019 */

             CHGVAR     &STAFF VALUE(1019)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  AGM : 1864 */

             CHGVAR     &STAFF VALUE(1864)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  AGM : 4339 */

             CHGVAR     &STAFF VALUE(4339)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  AGM : 7181 */

             CHGVAR     &STAFF VALUE(7181)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  AFD : 1585 */

             CHGVAR     &STAFF VALUE(1585)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  2ND HAND : 1092 */

             CHGVAR     &STAFF VALUE(1092)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  AV : 5275 */

             CHGVAR     &STAFF VALUE(5275)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /*  WS : 16193 */

             CHGVAR     &STAFF VALUE(16193)
             CHGVAR     &ONHALF VALUE(0)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /* ON BEHALF */

             CHGVAR     &STAFF VALUE(0)
             CHGVAR     &ONHALF VALUE(15022)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CHGVAR     &STAFF VALUE(0)
             CHGVAR     &ONHALF VALUE(4519)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CHGVAR     &STAFF VALUE(0)
             CHGVAR     &ONHALF VALUE(94206)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CHGVAR     &STAFF VALUE(0)
             CHGVAR     &ONHALF VALUE(16061)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CHGVAR     &STAFF VALUE(0)
             CHGVAR     &ONHALF VALUE(1585)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CHGVAR     &STAFF VALUE(0)
             CHGVAR     &ONHALF VALUE(5275)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CHGVAR     &STAFF VALUE(0)
             CHGVAR     &ONHALF VALUE(14029)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CHGVAR     &STAFF VALUE(0)
             CHGVAR     &ONHALF VALUE(16193)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

             CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)

   /* TOTAL */

 /*          CHGVAR     &STAFF VALUE(0)     */
 /*          CHGVAR     &ONHALF VALUE(0)    */

 /*          CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &RTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)      */

 /*          CALL       PGM(SOE776JQ) PARM(&SDATE &EDATE &WTYPE +
                          &DISC &STAFF &OVRFLG &ONHALF)  */

 END1:       ENDPGM
