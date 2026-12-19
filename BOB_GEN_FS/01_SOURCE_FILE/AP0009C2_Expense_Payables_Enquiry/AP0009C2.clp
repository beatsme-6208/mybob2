/**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**/
/** Created On : 06/08/1998                                         **/
/** Created By : Chua Ee Shan                                       **/
/** Notes      : cl to run expense invoice inquiry                  **/
/**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**/

             PGM

             DCL        VAR(&VENDOR#) TYPE(*DEC) LEN(6 0) VALUE(0)

             CHGDTAARA  DTAARA(*LDA (1 3)) VALUE('   ')  /* MAKE +
                     SURE THE LDA IS BLANK, AP0009 WILL CALL GETCMP */

             CALL       PGM(AP0009) PARM('2' &VENDOR#)

             CHGDTAARA  DTAARA(*LDA (1 3)) VALUE('   ')

             ENDPGM
