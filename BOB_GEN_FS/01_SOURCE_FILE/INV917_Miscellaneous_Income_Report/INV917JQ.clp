/************************************************************/
/* Program Name: INV917JQ                                    */
/* Written on  : 05 April 2000                               */
/* Programmer  : Bin Abdullah                                */
/* Yamaha Req  :                                             */
/* Notes       : JQ to run POS report for Misc Code Charges  */
/*             : JQ to run Invc report for Misc Code Charges */
/************************************************************/
             PGM        PARM(&INCTYP &FRMDTD &TODTD &SUMMRY &DETAIL +
                          &MBR)

             DCL        VAR(&INCTYP) TYPE(*CHAR) LEN(1)
             DCL        VAR(&FRMDTD) TYPE(*CHAR) LEN(7)
             DCL        VAR(&TODTD) TYPE(*CHAR) LEN(7)
             DCL        VAR(&DTDFR) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&DTDTO) TYPE(*DEC) LEN(7 0)
             DCL        VAR(&SUMMRY) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DETAIL) TYPE(*CHAR) LEN(1)
             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR2) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR3) TYPE(*CHAR) LEN(8)
             DCL        VAR(&SELECT) TYPE(*CHAR) LEN(200)
             DCL        VAR(&QUOTE) TYPE(*CHAR) LEN(1) VALUE('''')
             DCL        VAR(&STSWRK) TYPE(*CHAR) LEN(1)

             OVRDBF     FILE(WRKSET) MBR(&MBR)
             OVRDBF     FILE(WRKDLC) MBR(&MBR)
             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       ADDMBR ('WRKMLT' &MBR1)
             CALL       PGM(MBRGET) PARM(&MBR2)
             CALL       ADDMBR ('WRKMLT' &MBR2)
             CALL       PGM(MBRGET) PARM(&MBR3)
             CALL       ADDMBR ('WRKMLT' &MBR3)
             CALL       PGM(ADDLFMBR) PARM('WRKMLTL3' 'WRKMLT' &MBR3)

   /* CONVERT TO 132 PRINT COLUMN */

   /*        RTVJOBA    USER(&USR400) */

             OVRPRTF    FILE(QPQXPRTF) TOFILE(BIBASSYS/YMAQXPRTF)

             CHGVAR     VAR(&DTDFR) VALUE(&FRMDTD)
             CHGVAR     VAR(&DTDTO) VALUE(&TODTD)

/* POS Summary Report By Misc Code, breakdown by Loc Summary */
             IF         COND(&INCTYP = '1') THEN(DO)

/* Status is Processed - 3 */
             CHGVAR     VAR(&STSWRK) VALUE('3')

/* Selected Date Range & Filter off non-Misc Code ie SKU > 999 */
             CHGVAR     VAR(&SELECT) VALUE('(((PSHCNT * 1000000) +
                          + PSHDAT) *EQ  %RANGE(' || &FRMDTD || ' +
                          ' || &TODTD || ')) *AND PSHSTA *EQ ' +
                          || &QUOTE || &STSWRK || &QUOTE || ' *AND +
                          PSDSKU *LT 999')

             IF         COND(&SELECT *NE ' ') THEN(DO)
             OPNQRYF    FILE((POSHDR) (POSDTL)) FORMAT(WRKMLT) +
                          QRYSLT(&SELECT) JFLD((POSHDR/PSHTID +
                          POSDTL/PSDTID) (POSHDR/PSHTRN +
                          POSDTL/PSDTRN)) MAPFLD((ISTORE +
                          'POSHDR/PSHSTR') (INUMBR 'POSDTL/PSDSKU') +
                          (ICUST 'POSHDR/PSHREC') (WRKQTY +
                          'POSDTL/PSDQTY') (WRKRET 'POSDTL/PSDRET') +
                          (IDEPT 'POSDTL/PSDSEQ') (ISDEPT 0) (ICLAS +
                          0) (ISCLAS 0) (WRSQTY 0) (WBOQTY 0) +
                          (WRKCST 0)) OPNID(MSTREC) +
                          ALWCPYDTA(*OPTIMIZE)

             OVRDBF     FILE(WRKMLT) MBR(&MBR1)

        /*   COPY QRY FILE FROM MSTREC TO WRKMLT */
             CPYFRMQRYF FROMOPNID(MSTREC) TOFILE(WRKMLT) +
                          TOMBR(&MBR1) MBROPT(*REPLACE) FMTOPT(*MAP +
                          *DROP) ERRLVL(*NOMAX)
             CLOF       MSTREC

             OVRDBF     FILE(WRKMLT) MBR(&MBR1)
             OPNQRYF    FILE((WRKMLT) (WRKSET) (WRKDLC)) +
                          FORMAT(WRKMLT) KEYFLD((INUMBR) (ISTORE)) +
                          JFLD((WRKMLT/INUMBR WRKSET/INUMBR) +
                          (WRKMLT/ISTORE WRKDLC/WSTORE)) +
                          MAPFLD((ISTORE 'WRKMLT/ISTORE') (INUMBR +
                          'WRKMLT/INUMBR') (ICUST 'WRKMLT/ICUST') +
                          (WRKQTY 'WRKMLT/WRKQTY') (WRKRET +
                          'WRKMLT/WRKRET') (IDEPT 'WRKMLT/IDEPT') +
                          (ISDEPT 0) (ICLAS 0) (ISCLAS 0) (WRSQTY +
                          0) (WBOQTY 0) (WRKCST 0)) OPNID(MSTRE2) +
                          ALWCPYDTA(*OPTIMIZE)

             OVRDBF     FILE(WRKMLT) MBR(&MBR3)
        /*   COPY QRY FILE FROM MSTRE2 TO WRKMLT */
             CPYFRMQRYF FROMOPNID(MSTRE2) TOFILE(WRKMLT) +
                          TOMBR(&MBR3) MBROPT(*REPLACE) FMTOPT(*MAP +
                          *DROP) ERRLVL(*NOMAX)
             CLOF       MSTRE2

             ENDDO

             OVRDBF     FILE(WRKMLTL3) MBR(&MBR3)
             IF         COND(&SUMMRY *EQ 'X') THEN(DO)
             CALL       PGM(INV919) PARM(&DTDFR &DTDTO &SUMMRY +
                          &QUOTE 'P')
             ENDDO
             IF         COND(&DETAIL *EQ 'X') THEN(DO)
             CALL       PGM(INV919) PARM(&DTDFR &DTDTO &QUOTE +
                          &DETAIL 'P')
             ENDDO
             ENDDO

/* Sale Order Summary Report By Misc Code, breakdown by Loc Summary */
             IF         COND(&INCTYP = '2') THEN(DO)

/* Status is delivered - 'D' */
             CHGVAR     VAR(&STSWRK) VALUE('D')

/* Selected Date Range */
             CHGVAR     VAR(&SELECT) VALUE('(((DRTCCN * 1000000) + +
                          DRTCDT) *EQ  %RANGE(' || &FRMDTD || ' ' +
                          || &TODTD || ')) *AND DRSTAT *EQ ' || +
                          &QUOTE || &STSWRK || &QUOTE || ' *AND +
                          DRDSKU *LT 999')


             IF         COND(&SELECT *NE ' ') THEN(DO)
             OPNQRYF    FILE((DELREC) (DELRED)) FORMAT(WRKMLT) +
                          QRYSLT(&SELECT) JFLD((DELREC/DRNUMB +
                          DELRED/DRDNUM)) MAPFLD((ISTORE 0) (INUMBR +
                          'DELRED/DRDSKU') (ICUST 'DELREC/DRCONT') +
                          (WRKQTY 'DELRED/DRDCQT') (WRKRET +
                          'DELRED/DRDPRI') (IDEPT 'DELRED/DRDSEQ') +
                          (ISDEPT 0) (ICLAS 0) (ISCLAS 0) (WRSQTY +
                          0) (WBOQTY 0) (WRKCST 0)) OPNID(MSTREC) +
                          ALWCPYDTA(*OPTIMIZE)

             OVRDBF     FILE(WRKMLT) MBR(&MBR1)

        /*   COPY QRY FILE FROM MSTREC TO WRKMLT */
             CPYFRMQRYF FROMOPNID(MSTREC) TOFILE(WRKMLT) +
                          TOMBR(&MBR1) MBROPT(*REPLACE) FMTOPT(*MAP +
                          *DROP) ERRLVL(*NOMAX)
             CLOF       MSTREC

             OVRDBF     FILE(WRKMLT) MBR(&MBR1)
             OPNQRYF    FILE((WRKMLT) (ARCNTR)) FORMAT(WRKMLT) +
                          KEYFLD((INUMBR)) JFLD((WRKMLT/ICUST +
                          ARCNTR/CTNUMB)) MAPFLD((ISTORE +
                          'ARCNTR/CTSTR#') (INUMBR 'WRKMLT/INUMBR') +
                          (ICUST 'WRKMLT/ICUST') (WRKQTY +
                          'WRKMLT/WRKQTY') (WRKRET 'WRKMLT/WRKRET') +
                          (IDEPT 'WRKMLT/IDEPT') (ISDEPT 0) (ICLAS +
                          0) (ISCLAS 0) (WRSQTY 0) (WBOQTY 0) +
                          (WRKCST 0)) OPNID(MSTRE2) +
                          ALWCPYDTA(*OPTIMIZE)

             OVRDBF     FILE(WRKMLT) MBR(&MBR2)
        /*   COPY QRY FILE FROM MSTREC TO WRKMLT */
             CPYFRMQRYF FROMOPNID(MSTRE2) TOFILE(WRKMLT) +
                          TOMBR(&MBR2) MBROPT(*REPLACE) FMTOPT(*MAP +
                          *DROP) ERRLVL(*NOMAX)
             CLOF       MSTRE2

             OVRDBF     FILE(WRKMLT) MBR(&MBR2)
             OPNQRYF    FILE((WRKMLT) (WRKSET) (WRKDLC)) +
                          FORMAT(WRKMLT) KEYFLD((INUMBR) (ISTORE)) +
                          JFLD((WRKMLT/INUMBR WRKSET/INUMBR) +
                          (WRKMLT/ISTORE WRKDLC/WSTORE)) +
                          MAPFLD((ISTORE 'WRKMLT/ISTORE') (INUMBR +
                          'WRKMLT/INUMBR') (ICUST 'WRKMLT/ICUST') +
                          (WRKQTY 'WRKMLT/WRKQTY') (WRKRET +
                          'WRKMLT/WRKRET') (IDEPT 'WRKMLT/IDEPT') +
                          (ISDEPT 0) (ICLAS 0) (ISCLAS 0) (WRSQTY +
                          0) (WBOQTY 0) (WRKCST 0)) OPNID(MSTRE3) +
                          ALWCPYDTA(*OPTIMIZE)

             OVRDBF     FILE(WRKMLT) MBR(&MBR3)
        /*   COPY QRY FILE FROM MSTREC TO WRKMLT */
             CPYFRMQRYF FROMOPNID(MSTRE3) TOFILE(WRKMLT) +
                          TOMBR(&MBR3) MBROPT(*REPLACE) FMTOPT(*MAP +
                          *DROP) ERRLVL(*NOMAX)
             CLOF       MSTRE3
             ENDDO

             OVRDBF     FILE(WRKMLTL3) MBR(&MBR3)
             IF         COND(&SUMMRY *EQ 'X') THEN(DO)
             CALL       PGM(INV919) PARM(&DTDFR &DTDTO &SUMMRY +
                          &QUOTE 'I')
             ENDDO
             IF         COND(&DETAIL *EQ 'X') THEN(DO)
             CALL       PGM(INV919) PARM(&DTDFR &DTDTO &QUOTE +
                          &DETAIL 'I')
             ENDDO
             ENDDO

 /* End of JQ */
             DLTOVR     FILE(*ALL)
             CALL       PGM(ZAPMBR) PARM('WRKSET' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKDLC' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKMLTL3' &MBR3)
             CALL       PGM(ZAPMBR) PARM('WRKMLT' &MBR3)
             CALL       PGM(ZAPMBR) PARM('WRKMLT' &MBR2)
             CALL       PGM(ZAPMBR) PARM('WRKMLT' &MBR1)
             RCLRSC

 END:        ENDPGM

