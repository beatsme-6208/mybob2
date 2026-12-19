/************************************************************/
/******                                                 *****/
/****** Program Name : SOE664CL                         *****/
/****** Written By   : Tee Chong Hong                   *****/
/****** Date Written : 01 June 2005                     *****/
/******                Maintain Shipping Invoice        *****/
/************************************************************/
             PGM
             DCL        &CANCOD *CHAR 2
             DCL        &SINV#     *DEC (8 0)

             CALL       PGM(SOE664) PARM(&CANCOD &SINV#)


             IF         (&CANCOD *EQ 'KA') THEN(GOTO END)

    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */

             CALL       PGM(SOE660) PARM(&SINV#)


 END:        ENDPGM
