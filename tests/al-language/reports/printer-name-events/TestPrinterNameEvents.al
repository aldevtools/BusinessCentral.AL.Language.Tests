// Which events a report run raises for the printer name and the paper tray, and which subscribers it calls
// (al-runner 12693, 12757). Measured on BC 28.5.
//
// Every test compares one string, "<log>|ok" or "<log>|ERR <error text>". The log holds one entry per subscriber call
// and per report trigger, in order. Placeholders, expanded by Expand(): #0; to #11; are the logged parts of a
// document payload, #E is the empty-report error, #L251,250 is the text-too-long error for that length and maximum.
//
// Test names:
//   AbP/AbF  a GetPrinterName / OnAfterGetPrinterName subscriber binds the target during its own call; 1 = it also
//            writes the printer name. AwP is the Word report. Afull binds every logger that way.
//   Ac/Ap    a logger bound before the run / in the report's OnPreReport; 1 = a GetPrinterName subscriber also
//            writes the printer name.
//   P*/F*    subscriber declaring PrinterName Text[250], Text, Text[100] or Text[300]; _w<n> writes n characters.
//   C<r|w|m> only ReportManagement subscribers: RDLC, Word or RunModal; _r0 is a run without a data row.
//   D        report extension: column only, added layout, added layout selected (sel).
//
// The cells with static subscribers are in TestPrinterNameStatic.al.

codeunit 52178 "Test Printer Name Events"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test] procedure AbP0_SP() begin Chk(60113, 1, 'bP', 'x=tSP', 'b.GPN(60113,);t.SP(0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP0_DL() begin Chk(60113, 1, 'bP', 'x=tDL', 'b.GPN(60113,);Tpre;Tagr;t.DL(60113,false#0;);Tpost|ok'); end;
    [Test] procedure AbP0_FN() begin Chk(60113, 1, 'bP', 'x=tFN', 'b.GPN(60113,);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP0_PR() begin Chk(60113, 1, 'bP', 'x=tPR', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP0_SLC() begin Chk(60113, 1, 'bP', 'x=tSLC', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP0_FBL() begin Chk(60113, 1, 'bP', 'x=tFBL', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP0_GPT() begin Chk(60113, 1, 'bP', 'x=tGPT', 'b.GPN(60113,);t.GPT(60113,0,0,0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP0_GPN() begin Chk(60113, 1, 'bP', 'x=tGPN', 'b.GPN(60113,);t.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP1_SP() begin Chk(60113, 1, 'bP', 'name,x=tSP', 'b.GPN(60113,);t.SP(0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP1_DL() begin Chk(60113, 1, 'bP', 'name,x=tDL', 'b.GPN(60113,);Tpre;Tagr;t.DL(60113,false#0;);Tpost|ok'); end;
    [Test] procedure AbP1_FN() begin Chk(60113, 1, 'bP', 'name,x=tFN', 'b.GPN(60113,);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP1_PR() begin Chk(60113, 1, 'bP', 'name,x=tPR', 'b.GPN(60113,);Tpre;Tagr;t.PRDY(60113,false#1;);Tpost|ok'); end;
    [Test] procedure AbP1_SLC() begin Chk(60113, 1, 'bP', 'name,x=tSLC', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP1_FBL() begin Chk(60113, 1, 'bP', 'name,x=tFBL', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP1_GPT() begin Chk(60113, 1, 'bP', 'name,x=tGPT', 'b.GPN(60113,);t.GPT(60113,0,0,0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbP1_GPN() begin Chk(60113, 1, 'bP', 'name,x=tGPN', 'b.GPN(60113,);t.GPN(60113,PROBE PRINTER);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF0_SP() begin Chk(60113, 1, 'bF', 'x=tSP', 'b.fPN(60113,);t.SP(0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF0_DL() begin Chk(60113, 1, 'bF', 'x=tDL', 'b.fPN(60113,);Tpre;Tagr;t.DL(60113,false#0;);Tpost|ok'); end;
    [Test] procedure AbF0_FN() begin Chk(60113, 1, 'bF', 'x=tFN', 'b.fPN(60113,);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF0_PR() begin Chk(60113, 1, 'bF', 'x=tPR', 'b.fPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF0_SLC() begin Chk(60113, 1, 'bF', 'x=tSLC', 'b.fPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF0_FBL() begin Chk(60113, 1, 'bF', 'x=tFBL', 'b.fPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF0_GPT() begin Chk(60113, 1, 'bF', 'x=tGPT', 'b.fPN(60113,);t.GPT(60113,0,0,0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF0_GPN() begin Chk(60113, 1, 'bF', 'x=tGPN', 'b.fPN(60113,);t.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF1_SP() begin Chk(60113, 1, 'bF', 'name,x=tSP', 'b.fPN(60113,);t.SP(0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF1_DL() begin Chk(60113, 1, 'bF', 'name,x=tDL', 'b.fPN(60113,);Tpre;Tagr;t.DL(60113,false#0;);Tpost|ok'); end;
    [Test] procedure AbF1_FN() begin Chk(60113, 1, 'bF', 'name,x=tFN', 'b.fPN(60113,);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF1_PR() begin Chk(60113, 1, 'bF', 'name,x=tPR', 'b.fPN(60113,);Tpre;Tagr;t.PRDY(60113,false#1;);Tpost|ok'); end;
    [Test] procedure AbF1_SLC() begin Chk(60113, 1, 'bF', 'name,x=tSLC', 'b.fPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF1_FBL() begin Chk(60113, 1, 'bF', 'name,x=tFBL', 'b.fPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF1_GPT() begin Chk(60113, 1, 'bF', 'name,x=tGPT', 'b.fPN(60113,);t.GPT(60113,0,0,0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AbF1_GPN() begin Chk(60113, 1, 'bF', 'name,x=tGPN', 'b.fPN(60113,);t.GPN(60113,PROBE PRINTER);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AwP0_SP() begin Chk(60114, 1, 'bP', 'x=tSP', 'b.GPN(60114,);t.SP(0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AwP0_DL() begin Chk(60114, 1, 'bP', 'x=tDL', 'b.GPN(60114,);Tpre;Tagr;t.DL(60114,false#2;);Tpost|ok'); end;
    [Test] procedure AwP0_FN() begin Chk(60114, 1, 'bP', 'x=tFN', 'b.GPN(60114,);t.FN(60114,PNE Word,.pdf,PNE Word.pdf,false);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AwP1_PR() begin Chk(60114, 1, 'bP', 'name,x=tPR', 'b.GPN(60114,);Tpre;Tagr;t.PRDY(60114,false#3;);Tpost|ok'); end;
    [Test] procedure AwP0_SLC() begin Chk(60114, 1, 'bP', 'x=tSLC', 'b.GPN(60114,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AwP0_FBL() begin Chk(60114, 1, 'bP', 'x=tFBL', 'b.GPN(60114,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AwP0_GPT() begin Chk(60114, 1, 'bP', 'x=tGPT', 'b.GPN(60114,);t.GPT(60114,0,0,0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AwP0_GPN() begin Chk(60114, 1, 'bP', 'x=tGPN', 'b.GPN(60114,);t.GPN(60114,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure AfullP0() begin Chk(60113, 1, 'bP', 'x=LP+LF+tSP+tDL+tFN+tPR+tSLC+tFBL+tGPT+tGPN', 'b.GPN(60113,);t.GPN(60113,);GPN(60113,);fTR(60113,000);t.GPT(60113,0,0,0);GPT(60113,000);MS(60113,Lay);fSP;t.SP(0);SP(0);fFN;t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf);Tpre;Tagr;RDY(60113#0;);fDL;t.DL(60113,false#0;);DL(60113#0;);Tpost|ok'); end;
    [Test] procedure AfullP1() begin Chk(60113, 1, 'bP', 'name,x=LP+LF+tSP+tDL+tFN+tPR+tSLC+tFBL+tGPT+tGPN', 'b.GPN(60113,);t.GPN(60113,PROBE PRINTER);GPN(60113,PROBE PRINTER);fSP;t.SP(0);SP(0);fTR(60113,000);t.GPT(60113,0,0,0);GPT(60113,000);MS(60113,Lay);fFN;t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf);Tpre;Tagr;RDY(60113#0;);fPRDY;t.PRDY(60113,false#1;);PRDY(60113#1;);fDL;t.DL(60113,false#0;);DL(60113#0;);Tpost|ok'); end;
    [Test] procedure AfullF0() begin Chk(60113, 1, 'bF', 'x=LP+LF+tSP+tDL+tFN+tPR+tSLC+tFBL+tGPT+tGPN', 'b.fPN(60113,);fPN(60113,,);t.GPN(60113,);GPN(60113,);fTR(60113,000);t.GPT(60113,0,0,0);GPT(60113,000);MS(60113,Lay);fSP;t.SP(0);SP(0);fFN;t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf);Tpre;Tagr;RDY(60113#0;);fDL;t.DL(60113,false#0;);DL(60113#0;);Tpost|ok'); end;
    [Test] procedure AfullF1() begin Chk(60113, 1, 'bF', 'name,x=LP+LF+tSP+tDL+tFN+tPR+tSLC+tFBL+tGPT+tGPN', 'b.fPN(60113,);fPN(60113,PROBE PRINTER,);t.GPN(60113,PROBE PRINTER);GPN(60113,PROBE PRINTER);fSP;t.SP(0);SP(0);fTR(60113,000);t.GPT(60113,0,0,0);GPT(60113,000);MS(60113,Lay);fFN;t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf);Tpre;Tagr;RDY(60113#0;);fPRDY;t.PRDY(60113,false#1;);PRDY(60113#1;);fDL;t.DL(60113,false#0;);DL(60113#0;);Tpost|ok'); end;

    [Test] procedure Ac0_SP() begin Chk(60113, 1, 'tSP', '', 't.SP(0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac0_DL() begin Chk(60113, 1, 'tDL', '', 'Tpre;Tagr;t.DL(60113,false#0;);Tpost|ok'); end;
    [Test] procedure Ac0_FN() begin Chk(60113, 1, 'tFN', '', 't.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac0_PR() begin Chk(60113, 1, 'tPR', '', 'Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac0_SLC() begin Chk(60113, 1, 'tSLC', '', 't.SLC(60113,,false);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac0_FBL() begin Chk(60113, 1, 'tFBL', '', 'Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac0_GPT() begin Chk(60113, 1, 'tGPT', '', 't.GPT(60113,0,0,0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac0_GPN() begin Chk(60113, 1, 'tGPN', '', 't.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac1_SP() begin Chk(60113, 1, 'tSP+bP', 'name', 'b.GPN(60113,);t.SP(0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac1_DL() begin Chk(60113, 1, 'tDL+bP', 'name', 'b.GPN(60113,);Tpre;Tagr;t.DL(60113,false#0;);Tpost|ok'); end;
    [Test] procedure Ac1_FN() begin Chk(60113, 1, 'tFN+bP', 'name', 'b.GPN(60113,);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac1_PR() begin Chk(60113, 1, 'tPR+bP', 'name', 'b.GPN(60113,);Tpre;Tagr;t.PRDY(60113,false#1;);Tpost|ok'); end;
    [Test] procedure Ac1_SLC() begin Chk(60113, 1, 'tSLC+bP', 'name', 't.SLC(60113,,false);b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac1_FBL() begin Chk(60113, 1, 'tFBL+bP', 'name', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac1_GPT() begin Chk(60113, 1, 'tGPT+bP', 'name', 'b.GPN(60113,);t.GPT(60113,0,0,0);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ac1_GPN() begin Chk(60113, 1, 'tGPN+bP', 'name', 'b.GPN(60113,);t.GPN(60113,PROBE PRINTER);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap0_SP() begin Chk(60113, 1, '', 'pre=tSP', 'Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap0_DL() begin Chk(60113, 1, '', 'pre=tDL', 'Tpre;Tagr;t.DL(60113,false#0;);Tpost|ok'); end;
    [Test] procedure Ap0_FN() begin Chk(60113, 1, '', 'pre=tFN', 'Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap0_PR() begin Chk(60113, 1, '', 'pre=tPR', 'Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap0_SLC() begin Chk(60113, 1, '', 'pre=tSLC', 'Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap0_FBL() begin Chk(60113, 1, '', 'pre=tFBL', 'Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap0_GPT() begin Chk(60113, 1, '', 'pre=tGPT', 'Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap0_GPN() begin Chk(60113, 1, '', 'pre=tGPN', 'Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap1_SP() begin Chk(60113, 1, 'bP', 'name,pre=tSP', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap1_DL() begin Chk(60113, 1, 'bP', 'name,pre=tDL', 'b.GPN(60113,);Tpre;Tagr;t.DL(60113,false#0;);Tpost|ok'); end;
    [Test] procedure Ap1_FN() begin Chk(60113, 1, 'bP', 'name,pre=tFN', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap1_PR() begin Chk(60113, 1, 'bP', 'name,pre=tPR', 'b.GPN(60113,);Tpre;Tagr;t.PRDY(60113,false#1;);Tpost|ok'); end;
    [Test] procedure Ap1_SLC() begin Chk(60113, 1, 'bP', 'name,pre=tSLC', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap1_FBL() begin Chk(60113, 1, 'bP', 'name,pre=tFBL', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap1_GPT() begin Chk(60113, 1, 'bP', 'name,pre=tGPT', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure Ap1_GPN() begin Chk(60113, 1, 'bP', 'name,pre=tGPN', 'b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;

    [Test] procedure P250_len() begin Chk(60113, 1, 'P250', '', 'P250 max=250 in=0;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure P250_in13() begin Chk(60113, 1, 'bP+P250', 'name', 'b.GPN(60113,);P250 max=250 in=13;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure P250_w250() begin Chk(60113, 1, 'P250+OPR', 'w=250', 'P250 max=250 in=0;wrote=250;Tpre;Tagr;obs.PRDY#4;;Tpost|ok'); end;
    [Test] procedure P250_w251() begin Chk(60113, 1, 'P250+OPR', 'w=251', 'P250 max=250 in=0|#L251,250'); end;
    [Test] procedure PText_len() begin Chk(60113, 1, 'PT', '', 'PText max=250 in=0;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure PText_in13() begin Chk(60113, 1, 'bP+PT', 'name', 'b.GPN(60113,);PText max=250 in=13;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure PText_w250() begin Chk(60113, 1, 'PT+OPR', 'w=250', 'PText max=250 in=0;wrote=250;Tpre;Tagr;obs.PRDY#4;;Tpost|ok'); end;
    [Test] procedure PText_w251() begin Chk(60113, 1, 'PT+OPR', 'w=251', 'PText max=250 in=0;wrote=251;Tpre;Tagr;obs.PRDY#5;;Tpost|ok'); end;
    [Test] procedure PText_w300() begin Chk(60113, 1, 'PT+OPR', 'w=300', 'PText max=250 in=0;wrote=300;Tpre;Tagr;obs.PRDY#6;;Tpost|ok'); end;
    [Test] procedure P100_len() begin Chk(60113, 1, 'P100', '', 'P100 max=250 in=0;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure P100_in13() begin Chk(60113, 1, 'bP+P100', 'name', 'b.GPN(60113,);P100 max=250 in=13;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure P100_w100() begin Chk(60113, 1, 'P100+OPR', 'w=100', 'P100 max=250 in=0;wrote=100;Tpre;Tagr;obs.PRDY#7;;Tpost|ok'); end;
    [Test] procedure P100_w101() begin Chk(60113, 1, 'P100+OPR', 'w=101', 'P100 max=250 in=0|#L101,100'); end;
    [Test] procedure P300_len() begin Chk(60113, 1, 'P300', '', 'P300 max=250 in=0;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure P300_w250() begin Chk(60113, 1, 'P300+OPR', 'w=250', 'P300 max=250 in=0;wrote=250;Tpre;Tagr;obs.PRDY#4;;Tpost|ok'); end;
    [Test] procedure P300_w251() begin Chk(60113, 1, 'P300+OPR', 'w=251', 'P300 max=250 in=0;wrote=251;Tpre;Tagr;obs.PRDY#5;;Tpost|ok'); end;
    [Test] procedure P300_w300() begin Chk(60113, 1, 'P300+OPR', 'w=300', 'P300 max=250 in=0;wrote=300;Tpre;Tagr;obs.PRDY#6;;Tpost|ok'); end;
    [Test] procedure F250_len() begin Chk(60113, 1, 'F250', '', 'F250 max=250 in=0;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure F250_in13() begin Chk(60113, 1, 'bP+F250', 'name', 'F250 max=250 in=0;b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure F250_w250() begin Chk(60113, 1, 'F250+OPR', 'w=250', 'F250 max=250 in=0;wrote=250;Tpre;Tagr;obs.PRDY#4;;Tpost|ok'); end;
    [Test] procedure F250_w251() begin Chk(60113, 1, 'F250+OPR', 'w=251', 'F250 max=250 in=0|#L251,250'); end;
    [Test] procedure FText_len() begin Chk(60113, 1, 'FT', '', 'FText max=250 in=0;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure FText_in13() begin Chk(60113, 1, 'bP+FT', 'name', 'FText max=250 in=0;b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure FText_w250() begin Chk(60113, 1, 'FT+OPR', 'w=250', 'FText max=250 in=0;wrote=250;Tpre;Tagr;obs.PRDY#4;;Tpost|ok'); end;
    [Test] procedure FText_w251() begin Chk(60113, 1, 'FT+OPR', 'w=251', 'FText max=250 in=0;wrote=251;Tpre;Tagr;obs.PRDY#5;;Tpost|ok'); end;
    [Test] procedure FText_w300() begin Chk(60113, 1, 'FT+OPR', 'w=300', 'FText max=250 in=0;wrote=300;Tpre;Tagr;obs.PRDY#6;;Tpost|ok'); end;
    [Test] procedure F100_len() begin Chk(60113, 1, 'F100', '', 'F100 max=250 in=0;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure F100_in13() begin Chk(60113, 1, 'bP+F100', 'name', 'F100 max=250 in=0;b.GPN(60113,);Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure F100_w100() begin Chk(60113, 1, 'F100+OPR', 'w=100', 'F100 max=250 in=0;wrote=100;Tpre;Tagr;obs.PRDY#7;;Tpost|ok'); end;
    [Test] procedure F100_w101() begin Chk(60113, 1, 'F100+OPR', 'w=101', 'F100 max=250 in=0|#L101,100'); end;
    [Test] procedure F300_len() begin Chk(60113, 1, 'F300', '', 'F300 max=250 in=0;Tpre;Tagr;Tpost|ok'); end;
    [Test] procedure F300_w250() begin Chk(60113, 1, 'F300+OPR', 'w=250', 'F300 max=250 in=0;wrote=250;Tpre;Tagr;obs.PRDY#4;;Tpost|ok'); end;
    [Test] procedure F300_w251() begin Chk(60113, 1, 'F300+OPR', 'w=251', 'F300 max=250 in=0;wrote=251;Tpre;Tagr;obs.PRDY#5;;Tpost|ok'); end;
    [Test] procedure F300_w300() begin Chk(60113, 1, 'F300+OPR', 'w=300', 'F300 max=250 in=0;wrote=300;Tpre;Tagr;obs.PRDY#6;;Tpost|ok'); end;

    [Test] procedure Cr_both_none_r0_n0() begin Chk(60113, 0, 'fPN+fTR', '', 'fPN(60113,);fTR(60113,000);Tpre|#E'); end;
    [Test] procedure Cr_both_none_r2_n0() begin Chk(60113, 2, 'fPN+fTR', '', 'fPN(60113,);fTR(60113,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_both_none_r0_n1() begin Chk(60113, 0, 'fPN+fTR', 'fname', 'fPN(60113,);fTR(60113,000);Tpre|#E'); end;
    [Test] procedure Cr_both_none_r2_n1() begin Chk(60113, 2, 'fPN+fTR', 'fname', 'fPN(60113,);fTR(60113,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_both_tFN_r0_n0() begin Chk(60113, 0, 'fPN+fTR+tFN', '', 'fPN(60113,);fTR(60113,000);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre|#E'); end;
    [Test] procedure Cr_both_tFN_r2_n0() begin Chk(60113, 2, 'fPN+fTR+tFN', '', 'fPN(60113,);fTR(60113,000);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_both_tFN_r0_n1() begin Chk(60113, 0, 'fPN+fTR+tFN', 'fname', 'fPN(60113,);fTR(60113,000);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre|#E'); end;
    [Test] procedure Cr_both_tFN_r2_n1() begin Chk(60113, 2, 'fPN+fTR+tFN', 'fname', 'fPN(60113,);fTR(60113,000);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_both_fFN_r0_n0() begin Chk(60113, 0, 'fPN+fTR+fFN', '', 'fPN(60113,);fTR(60113,000);fFN(60113,.pdf,PNE Rdlc.pdf);Tpre|#E'); end;
    [Test] procedure Cr_both_fFN_r2_n0() begin Chk(60113, 2, 'fPN+fTR+fFN', '', 'fPN(60113,);fTR(60113,000);fFN(60113,.pdf,PNE Rdlc.pdf);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_both_fFN_r0_n1() begin Chk(60113, 0, 'fPN+fTR+fFN', 'fname', 'fPN(60113,);fTR(60113,000);fFN(60113,.pdf,PNE Rdlc.pdf);Tpre|#E'); end;
    [Test] procedure Cr_both_fFN_r2_n1() begin Chk(60113, 2, 'fPN+fTR+fFN', 'fname', 'fPN(60113,);fTR(60113,000);fFN(60113,.pdf,PNE Rdlc.pdf);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_both_tPR_r0_n0() begin Chk(60113, 0, 'fPN+fTR+tPR', '', 'fPN(60113,);fTR(60113,000);Tpre|#E'); end;
    [Test] procedure Cr_both_tPR_r2_n0() begin Chk(60113, 2, 'fPN+fTR+tPR', '', 'fPN(60113,);fTR(60113,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_both_tPR_r0_n1() begin Chk(60113, 0, 'fPN+fTR+tPR', 'fname', 'fPN(60113,);fTR(60113,000);Tpre|#E'); end;
    [Test] procedure Cr_both_tPR_r2_n1() begin Chk(60113, 2, 'fPN+fTR+tPR', 'fname', 'fPN(60113,);fTR(60113,000);Tpre;Tagr;Tagr;t.PRDY(60113,false#1;);Tpost|ok'); end;
    [Test] procedure Cr_both_fPR_r0_n0() begin Chk(60113, 0, 'fPN+fTR+fPR', '', 'fPN(60113,);fTR(60113,000);Tpre|#E'); end;
    [Test] procedure Cr_both_fPR_r2_n0() begin Chk(60113, 2, 'fPN+fTR+fPR', '', 'fPN(60113,);fTR(60113,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_both_fPR_r0_n1() begin Chk(60113, 0, 'fPN+fTR+fPR', 'fname', 'fPN(60113,);fTR(60113,000);Tpre|#E'); end;
    [Test] procedure Cr_both_fPR_r2_n1() begin Chk(60113, 2, 'fPN+fTR+fPR', 'fname', 'fPN(60113,);fTR(60113,000);Tpre;Tagr;Tagr;fPRDY(60113,false#1;);Tpost|ok'); end;
    [Test] procedure Cw_both_none_r0_n0() begin Chk(60114, 0, 'fPN+fTR', '', 'fPN(60114,);fTR(60114,000);Tpre|#E'); end;
    [Test] procedure Cw_both_none_r2_n0() begin Chk(60114, 2, 'fPN+fTR', '', 'fPN(60114,);fTR(60114,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cw_both_none_r0_n1() begin Chk(60114, 0, 'fPN+fTR', 'fname', 'fPN(60114,);fTR(60114,000);Tpre|#E'); end;
    [Test] procedure Cw_both_none_r2_n1() begin Chk(60114, 2, 'fPN+fTR', 'fname', 'fPN(60114,);fTR(60114,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cw_both_tFN_r0_n0() begin Chk(60114, 0, 'fPN+fTR+tFN', '', 'fPN(60114,);fTR(60114,000);t.FN(60114,PNE Word,.pdf,PNE Word.pdf,false);Tpre|#E'); end;
    [Test] procedure Cw_both_tFN_r2_n0() begin Chk(60114, 2, 'fPN+fTR+tFN', '', 'fPN(60114,);fTR(60114,000);t.FN(60114,PNE Word,.pdf,PNE Word.pdf,false);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cw_both_tFN_r0_n1() begin Chk(60114, 0, 'fPN+fTR+tFN', 'fname', 'fPN(60114,);fTR(60114,000);t.FN(60114,PNE Word,.pdf,PNE Word.pdf,false);Tpre|#E'); end;
    [Test] procedure Cw_both_tFN_r2_n1() begin Chk(60114, 2, 'fPN+fTR+tFN', 'fname', 'fPN(60114,);fTR(60114,000);t.FN(60114,PNE Word,.pdf,PNE Word.pdf,false);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cw_both_fFN_r0_n0() begin Chk(60114, 0, 'fPN+fTR+fFN', '', 'fPN(60114,);fTR(60114,000);fFN(60114,.pdf,PNE Word.pdf);Tpre|#E'); end;
    [Test] procedure Cw_both_fFN_r2_n0() begin Chk(60114, 2, 'fPN+fTR+fFN', '', 'fPN(60114,);fTR(60114,000);fFN(60114,.pdf,PNE Word.pdf);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cw_both_tPR_r0_n0() begin Chk(60114, 0, 'fPN+fTR+tPR', '', 'fPN(60114,);fTR(60114,000);Tpre|#E'); end;
    [Test] procedure Cw_both_tPR_r2_n0() begin Chk(60114, 2, 'fPN+fTR+tPR', '', 'fPN(60114,);fTR(60114,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cw_both_tPR_r0_n1() begin Chk(60114, 0, 'fPN+fTR+tPR', 'fname', 'fPN(60114,);fTR(60114,000);Tpre|#E'); end;
    [Test] procedure Cw_both_tPR_r2_n1() begin Chk(60114, 2, 'fPN+fTR+tPR', 'fname', 'fPN(60114,);fTR(60114,000);Tpre;Tagr;Tagr;t.PRDY(60114,false#3;);Tpost|ok'); end;
    [Test] procedure Cw_both_fPR_r2_n1() begin Chk(60114, 2, 'fPN+fTR+fPR', 'fname', 'fPN(60114,);fTR(60114,000);Tpre;Tagr;Tagr;fPRDY(60114,false#3;);Tpost|ok'); end;
    [Test] procedure Cr_fPN_none_r0_n0() begin Chk(60113, 0, 'fPN', '', 'fPN(60113,);Tpre|#E'); end;
    [Test] procedure Cr_fPN_none_r2_n0() begin Chk(60113, 2, 'fPN', '', 'fPN(60113,);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_fPN_none_r0_n1() begin Chk(60113, 0, 'fPN', 'fname', 'fPN(60113,);Tpre|#E'); end;
    [Test] procedure Cr_fPN_none_r2_n1() begin Chk(60113, 2, 'fPN', 'fname', 'fPN(60113,);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_fPN_tFN_r0_n0() begin Chk(60113, 0, 'fPN+tFN', '', 'fPN(60113,);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre|#E'); end;
    [Test] procedure Cr_fPN_tFN_r2_n0() begin Chk(60113, 2, 'fPN+tFN', '', 'fPN(60113,);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_fPN_tPR_r0_n0() begin Chk(60113, 0, 'fPN+tPR', '', 'fPN(60113,);Tpre|#E'); end;
    [Test] procedure Cr_fPN_tPR_r2_n0() begin Chk(60113, 2, 'fPN+tPR', '', 'fPN(60113,);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_fPN_tPR_r0_n1() begin Chk(60113, 0, 'fPN+tPR', 'fname', 'fPN(60113,);Tpre|#E'); end;
    [Test] procedure Cr_fPN_tPR_r2_n1() begin Chk(60113, 2, 'fPN+tPR', 'fname', 'fPN(60113,);Tpre;Tagr;Tagr;t.PRDY(60113,false#1;);Tpost|ok'); end;
    [Test] procedure Cr_fTR_none_r0_n0() begin Chk(60113, 0, 'fTR', '', 'fTR(60113,000);Tpre|#E'); end;
    [Test] procedure Cr_fTR_none_r2_n0() begin Chk(60113, 2, 'fTR', '', 'fTR(60113,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_fTR_tFN_r0_n0() begin Chk(60113, 0, 'fTR+tFN', '', 'fTR(60113,000);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre|#E'); end;
    [Test] procedure Cr_fTR_tFN_r2_n0() begin Chk(60113, 2, 'fTR+tFN', '', 'fTR(60113,000);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cr_fTR_tPR_r0_n0() begin Chk(60113, 0, 'fTR+tPR', '', 'fTR(60113,000);Tpre|#E'); end;
    [Test] procedure Cr_fTR_tPR_r2_n0() begin Chk(60113, 2, 'fTR+tPR', '', 'fTR(60113,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cm_both_none_r0_n0() begin ChkModal(60113, 0, 'fPN+fTR', '', 'fPN(60113,);fTR(60113,000);Tpre|#E'); end;
    [Test] procedure Cm_both_none_r2_n0() begin ChkModal(60113, 2, 'fPN+fTR', '', 'fPN(60113,);fTR(60113,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Cm_both_tFN_r0_n0() begin ChkModal(60113, 0, 'fPN+fTR+tFN', '', 'fPN(60113,);fTR(60113,000);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre|#E'); end;
    [Test] procedure Cm_both_tFN_r2_n0() begin ChkModal(60113, 2, 'fPN+fTR+tFN', '', 'fPN(60113,);fTR(60113,000);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tagr;Tpost|ok'); end;

    [Test] procedure Dbase_all() begin Chk(60113, 2, 'LP+LF', '', 'SUB(60113);SLC(60113,);HCL(60113,0);SBL(60113,0);fPN(60113,,);GPN(60113,);fTR(60113,000);GPT(60113,000);MS(60113,Lay);fSP;SP(0);fFN;FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf);Tpre;Tagr;Tagr;RDY(60113#0;);fDL;DL(60113#0;);Tpost|ok'); end;
    [Test] procedure Dbase_allname() begin Chk(60113, 2, 'LP+LF', 'lpname', 'SUB(60113);SLC(60113,);HCL(60113,0);SBL(60113,0);fPN(60113,,);GPN(60113,);fSP;SP(0);fTR(60113,000);GPT(60113,000);MS(60113,Lay);fFN;FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf);Tpre;Tagr;Tagr;RDY(60113#0;);fPRDY;PRDY(60113#1;);fDL;DL(60113#0;);Tpost|ok'); end;
    [Test] procedure Dbase_fwd() begin Chk(60113, 2, 'fPN+fTR', '', 'fPN(60113,);fTR(60113,000);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Dbase_fwd0() begin Chk(60113, 0, 'fPN+fTR', '', 'fPN(60113,);fTR(60113,000);Tpre|#E'); end;
    [Test] procedure Dbase_fwdFN() begin Chk(60113, 2, 'fPN+fTR+tFN', '', 'fPN(60113,);fTR(60113,000);t.FN(60113,PNE Rdlc,.pdf,PNE Rdlc.pdf,false);Tpre;Tagr;Tagr;Tpost|ok'); end;
    [Test] procedure Dcol_all() begin Chk(60117, 2, 'LP+LF', '', 'SUB(60117);SLC(60117,);HCL(60117,0);SBL(60117,0);fPN(60117,,);GPN(60117,);fTR(60117,000);GPT(60117,000);MS(60117,Lay);fSP;SP(0);fFN;FN(60117,PNE ExtC,.pdf,PNE ExtC.pdf);RDY(60117#0;);fDL;DL(60117#0;)|ok'); end;
    [Test] procedure Dcol_allname() begin Chk(60117, 2, 'LP+LF', 'lpname', 'SUB(60117);SLC(60117,);HCL(60117,0);SBL(60117,0);fPN(60117,,);GPN(60117,);fSP;SP(0);fTR(60117,000);GPT(60117,000);MS(60117,Lay);fFN;FN(60117,PNE ExtC,.pdf,PNE ExtC.pdf);RDY(60117#0;);fPRDY;PRDY(60117#1;);fDL;DL(60117#0;)|ok'); end;
    [Test] procedure Dcol_fwd() begin Chk(60117, 2, 'fPN+fTR', '', 'fPN(60117,);fTR(60117,000)|ok'); end;
    [Test] procedure Dcol_fwd0() begin Chk(60117, 0, 'fPN+fTR', '', 'fPN(60117,);fTR(60117,000)|#E'); end;
    [Test] procedure Dcol_fwdFN() begin Chk(60117, 2, 'fPN+fTR+tFN', '', 'fPN(60117,);fTR(60117,000);t.FN(60117,PNE ExtC,.pdf,PNE ExtC.pdf,false)|ok'); end;
    [Test] procedure DR_all() begin Chk(60115, 2, 'LP+LF', '', 'SUB(60115);SLC(60115,);HCL(60115,0);SBL(60115,0);fPN(60115,,);GPN(60115,);fTR(60115,000);GPT(60115,000);MS(60115,Lay);fSP;SP(0);fFN;FN(60115,PNE ExtR,.pdf,PNE ExtR.pdf);RDY(60115#0;);fDL;DL(60115#0;)|ok'); end;
    [Test] procedure DR_allname() begin Chk(60115, 2, 'LP+LF', 'lpname', 'SUB(60115);SLC(60115,);HCL(60115,0);SBL(60115,0);fPN(60115,,);GPN(60115,);fSP;SP(0);fTR(60115,000);GPT(60115,000);MS(60115,Lay);fFN;FN(60115,PNE ExtR,.pdf,PNE ExtR.pdf);RDY(60115#0;);fPRDY;PRDY(60115#1;);fDL;DL(60115#0;)|ok'); end;
    [Test] procedure DR_fwd() begin Chk(60115, 2, 'fPN+fTR', '', 'fPN(60115,);fTR(60115,000)|ok'); end;
    [Test] procedure DR_fwd0() begin Chk(60115, 0, 'fPN+fTR', '', 'fPN(60115,);fTR(60115,000)|#E'); end;
    [Test] procedure DR_fwdFN() begin Chk(60115, 2, 'fPN+fTR+tFN', '', 'fPN(60115,);fTR(60115,000);t.FN(60115,PNE ExtR,.pdf,PNE ExtR.pdf,false)|ok'); end;
    [Test] procedure DRsel_all() begin Chk(60115, 2, 'LP+LF', 'sel=XWord', 'SUB(60115);SLC(60115,);HCL(60115,0);SBL(60115,0);fPN(60115,,);GPN(60115,);fTR(60115,000);GPT(60115,000);MS(60115,XWord);fSP;SP(0);fFN;FN(60115,PNE ExtR,.pdf,PNE ExtR.pdf);INT(60115);INT(60115);RDY(60115#8;);fDL;DL(60115#8;)|ok'); end;
    [Test] procedure DRsel_allname() begin Chk(60115, 2, 'LP+LF', 'sel=XWord,lpname', 'SUB(60115);SLC(60115,);HCL(60115,0);SBL(60115,0);fPN(60115,,);GPN(60115,);fSP;SP(0);fTR(60115,000);GPT(60115,000);MS(60115,XWord);fFN;FN(60115,PNE ExtR,.pdf,PNE ExtR.pdf);INT(60115);INT(60115);RDY(60115#8;);fPRDY;PRDY(60115#9;);fDL;DL(60115#8;)|ok'); end;
    [Test] procedure DRsel_fwd() begin Chk(60115, 2, 'fPN+fTR', 'sel=XWord', 'fPN(60115,);fTR(60115,000)|ok'); end;
    [Test] procedure DRsel_fwd0() begin Chk(60115, 0, 'fPN+fTR', 'sel=XWord', 'fPN(60115,);fTR(60115,000)|#E'); end;
    [Test] procedure DRsel_fwdFN() begin Chk(60115, 2, 'fPN+fTR+tFN', 'sel=XWord', 'fPN(60115,);fTR(60115,000);t.FN(60115,PNE ExtR,.pdf,PNE ExtR.pdf,false)|ok'); end;
    [Test] procedure DW_all() begin Chk(60116, 2, 'LP+LF', '', 'SUB(60116);SLC(60116,);HCL(60116,0);SBL(60116,0);fPN(60116,,);GPN(60116,);fTR(60116,000);GPT(60116,000);MS(60116,Lay);fSP;SP(0);fFN;FN(60116,PNE ExtW,.pdf,PNE ExtW.pdf);INT(60116);INT(60116);RDY(60116#2;);fDL;DL(60116#2;)|ok'); end;
    [Test] procedure DW_allname() begin Chk(60116, 2, 'LP+LF', 'lpname', 'SUB(60116);SLC(60116,);HCL(60116,0);SBL(60116,0);fPN(60116,,);GPN(60116,);fSP;SP(0);fTR(60116,000);GPT(60116,000);MS(60116,Lay);fFN;FN(60116,PNE ExtW,.pdf,PNE ExtW.pdf);INT(60116);INT(60116);RDY(60116#2;);fPRDY;PRDY(60116#3;);fDL;DL(60116#2;)|ok'); end;
    [Test] procedure DW_fwd() begin Chk(60116, 2, 'fPN+fTR', '', 'fPN(60116,);fTR(60116,000)|ok'); end;
    [Test] procedure DW_fwd0() begin Chk(60116, 0, 'fPN+fTR', '', 'fPN(60116,);fTR(60116,000)|#E'); end;
    [Test] procedure DW_fwdFN() begin Chk(60116, 2, 'fPN+fTR+tFN', '', 'fPN(60116,);fTR(60116,000);t.FN(60116,PNE ExtW,.pdf,PNE ExtW.pdf,false)|ok'); end;
    [Test] procedure DWsel_all() begin Chk(60116, 2, 'LP+LF', 'sel=XRdlc', 'SUB(60116);SLC(60116,);HCL(60116,0);SBL(60116,0);fPN(60116,,);GPN(60116,);fTR(60116,000);GPT(60116,000);MS(60116,XRdlc);fSP;SP(0);fFN;FN(60116,PNE ExtW,.pdf,PNE ExtW.pdf);RDY(60116#10;);fDL;DL(60116#10;)|ok'); end;
    [Test] procedure DWsel_allname() begin Chk(60116, 2, 'LP+LF', 'sel=XRdlc,lpname', 'SUB(60116);SLC(60116,);HCL(60116,0);SBL(60116,0);fPN(60116,,);GPN(60116,);fSP;SP(0);fTR(60116,000);GPT(60116,000);MS(60116,XRdlc);fFN;FN(60116,PNE ExtW,.pdf,PNE ExtW.pdf);RDY(60116#10;);fPRDY;PRDY(60116#11;);fDL;DL(60116#10;)|ok'); end;
    [Test] procedure DWsel_fwd() begin Chk(60116, 2, 'fPN+fTR', 'sel=XRdlc', 'fPN(60116,);fTR(60116,000)|ok'); end;
    [Test] procedure DWsel_fwd0() begin Chk(60116, 0, 'fPN+fTR', 'sel=XRdlc', 'fPN(60116,);fTR(60116,000)|#E'); end;
    [Test] procedure DWsel_fwdFN() begin Chk(60116, 2, 'fPN+fTR+tFN', 'sel=XRdlc', 'fPN(60116,);fTR(60116,000);t.FN(60116,PNE ExtW,.pdf,PNE ExtW.pdf,false)|ok'); end;

    local procedure Chk(ReportNo: Integer; Rows: Integer; BindList: Text; Flags: Text; Expected: Text)
    begin
        Assert.AreEqual(Expand(Expected), Run(ReportNo, 1, Rows, BindList, Flags), 'calls and result');
    end;

    local procedure ChkModal(ReportNo: Integer; Rows: Integer; BindList: Text; Flags: Text; Expected: Text)
    begin
        Assert.AreEqual(Expand(Expected), Run(ReportNo, 2, Rows, BindList, Flags), 'calls and result');
    end;

    local procedure Run(ReportNo: Integer; Route: Integer; Rows: Integer; BindList: Text; Flags: Text) Got: Text
    var
        Row: Record "PNE Row";
        Sel: Record "Tenant Report Layout Selection";
        L: Codeunit "PNE Log";
        B: Codeunit "PNE Binds";
        App: ModuleInfo;
        Res: Text;
        I: Integer;
    begin
        B.UnbindAll();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.No := I;
            Row.Insert();
        end;
        Sel.SetRange("Report ID", 60113, 60117);
        Sel.DeleteAll();
        L.Setup(ReportNo, Route, Flags);
        if L.Value('sel=') <> '' then begin
            NavApp.GetCurrentModuleInfo(App);
            Sel.Init();
            Sel."Report ID" := ReportNo;
            Sel."Company Name" := CopyStr(CompanyName(), 1, 30);
            Sel."Layout Name" := CopyStr(L.Value('sel='), 1, 250);
            Sel."App ID" := App.Id();
            Sel.Insert();
        end;
        Commit();
        B.BindList(BindList);
        if Codeunit.Run(Codeunit::"PNE Runner") then
            Res := 'ok'
        else
            Res := 'ERR ' + CopyStr(GetLastErrorText(), 1, 200);
        B.UnbindAll();
        Got := L.Take() + '|' + Res;
        L.Setup(0, 0, '');
        Row.DeleteAll();
        Sel.DeleteAll();
        Commit();
    end;

    local procedure Expand(S: Text): Text
    var
        P: Integer;
    begin
        S := S.Replace('#0;', Document('Rdlc', 'Lay'));
        S := S.Replace('#1;', Printed(13, '"PROBE PRINTER"', 'Rdlc', 'Lay'));
        S := S.Replace('#2;', Document('Word', 'Lay'));
        S := S.Replace('#3;', Printed(13, '"PROBE PRINTER"', 'Word', 'Lay'));
        S := S.Replace('#4;', Printed(250, '"' + PadStr('', 29, 'x'), 'Rdlc', 'Lay'));
        S := S.Replace('#5;', Printed(251, '"' + PadStr('', 29, 'x'), 'Rdlc', 'Lay'));
        S := S.Replace('#6;', Printed(300, '"' + PadStr('', 29, 'x'), 'Rdlc', 'Lay'));
        S := S.Replace('#7;', Printed(100, '"' + PadStr('', 29, 'x'), 'Rdlc', 'Lay'));
        S := S.Replace('#8;', Document('Word', 'XWord'));
        S := S.Replace('#9;', Printed(13, '"PROBE PRINTER"', 'Word', 'XWord'));
        S := S.Replace('#10;', Document('Rdlc', 'XRdlc'));
        S := S.Replace('#11;', Printed(13, '"PROBE PRINTER"', 'Rdlc', 'XRdlc'));
        S := S.Replace('#E', 'ERR The report couldn’t be generated, because it was empty. Adjust your filters and try again.');
        P := S.IndexOf('#L');
        if P > 0 then
            S := CopyStr(S, 1, P - 1) + TooLong(CopyStr(S, P + 2));
        exit(S);
    end;

    // The logged part of the payload of a document event: the first 30 characters of each JSON value.
    local procedure Document(Model: Text; LayoutName: Text): Text
    begin
        exit('{printernamelen=0,printername="",layoutmodel="' + Model + '",layoutname="' + LayoutName +
            '",layoutmimetype="Application/ReportLayout/' + Model + ',layoutapplicationid="a1b2c3d4-e5f6-7890-abcd-ef123,}');
    end;

    // The same for the payload of a print-ready event: blank mime type and application id.
    local procedure Printed(Length: Integer; PrinterJson: Text; Model: Text; LayoutName: Text): Text
    begin
        exit('{printernamelen=' + Format(Length) + ',printername=' + PrinterJson + ',layoutmodel="' + Model + '",layoutname="' +
            LayoutName + '",layoutmimetype="",layoutapplicationid="00000000-0000-0000-0000-00000,}');
    end;

    local procedure ToInteger(Digits: Text) Result: Integer
    begin
        Evaluate(Result, Digits);
    end;

    local procedure TooLong(LengthAndMax: Text): Text
    var
        Parts: List of [Text];
    begin
        Parts := LengthAndMax.Split(',');
        exit('ERR ' + CopyStr('The length of the string is ' + Parts.Get(1) + ', but it must be less than or equal to ' +
            Parts.Get(2) + ' characters. Value: ' + PadStr('', 251, 'x').Substring(1, ToInteger(Parts.Get(1))), 1, 200));
    end;
}
