/**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**/
/** Modified On  : 24/07/1998                                       **/
/** Modified By  : Chua Ee Shan                                     **/
/** Modification : add a new parameter Vendor# to be passed to      **/
/**              : ap0009 program                                   **/
/**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**/
             /* CL TO RUN THE GENERAL INVOICE INQUIRY */
             PGM

             DCL        VAR(&VENDOR#) TYPE(*DEC) LEN(6 0) VALUE(0)

             CHGDTAARA  DTAARA(*LDA (1 3)) VALUE('   ')  /* MAKE +
                     SURE THE LDA IS BLANK, AP0009 WILL CALL GETCMP */

             CALL       PGM(AP0009) PARM('1' &VENDOR#)

             CHGDTAARA  DTAARA(*LDA (1 3)) VALUE('   ')

             ENDPGM
