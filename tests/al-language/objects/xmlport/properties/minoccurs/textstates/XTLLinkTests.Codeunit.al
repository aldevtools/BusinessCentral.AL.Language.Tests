// CLAIM: the link of a table element with LinkTable and LinkFields in an export is the filter on its link field in FilterGroup 4. Each pass sets
// it before OnPreXmlItem from the record of the LinkTable, and it replaces a filter that stood there. A field of that record changed in
// OnPreXmlItem does not change the rows; a filter on the link field in FilterGroup 0 counts beside the link; one in FilterGroup 4 replaces it;
// clearing FilterGroup 4 or Reset frees the rows. After the export the link stays on the record, and the next export replaces it. The same
// holds with a text element or another table element between the element and its LinkTable.
// Each cell is "<exports, joined by //>~<log>". The log holds "h<Id>" for a parent record, "n<Count>" at the start of OnPreXmlItem, "p<Count>" after
// the change there, the Id of each record OnAfterGetRecord saw with "g<Count>" after a change, and "held <Id> n<Count>" after the export. A cell
// is named after the view given with SetTableView (V...), the change made in the trigger as "XTL State".Act spells it, and the mode (M1 one line per
// parent, M2 two exports, T the filter texts of each filter group).
codeunit 61805 "LT XTL Link Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure VariableTextNested_PreItemPass1()
    begin
        Cell('HREF', 'VN', 'P1', 'HREF', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('HREF30', 'VN', 'P1', 'HREF30', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('HREF0', 'VN', 'P1', 'HREF0', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'VN', 'P1', 'G4P10', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4CLR', 'VN', 'P1', 'G4CLR', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 n3 p7 110 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4ID', 'VN', 'P1', 'G4ID', '', '', '10,120!130#!20,210!220#!30,310!320#~h10 n3 p2 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_PreItemPass1()
    begin
        Cell('HREF', 'XN', 'P1', 'HREF', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('HREF30', 'XN', 'P1', 'HREF30', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('HREF0', 'XN', 'P1', 'HREF0', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'XN', 'P1', 'G4P10', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4CLR', 'XN', 'P1', 'G4CLR', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 p7 110 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4ID', 'XN', 'P1', 'G4ID', '', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 p2 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTextBetween_PreItemPass1()
    begin
        Cell('HREF', 'VT', 'P1', 'HREF', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'VT', 'P1', 'G4P10', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4CLR', 'VT', 'P1', 'G4CLR', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 n3 p7 110 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('KEY', 'VT', 'P1', 'KEY', '', '', '10,120!130!110#!20,210!220#!30,310!320#~h10 n3 p3 120 130 110 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID', 'VT', 'P1', 'FID', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FG2', 'VT', 'P1', 'FG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('GROUP', 'VT', 'P1', 'GROUP', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('P10', 'VT', 'P1', 'P10', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('CLR', 'VT', 'P1', 'CLR', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('RESET', 'VT', 'P1', 'RESET', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 n3 p7 110 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('MARK', 'VT', 'P1', 'MARK', '', '', '10,#!20,210!220#!30,310!320#~h10 n3 p0 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID_MT', 'VT', 'P1', 'FID', '', 'T', '10,110!120!130#!20,210!220#!30,310!320#~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 p3 110 120 130 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 220 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 320 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextBetween_PreItemPass1()
    begin
        Cell('HREF', 'XT', 'P1', 'HREF', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'XT', 'P1', 'G4P10', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4CLR', 'XT', 'P1', 'G4CLR', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />      <L L0="210" />      <L L0="220" />      <L L0="310" />      <L L0="320" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p7 110 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('KEY', 'XT', 'P1', 'KEY', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="120" />      <L L0="130" />      <L L0="110" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p3 120 130 110 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID', 'XT', 'P1', 'FID', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FG2', 'XT', 'P1', 'FG2', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('GROUP', 'XT', 'P1', 'GROUP', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('P10', 'XT', 'P1', 'P10', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('CLR', 'XT', 'P1', 'CLR', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('RESET', 'XT', 'P1', 'RESET', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />      <L L0="210" />      <L L0="220" />      <L L0="310" />      <L L0="320" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p7 110 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('MARK', 'XT', 'P1', 'MARK', '', '', '<Root>  <H H0="10">    <Lines />  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 p0 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID_MT', 'XT', 'P1', 'FID', '', 'T', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 p3 110 120 130 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 220 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 320 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTwoUp_PreItemPass1()
    begin
        Cell('HREF', 'XU', 'P1', 'HREF', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p3 110 120 130 n2 210 220 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'XU', 'P1', 'G4P10', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4CLR', 'XU', 'P1', 'G4CLR', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />      <L L0="210" />      <L L0="220" />      <L L0="310" />      <L L0="320" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p7 110 120 130 210 220 310 320 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('KEY', 'XU', 'P1', 'KEY', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="120" />      <L L0="130" />      <L L0="110" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p3 120 130 110 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID', 'XU', 'P1', 'FID', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FG2', 'XU', 'P1', 'FG2', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('GROUP', 'XU', 'P1', 'GROUP', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('P10', 'XU', 'P1', 'P10', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('CLR', 'XU', 'P1', 'CLR', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('RESET', 'XU', 'P1', 'RESET', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />      <L L0="210" />      <L L0="220" />      <L L0="310" />      <L L0="320" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p7 110 120 130 210 220 310 320 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('MARK', 'XU', 'P1', 'MARK', '', '', '<Root>  <H H0="10">    <M M0="1010" />    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 p0 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID_MT', 'XU', 'P1', 'FID', '', 'T', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 p3 110 120 130 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 120 130 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 220 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 320 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextNested_PreItemPass2()
    begin
        Cell('HREF', 'VN', 'P2', 'HREF', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 p2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'VN', 'P2', 'G4P10', '', '', '10,110!120!130#!20,110!120!130#!30,310!320#~h10 n3 110 120 130 h20 n2 p3 110 120 130 h30 n2 310 320 | held 320 n2 ');
        Cell('G4CLR', 'VN', 'P2', 'G4CLR', '', '', '10,110!120!130#!20,110!120!130!210!220!310!320#!30,310!320#~h10 n3 110 120 130 h20 n2 p7 110 120 130 210 220 310 320 h30 n2 310 320 | held 320 n2 ');
        Cell('G4ID', 'VN', 'P2', 'G4ID', '', '', '10,110!120!130#!20,210#!30,310!320#~h10 n3 110 120 130 h20 n2 p1 210 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_PreItemPass2()
    begin
        Cell('HREF', 'XN', 'P2', 'HREF', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 120 130 h20 n2 p2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'XN', 'P2', 'G4P10', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 120 130 h20 n2 p3 110 120 130 h30 n2 310 320 | held 320 n2 ');
        Cell('G4CLR', 'XN', 'P2', 'G4CLR', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 120 130 h20 n2 p7 110 120 130 210 220 310 320 h30 n2 310 320 | held 320 n2 ');
        Cell('G4ID', 'XN', 'P2', 'G4ID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 120 130 h20 n2 p1 210 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTextBetween_PreItemPass2()
    begin
        Cell('HREF', 'VT', 'P2', 'HREF', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 p2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextBetween_PreItemPass2()
    begin
        Cell('HREF', 'XT', 'P2', 'HREF', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n2 p2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTwoUp_PreItemPass2()
    begin
        Cell('HREF', 'XU', 'P2', 'HREF', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextNested_FirstRecord()
    begin
        Cell('HREF', 'VN', 'G1', 'HREF', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('CLR', 'VN', 'G1', 'CLR', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4CLR', 'VN', 'G1', 'G4CLR', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 n3 110 g7 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('P10', 'VN', 'G1', 'P10', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('RESET', 'VN', 'G1', 'RESET', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 n3 110 g7 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'VN', 'G1', 'G4P10', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_FirstRecord()
    begin
        Cell('HREF', 'XN', 'G1', 'HREF', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('CLR', 'XN', 'G1', 'CLR', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('P10', 'XN', 'G1', 'P10', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'XN', 'G1', 'G4P10', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTextBetween_FirstRecord()
    begin
        Cell('HREF', 'VT', 'G1', 'HREF', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('CLR', 'VT', 'G1', 'CLR', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4CLR', 'VT', 'G1', 'G4CLR', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 n3 110 g7 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('P10', 'VT', 'G1', 'P10', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('RESET', 'VT', 'G1', 'RESET', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 n3 110 g7 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'VT', 'G1', 'G4P10', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextBetween_FirstRecord()
    begin
        Cell('HREF', 'XT', 'G1', 'HREF', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('CLR', 'XT', 'G1', 'CLR', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('P10', 'XT', 'G1', 'P10', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'XT', 'G1', 'G4P10', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 g3 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTwoUp_FirstRecord()
    begin
        Cell('HREF', 'XU', 'G1', 'HREF', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 g3 120 130 n2 210 220 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('CLR', 'XU', 'G1', 'CLR', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 g3 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('P10', 'XU', 'G1', 'P10', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 g3 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('G4P10', 'XU', 'G1', 'G4P10', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 g3 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextKeyLinked_PreItemPass1()
    begin
        Cell('HID', 'VI', 'P1', 'HID', '', '', '10,110!120!130#!30,310!320#~h10 n3 p3 110 120 130 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextNested_PreItemEveryPass()
    begin
        Cell('HREF', 'VN', 'PA', 'HREF', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 p3 110 120 130 h20 n2 p2 210 220 h30 n2 p2 310 320 | held 320 n2 ');
        Cell('G4P10', 'VN', 'PA', 'G4P10', '', '', '10,110!120!130#!20,110!120!130#!30,110!120!130#~h10 n3 p3 110 120 130 h20 n2 p3 110 120 130 h30 n2 p3 110 120 130 | held 130 n3 ');
        Cell('G4CLR', 'VN', 'PA', 'G4CLR', '', '', '10,110!120!130!210!220!310!320#!20,110!120!130!210!220!310!320#!30,110!120!130!210!220!310!320#~h10 n3 p7 110 120 130 210 220 310 320 h20 n2 p7 110 120 130 210 220 310 320 h30 n2 p7 110 120 130 210 220 310 320 | held 320 n7 ');
        Cell('G4ID', 'VN', 'PA', 'G4ID', '', '', '10,120!130#!20,210#!30,310!320#~h10 n3 p2 120 130 h20 n2 p1 210 h30 n2 p2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_PreItemEveryPass()
    begin
        Cell('HREF', 'XN', 'PA', 'HREF', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 p3 110 120 130 h20 n2 p2 210 220 h30 n2 p2 310 320 | held 320 n2 ');
        Cell('G4P10', 'XN', 'PA', 'G4P10', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="30">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H></Root>~h10 n3 p3 110 120 130 h20 n2 p3 110 120 130 h30 n2 p3 110 120 130 | held 130 n3 ');
        Cell('G4CLR', 'XN', 'PA', 'G4CLR', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="30">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 p7 110 120 130 210 220 310 320 h20 n2 p7 110 120 130 210 220 310 320 h30 n2 p7 110 120 130 210 220 310 320 | held 320 n7 ');
        Cell('G4ID', 'XN', 'PA', 'G4ID', '', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 p2 120 130 h20 n2 p1 210 h30 n2 p2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextNested_NoTrigger()
    begin
        Cell('VG4P10', 'VN', '', '', 'G4P10', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('VG4P1020', 'VN', '', '', 'G4P1020', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('VG4ID', 'VN', '', '', 'G4ID', '', '10,120!130#!20,210#!30,310!320#~h10 n2 120 130 h20 n1 210 h30 n2 310 320 | held 320 n2 ');
        Cell('VP10', 'VN', '', '', 'P10', '', '10,110!120!130#!20,#!30,#~h10 n3 110 120 130 h20 n0 h30 n0 | held 130 n0 ');
        Cell('VP1020', 'VN', '', '', 'P1020', '', '10,110!120!130#!20,210!220#!30,#~h10 n3 110 120 130 h20 n2 210 220 h30 n0 | held 220 n0 ');
        Cell('M2', 'VN', '', '', '', '2', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('M21', 'VN', '', '', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('NONE', 'VN', '', '', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_NoTrigger()
    begin
        Cell('VG4P10', 'XN', '', '', 'G4P10', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('VG4P1020', 'XN', '', '', 'G4P1020', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('VG4ID', 'XN', '', '', 'G4ID', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n2 120 130 h20 n1 210 h30 n2 310 320 | held 320 n2 ');
        Cell('VP10', 'XN', '', '', 'P10', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 n3 110 120 130 h20 n0 h30 n0 | held 130 n0 ');
        Cell('VP1020', 'XN', '', '', 'P1020', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30" /></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n0 | held 220 n0 ');
        Cell('M2', 'XN', '', '', '', '2', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('M21', 'XN', '', '', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('NONE', 'XN', '', '', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTextBetween_NoTrigger()
    begin
        Cell('VG4P10', 'VT', '', '', 'G4P10', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('VG4P1020', 'VT', '', '', 'G4P1020', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('VG4ID', 'VT', '', '', 'G4ID', '', '10,120!130#!20,210#!30,310!320#~h10 n2 120 130 h20 n1 210 h30 n2 310 320 | held 320 n2 ');
        Cell('VP10', 'VT', '', '', 'P10', '', '10,110!120!130#!20,#!30,#~h10 n3 110 120 130 h20 n0 h30 n0 | held 130 n0 ');
        Cell('VP1020', 'VT', '', '', 'P1020', '', '10,110!120!130#!20,210!220#!30,#~h10 n3 110 120 130 h20 n2 210 220 h30 n0 | held 220 n0 ');
        Cell('VKEY', 'VT', '', '', 'KEY', '', '10,120!130!110#!20,220!210#!30,320!310#~h10 n3 120 130 110 h20 n2 220 210 h30 n2 320 310 | held 310 n2 ');
        Cell('VFID', 'VT', '', '', 'FID', '', '10,110!120!130#!20,210#!30,320#~h10 n3 110 120 130 h20 n1 210 h30 n1 320 | held 320 n1 ');
        Cell('VFG2', 'VT', '', '', 'FG2', '', '10,110!120!130#!20,210#!30,320#~h10 n3 110 120 130 h20 n1 210 h30 n1 320 | held 320 n1 ');
        Cell('MT', 'VT', '', '', '', 'T', '10,110!120!130#!20,210!220#!30,310!320#~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 120 130 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 220 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 320 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Cell('VP10_MT', 'VT', '', '', 'P10', 'T', '10,110!120!130#!20,#!30,#~h10 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 10 } n3 110 120 130 h20 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 20 } n0 h30 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 30 } n0 | held 130 n0 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 30 } ');
        Cell('NONE', 'VT', '', '', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('M2', 'VT', '', '', '', '2', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextBetween_NoTrigger()
    begin
        Cell('VG4P10', 'XT', '', '', 'G4P10', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('VG4P1020', 'XT', '', '', 'G4P1020', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('VG4ID', 'XT', '', '', 'G4ID', '', '<Root>  <H H0="10">    <Lines>      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n2 120 130 h20 n1 210 h30 n2 310 320 | held 320 n2 ');
        Cell('VP10', 'XT', '', '', 'P10', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines />  </H>  <H H0="30">    <Lines />  </H></Root>~h10 n3 110 120 130 h20 n0 h30 n0 | held 130 n0 ');
        Cell('VP1020', 'XT', '', '', 'P1020', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines />  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n0 | held 220 n0 ');
        Cell('VKEY', 'XT', '', '', 'KEY', '', '<Root>  <H H0="10">    <Lines>      <L L0="120" />      <L L0="130" />      <L L0="110" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="220" />      <L L0="210" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="320" />      <L L0="310" />    </Lines>  </H></Root>~h10 n3 120 130 110 h20 n2 220 210 h30 n2 320 310 | held 310 n2 ');
        Cell('VFID', 'XT', '', '', 'FID', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n1 210 h30 n1 320 | held 320 n1 ');
        Cell('VFG2', 'XT', '', '', 'FG2', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n1 210 h30 n1 320 | held 320 n1 ');
        Cell('MT', 'XT', '', '', '', 'T', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 120 130 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 220 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 320 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Cell('VP10_MT', 'XT', '', '', 'P10', 'T', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines />  </H>  <H H0="30">    <Lines />  </H></Root>~h10 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 10 } n3 110 120 130 h20 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 20 } n0 h30 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 30 } n0 | held 130 n0 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 30 } ');
        Cell('NONE', 'XT', '', '', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('M2', 'XT', '', '', '', '2', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>//<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTwoUp_NoTrigger()
    begin
        Cell('VG4P10', 'XU', '', '', 'G4P10', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('VG4P1020', 'XU', '', '', 'G4P1020', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('VG4ID', 'XU', '', '', 'G4ID', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n2 120 130 n2 120 130 h20 n1 210 h30 n2 310 320 | held 320 n2 ');
        Cell('VP10', 'XU', '', '', 'P10', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010" />  </H>  <H H0="30">    <M M0="3010" />  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n0 h30 n0 | held 130 n0 ');
        Cell('VP1020', 'XU', '', '', 'P1020', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010" />  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n0 | held 220 n0 ');
        Cell('VKEY', 'XU', '', '', 'KEY', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="120" />      <L L0="130" />      <L L0="110" />    </M>    <M M0="1020">      <L L0="120" />      <L L0="130" />      <L L0="110" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="220" />      <L L0="210" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="320" />      <L L0="310" />    </M>  </H></Root>~h10 n3 120 130 110 n3 120 130 110 h20 n2 220 210 h30 n2 320 310 | held 310 n2 ');
        Cell('VFID', 'XU', '', '', 'FID', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n1 210 h30 n1 320 | held 320 n1 ');
        Cell('VFG2', 'XU', '', '', 'FG2', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n1 210 h30 n1 320 | held 320 n1 ');
        Cell('MT', 'XU', '', '', '', 'T', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 120 130 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 120 130 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 220 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 320 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Cell('VP10_MT', 'XU', '', '', 'P10', 'T', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010" />  </H>  <H H0="30">    <M M0="3010" />  </H></Root>~h10 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 10 } n3 110 120 130 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 10 } n3 110 120 130 h20 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 20 } n0 h30 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 30 } n0 | held 130 n0 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 30 } ');
        Cell('NONE', 'XU', '', '', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('M2', 'XU', '', '', '', '2', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>//<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextNested_PreXmlPort()
    begin
        Cell('G4P10', 'VN', 'I', 'G4P10', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_PreXmlPort()
    begin
        Cell('G4P10', 'XN', 'I', 'G4P10', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextNested_EveryRecord()
    begin
        Cell('CLR', 'VN', 'GA', 'CLR', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 g3 120 g3 130 g3 h20 n2 210 g2 220 g2 h30 n2 310 g2 320 g2 | held 320 n2 ');
        Cell('G4CLR', 'VN', 'GA', 'G4CLR', '', '', '10,110!120!130!210!220!310!320#!20,210!220!310!320#!30,310!320#~h10 n3 110 g7 120 g7 130 g7 210 g7 220 g7 310 g7 320 g7 h20 n2 210 g7 220 g7 310 g7 320 g7 h30 n2 310 g7 320 g7 | held 320 n7 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_EveryRecord()
    begin
        Cell('CLR', 'XN', 'GA', 'CLR', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 g3 120 g3 130 g3 h20 n2 210 g2 220 g2 h30 n2 310 g2 320 g2 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextOnceZero_NoTrigger()
    begin
        Cell('M2', 'VO', '', '', '', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('VFID99_M2', 'VO', '', '', 'FID99', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('M21', 'VO', '', '', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('VFID99_M21', 'VO', '', '', 'FID99', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('M2T', 'VO', '', '', '', '2T', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextOnce_NoTrigger()
    begin
        Cell('M2', 'VD', '', '', '', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('VFID99_M2', 'VD', '', '', 'FID99', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('M21', 'VD', '', '', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('VFID99_M21', 'VD', '', '', 'FID99', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('M2T', 'VD', '', '', '', '2T', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextOnceZero_LastParentFirstExport()
    begin
        Cell('FID99_M2', 'VO', 'Z', 'FID99', '', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('CLR_M2', 'VO', 'Z', 'CLR', '', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('G4CLR_M2', 'VO', 'Z', 'G4CLR', '', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 g7 | held 320 n7 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('FG2_M2', 'VO', 'Z', 'FG2', '', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 g1 | held 320 n1 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('KEY_M2', 'VO', 'Z', 'KEY', '', '2', '10,110#!20,210#!30,310#//10,120#!20,220#!30,320#~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 310 n2 h10 n3 120 h20 n2 220 h30 n2 320 | held 310 n2 ');
        Cell('VFID99_FID99_M2', 'VO', 'Z', 'FID99', 'FID99', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('FID99_M21', 'VO', 'Z', 'FID99', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('CLR_M21', 'VO', 'Z', 'CLR', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('G4CLR_M21', 'VO', 'Z', 'G4CLR', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g3 | held 310 n3 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('FG2_M21', 'VO', 'Z', 'FG2', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g0 | held 310 n0 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('KEY_M21', 'VO', 'Z', 'KEY', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('VFID99_FID99_M21', 'VO', 'Z', 'FID99', 'FID99', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('FID99_M2T', 'VO', 'Z', 'FID99', '', '2T', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 g2 | held 320 n2 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } h10 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextOnce_LastParentFirstExport()
    begin
        Cell('FID99_M2', 'VD', 'Z', 'FID99', '', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('CLR_M2', 'VD', 'Z', 'CLR', '', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('G4CLR_M2', 'VD', 'Z', 'G4CLR', '', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 g7 | held 320 n7 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('FG2_M2', 'VD', 'Z', 'FG2', '', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 g1 | held 320 n1 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('KEY_M2', 'VD', 'Z', 'KEY', '', '2', '10,110#!20,210#!30,310#//10,120#!20,220#!30,320#~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 310 n2 h10 n3 120 h20 n2 220 h30 n2 320 | held 310 n2 ');
        Cell('VFID99_FID99_M2', 'VD', 'Z', 'FID99', 'FID99', '2', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Cell('FID99_M21', 'VD', 'Z', 'FID99', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('CLR_M21', 'VD', 'Z', 'CLR', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('G4CLR_M21', 'VD', 'Z', 'G4CLR', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g3 | held 310 n3 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('FG2_M21', 'VD', 'Z', 'FG2', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g0 | held 310 n0 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('KEY_M21', 'VD', 'Z', 'KEY', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('VFID99_FID99_M21', 'VD', 'Z', 'FID99', 'FID99', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('FID99_M2T', 'VD', 'Z', 'FID99', '', '2T', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 g2 | held 320 n2 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } h10 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextNested_LastParentFirstExport()
    begin
        Cell('FID99_M2', 'VN', 'Z', 'FID99', '', '2', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 g2 320 | held 320 n2 h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID99_M21', 'VN', 'Z', 'FID99', '', '21', '10,110#!20,210#!30,310#//10,110#!20,210#!30,310#~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_LastParentFirstExport()
    begin
        Cell('FID99_M2', 'XN', 'Z', 'FID99', '', '2', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 g2 320 | held 320 n2 h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID99_M21', 'XN', 'Z', 'FID99', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_NoTrigger()
    begin
        Cell('M21', 'XO', '', '', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('VFID99_M21', 'XO', '', '', 'FID99', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_NoTrigger()
    begin
        Cell('M21', 'XD', '', '', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('VFID99_M21', 'XD', '', '', 'FID99', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_LastParentFirstExport()
    begin
        Cell('FID99_M21', 'XO', 'Z', 'FID99', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('CLR_M21', 'XO', 'Z', 'CLR', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('G4CLR_M21', 'XO', 'Z', 'G4CLR', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g3 | held 310 n3 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('FG2_M21', 'XO', 'Z', 'FG2', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g0 | held 310 n0 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('KEY_M21', 'XO', 'Z', 'KEY', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('VFID99_FID99_M21', 'XO', 'Z', 'FID99', 'FID99', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_LastParentFirstExport()
    begin
        Cell('FID99_M21', 'XD', 'Z', 'FID99', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('CLR_M21', 'XD', 'Z', 'CLR', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('G4CLR_M21', 'XD', 'Z', 'G4CLR', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g3 | held 310 n3 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('FG2_M21', 'XD', 'Z', 'FG2', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g0 | held 310 n0 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('KEY_M21', 'XD', 'Z', 'KEY', '', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Cell('VFID99_FID99_M21', 'XD', 'Z', 'FID99', 'FID99', '21', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n1 110 h20 n1 210 h30 n1 310 g1 | held 310 n1 h10 n1 110 h20 n1 210 h30 n1 310 | held 310 n1 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTextBetween_PreXmlPort()
    begin
        Cell('KEY', 'VT', 'I', 'KEY', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID', 'VT', 'I', 'FID', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FG2', 'VT', 'I', 'FG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextBetween_PreXmlPort()
    begin
        Cell('KEY', 'XT', 'I', 'KEY', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID', 'XT', 'I', 'FID', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FG2', 'XT', 'I', 'FG2', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTwoUp_PreXmlPort()
    begin
        Cell('KEY', 'XU', 'I', 'KEY', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FID', 'XU', 'I', 'FID', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Cell('FG2', 'XU', 'I', 'FG2', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTextBetween_LastParentFirstExport()
    begin
        Cell('FID99_M2', 'VT', 'Z', 'FID99', '', '2', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 g2 320 | held 320 n2 h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextBetween_LastParentFirstExport()
    begin
        Cell('FID99_M2', 'XT', 'Z', 'FID99', '', '2', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>//<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 g2 320 | held 320 n2 h10 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTwoUp_LastParentFirstExport()
    begin
        Cell('FID99_M2', 'XU', 'Z', 'FID99', '', '2', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>//<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 g2 320 | held 320 n2 h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_HREF()
    begin
        Cell('HREF', 'VU', 'P1', 'HREF', '', '', '10,1010,110!120!130#!1020,210!220##!20,2010,210!220##!30,3010,310!320##~h10 n3 p3 110 120 130 n2 210 220 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass2_HREF()
    begin
        Cell('HREF', 'VU', 'P2', 'HREF', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 120 130 n3 p3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_FirstRecord_HREF()
    begin
        Cell('HREF', 'VU', 'G1', 'HREF', '', '', '10,1010,110!120!130#!1020,210!220##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 g3 120 130 n2 210 220 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlKeyLinked_PreItemPass1_HID()
    begin
        Cell('HID', 'XI', 'P1', 'HID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 p3 110 120 130 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_VG4P10()
    begin
        Cell('VG4P10', 'VU', '', '', 'G4P10', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_VG4P1020()
    begin
        Cell('VG4P1020', 'VU', '', '', 'G4P1020', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_VG4ID()
    begin
        Cell('VG4ID', 'VU', '', '', 'G4ID', '', '10,1010,120!130#!1020,120!130##!20,2010,210##!30,3010,310!320##~h10 n2 120 130 n2 120 130 h20 n1 210 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_VP10()
    begin
        Cell('VP10', 'VU', '', '', 'P10', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,##!30,3010,##~h10 n3 110 120 130 n3 110 120 130 h20 n0 h30 n0 | held 130 n0 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_VP1020()
    begin
        Cell('VP1020', 'VU', '', '', 'P1020', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,##~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n0 | held 220 n0 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_G4P10()
    begin
        Cell('G4P10', 'VU', 'P1', 'G4P10', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_G4CLR()
    begin
        Cell('G4CLR', 'VU', 'P1', 'G4CLR', '', '', '10,1010,110!120!130!210!220!310!320#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 p7 110 120 130 210 220 310 320 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_FirstRecord_CLR()
    begin
        Cell('CLR', 'VU', 'G1', 'CLR', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 g3 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_FirstRecord_G4CLR()
    begin
        Cell('G4CLR', 'XN', 'G1', 'G4CLR', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 g7 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextBetween_FirstRecord_G4CLR()
    begin
        Cell('G4CLR', 'XT', 'G1', 'G4CLR', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />      <L L0="210" />      <L L0="220" />      <L L0="310" />      <L L0="320" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 g7 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_FirstRecord_G4CLR()
    begin
        Cell('G4CLR', 'VU', 'G1', 'G4CLR', '', '', '10,1010,110!120!130!210!220!310!320#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 g7 120 130 210 220 310 320 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTwoUp_FirstRecord_G4CLR()
    begin
        Cell('G4CLR', 'XU', 'G1', 'G4CLR', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />      <L L0="210" />      <L L0="220" />      <L L0="310" />      <L L0="320" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 g7 120 130 210 220 310 320 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_FirstRecord_P10()
    begin
        Cell('P10', 'VU', 'G1', 'P10', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 g3 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_FirstRecord_RESET()
    begin
        Cell('RESET', 'XN', 'G1', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 g7 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextBetween_FirstRecord_RESET()
    begin
        Cell('RESET', 'XT', 'G1', 'RESET', '', '', '<Root>  <H H0="10">    <Lines>      <L L0="110" />      <L L0="120" />      <L L0="130" />      <L L0="210" />      <L L0="220" />      <L L0="310" />      <L L0="320" />    </Lines>  </H>  <H H0="20">    <Lines>      <L L0="210" />      <L L0="220" />    </Lines>  </H>  <H H0="30">    <Lines>      <L L0="310" />      <L L0="320" />    </Lines>  </H></Root>~h10 n3 110 g7 120 130 210 220 310 320 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_FirstRecord_RESET()
    begin
        Cell('RESET', 'VU', 'G1', 'RESET', '', '', '10,1010,110!120!130!210!220!310!320#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 g7 120 130 210 220 310 320 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTwoUp_FirstRecord_RESET()
    begin
        Cell('RESET', 'XU', 'G1', 'RESET', '', '', '<Root>  <H H0="10">    <M M0="1010">      <L L0="110" />      <L L0="120" />      <L L0="130" />      <L L0="210" />      <L L0="220" />      <L L0="310" />      <L L0="320" />    </M>    <M M0="1020">      <L L0="110" />      <L L0="120" />      <L L0="130" />    </M>  </H>  <H H0="20">    <M M0="2010">      <L L0="210" />      <L L0="220" />    </M>  </H>  <H H0="30">    <M M0="3010">      <L L0="310" />      <L L0="320" />    </M>  </H></Root>~h10 n3 110 g7 120 130 210 220 310 320 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_FirstRecord_G4P10()
    begin
        Cell('G4P10', 'VU', 'G1', 'G4P10', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 g3 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNested_EveryRecord_G4CLR()
    begin
        Cell('G4CLR', 'XN', 'GA', 'G4CLR', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 n3 110 g7 120 g7 130 g7 210 g7 220 g7 310 g7 320 g7 h20 n2 210 g7 220 g7 310 g7 320 g7 h30 n2 310 g7 320 g7 | held 320 n7 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_NoTrigger_M2()
    begin
        Cell('M2', 'XO', '', '', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_NoTrigger_M2()
    begin
        Cell('M2', 'XD', '', '', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_LastParentFirstExport_FID99_M2()
    begin
        Cell('FID99_M2', 'XO', 'Z', 'FID99', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_LastParentFirstExport_FID99_M2()
    begin
        Cell('FID99_M2', 'XD', 'Z', 'FID99', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_LastParentFirstExport_CLR_M2()
    begin
        Cell('CLR_M2', 'XO', 'Z', 'CLR', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_LastParentFirstExport_CLR_M2()
    begin
        Cell('CLR_M2', 'XD', 'Z', 'CLR', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_LastParentFirstExport_G4CLR_M2()
    begin
        Cell('G4CLR_M2', 'XO', 'Z', 'G4CLR', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g7 | held 320 n7 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_LastParentFirstExport_G4CLR_M2()
    begin
        Cell('G4CLR_M2', 'XD', 'Z', 'G4CLR', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g7 | held 320 n7 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_LastParentFirstExport_FG2_M2()
    begin
        Cell('FG2_M2', 'XO', 'Z', 'FG2', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g1 | held 320 n1 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_LastParentFirstExport_FG2_M2()
    begin
        Cell('FG2_M2', 'XD', 'Z', 'FG2', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g1 | held 320 n1 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_LastParentFirstExport_KEY_M2()
    begin
        Cell('KEY_M2', 'XO', 'Z', 'KEY', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />  </H>  <H H0="20">    <L L0="220" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 310 n2 h10 n3 120 h20 n2 220 h30 n2 320 | held 310 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_LastParentFirstExport_KEY_M2()
    begin
        Cell('KEY_M2', 'XD', 'Z', 'KEY', '', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />  </H>  <H H0="20">    <L L0="220" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 310 n2 h10 n3 120 h20 n2 220 h30 n2 320 | held 310 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_NoTrigger_VFID99_M2()
    begin
        Cell('VFID99_M2', 'XO', '', '', 'FID99', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_NoTrigger_VFID99_M2()
    begin
        Cell('VFID99_M2', 'XD', '', '', 'FID99', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_LastParentFirstExport_VFID99_FID99_M2()
    begin
        Cell('VFID99_FID99_M2', 'XO', 'Z', 'FID99', 'FID99', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_LastParentFirstExport_VFID99_FID99_M2()
    begin
        Cell('VFID99_FID99_M2', 'XD', 'Z', 'FID99', 'FID99', '2', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 n3 110 h20 n2 210 h30 n2 310 g2 | held 320 n2 h10 n3 110 h20 n2 210 h30 n2 310 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_NoTrigger_M2T()
    begin
        Cell('M2T', 'XO', '', '', '', '2T', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_NoTrigger_M2T()
    begin
        Cell('M2T', 'XD', '', '', '', '2T', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnceZero_LastParentFirstExport_FID99_M2T()
    begin
        Cell('FID99_M2T', 'XO', 'Z', 'FID99', '', '2T', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 g2 | held 320 n2 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } h10 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlOnce_LastParentFirstExport_FID99_M2T()
    begin
        Cell('FID99_M2T', 'XD', 'Z', 'FID99', '', '2T', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 g2 | held 320 n2 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } h10 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 10 } n3 110 h20 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 20 } n2 210 h30 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } n2 310 | held 320 n2 {Id true g0 mfalse f=Id: <>999 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>999)) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_KEY()
    begin
        Cell('KEY', 'VU', 'P1', 'KEY', '', '', '10,1010,120!130!110#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 p3 120 130 110 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_FID()
    begin
        Cell('FID', 'VU', 'P1', 'FID', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_FG2()
    begin
        Cell('FG2', 'VU', 'P1', 'FG2', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_GROUP()
    begin
        Cell('GROUP', 'VU', 'P1', 'GROUP', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_P10()
    begin
        Cell('P10', 'VU', 'P1', 'P10', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_CLR()
    begin
        Cell('CLR', 'VU', 'P1', 'CLR', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 p3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_RESET()
    begin
        Cell('RESET', 'VU', 'P1', 'RESET', '', '', '10,1010,110!120!130!210!220!310!320#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 p7 110 120 130 210 220 310 320 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_MARK()
    begin
        Cell('MARK', 'VU', 'P1', 'MARK', '', '', '10,1010,#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 p0 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_VKEY()
    begin
        Cell('VKEY', 'VU', '', '', 'KEY', '', '10,1010,120!130!110#!1020,120!130!110##!20,2010,220!210##!30,3010,320!310##~h10 n3 120 130 110 n3 120 130 110 h20 n2 220 210 h30 n2 320 310 | held 310 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreXmlPort_KEY()
    begin
        Cell('KEY', 'VU', 'I', 'KEY', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_VFID()
    begin
        Cell('VFID', 'VU', '', '', 'FID', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210##!30,3010,320##~h10 n3 110 120 130 n3 110 120 130 h20 n1 210 h30 n1 320 | held 320 n1 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreXmlPort_FID()
    begin
        Cell('FID', 'VU', 'I', 'FID', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_VFG2()
    begin
        Cell('VFG2', 'VU', '', '', 'FG2', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210##!30,3010,320##~h10 n3 110 120 130 n3 110 120 130 h20 n1 210 h30 n1 320 | held 320 n1 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreXmlPort_FG2()
    begin
        Cell('FG2', 'VU', 'I', 'FG2', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_MT()
    begin
        Cell('MT', 'VU', '', '', '', 'T', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 120 130 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 120 130 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 220 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 320 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_PreItemPass1_FID_MT()
    begin
        Cell('FID_MT', 'VU', 'P1', 'FID', '', 'T', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 p3 110 120 130 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 10 } n3 110 120 130 h20 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 20 } n2 210 220 h30 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } n2 310 320 | held 320 n2 {Id true g0 mfalse f= has=false v=VERSION(1) SORTING(Id) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_VP10_MT()
    begin
        Cell('VP10_MT', 'VU', '', '', 'P10', 'T', '10,1010,110!120!130#!1020,110!120!130##!20,2010,##!30,3010,##~h10 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 10 } n3 110 120 130 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 10 } n3 110 120 130 h20 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 20 } n0 h30 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 30 } n0 | held 130 n0 {Id true g0 mfalse f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) 4:Parent: 30 } ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_NONE()
    begin
        Cell('NONE', 'VU', '', '', '', '', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_NoTrigger_M2()
    begin
        Cell('M2', 'VU', '', '', '', '2', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##//10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextTwoUp_LastParentFirstExport_FID99_M2()
    begin
        Cell('FID99_M2', 'VU', 'Z', 'FID99', '', '2', '10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##//10,1010,110!120!130#!1020,110!120!130##!20,2010,210!220##!30,3010,310!320##~h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 g2 320 | held 320 n2 h10 n3 110 120 130 n3 110 120 130 h20 n2 210 220 h30 n2 310 320 | held 320 n2 ');
        Observer.Verify();
    end;

    local procedure Cell(CellName: Text; Port: Text; Who: Text; What: Text; Given: Text; Mode: Text; Result: Text)
    begin
        Observer.Observe(CellName, S.RunCell(Port, Who, What, Given, Mode));
        Observer.Expect(CellName, Result);
    end;

    var
        Observer: Codeunit "Probe Observer";
        S: Codeunit "XTL State";
}
