// CLAIM: a linked nested table element (LinkTable, LinkFields) of an export starts each pass from one view: its record as SetTableView left
// it, with the SourceTableView. Filters of every group, FilterGroup, key, direction and MarkedOnly come back; the link stands in FilterGroup 4.
// A later export of one instance starts from what the export before left. Only when GetFilters gives the same text as at the start of that
// export, the filters of every group and the FilterGroup go back to it; key and direction stay.
// Each cell is "<exports, joined by //>~<log>". The log holds "h<Id>" for a parent record, "[key ascending GetFilters gFilterGroup mMarkedOnly
// nCount]" in OnPreXmlItem of the nested element, and the Id of each record its OnAfterGetRecord saw. A cell is named after the view given with
// SetTableView, the change made in the trigger, and the change of the second export, as "XTN State".Act spells them.
codeunit 61947 "LT XTN View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure VariableText_FirstRecord()
    begin
        Cell('NONE', 'VP', 'G1', '', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('KEY', 'VP', 'G1', 'KEY', '', '', '10,110#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VP', 'G1', 'DESC', '', '', '10,110#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VP', 'G1', 'ASC', '', '', '10,110#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VP', 'G1', 'FID', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VP', 'G1', 'FNAME', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VP', 'G1', 'FG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VP', 'G1', 'GROUP', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VP', 'G1', 'LINK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VP', 'G1', 'LINKG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VP', 'G1', 'MARK', '', '', '10,110#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VP', 'G1', 'MONLY', '', '', '10,110#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VP', 'G1', 'RESET', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 210 220 310 320 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VP', 'G1', 'VIEW', '', '', '10,110#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_PreItemPass1()
    begin
        Cell('KEY', 'VP', 'P1', 'KEY', '', '', '10,120!130!110#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 120 130 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VP', 'P1', 'DESC', '', '', '10,130!120!110#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 130 120 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VP', 'P1', 'ASC', '', '', '10,130!120!110#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 130 120 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VP', 'P1', 'FID', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VP', 'P1', 'FNAME', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VP', 'P1', 'FG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VP', 'P1', 'GROUP', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VP', 'P1', 'LINK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VP', 'P1', 'LINKG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VP', 'P1', 'MARK', '', '', '10,#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VP', 'P1', 'MONLY', '', '', '10,#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VP', 'P1', 'RESET', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 210 220 310 320 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VP', 'P1', 'VIEW', '', '', '10,120!130!110#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 120 130 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_PreItemPass2()
    begin
        Cell('KEY', 'VP', 'P2', 'KEY', '', '', '10,110!120!130#!20,220!210#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 220 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VP', 'P2', 'DESC', '', '', '10,110!120!130#!20,220!210#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 220 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VP', 'P2', 'ASC', '', '', '10,110!120!130#!20,220!210#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 220 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VP', 'P2', 'FID', '', '', '10,110!120!130#!20,210#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VP', 'P2', 'FNAME', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VP', 'P2', 'FG2', '', '', '10,110!120!130#!20,210#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VP', 'P2', 'GROUP', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VP', 'P2', 'LINK', '', '', '10,110!120!130#!20,#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VP', 'P2', 'LINKG2', '', '', '10,110!120!130#!20,#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VP', 'P2', 'MARK', '', '', '10,110!120!130#!20,#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VP', 'P2', 'MONLY', '', '', '10,110!120!130#!20,#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VP', 'P2', 'RESET', '', '', '10,110!120!130#!20,110!120!130!210!220!310!320#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 110 120 130 210 220 310 320 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VP', 'P2', 'VIEW', '', '', '10,110!120!130#!20,210#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_GivenView()
    begin
        Cell('NONE', 'VP', 'V', '', 'NONE', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('KEY', 'VP', 'V', '', 'KEY', '', '10,120!130!110#!20,220!210#!30,320!310#~h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Cell('DESC', 'VP', 'V', '', 'DESC', '', '10,130!120!110#!20,220!210#!30,320!310#~h10 [Id false  g0 mfalse n3] 130 120 110 h20 [Id false  g0 mfalse n2] 220 210 h30 [Id false  g0 mfalse n2] 320 310 ');
        Cell('ASC', 'VP', 'V', '', 'ASC', '', '10,130!120!110#!20,220!210#!30,320!310#~h10 [Id false  g0 mfalse n3] 130 120 110 h20 [Id false  g0 mfalse n2] 220 210 h30 [Id false  g0 mfalse n2] 320 310 ');
        Cell('FID', 'VP', 'V', '', 'FID', '', '10,110!120!130#!20,210#!30,320#~h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FNAME', 'VP', 'V', '', 'FNAME', '', '10,110!120#!20,210!220#!30,310#~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 ');
        Cell('FG2', 'VP', 'V', '', 'FG2', '', '10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP', 'VP', 'V', '', 'GROUP', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 ');
        Cell('LINK', 'VP', 'V', '', 'LINK', '', '10,110!120!130#!20,#!30,#~h10 [Id true Parent: 10 g0 mfalse n3] 110 120 130 h20 [Id true Parent: 10 g0 mfalse n0] h30 [Id true Parent: 10 g0 mfalse n0] ');
        Cell('LINKG2', 'VP', 'V', '', 'LINKG2', '', '10,110!120!130#!20,#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] ');
        Cell('RESET', 'VP', 'V', '', 'RESET', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VP', 'V', '', 'VIEW', '', '10,120!130!110#!20,210#!30,320#~h10 [Other true Id: <>310&<>220 g0 mfalse n3] 120 130 110 h20 [Other true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_GivenViewFirstRecord()
    begin
        Cell('KEYFID120', 'VP', 'VG', '', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_KEY', 'VP', 'VG', 'KEY', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_DESC', 'VP', 'VG', 'DESC', 'KEYFID120', '', 'ERR The specified sorting could not be set on field ''Id'' with the key consisting of ''Other''.~h10 [Other true Id: <>120 g0 mfalse n2] 130 ');
        Cell('KEYFID120_ASC', 'VP', 'VG', 'ASC', 'KEYFID120', '', '10,130#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FID', 'VP', 'VG', 'FID', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FNAME', 'VP', 'VG', 'FNAME', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FG2', 'VP', 'VG', 'FG2', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_GROUP', 'VP', 'VG', 'GROUP', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINK', 'VP', 'VG', 'LINK', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINKG2', 'VP', 'VG', 'LINKG2', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_MARK', 'VP', 'VG', 'MARK', 'KEYFID120', '', '10,130#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_MONLY', 'VP', 'VG', 'MONLY', 'KEYFID120', '', '10,130#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_RESET', 'VP', 'VG', 'RESET', 'KEYFID120', '', '10,130!210!220!310!320#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 210 220 310 320 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_VIEW', 'VP', 'VG', 'VIEW', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_GivenViewPreItemPass1()
    begin
        Cell('KEYFID120_KEY', 'VP', 'VP', 'KEY', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_DESC', 'VP', 'VP', 'DESC', 'KEYFID120', '', 'ERR The specified sorting could not be set on field ''Id'' with the key consisting of ''Other''.~h10 [Other true Id: <>120 g0 mfalse n2] ');
        Cell('KEYFID120_ASC', 'VP', 'VP', 'ASC', 'KEYFID120', '', '10,110!130#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 110 130 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FID', 'VP', 'VP', 'FID', 'KEYFID120', '', '10,120!130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 120 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FNAME', 'VP', 'VP', 'FNAME', 'KEYFID120', '', '10,110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FG2', 'VP', 'VP', 'FG2', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_GROUP', 'VP', 'VP', 'GROUP', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINK', 'VP', 'VP', 'LINK', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINKG2', 'VP', 'VP', 'LINKG2', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_MARK', 'VP', 'VP', 'MARK', 'KEYFID120', '', '10,#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_MONLY', 'VP', 'VP', 'MONLY', 'KEYFID120', '', '10,#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_RESET', 'VP', 'VP', 'RESET', 'KEYFID120', '', '10,110!120!130!210!220!310!320#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 110 120 130 210 220 310 320 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_VIEW', 'VP', 'VP', 'VIEW', 'KEYFID120', '', '10,120!130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 120 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_GivenViewParentRecord1()
    begin
        Cell('KEYFID120_KEY', 'VP', 'VA1', 'KEY', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_DESC', 'VP', 'VA1', 'DESC', 'KEYFID120', '', 'ERR The specified sorting could not be set on field ''Id'' with the key consisting of ''Other''.~h10 ');
        Cell('KEYFID120_ASC', 'VP', 'VA1', 'ASC', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FID', 'VP', 'VA1', 'FID', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FNAME', 'VP', 'VA1', 'FNAME', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FG2', 'VP', 'VA1', 'FG2', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_GROUP', 'VP', 'VA1', 'GROUP', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINK', 'VP', 'VA1', 'LINK', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINKG2', 'VP', 'VA1', 'LINKG2', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_MARK', 'VP', 'VA1', 'MARK', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_MONLY', 'VP', 'VA1', 'MONLY', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_RESET', 'VP', 'VA1', 'RESET', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_VIEW', 'VP', 'VA1', 'VIEW', 'KEYFID120', '', '10,130!110#!20,220!210#!30,320!310#~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_ParentRecord1()
    begin
        Cell('KEY', 'VP', 'A1', 'KEY', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VP', 'A1', 'DESC', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VP', 'A1', 'ASC', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VP', 'A1', 'FID', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VP', 'A1', 'FNAME', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VP', 'A1', 'FG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VP', 'A1', 'GROUP', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VP', 'A1', 'LINK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VP', 'A1', 'LINKG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VP', 'A1', 'MARK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VP', 'A1', 'MONLY', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VP', 'A1', 'RESET', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VP', 'A1', 'VIEW', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_ParentRecord2()
    begin
        Cell('KEY', 'VP', 'A2', 'KEY', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VP', 'A2', 'DESC', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VP', 'A2', 'ASC', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VP', 'A2', 'FID', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VP', 'A2', 'FNAME', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VP', 'A2', 'FG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VP', 'A2', 'GROUP', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VP', 'A2', 'LINK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VP', 'A2', 'LINKG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VP', 'A2', 'MARK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VP', 'A2', 'MONLY', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VP', 'A2', 'RESET', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VP', 'A2', 'VIEW', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_ParentPreItem()
    begin
        Cell('KEY', 'VP', 'HP', 'KEY', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VP', 'HP', 'DESC', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VP', 'HP', 'ASC', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VP', 'HP', 'FID', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VP', 'HP', 'FNAME', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VP', 'HP', 'FG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VP', 'HP', 'GROUP', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VP', 'HP', 'LINK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VP', 'HP', 'LINKG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VP', 'HP', 'MARK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VP', 'HP', 'MONLY', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VP', 'HP', 'RESET', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VP', 'HP', 'VIEW', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_PreXmlPort()
    begin
        Cell('KEY', 'VP', 'I', 'KEY', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VP', 'I', 'DESC', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VP', 'I', 'ASC', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VP', 'I', 'FID', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VP', 'I', 'FNAME', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VP', 'I', 'FG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VP', 'I', 'GROUP', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VP', 'I', 'LINK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VP', 'I', 'LINKG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VP', 'I', 'MARK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VP', 'I', 'MONLY', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VP', 'I', 'RESET', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VP', 'I', 'VIEW', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_LastPassTwoExports()
    begin
        Cell('NONE', 'VP', 'Z', '', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('KEY', 'VP', 'Z', 'KEY', '', '', '10,110!120!130#!20,210!220#!30,310#//10,120!130!110#!20,220!210#!30,320!310#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Cell('DESC', 'VP', 'Z', 'DESC', '', '', '10,110!120!130#!20,210!220#!30,310#//10,130!120!110#!20,220!210#!30,320!310#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id false  g0 mfalse n3] 130 120 110 h20 [Id false  g0 mfalse n2] 220 210 h30 [Id false  g0 mfalse n2] 320 310 ');
        Cell('ASC', 'VP', 'Z', 'ASC', '', '', '10,110!120!130#!20,210!220#!30,310#//10,130!120!110#!20,220!210#!30,320!310#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id false  g0 mfalse n3] 130 120 110 h20 [Id false  g0 mfalse n2] 220 210 h30 [Id false  g0 mfalse n2] 320 310 ');
        Cell('FID', 'VP', 'Z', 'FID', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FNAME', 'VP', 'Z', 'FNAME', '', '', '10,110!120!130#!20,210!220#!30,310#//10,110!120#!20,210!220#!30,310#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 ');
        Cell('FG2', 'VP', 'Z', 'FG2', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VP', 'Z', 'GROUP', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VP', 'Z', 'LINK', '', '', '10,110!120!130#!20,210!220#!30,310#//10,110!120!130#!20,#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Parent: 10 g0 mfalse n3] 110 120 130 h20 [Id true Parent: 10 g0 mfalse n0] h30 [Id true Parent: 10 g0 mfalse n0] ');
        Cell('LINKG2', 'VP', 'Z', 'LINKG2', '', '', '10,110!120!130#!20,210!220#!30,310#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VP', 'Z', 'MARK', '', '', '10,110!120!130#!20,210!220#!30,310#//10,#!20,#!30,310#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Marked: Yes g0 mtrue n0] h20 [Id true Marked: Yes g0 mtrue n0] h30 [Id true Marked: Yes g0 mtrue n1] 310 ');
        Cell('MONLY', 'VP', 'Z', 'MONLY', '', '', '10,110!120!130#!20,210!220#!30,310#//10,#!20,#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Marked: Yes g0 mtrue n0] h20 [Id true Marked: Yes g0 mtrue n0] h30 [Id true Marked: Yes g0 mtrue n0] ');
        Cell('RESET', 'VP', 'Z', 'RESET', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VP', 'Z', 'VIEW', '', '', '10,110!120!130#!20,210!220#!30,310#//10,120!130!110#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Other true Id: <>310&<>220 g0 mfalse n3] 120 130 110 h20 [Other true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FG3', 'VP', 'Z', 'FG3', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP3', 'VP', 'Z', 'GROUP3', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2GROUP3', 'VP', 'Z', 'FG2GROUP3', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG0GROUP2', 'VP', 'Z', 'FG0GROUP2', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2LEFT', 'VP', 'Z', 'FG2LEFT', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 ');
        Cell('FG3LEFT', 'VP', 'Z', 'FG3LEFT', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g3 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g3 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g3 mfalse n1] 320 ');
        Cell('NAMEFG2LEFT', 'VP', 'Z', 'NAMEFG2LEFT', '', '', '10,110!120!130#!20,210!220#!30,310#//10,110!120#!20,210#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] ');
        Cell('FG2NAME0', 'VP', 'Z', 'FG2NAME0', '', '', '10,110!120!130#!20,210!220#!30,310#//10,110!120#!20,210#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n1] 210 h30 [Id true Name: <>c&<>g g0 mfalse n0] ');
        Cell('FG2KEY', 'VP', 'Z', 'FG2KEY', '', '', '10,110!120!130#!20,210!220#!30,310#//10,120!130!110#!20,220!210#!30,320!310#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Cell('FG2DESC', 'VP', 'Z', 'FG2DESC', '', '', '10,110!120!130#!20,210!220#!30,310#//10,130!120!110#!20,220!210#!30,320!310#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id false  g0 mfalse n3] 130 120 110 h20 [Id false  g0 mfalse n2] 220 210 h30 [Id false  g0 mfalse n2] 320 310 ');
        Cell('FG2MONLY', 'VP', 'Z', 'FG2MONLY', '', '', '10,110!120!130#!20,210!220#!30,310#//10,#!20,#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Marked: Yes g0 mtrue n0] h20 [Id true Marked: Yes g0 mtrue n0] h30 [Id true Marked: Yes g0 mtrue n0] ');
        Cell('FG3FG2ID0', 'VP', 'Z', 'FG3FG2ID0', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g0 mfalse n2] 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('NAMEBACK', 'VP', 'Z', 'NAMEBACK', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLYGROUP', 'VP', 'Z', 'MONLYGROUP', '', '', '10,110!120!130#!20,210!220#!30,310#//10,#!20,#!30,310#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Marked: Yes g2 mtrue n0] h20 [Id true Marked: Yes g2 mtrue n0] h30 [Id true Marked: Yes g2 mtrue n1] 310 ');
        Cell('KEYGROUP', 'VP', 'Z', 'KEYGROUP', '', '', '10,110!120!130#!20,210!220#!30,310#//10,120!130!110#!20,220!210#!30,320!310#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Cell('FG2NAME0_FG2OTHER0', 'VP', 'Z', 'FG2NAME0', '', 'FG2OTHER0', '10,110!120!130#!20,210!220#!30,310#//10,110!120#!20,210#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n1] 210 h30 [Id true Name: <>c&<>g g0 mfalse n0] ');
        Cell('FID_FG2OTHER0', 'VP', 'Z', 'FID', '', 'FG2OTHER0', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FG2_FID', 'VP', 'Z', 'FG2', '', 'FID', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FNAME_RESET', 'VP', 'Z', 'FNAME', '', 'RESET', '10,110!120!130#!20,210!220#!30,310#//10,110!120#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP4', 'VP', 'Z', 'GROUP4', '', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Parent: 10 g4 mfalse n3] 110 120 130 h20 [Id true Parent: 20 g4 mfalse n2] 210 220 h30 [Id true Parent: 30 g4 mfalse n2] 310 320 ');
        Cell('GROUP4FG2', 'VP', 'Z', 'GROUP4FG2', '', '', '10,110!120!130#!20,210!220#!30,310#//10,110!120!130#!20,210!220#!30,310#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Parent: 10 g4 mfalse n3] 110 120 130 h20 [Id true Parent: 20 g4 mfalse n2] 210 220 h30 [Id true Parent: 30 g4 mfalse n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_FirstRecord()
    begin
        Cell('NONE', 'VW', 'G1', '', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('KEY', 'VW', 'G1', 'KEY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VW', 'G1', 'DESC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VW', 'G1', 'ASC', '', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VW', 'G1', 'FID', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VW', 'G1', 'FNAME', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VW', 'G1', 'FG2', '', '', '10,110!130!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 130 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VW', 'G1', 'GROUP', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VW', 'G1', 'LINK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VW', 'G1', 'LINKG2', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VW', 'G1', 'MARK', '', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VW', 'G1', 'MONLY', '', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VW', 'G1', 'RESET', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 130 210 220 310 320 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VW', 'G1', 'VIEW', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_PreItemPass1()
    begin
        Cell('KEY', 'VW', 'P1', 'KEY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VW', 'P1', 'DESC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VW', 'P1', 'ASC', '', '', '10,120!110#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 120 110 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VW', 'P1', 'FID', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VW', 'P1', 'FNAME', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VW', 'P1', 'FG2', '', '', '10,110!130!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 130 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VW', 'P1', 'GROUP', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VW', 'P1', 'LINK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VW', 'P1', 'LINKG2', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VW', 'P1', 'MARK', '', '', '10,#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VW', 'P1', 'MONLY', '', '', '10,#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VW', 'P1', 'RESET', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 130 210 220 310 320 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VW', 'P1', 'VIEW', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_PreItemPass2()
    begin
        Cell('KEY', 'VW', 'P2', 'KEY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VW', 'P2', 'DESC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VW', 'P2', 'ASC', '', '', '10,110!120#!20,220!210#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 220 210 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VW', 'P2', 'FID', '', '', '10,110!120#!20,210#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VW', 'P2', 'FNAME', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VW', 'P2', 'FG2', '', '', '10,110!120#!20,210#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VW', 'P2', 'GROUP', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VW', 'P2', 'LINK', '', '', '10,110!120#!20,#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VW', 'P2', 'LINKG2', '', '', '10,110!120#!20,#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VW', 'P2', 'MARK', '', '', '10,110!120#!20,#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VW', 'P2', 'MONLY', '', '', '10,110!120#!20,#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VW', 'P2', 'RESET', '', '', '10,110!120#!20,110!120!130!210!220!310!320#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 110 120 130 210 220 310 320 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VW', 'P2', 'VIEW', '', '', '10,110!120#!20,210#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_GivenView()
    begin
        Cell('NONE', 'VW', 'V', '', 'NONE', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('KEY', 'VW', 'V', '', 'KEY', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VW', 'V', '', 'DESC', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VW', 'V', '', 'ASC', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VW', 'V', '', 'FID', '', '10,110!120#!20,210#!30,320#~h10 [Other false Id: <>310&<>220 g0 mfalse n2] 110 120 h20 [Other false Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other false Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FNAME', 'VW', 'V', '', 'FNAME', '', '10,110!120#!20,210!220#!30,310#~h10 [Other false Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Other false Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Other false Name: <>c&<>g g0 mfalse n1] 310 ');
        Cell('FG2', 'VW', 'V', '', 'FG2', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VW', 'V', '', 'GROUP', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false Id: <>130 g2 mfalse n2] 110 120 h20 [Other false Id: <>130 g2 mfalse n2] 210 220 h30 [Other false Id: <>130 g2 mfalse n2] 310 320 ');
        Cell('LINK', 'VW', 'V', '', 'LINK', '', '10,110!120#!20,#!30,#~h10 [Other false Parent: 10 g0 mfalse n2] 110 120 h20 [Other false Parent: 10 g0 mfalse n0] h30 [Other false Parent: 10 g0 mfalse n0] ');
        Cell('LINKG2', 'VW', 'V', '', 'LINKG2', '', '10,110!120#!20,#!30,#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n0] h30 [Other false  g0 mfalse n0] ');
        Cell('MARK', 'VW', 'V', '', 'MARK', '', '10,#!20,#!30,310#~h10 [Other false Marked: Yes g0 mtrue n0] h20 [Other false Marked: Yes g0 mtrue n0] h30 [Other false Marked: Yes g0 mtrue n1] 310 ');
        Cell('MONLY', 'VW', 'V', '', 'MONLY', '', '10,#!20,#!30,#~h10 [Other false Marked: Yes g0 mtrue n0] h20 [Other false Marked: Yes g0 mtrue n0] h30 [Other false Marked: Yes g0 mtrue n0] ');
        Cell('RESET', 'VW', 'V', '', 'RESET', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VW', 'V', '', 'VIEW', '', '10,110!120#!20,210#!30,320#~h10 [Other false Id: <>310&<>220 g0 mfalse n2] 110 120 h20 [Other false Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other false Id: <>310&<>220 g0 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_GivenViewFirstRecord()
    begin
        Cell('KEYFID120', 'VW', 'VG', '', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_KEY', 'VW', 'VG', 'KEY', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_DESC', 'VW', 'VG', 'DESC', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_ASC', 'VW', 'VG', 'ASC', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FID', 'VW', 'VG', 'FID', 'KEYFID120', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FNAME', 'VW', 'VG', 'FNAME', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FG2', 'VW', 'VG', 'FG2', 'KEYFID120', '', '10,110!130#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 130 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_GROUP', 'VW', 'VG', 'GROUP', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINK', 'VW', 'VG', 'LINK', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINKG2', 'VW', 'VG', 'LINKG2', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MARK', 'VW', 'VG', 'MARK', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MONLY', 'VW', 'VG', 'MONLY', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_RESET', 'VW', 'VG', 'RESET', 'KEYFID120', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 130 210 220 310 320 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_VIEW', 'VW', 'VG', 'VIEW', 'KEYFID120', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_GivenViewPreItemPass1()
    begin
        Cell('KEYFID120_KEY', 'VW', 'VP', 'KEY', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_DESC', 'VW', 'VP', 'DESC', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_ASC', 'VW', 'VP', 'ASC', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FID', 'VW', 'VP', 'FID', 'KEYFID120', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FNAME', 'VW', 'VP', 'FNAME', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FG2', 'VW', 'VP', 'FG2', 'KEYFID120', '', '10,110!130#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 130 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_GROUP', 'VW', 'VP', 'GROUP', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINK', 'VW', 'VP', 'LINK', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINKG2', 'VW', 'VP', 'LINKG2', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MARK', 'VW', 'VP', 'MARK', 'KEYFID120', '', '10,#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MONLY', 'VW', 'VP', 'MONLY', 'KEYFID120', '', '10,#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_RESET', 'VW', 'VP', 'RESET', 'KEYFID120', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 130 210 220 310 320 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_VIEW', 'VW', 'VP', 'VIEW', 'KEYFID120', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_GivenViewParentRecord1()
    begin
        Cell('KEYFID120_KEY', 'VW', 'VA1', 'KEY', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_DESC', 'VW', 'VA1', 'DESC', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_ASC', 'VW', 'VA1', 'ASC', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FID', 'VW', 'VA1', 'FID', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FNAME', 'VW', 'VA1', 'FNAME', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FG2', 'VW', 'VA1', 'FG2', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_GROUP', 'VW', 'VA1', 'GROUP', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINK', 'VW', 'VA1', 'LINK', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINKG2', 'VW', 'VA1', 'LINKG2', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MARK', 'VW', 'VA1', 'MARK', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MONLY', 'VW', 'VA1', 'MONLY', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_RESET', 'VW', 'VA1', 'RESET', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_VIEW', 'VW', 'VA1', 'VIEW', 'KEYFID120', '', '10,110#!20,210!220#!30,310!320#~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_ParentRecord1()
    begin
        Cell('KEY', 'VW', 'A1', 'KEY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VW', 'A1', 'DESC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VW', 'A1', 'ASC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VW', 'A1', 'FID', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VW', 'A1', 'FNAME', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VW', 'A1', 'FG2', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VW', 'A1', 'GROUP', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VW', 'A1', 'LINK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VW', 'A1', 'LINKG2', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VW', 'A1', 'MARK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VW', 'A1', 'MONLY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VW', 'A1', 'RESET', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VW', 'A1', 'VIEW', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_ParentRecord2()
    begin
        Cell('KEY', 'VW', 'A2', 'KEY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VW', 'A2', 'DESC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VW', 'A2', 'ASC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VW', 'A2', 'FID', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VW', 'A2', 'FNAME', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VW', 'A2', 'FG2', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VW', 'A2', 'GROUP', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VW', 'A2', 'LINK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VW', 'A2', 'LINKG2', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VW', 'A2', 'MARK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VW', 'A2', 'MONLY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VW', 'A2', 'RESET', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VW', 'A2', 'VIEW', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_ParentPreItem()
    begin
        Cell('KEY', 'VW', 'HP', 'KEY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VW', 'HP', 'DESC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VW', 'HP', 'ASC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VW', 'HP', 'FID', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VW', 'HP', 'FNAME', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VW', 'HP', 'FG2', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VW', 'HP', 'GROUP', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VW', 'HP', 'LINK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VW', 'HP', 'LINKG2', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VW', 'HP', 'MARK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VW', 'HP', 'MONLY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VW', 'HP', 'RESET', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VW', 'HP', 'VIEW', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_PreXmlPort()
    begin
        Cell('KEY', 'VW', 'I', 'KEY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VW', 'I', 'DESC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VW', 'I', 'ASC', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'VW', 'I', 'FID', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'VW', 'I', 'FNAME', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VW', 'I', 'FG2', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VW', 'I', 'GROUP', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'VW', 'I', 'LINK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VW', 'I', 'LINKG2', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VW', 'I', 'MARK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'VW', 'I', 'MONLY', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'VW', 'I', 'RESET', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VW', 'I', 'VIEW', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_LastPassTwoExports()
    begin
        Cell('NONE', 'VW', 'Z', '', '', '', '10,110!120#!20,210!220#!30,310!320#//10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('KEY', 'VW', 'Z', 'KEY', '', '', '10,110!120#!20,210!220#!30,310!320#//10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'VW', 'Z', 'DESC', '', '', '10,110!120#!20,210!220#!30,310!320#//10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'VW', 'Z', 'ASC', '', '', '10,110!120#!20,210!220#!30,310#//10,120!110#!20,220!210#!30,320!310#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other true  g0 mfalse n2] 120 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Cell('FID', 'VW', 'Z', 'FID', '', '', '10,110!120#!20,210!220#!30,310!320#//10,110!120#!20,210#!30,320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false Id: <>310&<>220 g0 mfalse n2] 110 120 h20 [Other false Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other false Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FNAME', 'VW', 'Z', 'FNAME', '', '', '10,110!120#!20,210!220#!30,310#//10,110!120#!20,210!220#!30,310#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other false Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Other false Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Other false Name: <>c&<>g g0 mfalse n1] 310 ');
        Cell('FG2', 'VW', 'Z', 'FG2', '', '', '10,110!120#!20,210!220#!30,310!320#//10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'VW', 'Z', 'GROUP', '', '', '10,110!120#!20,210!220#!30,310!320#//10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false Id: <>130 g2 mfalse n2] 110 120 h20 [Other false Id: <>130 g2 mfalse n2] 210 220 h30 [Other false Id: <>130 g2 mfalse n2] 310 320 ');
        Cell('LINK', 'VW', 'Z', 'LINK', '', '', '10,110!120#!20,210!220#!30,310#//10,110!120#!20,#!30,#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other false Parent: 10 g0 mfalse n2] 110 120 h20 [Other false Parent: 10 g0 mfalse n0] h30 [Other false Parent: 10 g0 mfalse n0] ');
        Cell('LINKG2', 'VW', 'Z', 'LINKG2', '', '', '10,110!120#!20,210!220#!30,310#//10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'VW', 'Z', 'MARK', '', '', '10,110!120#!20,210!220#!30,310#//10,#!20,#!30,310#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other false Marked: Yes g0 mtrue n0] h20 [Other false Marked: Yes g0 mtrue n0] h30 [Other false Marked: Yes g0 mtrue n1] 310 ');
        Cell('MONLY', 'VW', 'Z', 'MONLY', '', '', '10,110!120#!20,210!220#!30,310#//10,#!20,#!30,#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other false Marked: Yes g0 mtrue n0] h20 [Other false Marked: Yes g0 mtrue n0] h30 [Other false Marked: Yes g0 mtrue n0] ');
        Cell('RESET', 'VW', 'Z', 'RESET', '', '', '10,110!120#!20,210!220#!30,310!320#//10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n2] 110 120 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'VW', 'Z', 'VIEW', '', '', '10,110!120#!20,210!220#!30,310!320#//10,110!120#!20,210#!30,320#~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false Id: <>310&<>220 g0 mfalse n2] 110 120 h20 [Other false Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other false Id: <>310&<>220 g0 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_FirstRecord()
    begin
        Cell('NONE', 'XP', 'G1', '', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XP', 'G1', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XP', 'G1', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XP', 'G1', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XP', 'G1', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XP', 'G1', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_PreItemPass1()
    begin
        Cell('KEY', 'XP', 'P1', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 120 130 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'XP', 'P1', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="120" />    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 130 120 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XP', 'P1', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="120" />    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 130 120 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XP', 'P1', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XP', 'P1', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XP', 'P1', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XP', 'P1', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XP', 'P1', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XP', 'P1', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XP', 'P1', 'MARK', '', '', '<Root>  <H H0="10" />  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XP', 'P1', 'MONLY', '', '', '<Root>  <H H0="10" />  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XP', 'P1', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 210 220 310 320 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XP', 'P1', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 120 130 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_PreItemPass2()
    begin
        Cell('KEY', 'XP', 'P2', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 220 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'XP', 'P2', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 220 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XP', 'P2', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 220 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XP', 'P2', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XP', 'P2', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XP', 'P2', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XP', 'P2', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XP', 'P2', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XP', 'P2', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XP', 'P2', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XP', 'P2', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XP', 'P2', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 110 120 130 210 220 310 320 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XP', 'P2', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenView()
    begin
        Cell('NONE', 'XP', 'V', '', 'NONE', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('KEY', 'XP', 'V', '', 'KEY', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Cell('DESC', 'XP', 'V', '', 'DESC', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="120" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Id false  g0 mfalse n3] 130 120 110 h20 [Id false  g0 mfalse n2] 220 210 h30 [Id false  g0 mfalse n2] 320 310 ');
        Cell('ASC', 'XP', 'V', '', 'ASC', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="120" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Id false  g0 mfalse n3] 130 120 110 h20 [Id false  g0 mfalse n2] 220 210 h30 [Id false  g0 mfalse n2] 320 310 ');
        Cell('FID', 'XP', 'V', '', 'FID', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FNAME', 'XP', 'V', '', 'FNAME', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 ');
        Cell('FG2', 'XP', 'V', '', 'FG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP', 'XP', 'V', '', 'GROUP', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 ');
        Cell('LINK', 'XP', 'V', '', 'LINK', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Id true Parent: 10 g0 mfalse n3] 110 120 130 h20 [Id true Parent: 10 g0 mfalse n0] h30 [Id true Parent: 10 g0 mfalse n0] ');
        Cell('LINKG2', 'XP', 'V', '', 'LINKG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] ');
        Cell('RESET', 'XP', 'V', '', 'RESET', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XP', 'V', '', 'VIEW', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Other true Id: <>310&<>220 g0 mfalse n3] 120 130 110 h20 [Other true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenViewFirstRecord()
    begin
        Cell('KEYFID120', 'XP', 'VG', '', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_KEY', 'XP', 'VG', 'KEY', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_DESC', 'XP', 'VG', 'DESC', 'KEYFID120', '', 'ERR The specified sorting could not be set on field ''Id'' with the key consisting of ''Other''.~h10 [Other true Id: <>120 g0 mfalse n2] 130 ');
        Cell('KEYFID120_FID', 'XP', 'VG', 'FID', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FNAME', 'XP', 'VG', 'FNAME', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FG2', 'XP', 'VG', 'FG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_GROUP', 'XP', 'VG', 'GROUP', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINK', 'XP', 'VG', 'LINK', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINKG2', 'XP', 'VG', 'LINKG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_VIEW', 'XP', 'VG', 'VIEW', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenViewPreItemPass1()
    begin
        Cell('KEYFID120_KEY', 'XP', 'VP', 'KEY', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_DESC', 'XP', 'VP', 'DESC', 'KEYFID120', '', 'ERR The specified sorting could not be set on field ''Id'' with the key consisting of ''Other''.~h10 [Other true Id: <>120 g0 mfalse n2] ');
        Cell('KEYFID120_ASC', 'XP', 'VP', 'ASC', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="130" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 110 130 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FID', 'XP', 'VP', 'FID', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 120 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FNAME', 'XP', 'VP', 'FNAME', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FG2', 'XP', 'VP', 'FG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_GROUP', 'XP', 'VP', 'GROUP', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINK', 'XP', 'VP', 'LINK', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINKG2', 'XP', 'VP', 'LINKG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_MARK', 'XP', 'VP', 'MARK', 'KEYFID120', '', '<Root>  <H H0="10" />  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_MONLY', 'XP', 'VP', 'MONLY', 'KEYFID120', '', '<Root>  <H H0="10" />  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_RESET', 'XP', 'VP', 'RESET', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 110 120 130 210 220 310 320 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_VIEW', 'XP', 'VP', 'VIEW', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 120 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenViewParentRecord1()
    begin
        Cell('KEYFID120_KEY', 'XP', 'VA1', 'KEY', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_DESC', 'XP', 'VA1', 'DESC', 'KEYFID120', '', 'ERR The specified sorting could not be set on field ''Id'' with the key consisting of ''Other''.~h10 ');
        Cell('KEYFID120_ASC', 'XP', 'VA1', 'ASC', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FID', 'XP', 'VA1', 'FID', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FNAME', 'XP', 'VA1', 'FNAME', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_FG2', 'XP', 'VA1', 'FG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_GROUP', 'XP', 'VA1', 'GROUP', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINK', 'XP', 'VA1', 'LINK', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_LINKG2', 'XP', 'VA1', 'LINKG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_MARK', 'XP', 'VA1', 'MARK', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_MONLY', 'XP', 'VA1', 'MONLY', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_RESET', 'XP', 'VA1', 'RESET', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Cell('KEYFID120_VIEW', 'XP', 'VA1', 'VIEW', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 110 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_ParentRecord1()
    begin
        Cell('KEY', 'XP', 'A1', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'XP', 'A1', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XP', 'A1', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XP', 'A1', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XP', 'A1', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XP', 'A1', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XP', 'A1', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XP', 'A1', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XP', 'A1', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XP', 'A1', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XP', 'A1', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XP', 'A1', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XP', 'A1', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_ParentRecord2()
    begin
        Cell('KEY', 'XP', 'A2', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'XP', 'A2', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XP', 'A2', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XP', 'A2', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XP', 'A2', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XP', 'A2', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XP', 'A2', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XP', 'A2', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XP', 'A2', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XP', 'A2', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XP', 'A2', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XP', 'A2', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XP', 'A2', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_ParentPreItem()
    begin
        Cell('KEY', 'XP', 'HP', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'XP', 'HP', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XP', 'HP', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XP', 'HP', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XP', 'HP', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XP', 'HP', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XP', 'HP', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XP', 'HP', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XP', 'HP', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XP', 'HP', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XP', 'HP', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XP', 'HP', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XP', 'HP', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_PreXmlPort()
    begin
        Cell('KEY', 'XP', 'I', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'XP', 'I', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XP', 'I', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XP', 'I', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XP', 'I', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XP', 'I', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XP', 'I', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XP', 'I', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XP', 'I', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XP', 'I', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XP', 'I', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XP', 'I', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XP', 'I', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports()
    begin
        Cell('NONE', 'XP', 'Z', '', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XP', 'Z', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FG2', 'XP', 'Z', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XP', 'Z', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XP', 'Z', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG3', 'XP', 'Z', 'FG3', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('GROUP3', 'XP', 'Z', 'GROUP3', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2GROUP3', 'XP', 'Z', 'FG2GROUP3', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG0GROUP2', 'XP', 'Z', 'FG0GROUP2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2LEFT', 'XP', 'Z', 'FG2LEFT', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 ');
        Cell('FG3LEFT', 'XP', 'Z', 'FG3LEFT', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g3 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g3 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g3 mfalse n1] 320 ');
        Cell('FG3FG2ID0', 'XP', 'Z', 'FG3FG2ID0', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g0 mfalse n2] 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('NAMEBACK', 'XP', 'Z', 'NAMEBACK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FID_FG2OTHER0', 'XP', 'Z', 'FID', '', 'FG2OTHER0', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FG2_FID', 'XP', 'Z', 'FG2', '', 'FID', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('GROUP4', 'XP', 'Z', 'GROUP4', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true Parent: 10 g4 mfalse n3] 110 120 130 h20 [Id true Parent: 20 g4 mfalse n2] 210 220 h30 [Id true Parent: 30 g4 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_FirstRecord()
    begin
        Cell('NONE', 'XW', 'G1', '', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('KEY', 'XW', 'G1', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XW', 'G1', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XW', 'G1', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XW', 'G1', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XW', 'G1', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XW', 'G1', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XW', 'G1', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_PreItemPass1()
    begin
        Cell('KEY', 'XW', 'P1', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XW', 'P1', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 120 110 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XW', 'P1', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XW', 'P1', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XW', 'P1', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XW', 'P1', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XW', 'P1', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XW', 'P1', 'MARK', '', '', '<Root>  <H H0="10" />  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XW', 'P1', 'MONLY', '', '', '<Root>  <H H0="10" />  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XW', 'P1', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 130 210 220 310 320 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XW', 'P1', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_PreItemPass2()
    begin
        Cell('KEY', 'XW', 'P2', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XW', 'P2', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 220 210 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XW', 'P2', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XW', 'P2', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XW', 'P2', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XW', 'P2', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XW', 'P2', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20" />  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XW', 'P2', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20" />  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XW', 'P2', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20" />  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XW', 'P2', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20" />  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XW', 'P2', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 110 120 130 210 220 310 320 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XW', 'P2', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenView()
    begin
        Cell('NONE', 'XW', 'V', '', 'NONE', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('KEY', 'XW', 'V', '', 'KEY', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'XW', 'V', '', 'DESC', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XW', 'V', '', 'ASC', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XW', 'V', '', 'FID', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Other false Id: <>310&<>220 g0 mfalse n2] 110 120 h20 [Other false Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other false Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FNAME', 'XW', 'V', '', 'FNAME', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Other false Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Other false Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Other false Name: <>c&<>g g0 mfalse n1] 310 ');
        Cell('LINK', 'XW', 'V', '', 'LINK', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Other false Parent: 10 g0 mfalse n2] 110 120 h20 [Other false Parent: 10 g0 mfalse n0] h30 [Other false Parent: 10 g0 mfalse n0] ');
        Cell('LINKG2', 'XW', 'V', '', 'LINKG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n0] h30 [Other false  g0 mfalse n0] ');
        Cell('RESET', 'XW', 'V', '', 'RESET', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XW', 'V', '', 'VIEW', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Other false Id: <>310&<>220 g0 mfalse n2] 110 120 h20 [Other false Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other false Id: <>310&<>220 g0 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewFirstRecord()
    begin
        Cell('KEYFID120', 'XW', 'VG', '', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_KEY', 'XW', 'VG', 'KEY', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_ASC', 'XW', 'VG', 'ASC', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FNAME', 'XW', 'VG', 'FNAME', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_GROUP', 'XW', 'VG', 'GROUP', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINK', 'XW', 'VG', 'LINK', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINKG2', 'XW', 'VG', 'LINKG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MARK', 'XW', 'VG', 'MARK', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MONLY', 'XW', 'VG', 'MONLY', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewPreItemPass1()
    begin
        Cell('KEYFID120_KEY', 'XW', 'VP', 'KEY', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_ASC', 'XW', 'VP', 'ASC', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FID', 'XW', 'VP', 'FID', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FNAME', 'XW', 'VP', 'FNAME', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_GROUP', 'XW', 'VP', 'GROUP', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINK', 'XW', 'VP', 'LINK', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINKG2', 'XW', 'VP', 'LINKG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MARK', 'XW', 'VP', 'MARK', 'KEYFID120', '', '<Root>  <H H0="10" />  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MONLY', 'XW', 'VP', 'MONLY', 'KEYFID120', '', '<Root>  <H H0="10" />  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_RESET', 'XW', 'VP', 'RESET', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 130 210 220 310 320 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_VIEW', 'XW', 'VP', 'VIEW', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewParentRecord1()
    begin
        Cell('KEYFID120_KEY', 'XW', 'VA1', 'KEY', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_ASC', 'XW', 'VA1', 'ASC', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FID', 'XW', 'VA1', 'FID', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FNAME', 'XW', 'VA1', 'FNAME', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_FG2', 'XW', 'VA1', 'FG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_GROUP', 'XW', 'VA1', 'GROUP', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINK', 'XW', 'VA1', 'LINK', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_LINKG2', 'XW', 'VA1', 'LINKG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MARK', 'XW', 'VA1', 'MARK', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_MONLY', 'XW', 'VA1', 'MONLY', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_RESET', 'XW', 'VA1', 'RESET', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Cell('KEYFID120_VIEW', 'XW', 'VA1', 'VIEW', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ParentRecord1()
    begin
        Cell('KEY', 'XW', 'A1', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XW', 'A1', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XW', 'A1', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XW', 'A1', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XW', 'A1', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XW', 'A1', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XW', 'A1', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XW', 'A1', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XW', 'A1', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XW', 'A1', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XW', 'A1', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XW', 'A1', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ParentRecord2()
    begin
        Cell('KEY', 'XW', 'A2', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XW', 'A2', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XW', 'A2', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XW', 'A2', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XW', 'A2', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XW', 'A2', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XW', 'A2', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XW', 'A2', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XW', 'A2', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XW', 'A2', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XW', 'A2', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XW', 'A2', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ParentPreItem()
    begin
        Cell('KEY', 'XW', 'HP', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XW', 'HP', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XW', 'HP', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XW', 'HP', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XW', 'HP', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XW', 'HP', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XW', 'HP', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XW', 'HP', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XW', 'HP', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XW', 'HP', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XW', 'HP', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XW', 'HP', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_PreXmlPort()
    begin
        Cell('KEY', 'XW', 'I', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('DESC', 'XW', 'I', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('ASC', 'XW', 'I', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FID', 'XW', 'I', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FNAME', 'XW', 'I', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XW', 'I', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('GROUP', 'XW', 'I', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINK', 'XW', 'I', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XW', 'I', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MARK', 'XW', 'I', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('MONLY', 'XW', 'I', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('RESET', 'XW', 'I', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Cell('VIEW', 'XW', 'I', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_GivenViewTwoExports()
    begin
        Cell('NONE', 'VP', 'VV', '', 'NONE', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VP', 'VV', '', 'FG2', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP', 'VP', 'VV', '', 'GROUP', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VP', 'VV', '', 'LINKG2', '', '10,110!120!130#!20,#!30,#//10,110!120!130#!20,#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] ');
        Cell('FG3', 'VP', 'VV', '', 'FG3', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP3', 'VP', 'VV', '', 'GROUP3', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n2] 210 220 h30 [Id true  g3 mfalse n2] 310 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n2] 210 220 h30 [Id true  g3 mfalse n2] 310 320 ');
        Cell('FG2GROUP3', 'VP', 'VV', '', 'FG2GROUP3', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 ');
        Cell('FG0GROUP2', 'VP', 'VV', '', 'FG0GROUP2', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n1] 210 h30 [Id true  g2 mfalse n1] 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n1] 210 h30 [Id true  g2 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_GivenViewBeforeEachExport()
    begin
        Cell('NONE', 'VP', 'VE', '', 'NONE', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VP', 'VE', '', 'FG2', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP', 'VP', 'VE', '', 'GROUP', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VP', 'VE', '', 'LINKG2', '', '10,110!120!130#!20,#!30,#//10,110!120!130#!20,#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] ');
        Cell('FG3', 'VP', 'VE', '', 'FG3', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP3', 'VP', 'VE', '', 'GROUP3', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n2] 210 220 h30 [Id true  g3 mfalse n2] 310 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n2] 210 220 h30 [Id true  g3 mfalse n2] 310 320 ');
        Cell('FG2GROUP3', 'VP', 'VE', '', 'FG2GROUP3', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 ');
        Cell('FG0GROUP2', 'VP', 'VE', '', 'FG0GROUP2', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n1] 210 h30 [Id true  g2 mfalse n1] 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n1] 210 h30 [Id true  g2 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_GivenViewBetweenExports()
    begin
        Cell('NONE', 'VP', 'VB', '', 'NONE', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'VP', 'VB', '', 'FG2', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP', 'VP', 'VB', '', 'GROUP', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 ');
        Cell('LINKG2', 'VP', 'VB', '', 'LINKG2', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] ');
        Cell('FG3', 'VP', 'VB', '', 'FG3', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP3', 'VP', 'VB', '', 'GROUP3', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n2] 210 220 h30 [Id true  g3 mfalse n2] 310 320 ');
        Cell('FG2GROUP3', 'VP', 'VB', '', 'FG2GROUP3', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 ');
        Cell('FG0GROUP2', 'VP', 'VB', '', 'FG0GROUP2', '', '10,110!120!130#!20,210!220#!30,310!320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n1] 210 h30 [Id true  g2 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_ReadsAfterPreItem()
    begin
        Cell('NONE', 'VP', 'R', '', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('FID', 'VP', 'R', 'FID', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/3 filters=Id: <>310&<>220/true/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/3 filters=Id: <>310&<>220/true/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('LINK', 'VP', 'R', 'LINK', '', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/3 filters=Parent: 10/true/3 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/3 filters=Parent: 10/true/3 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('RESET', 'VP', 'R', 'RESET', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 120 130 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 220 310 320 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_ReadsGivenView()
    begin
        Cell('NONE', 'VP', 'RV', '', 'NONE', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('FID', 'VP', 'RV', '', 'FID', '', '10,110!120!130#!20,210#!30,320#~h10 [Id true Id: <>310&<>220 g0 mfalse n3] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/3 filters=Id: <>310&<>220/true/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/3 filters=Id: <>310&<>220/true/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/1 filters=Id: <>310&<>220/true/1 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/1 filters=Id: <>310&<>220/true/1 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Id true Id: <>310&<>220 g0 mfalse n1] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/1 filters=Id: <>310&<>220/true/1 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 320 ');
        Cell('LINK', 'VP', 'RV', '', 'LINK', '', '10,110!120!130#!20,#!30,#~h10 [Id true Parent: 10 g0 mfalse n3] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/3 filters=Parent: 10/true/3 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/3 filters=Parent: 10/true/3 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true Parent: 10 g0 mfalse n0] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 copy=Parent: 10/true/0 filters=Parent: 10/true/0 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Id true Parent: 10 g0 mfalse n0] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 copy=Parent: 10/true/0 filters=Parent: 10/true/0 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} ');
        Cell('RESET', 'VP', 'RV', '', 'RESET', '', '10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_ReadsAfterPreItem()
    begin
        Cell('NONE', 'VW', 'R', '', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('FID', 'VW', 'R', 'FID', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/2 filters=Id: <>310&<>220/true/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/2 filters=Id: <>310&<>220/true/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('LINK', 'VW', 'R', 'LINK', '', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/2 filters=Parent: 10/true/2 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/2 filters=Parent: 10/true/2 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('RESET', 'VW', 'R', 'RESET', '', '', '10,110!120!130!210!220!310!320#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 120 130 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 220 310 320 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableTextSourceView_ReadsGivenView()
    begin
        Cell('NONE', 'VW', 'RV', '', 'NONE', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('FID', 'VW', 'RV', '', 'FID', '', '10,110!120#!20,210#!30,320#~h10 [Other false Id: <>310&<>220 g0 mfalse n2] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/2 filters=Id: <>310&<>220/true/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/2 filters=Id: <>310&<>220/true/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false Id: <>310&<>220 g0 mfalse n1] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/1 filters=Id: <>310&<>220/true/1 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 h30 [Other false Id: <>310&<>220 g0 mfalse n1] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/1 filters=Id: <>310&<>220/true/1 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 320 {get f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/1 filters=Id: <>310&<>220/true/1 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} ');
        Cell('LINK', 'VW', 'RV', '', 'LINK', '', '10,110!120#!20,#!30,#~h10 [Other false Parent: 10 g0 mfalse n2] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/2 filters=Parent: 10/true/2 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/2 filters=Parent: 10/true/2 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false Parent: 10 g0 mfalse n0] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 copy=Parent: 10/true/0 filters=Parent: 10/true/0 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false Parent: 10 g0 mfalse n0] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 copy=Parent: 10/true/0 filters=Parent: 10/true/0 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} ');
        Cell('RESET', 'VW', 'RV', '', 'RESET', '', '10,110!120#!20,210!220#!30,310!320#~h10 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenViewTwoExports()
    begin
        Cell('NONE', 'XP', 'VV', '', 'NONE', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XP', 'VV', '', 'FG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP', 'XP', 'VV', '', 'GROUP', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XP', 'VV', '', 'LINKG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30" /></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] ');
        Cell('FG3', 'XP', 'VV', '', 'FG3', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP3', 'XP', 'VV', '', 'GROUP3', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n2] 210 220 h30 [Id true  g3 mfalse n2] 310 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n2] 210 220 h30 [Id true  g3 mfalse n2] 310 320 ');
        Cell('FG2GROUP3', 'XP', 'VV', '', 'FG2GROUP3', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 ');
        Cell('FG0GROUP2', 'XP', 'VV', '', 'FG0GROUP2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n1] 210 h30 [Id true  g2 mfalse n1] 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n1] 210 h30 [Id true  g2 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenViewBeforeEachExport()
    begin
        Cell('NONE', 'XP', 'VE', '', 'NONE', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XP', 'VE', '', 'FG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP', 'XP', 'VE', '', 'GROUP', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XP', 'VE', '', 'LINKG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30" /></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] ');
        Cell('FG3', 'XP', 'VE', '', 'FG3', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP3', 'XP', 'VE', '', 'GROUP3', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n2] 210 220 h30 [Id true  g3 mfalse n2] 310 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n2] 210 220 h30 [Id true  g3 mfalse n2] 310 320 ');
        Cell('FG2GROUP3', 'XP', 'VE', '', 'FG2GROUP3', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 ');
        Cell('FG0GROUP2', 'XP', 'VE', '', 'FG0GROUP2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n1] 210 h30 [Id true  g2 mfalse n1] 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n1] 210 h30 [Id true  g2 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenViewBetweenExports()
    begin
        Cell('NONE', 'XP', 'VB', '', 'NONE', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FG2', 'XP', 'VB', '', 'FG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP', 'XP', 'VB', '', 'GROUP', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n2] 310 320 ');
        Cell('LINKG2', 'XP', 'VB', '', 'LINKG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n0] h30 [Id true  g0 mfalse n0] ');
        Cell('FG3', 'XP', 'VB', '', 'FG3', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('GROUP3', 'XP', 'VB', '', 'GROUP3', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n2] 210 220 h30 [Id true  g3 mfalse n2] 310 320 ');
        Cell('FG2GROUP3', 'XP', 'VB', '', 'FG2GROUP3', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 ');
        Cell('FG0GROUP2', 'XP', 'VB', '', 'FG0GROUP2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 h10 [Id true  g2 mfalse n3] 110 120 130 h20 [Id true  g2 mfalse n1] 210 h30 [Id true  g2 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_ReadsAfterPreItem()
    begin
        Cell('NONE', 'XP', 'R', '', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('FID', 'XP', 'R', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/3 filters=Id: <>310&<>220/true/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/3 filters=Id: <>310&<>220/true/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('LINK', 'XP', 'R', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/3 filters=Parent: 10/true/3 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/3 filters=Parent: 10/true/3 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('RESET', 'XP', 'R', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 120 130 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 220 310 320 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_ReadsGivenView()
    begin
        Cell('NONE', 'XP', 'RV', '', 'NONE', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Cell('FID', 'XP', 'RV', '', 'FID', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true Id: <>310&<>220 g0 mfalse n3] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/3 filters=Id: <>310&<>220/true/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/3 filters=Id: <>310&<>220/true/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/1 filters=Id: <>310&<>220/true/1 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/1 filters=Id: <>310&<>220/true/1 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Id true Id: <>310&<>220 g0 mfalse n1] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Id) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/1 filters=Id: <>310&<>220/true/1 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 320 ');
        Cell('LINK', 'XP', 'RV', '', 'LINK', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Id true Parent: 10 g0 mfalse n3] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/3 filters=Parent: 10/true/3 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/3 filters=Parent: 10/true/3 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true Parent: 10 g0 mfalse n0] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 copy=Parent: 10/true/0 filters=Parent: 10/true/0 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Id true Parent: 10 g0 mfalse n0] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Id) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field1) WHERE(Field4=1(10)) p=10 copy=Parent: 10/true/0 filters=Parent: 10/true/0 named=Id: 10 val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} ');
        Cell('RESET', 'XP', 'RV', '', 'RESET', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/3 filters=/false/3 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 130 h20 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 220 h30 [Id true  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:/false 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_LastPassTwoExports_Given()
    begin
        Cell('FG2_GROUP', 'VP', 'Z', 'GROUP', 'FG2', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 ');
        Cell('FG2_FG2OTHER', 'VP', 'Z', 'FG2OTHER', 'FG2', '', '10,110!120!130#!20,210#!30,320#//10,120!130#!20,210!220#!30,310!320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true Id: <>110 g2 mfalse n2] 120 130 h20 [Id true Id: <>110 g2 mfalse n2] 210 220 h30 [Id true Id: <>110 g2 mfalse n2] 310 320 ');
        Cell('FG2_FG2NAME', 'VP', 'Z', 'FG2NAME', 'FG2', '', '10,110!120!130#!20,210#!30,320#//10,110!120#!20,210#!30,#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true Id: <>310&<>220, Name: <>c&<>g g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220, Name: <>c&<>g g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220, Name: <>c&<>g g2 mfalse n0] ');
        Cell('FG2LEFT_FG0ID', 'VP', 'Z', 'FG0ID', 'FG2LEFT', '', '10,110!120!130#!20,210#!30,320#//10,120!130#!20,210#!30,320#~h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 h10 [Id true Id: <>110 g0 mfalse n2] 120 130 h20 [Id true Id: <>110 g0 mfalse n1] 210 h30 [Id true Id: <>110 g0 mfalse n1] 320 ');
        Cell('FG2LEFT_FG0NAME', 'VP', 'Z', 'FG0NAME', 'FG2LEFT', '', '10,110!120!130#!20,210#!30,320#//10,110!120#!20,210#!30,#~h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n1] 210 h30 [Id true Name: <>c&<>g g0 mfalse n0] ');
        Cell('FG2LEFT_FG3OTHER', 'VP', 'Z', 'FG3OTHER', 'FG2LEFT', '', '10,110!120!130#!20,210#!30,320#//10,120!130#!20,210#!30,320#~h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 h10 [Id true Id: <>110 g3 mfalse n2] 120 130 h20 [Id true Id: <>110 g3 mfalse n1] 210 h30 [Id true Id: <>110 g3 mfalse n1] 320 ');
        Cell('FNAME_FG2LEFT', 'VP', 'Z', 'FG2LEFT', 'FNAME', '', '10,110!120#!20,210!220#!30,310#//10,110!120#!20,210#!30,#~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] ');
        Cell('FNAME_GROUP', 'VP', 'Z', 'GROUP', 'FNAME', '', '10,110!120#!20,210!220#!30,310#//10,110!120#!20,210!220#!30,310#~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 h10 [Id true  g2 mfalse n2] 110 120 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n1] 310 ');
        Cell('FG3_FG2OTHER', 'VP', 'Z', 'FG2OTHER', 'FG3', '', '10,110!120!130#!20,210#!30,320#//10,120!130#!20,210#!30,320#~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true Id: <>110 g2 mfalse n2] 120 130 h20 [Id true Id: <>110 g2 mfalse n1] 210 h30 [Id true Id: <>110 g2 mfalse n1] 320 ');
        Cell('NAMEFG2LEFT_GROUP3', 'VP', 'Z', 'GROUP3', 'NAMEFG2LEFT', '', '10,110!120#!20,210#!30,#//10,110!120#!20,210#!30,#~h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] ');
        Cell('NAMEFG2LEFT_FG0ID', 'VP', 'Z', 'FG0ID', 'NAMEFG2LEFT', '', '10,110!120#!20,210#!30,#//10,110!120#!20,210#!30,#~h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] ');
        Cell('FID_FG2LEFT', 'VP', 'Z', 'FG2LEFT', 'FID', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FNAME_FG2', 'VP', 'Z', 'FG2', 'FNAME', '', '10,110!120#!20,210!220#!30,310#//10,110!120#!20,210!220#!30,310#~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 ');
        Cell('KEY_FG2', 'VP', 'Z', 'FG2', 'KEY', '', '10,120!130!110#!20,220!210#!30,320#//10,120!130!110#!20,220!210#!30,320!310#~h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Cell('KEY_GROUP', 'VP', 'Z', 'GROUP', 'KEY', '', '10,120!130!110#!20,220!210#!30,320!310#//10,120!130!110#!20,220!210#!30,320!310#~h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Cell('FG2LEFT_GROUP3', 'VP', 'Z', 'GROUP3', 'FG2LEFT', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 ');
        Cell('FG2LEFT_FG3', 'VP', 'Z', 'FG3', 'FG2LEFT', '', '10,110!120!130#!20,210#!30,320#//10,110!120!130#!20,210#!30,320#~h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('FNAME_RESET', 'VP', 'Z', 'RESET', 'FNAME', '', '10,110!120#!20,210!220#!30,310!320#//10,110!120!130#!20,210!220#!30,310!320#~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Cell('FNAME_FG2_FG2OTHER0', 'VP', 'Z', 'FG2', 'FNAME', 'FG2OTHER0', '10,110!120#!20,210!220#!30,310#//10,110!120#!20,210!220#!30,310#//10,110!120#!20,210!220#!30,310#~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 ');
        Cell('P30_P30TEXTFG2', 'VP', 'Z', 'P30TEXTFG2', 'P30', '', '10,#!20,#!30,310#//10,#!20,#!30,310!320#~h10 [Id true Parent: 30 g0 mfalse n0] h20 [Id true Parent: 30 g0 mfalse n0] h30 [Id true Parent: 30 g0 mfalse n2] 310 h10 [Id true Parent: 30 g0 mfalse n0] h20 [Id true Parent: 30 g0 mfalse n0] h30 [Id true Parent: 30 g0 mfalse n2] 310 320 ');
        Cell('P30_P30ENDSFG2', 'VP', 'Z', 'P30ENDSFG2', 'P30', '', '10,#!20,#!30,310#//10,#!20,#!30,310#~h10 [Id true Parent: 30 g0 mfalse n0] h20 [Id true Parent: 30 g0 mfalse n0] h30 [Id true Parent: 30 g0 mfalse n2] 310 h10 [Id true Parent: 30..30 g0 mfalse n0] h20 [Id true Parent: 30..30 g0 mfalse n0] h30 [Id true Parent: 30..30 g0 mfalse n1] 310 ');
        Cell('IDNAME_NAMEIDFG2', 'VP', 'Z', 'NAMEIDFG2', 'IDNAME', '', '10,130#!20,210!220#!30,310#//10,130#!20,210!220#!30,310!320#~h10 [Id true Id: <>110, Name: <>b g0 mfalse n1] 130 h20 [Id true Id: <>110, Name: <>b g0 mfalse n2] 210 220 h30 [Id true Id: <>110, Name: <>b g0 mfalse n2] 310 h10 [Id true Id: <>110, Name: <>b g0 mfalse n1] 130 h20 [Id true Id: <>110, Name: <>b g0 mfalse n2] 210 220 h30 [Id true Id: <>110, Name: <>b g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_Given()
    begin
        Cell('FG2_GROUP', 'XP', 'Z', 'GROUP', 'FG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 ');
        Cell('FG2_FG2OTHER', 'XP', 'Z', 'FG2OTHER', 'FG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true Id: <>110 g2 mfalse n2] 120 130 h20 [Id true Id: <>110 g2 mfalse n2] 210 220 h30 [Id true Id: <>110 g2 mfalse n2] 310 320 ');
        Cell('FG2_FG2NAME', 'XP', 'Z', 'FG2NAME', 'FG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true Id: <>310&<>220, Name: <>c&<>g g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220, Name: <>c&<>g g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220, Name: <>c&<>g g2 mfalse n0] ');
        Cell('FG2LEFT_FG0ID', 'XP', 'Z', 'FG0ID', 'FG2LEFT', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 h10 [Id true Id: <>110 g0 mfalse n2] 120 130 h20 [Id true Id: <>110 g0 mfalse n1] 210 h30 [Id true Id: <>110 g0 mfalse n1] 320 ');
        Cell('FG2LEFT_FG0NAME', 'XP', 'Z', 'FG0NAME', 'FG2LEFT', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30" /></Root>~h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n1] 210 h30 [Id true Name: <>c&<>g g0 mfalse n0] ');
        Cell('FG2LEFT_FG3OTHER', 'XP', 'Z', 'FG3OTHER', 'FG2LEFT', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 h10 [Id true Id: <>110 g3 mfalse n2] 120 130 h20 [Id true Id: <>110 g3 mfalse n1] 210 h30 [Id true Id: <>110 g3 mfalse n1] 320 ');
        Cell('FNAME_FG2LEFT', 'XP', 'Z', 'FG2LEFT', 'FNAME', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30" /></Root>~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] ');
        Cell('FNAME_GROUP', 'XP', 'Z', 'GROUP', 'FNAME', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 h10 [Id true  g2 mfalse n2] 110 120 h20 [Id true  g2 mfalse n2] 210 220 h30 [Id true  g2 mfalse n1] 310 ');
        Cell('FG3_FG2OTHER', 'XP', 'Z', 'FG2OTHER', 'FG3', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 h10 [Id true Id: <>110 g2 mfalse n2] 120 130 h20 [Id true Id: <>110 g2 mfalse n1] 210 h30 [Id true Id: <>110 g2 mfalse n1] 320 ');
        Cell('NAMEFG2LEFT_GROUP3', 'XP', 'Z', 'GROUP3', 'NAMEFG2LEFT', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30" /></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30" /></Root>~h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] ');
        Cell('NAMEFG2LEFT_FG0ID', 'XP', 'Z', 'FG0ID', 'NAMEFG2LEFT', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30" /></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30" /></Root>~h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] ');
        Cell('FID_FG2LEFT', 'XP', 'Z', 'FG2LEFT', 'FID', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 h10 [Id true Id: <>310&<>220 g0 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Cell('FNAME_FG2', 'XP', 'Z', 'FG2', 'FNAME', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 ');
        Cell('KEY_GROUP', 'XP', 'Z', 'GROUP', 'KEY', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Cell('FG2LEFT_GROUP3', 'XP', 'Z', 'GROUP3', 'FG2LEFT', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 h10 [Id true  g3 mfalse n3] 110 120 130 h20 [Id true  g3 mfalse n1] 210 h30 [Id true  g3 mfalse n1] 320 ');
        Cell('FG2LEFT_FG3', 'XP', 'Z', 'FG3', 'FG2LEFT', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true Id: <>310&<>220 g2 mfalse n3] 110 120 130 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n1] 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n1] 210 h30 [Id true  g0 mfalse n1] 320 ');
        Cell('FNAME_FG2_FG2OTHER0', 'XP', 'Z', 'FG2', 'FNAME', 'FG2OTHER0', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_GivenView_MARK()
    begin
        Cell('MARK', 'VP', 'V', '', 'MARK', '', '10,#!20,#!30,310#~h10 [Id true Marked: Yes g0 mtrue n0] h20 [Id true Marked: Yes g0 mtrue n0] h30 [Id true Marked: Yes g0 mtrue n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure VariableText_GivenView_MONLY()
    begin
        Cell('MONLY', 'VP', 'V', '', 'MONLY', '', '10,#!20,#!30,#~h10 [Id true Marked: Yes g0 mtrue n0] h20 [Id true Marked: Yes g0 mtrue n0] h30 [Id true Marked: Yes g0 mtrue n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_FirstRecord_KEY()
    begin
        Cell('KEY', 'XP', 'G1', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_FirstRecord_DESC()
    begin
        Cell('DESC', 'XP', 'G1', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_FirstRecord_ASC()
    begin
        Cell('ASC', 'XP', 'G1', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_FirstRecord_FNAME()
    begin
        Cell('FNAME', 'XP', 'G1', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_FirstRecord_MARK()
    begin
        Cell('MARK', 'XP', 'G1', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_FirstRecord_MONLY()
    begin
        Cell('MONLY', 'XP', 'G1', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_FirstRecord_RESET()
    begin
        Cell('RESET', 'XP', 'G1', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 210 220 310 320 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_FirstRecord_VIEW()
    begin
        Cell('VIEW', 'XP', 'G1', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenView_MARK()
    begin
        Cell('MARK', 'XP', 'V', '', 'MARK', '', '<Root>  <H H0="10" />  <H H0="20" />  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Id true Marked: Yes g0 mtrue n0] h20 [Id true Marked: Yes g0 mtrue n0] h30 [Id true Marked: Yes g0 mtrue n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenView_MONLY()
    begin
        Cell('MONLY', 'XP', 'V', '', 'MONLY', '', '<Root>  <H H0="10" />  <H H0="20" />  <H H0="30" /></Root>~h10 [Id true Marked: Yes g0 mtrue n0] h20 [Id true Marked: Yes g0 mtrue n0] h30 [Id true Marked: Yes g0 mtrue n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenViewFirstRecord_KEYFID120_ASC()
    begin
        Cell('KEYFID120_ASC', 'XP', 'VG', 'ASC', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenViewFirstRecord_KEYFID120_MARK()
    begin
        Cell('KEYFID120_MARK', 'XP', 'VG', 'MARK', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenViewFirstRecord_KEYFID120_MONLY()
    begin
        Cell('KEYFID120_MONLY', 'XP', 'VG', 'MONLY', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_GivenViewFirstRecord_KEYFID120_RESET()
    begin
        Cell('KEYFID120_RESET', 'XP', 'VG', 'RESET', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true Id: <>120 g0 mfalse n2] 130 210 220 310 320 h20 [Other true Id: <>120 g0 mfalse n2] 220 210 h30 [Other true Id: <>120 g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_KEY()
    begin
        Cell('KEY', 'XP', 'Z', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_DESC()
    begin
        Cell('DESC', 'XP', 'Z', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="130" />    <L L0="120" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id false  g0 mfalse n3] 130 120 110 h20 [Id false  g0 mfalse n2] 220 210 h30 [Id false  g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_ASC()
    begin
        Cell('ASC', 'XP', 'Z', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="130" />    <L L0="120" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id false  g0 mfalse n3] 130 120 110 h20 [Id false  g0 mfalse n2] 220 210 h30 [Id false  g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_FNAME()
    begin
        Cell('FNAME', 'XP', 'Z', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_LINK()
    begin
        Cell('LINK', 'XP', 'Z', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Parent: 10 g0 mfalse n3] 110 120 130 h20 [Id true Parent: 10 g0 mfalse n0] h30 [Id true Parent: 10 g0 mfalse n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_LINKG2()
    begin
        Cell('LINKG2', 'XP', 'Z', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_MARK()
    begin
        Cell('MARK', 'XP', 'Z', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10" />  <H H0="20" />  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Marked: Yes g0 mtrue n0] h20 [Id true Marked: Yes g0 mtrue n0] h30 [Id true Marked: Yes g0 mtrue n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_MONLY()
    begin
        Cell('MONLY', 'XP', 'Z', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10" />  <H H0="20" />  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Marked: Yes g0 mtrue n0] h20 [Id true Marked: Yes g0 mtrue n0] h30 [Id true Marked: Yes g0 mtrue n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_VIEW()
    begin
        Cell('VIEW', 'XP', 'Z', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Other true Id: <>310&<>220 g0 mfalse n3] 120 130 110 h20 [Other true Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other true Id: <>310&<>220 g0 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_FirstRecord_DESC()
    begin
        Cell('DESC', 'XW', 'G1', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_FirstRecord_ASC()
    begin
        Cell('ASC', 'XW', 'G1', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_FirstRecord_FG2()
    begin
        Cell('FG2', 'XW', 'G1', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="130" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 130 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_FirstRecord_MARK()
    begin
        Cell('MARK', 'XW', 'G1', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_FirstRecord_MONLY()
    begin
        Cell('MONLY', 'XW', 'G1', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_FirstRecord_RESET()
    begin
        Cell('RESET', 'XW', 'G1', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 130 210 220 310 320 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_PreItemPass1_DESC()
    begin
        Cell('DESC', 'XW', 'P1', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_PreItemPass1_FG2()
    begin
        Cell('FG2', 'XW', 'P1', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="130" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 130 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_PreItemPass2_DESC()
    begin
        Cell('DESC', 'XW', 'P2', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenView_FG2()
    begin
        Cell('FG2', 'XW', 'V', '', 'FG2', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenView_GROUP()
    begin
        Cell('GROUP', 'XW', 'V', '', 'GROUP', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>130 g2 mfalse n2] 110 120 h20 [Other false Id: <>130 g2 mfalse n2] 210 220 h30 [Other false Id: <>130 g2 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenView_MARK()
    begin
        Cell('MARK', 'XW', 'V', '', 'MARK', '', '<Root>  <H H0="10" />  <H H0="20" />  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Other false Marked: Yes g0 mtrue n0] h20 [Other false Marked: Yes g0 mtrue n0] h30 [Other false Marked: Yes g0 mtrue n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenView_MONLY()
    begin
        Cell('MONLY', 'XW', 'V', '', 'MONLY', '', '<Root>  <H H0="10" />  <H H0="20" />  <H H0="30" /></Root>~h10 [Other false Marked: Yes g0 mtrue n0] h20 [Other false Marked: Yes g0 mtrue n0] h30 [Other false Marked: Yes g0 mtrue n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewFirstRecord_KEYFID120_DESC()
    begin
        Cell('KEYFID120_DESC', 'XW', 'VG', 'DESC', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewFirstRecord_KEYFID120_FID()
    begin
        Cell('KEYFID120_FID', 'XW', 'VG', 'FID', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewFirstRecord_KEYFID120_FG2()
    begin
        Cell('KEYFID120_FG2', 'XW', 'VG', 'FG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 130 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewFirstRecord_KEYFID120_RESET()
    begin
        Cell('KEYFID120_RESET', 'XW', 'VG', 'RESET', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 130 210 220 310 320 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewFirstRecord_KEYFID120_VIEW()
    begin
        Cell('KEYFID120_VIEW', 'XW', 'VG', 'VIEW', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 120 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewPreItemPass1_KEYFID120_DESC()
    begin
        Cell('KEYFID120_DESC', 'XW', 'VP', 'DESC', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewPreItemPass1_KEYFID120_FG2()
    begin
        Cell('KEYFID120_FG2', 'XW', 'VP', 'FG2', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 130 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_GivenViewParentRecord1_KEYFID120_DESC()
    begin
        Cell('KEYFID120_DESC', 'XW', 'VA1', 'DESC', 'KEYFID120', '', '<Root>  <H H0="10">    <L L0="110" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false Id: <>120 g0 mfalse n1] 110 h20 [Other false Id: <>120 g0 mfalse n2] 210 220 h30 [Other false Id: <>120 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ParentRecord1_DESC()
    begin
        Cell('DESC', 'XW', 'A1', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ParentRecord2_DESC()
    begin
        Cell('DESC', 'XW', 'A2', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ParentPreItem_DESC()
    begin
        Cell('DESC', 'XW', 'HP', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_NONE()
    begin
        Cell('NONE', 'XW', 'Z', '', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_KEY()
    begin
        Cell('KEY', 'XW', 'Z', 'KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_DESC()
    begin
        Cell('DESC', 'XW', 'Z', 'DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_ASC()
    begin
        Cell('ASC', 'XW', 'Z', 'ASC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other true  g0 mfalse n2] 120 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_FID()
    begin
        Cell('FID', 'XW', 'Z', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false Id: <>310&<>220 g0 mfalse n2] 110 120 h20 [Other false Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other false Id: <>310&<>220 g0 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_FNAME()
    begin
        Cell('FNAME', 'XW', 'Z', 'FNAME', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other false Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Other false Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Other false Name: <>c&<>g g0 mfalse n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_FG2()
    begin
        Cell('FG2', 'XW', 'Z', 'FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_GROUP()
    begin
        Cell('GROUP', 'XW', 'Z', 'GROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false Id: <>130 g2 mfalse n2] 110 120 h20 [Other false Id: <>130 g2 mfalse n2] 210 220 h30 [Other false Id: <>130 g2 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_LINK()
    begin
        Cell('LINK', 'XW', 'Z', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other false Parent: 10 g0 mfalse n2] 110 120 h20 [Other false Parent: 10 g0 mfalse n0] h30 [Other false Parent: 10 g0 mfalse n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_LINKG2()
    begin
        Cell('LINKG2', 'XW', 'Z', 'LINKG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_MARK()
    begin
        Cell('MARK', 'XW', 'Z', 'MARK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10" />  <H H0="20" />  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other false Marked: Yes g0 mtrue n0] h20 [Other false Marked: Yes g0 mtrue n0] h30 [Other false Marked: Yes g0 mtrue n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_MONLY()
    begin
        Cell('MONLY', 'XW', 'Z', 'MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10" />  <H H0="20" />  <H H0="30" /></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 h10 [Other false Marked: Yes g0 mtrue n0] h20 [Other false Marked: Yes g0 mtrue n0] h30 [Other false Marked: Yes g0 mtrue n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_RESET()
    begin
        Cell('RESET', 'XW', 'Z', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Id true  g0 mfalse n2] 110 120 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_LastPassTwoExports_VIEW()
    begin
        Cell('VIEW', 'XW', 'Z', 'VIEW', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] 110 120 h20 [Other false  g0 mfalse n2] 210 220 h30 [Other false  g0 mfalse n2] 310 320 h10 [Other false Id: <>310&<>220 g0 mfalse n2] 110 120 h20 [Other false Id: <>310&<>220 g0 mfalse n1] 210 h30 [Other false Id: <>310&<>220 g0 mfalse n1] 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ReadsAfterPreItem_NONE()
    begin
        Cell('NONE', 'XW', 'R', '', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ReadsAfterPreItem_FID()
    begin
        Cell('FID', 'XW', 'R', 'FID', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] {pre f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/2 filters=Id: <>310&<>220/true/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Id: <>310&<>220 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Id=FILTER(<>310&<>220)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field1=1(<>310&<>220)) p= min copy=Id: <>310&<>220/true/2 filters=Id: <>310&<>220/true/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ReadsAfterPreItem_LINK()
    begin
        Cell('LINK', 'XW', 'R', 'LINK', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/2 filters=Parent: 10/true/2 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/2 filters=Parent: 10/true/2 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ReadsAfterPreItem_RESET()
    begin
        Cell('RESET', 'XW', 'R', 'RESET', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />    <L L0="210" />    <L L0="220" />    <L L0="310" />    <L L0="320" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 120 130 210 {get f= has=false v=VERSION(1) SORTING(Id) w=VERSION(1) SORTING(Field1) p= copy=/false/7 filters=/false/7 named= val=/false/7 1:/false 2:/false 3:/false 4:/false 5:/false 6:/false 7:/false -1:/false} 220 310 320 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ReadsGivenView_NONE()
    begin
        Cell('NONE', 'XW', 'RV', '', 'NONE', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ReadsGivenView_LINK()
    begin
        Cell('LINK', 'XW', 'RV', '', 'LINK', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20" />  <H H0="30" /></Root>~h10 [Other false Parent: 10 g0 mfalse n2] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/2 filters=Parent: 10/true/2 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 min copy=Parent: 10/true/2 filters=Parent: 10/true/2 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false Parent: 10 g0 mfalse n0] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 copy=Parent: 10/true/0 filters=Parent: 10/true/0 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false Parent: 10 g0 mfalse n0] {pre f=Parent: 10 has=true v=VERSION(1) SORTING(Other) ORDER(Descending) WHERE(Parent=FILTER(10)) w=VERSION(1) SORTING(Field3) ORDER(1) WHERE(Field4=1(10)) p=10 copy=Parent: 10/true/0 filters=Parent: 10/true/0 named=Id: 10 val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} ');
        Observer.Verify();
    end;

    [Test]
    procedure XmlSourceView_ReadsGivenView_RESET()
    begin
        Cell('RESET', 'XW', 'RV', '', 'RESET', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 110 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 10/true 5:/false 6:/false 7:/false -1:/false} 120 h20 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} 210 220 {get f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 20/true 5:/false 6:/false 7:/false -1:/false} h30 [Other false  g0 mfalse n2] {pre f= has=false v=VERSION(1) SORTING(Other) ORDER(Descending) w=VERSION(1) SORTING(Field3) ORDER(1) p= min copy=/false/2 filters=/false/2 named= val=/false/7 1:/false 2:Id: <>130/true 3:/false 4:Parent: 30/true 5:/false 6:/false 7:/false -1:/false} 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_NAMEFG2LEFT()
    begin
        Cell('NAMEFG2LEFT', 'XP', 'Z', 'NAMEFG2LEFT', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Id: <>310&<>220 g2 mfalse n2] 110 120 h20 [Id true Id: <>310&<>220 g2 mfalse n1] 210 h30 [Id true Id: <>310&<>220 g2 mfalse n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_FG2NAME0()
    begin
        Cell('FG2NAME0', 'XP', 'Z', 'FG2NAME0', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n1] 210 h30 [Id true Name: <>c&<>g g0 mfalse n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_FG2KEY()
    begin
        Cell('FG2KEY', 'XP', 'Z', 'FG2KEY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_FG2DESC()
    begin
        Cell('FG2DESC', 'XP', 'Z', 'FG2DESC', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="130" />    <L L0="120" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id false  g0 mfalse n3] 130 120 110 h20 [Id false  g0 mfalse n2] 220 210 h30 [Id false  g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_FG2MONLY()
    begin
        Cell('FG2MONLY', 'XP', 'Z', 'FG2MONLY', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10" />  <H H0="20" />  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Marked: Yes g0 mtrue n0] h20 [Id true Marked: Yes g0 mtrue n0] h30 [Id true Marked: Yes g0 mtrue n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_MONLYGROUP()
    begin
        Cell('MONLYGROUP', 'XP', 'Z', 'MONLYGROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10" />  <H H0="20" />  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Marked: Yes g2 mtrue n0] h20 [Id true Marked: Yes g2 mtrue n0] h30 [Id true Marked: Yes g2 mtrue n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_KEYGROUP()
    begin
        Cell('KEYGROUP', 'XP', 'Z', 'KEYGROUP', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_Given_KEY_FG2()
    begin
        Cell('KEY_FG2', 'XP', 'Z', 'FG2', 'KEY', '', '<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="120" />    <L L0="130" />    <L L0="110" />  </H>  <H H0="20">    <L L0="220" />    <L L0="210" />  </H>  <H H0="30">    <L L0="320" />    <L L0="310" />  </H></Root>~h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 h10 [Other true  g0 mfalse n3] 120 130 110 h20 [Other true  g0 mfalse n2] 220 210 h30 [Other true  g0 mfalse n2] 320 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_Given_FNAME_RESET()
    begin
        Cell('FNAME_RESET', 'XP', 'Z', 'RESET', 'FNAME', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_FG2NAME0_FG2OTHER0()
    begin
        Cell('FG2NAME0_FG2OTHER0', 'XP', 'Z', 'FG2NAME0', '', 'FG2OTHER0', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />  </H>  <H H0="30" /></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n1] 210 h30 [Id true Name: <>c&<>g g0 mfalse n0] ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_FNAME_RESET()
    begin
        Cell('FNAME_RESET', 'XP', 'Z', 'FNAME', '', 'RESET', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Name: <>c&<>g g0 mfalse n2] 110 120 h20 [Id true Name: <>c&<>g g0 mfalse n2] 210 220 h30 [Id true Name: <>c&<>g g0 mfalse n1] 310 320 h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_Given_P30_P30TEXTFG2()
    begin
        Cell('P30_P30TEXTFG2', 'XP', 'Z', 'P30TEXTFG2', 'P30', '', '<Root>  <H H0="10" />  <H H0="20" />  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10" />  <H H0="20" />  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true Parent: 30 g0 mfalse n0] h20 [Id true Parent: 30 g0 mfalse n0] h30 [Id true Parent: 30 g0 mfalse n2] 310 h10 [Id true Parent: 30 g0 mfalse n0] h20 [Id true Parent: 30 g0 mfalse n0] h30 [Id true Parent: 30 g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_Given_P30_P30ENDSFG2()
    begin
        Cell('P30_P30ENDSFG2', 'XP', 'Z', 'P30ENDSFG2', 'P30', '', '<Root>  <H H0="10" />  <H H0="20" />  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10" />  <H H0="20" />  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Id true Parent: 30 g0 mfalse n0] h20 [Id true Parent: 30 g0 mfalse n0] h30 [Id true Parent: 30 g0 mfalse n2] 310 h10 [Id true Parent: 30..30 g0 mfalse n0] h20 [Id true Parent: 30..30 g0 mfalse n0] h30 [Id true Parent: 30..30 g0 mfalse n1] 310 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_Given_IDNAME_NAMEIDFG2()
    begin
        Cell('IDNAME_NAMEIDFG2', 'XP', 'Z', 'NAMEIDFG2', 'IDNAME', '', '<Root>  <H H0="10">    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />    <L L0="320" />  </H></Root>~h10 [Id true Id: <>110, Name: <>b g0 mfalse n1] 130 h20 [Id true Id: <>110, Name: <>b g0 mfalse n2] 210 220 h30 [Id true Id: <>110, Name: <>b g0 mfalse n2] 310 h10 [Id true Id: <>110, Name: <>b g0 mfalse n1] 130 h20 [Id true Id: <>110, Name: <>b g0 mfalse n2] 210 220 h30 [Id true Id: <>110, Name: <>b g0 mfalse n2] 310 320 ');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_LastPassTwoExports_GROUP4FG2()
    begin
        Cell('GROUP4FG2', 'XP', 'Z', 'GROUP4FG2', '', '', '<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>//<Root>  <H H0="10">    <L L0="110" />    <L L0="120" />    <L L0="130" />  </H>  <H H0="20">    <L L0="210" />    <L L0="220" />  </H>  <H H0="30">    <L L0="310" />  </H></Root>~h10 [Id true  g0 mfalse n3] 110 120 130 h20 [Id true  g0 mfalse n2] 210 220 h30 [Id true  g0 mfalse n2] 310 h10 [Id true Parent: 10 g4 mfalse n3] 110 120 130 h20 [Id true Parent: 20 g4 mfalse n2] 210 220 h30 [Id true Parent: 30 g4 mfalse n1] 310 ');
        Observer.Verify();
    end;

    local procedure Cell(CellName: Text; Port: Text; Who: Text; What: Text; Given: Text; Second: Text; Result: Text)
    begin
        Observer.Observe(CellName, S.RunCell(Port, Who, What, Given, Second));
        Observer.Expect(CellName, Result);
    end;

    var
        Observer: Codeunit "Probe Observer";
        S: Codeunit "XTN State";
}
