     /************************************************************* +
        PROGRAM NAME: SST725CL                                      +
        WRITTEN ON  : 17 Mar 2005                                   +
        PROGRAMMER  : Tee Chong Hong                                +
        Description : Class Confirmation Slip Printing and Student  +
                      Label for Student Card printing               +
     /**************************************************************/
             PGM

             DCL        VAR(&STD#) TYPE(*DEC) LEN(8 0) VALUE(46932)
             DCL        VAR(&CLS#) TYPE(*DEC) LEN(8 0) VALUE(27082)
             DCL        VAR(&SDATE) TYPE(*DEC) LEN(8 0) VALUE(20050501)

             CALL       PGM(SST725CL) PARM(&STD# &CLS# &SDATE)
             CHGVAR     VAR(&STD#) VALUE(89543)
             CALL       PGM(SST725CL) PARM(&STD# &CLS# &SDATE)
             CHGVAR     VAR(&STD#) VALUE(120273)
             CALL       PGM(SST725CL) PARM(&STD# &CLS# &SDATE)
             CHGVAR     VAR(&STD#) VALUE(122116)
             CALL       PGM(SST725CL) PARM(&STD# &CLS# &SDATE)


 END:        ENDPGM
