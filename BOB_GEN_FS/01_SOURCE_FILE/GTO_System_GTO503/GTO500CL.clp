/*********************************************************************/
/** Program Name : GTO500CL                                         **/
/** Created On   : 17/07/2008                                       **/
/** Created By   : LIM SWEE ANN                                     **/
/** Description  : Main Program for GTO processing                  **/
/*********************************************************************/
/** Modified On  : 02/03/2009                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : to call GTO514 to create GTOHDR based on GTORTE  **/
/**              : on first day of month (based on inventory date)  **/
/*********************************************************************/

             PGM

             /**********************************/
             /** to declare program variables **/
             /**********************************/

             DCL        VAR(&INCENT) TYPE(*DEC) LEN(1) VALUE(0)
             DCL        VAR(&INDATE) TYPE(*DEC) LEN(6) VALUE(0)
             DCL        VAR(&XDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&OTDATE) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&OTCENT) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&INFORM) TYPE(*CHAR) LEN(3) VALUE('SYS')
             DCL        VAR(&OTFORM) TYPE(*CHAR) LEN(3) VALUE('YMD')

             CALL       PGM(GETDAT)  PARM(&XDATE)

             CALL       PGM(DATCHG) PARM(&XDATE &INFORM &OTFORM +
                          &OTDATE &OTCENT)

             CHGVAR     &INDATE &OTDATE
             CHGVAR     &INCENT &OTCENT

/* To Create GTO records */

             CALL       PGM(GTO500) PARM(&INCENT &INDATE)
             CALL       PGM(GTO505) PARM(&INCENT &INDATE)
             CALL       PGM(GTO513) PARM(&INCENT &INDATE)
             CALL       PGM(GTO514) PARM(&INDATE)
             CALL       PGM(GTO510)

             ENDPGM
