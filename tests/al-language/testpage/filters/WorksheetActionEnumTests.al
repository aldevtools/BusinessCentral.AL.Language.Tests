// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-getfilter-method
// On a trapped Worksheet page: what TestPage Filter.GetFilter reads for Enum filters, and what a =1 text on a
// Boolean field does after actions that filter or move, with a FactBox, a page extension or SourceTableView filters.
// S = stored source table, T = temporary source table. The observed text:
//   pre=<row>[ box=<row>]:<log>   the row and the log before the text
//   set=<log>                     the log of SetFilter
//   g=                            TestPage GetFilter of Flag|Plain|Cap|Ext|Emp|Ml[|D]
//   id=<row>[ box=<row>]:<log>    the row after the text
//   R= Fs=                        page-side Rec.GetFilter per field and Rec.GetFilters, from an action
//   ids=                          the rows of First() and Next()

codeunit 89943 "XA R5L Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "XA R5L Log";
        Prep: Codeunit "XA R5L Prep";

    local procedure T(Route: Text; Kind: Text; Acts: Text; Fld: Text; Txt: Text) R: Text
    var
        P: TestPage "XA R5L Temp";
        H: Page "XA R5L Temp";
        Line: Record "XA R5L Line";
        I: Integer;
        Guard: Integer;
        Ids: Text;
    begin
        P.Trap();
        H.Fill();
        if Route = 'proc' then
            H.Prep(Kind);
        if Route = 'tableview' then begin
            Prep.Apply(Line, Kind);
            H.SetTableView(Line);
        end;
        Log.Take();
        H.Run();
        for I := 1 to StrLen(Acts) do
            case Acts[I] of
                'n':
                    P.Noop.Invoke();
                'f':
                    P.Flt.Invoke();
                'm':
                    P.Mov.Invoke();
                'F':
                    if P.First() then;
                'N':
                    if P.Next() then;
            end;
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        case Fld of
            'flag':
                P.Filter.SetFilter(Flag, Txt);
            'cap':
                P.Filter.SetFilter(Cap, Txt);
        end;
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + '|' + P.Filter.GetFilter(Plain) + '|' + P.Filter.GetFilter(Cap) + '|' + P.Filter.GetFilter(Ext) + '|' + P.Filter.GetFilter(Emp) + '|' + P.Filter.GetFilter(Ml) + '|' + P.Filter.GetFilter(D);
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Rep.Invoke();
        R += ' ' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 8) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure S(Route: Text; Kind: Text; Acts: Text; Fld: Text; Txt: Text) R: Text
    var
        P: TestPage "XA R5L Stored";
        H: Page "XA R5L Stored";
        Line: Record "XA R5L Line";
        I: Integer;
        Guard: Integer;
        Ids: Text;
    begin
        Prep.Fill(Line);
        Line.Reset();
        P.Trap();
        if Route = 'proc' then
            H.Prep(Kind);
        if Route = 'tableview' then begin
            Prep.Apply(Line, Kind);
            H.SetTableView(Line);
        end;
        Log.Take();
        H.Run();
        for I := 1 to StrLen(Acts) do
            case Acts[I] of
                'n':
                    P.Noop.Invoke();
                'f':
                    P.Flt.Invoke();
                'm':
                    P.Mov.Invoke();
                'F':
                    if P.First() then;
                'N':
                    if P.Next() then;
            end;
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        case Fld of
            'flag':
                P.Filter.SetFilter(Flag, Txt);
            'cap':
                P.Filter.SetFilter(Cap, Txt);
            'ext':
                P.Filter.SetFilter(Ext, Txt);
            'emp':
                P.Filter.SetFilter(Emp, Txt);
            'ml':
                P.Filter.SetFilter(Ml, Txt);
        end;
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + '|' + P.Filter.GetFilter(Plain) + '|' + P.Filter.GetFilter(Cap) + '|' + P.Filter.GetFilter(Ext) + '|' + P.Filter.GetFilter(Emp) + '|' + P.Filter.GetFilter(Ml) + '|' + P.Filter.GetFilter(D);
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Rep.Invoke();
        R += ' ' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 8) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
        P.Close();
    end;

    local procedure Seed()
    var
        Line: Record "XA R5L Line";
    begin
        Prep.Fill(Line);
        Log.Take();
    end;

    local procedure Ext(Kind: Text) R: Text
    var
        P: TestPage "XA R5L Extended";
        H: Page "XA R5L Extended";
    begin
        Seed();
        P.Trap();
        H.Prep(Kind);
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Rep.Invoke();
        R += ' ' + Log.Take();
        P.Close();
    end;

    local procedure Fb(Kind: Text) R: Text
    var
        P: TestPage "XA R5L FactBox";
        H: Page "XA R5L FactBox";
    begin
        Seed();
        P.Trap();
        H.Prep(Kind);
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ' box=' + P.Box.BoxId.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ' box=' + P.Box.BoxId.Value() + ':' + Log.Take();
        P.Rep.Invoke();
        R += ' ' + Log.Take();
        P.Close();
    end;

    local procedure TView(Txt: Text) R: Text
    var
        P: TestPage "XA R5L Temp View";
        H: Page "XA R5L Temp View";
    begin
        P.Trap();
        H.Fill();
        Log.Take();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        if Txt <> '' then
            P.Filter.SetFilter(Flag, Txt);
        R += ' g=' + P.Filter.GetFilter(Flag) + '|' + P.Filter.GetFilter(Plain) + '|' + P.Filter.GetFilter(Cap) + '|' + P.Filter.GetFilter(Ext) + '|' + P.Filter.GetFilter(Emp) + '|' + P.Filter.GetFilter(Ml) + ' id=' + P.IdCtl.Value();
        P.Rep.Invoke();
        R += ' ' + Log.Take();
        P.Close();
    end;

    local procedure SView(Txt: Text) R: Text
    var
        P: TestPage "XA R5L Stored View";
        H: Page "XA R5L Stored View";
    begin
        Seed();
        P.Trap();
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        if Txt <> '' then
            P.Filter.SetFilter(Flag, Txt);
        R += ' g=' + P.Filter.GetFilter(Flag) + '|' + P.Filter.GetFilter(Plain) + '|' + P.Filter.GetFilter(Cap) + '|' + P.Filter.GetFilter(Ext) + '|' + P.Filter.GetFilter(Emp) + '|' + P.Filter.GetFilter(Ml) + ' id=' + P.IdCtl.Value();
        P.Rep.Invoke();
        R += ' ' + Log.Take();
        P.Close();
    end;

    [Test]
    procedure GetFilter_S_Procedure_Range()
    begin
        Assert.AreEqual('pre=1: set= g=1|0..1|0..1|1..50100|0..1|0..1| id=1: R=Yes|A..B|First one..Second one|B..Added|A..1|Ay..Bee| Fs=Flag: Yes, Plain: A..B, Cap: First one..Second one, Ext: B..Added, Emp: A..1, Ml: Ay..Bee; ids=1,4,:', S('proc', 'allrange', '', '', ''), 'S_Procedure_Range');
    end;

    [Test]
    procedure GetFilter_T_Procedure_Range()
    begin
        Assert.AreEqual('pre=4: set= g=1|0..1|0..1|1..50100|0..1|0..1| id=4: R=Yes|A..B|First one..Second one|B..Added|A..1|Ay..Bee| Fs=Flag: Yes, Plain: A..B, Cap: First one..Second one, Ext: B..Added, Emp: A..1, Ml: Ay..Bee; ids=1,4,:', T('proc', 'allrange', '', '', ''), 'T_Procedure_Range');
    end;

    [Test]
    procedure GetFilter_S_SetTableView_Range()
    begin
        Assert.AreEqual('pre=1: set= g=1|0..1|0..1|1..50100|0..1|0..1| id=1: R=Yes|A..B|First one..Second one|B..Added|A..1|Ay..Bee| Fs=Flag: Yes, Plain: A..B, Cap: First one..Second one, Ext: B..Added, Emp: A..1, Ml: Ay..Bee; ids=1,4,:', S('tableview', 'allrange', '', '', ''), 'S_SetTableView_Range');
    end;

    [Test]
    procedure GetFilter_T_SetTableView_Range()
    begin
        Assert.AreEqual('pre=4: set= g=1|0..1|0..1|1..50100|0..1|0..1| id=4: R=Yes|A..B|First one..Second one|B..Added|A..1|Ay..Bee| Fs=Flag: Yes, Plain: A..B, Cap: First one..Second one, Ext: B..Added, Emp: A..1, Ml: Ay..Bee; ids=1,4,:', T('tableview', 'allrange', '', '', ''), 'T_SetTableView_Range');
    end;

    [Test]
    procedure GetFilter_S_Procedure_ListOfTwo()
    begin
        Assert.AreEqual('pre=1: set= g=|B|C|Second one|Third one|Added|B||C|Bee|Cee| id=1: R=|B|C|Second one|Third one|Added|B|1|C|Bee|Cee| Fs=Plain: B|C, Cap: Second one|Third one, Ext: Added|B, Emp: 1|C, Ml: Bee|Cee; ids=1,2,4,5,:', S('proc', 'allbc', '', '', ''), 'S_Procedure_ListOfTwo');
    end;

    [Test]
    procedure GetFilter_T_Procedure_ListOfTwo()
    begin
        Assert.AreEqual('pre=5: set= g=|B|C|Second one|Third one|Added|B||C|Bee|Cee| id=5: R=|B|C|Second one|Third one|Added|B|1|C|Bee|Cee| Fs=Plain: B|C, Cap: Second one|Third one, Ext: Added|B, Emp: 1|C, Ml: Bee|Cee; ids=1,2,4,5,:', T('proc', 'allbc', '', '', ''), 'T_Procedure_ListOfTwo');
    end;

    [Test]
    procedure GetFilter_S_Procedure_RangeOfTwo()
    begin
        Assert.AreEqual('pre=1: set= g=|1..2|1..2||1..2|1..2| id=1: R=|B..C|Second one..Third one||1..C|Bee..Cee| Fs=Plain: B..C, Cap: Second one..Third one, Emp: 1..C, Ml: Bee..Cee; ids=1,2,4,5,:', S('proc', 'rngbc', '', '', ''), 'S_Procedure_RangeOfTwo');
    end;

    [Test]
    procedure GetFilter_T_Procedure_RangeOfTwo()
    begin
        Assert.AreEqual('pre=5: set= g=|1..2|1..2||1..2|1..2| id=5: R=|B..C|Second one..Third one||1..C|Bee..Cee| Fs=Plain: B..C, Cap: Second one..Third one, Emp: 1..C, Ml: Bee..Cee; ids=1,2,4,5,:', T('proc', 'rngbc', '', '', ''), 'T_Procedure_RangeOfTwo');
    end;

    [Test]
    procedure GetFilter_S_SetTableView_List()
    begin
        Assert.AreEqual('pre=1: set= g=Yes|No|A|B|First one|Second one|A|Added|A||Ay|Bee| id=1: R=Yes|No|A|B|First one|Second one|A|Added|A|1|Ay|Bee| Fs=Flag: Yes|No, Plain: A|B, Cap: First one|Second one, Ext: A|Added, Emp: A|1, Ml: Ay|Bee; ids=1,3,4,6,:', S('tableview', 'alllist', '', '', ''), 'S_SetTableView_List');
    end;

    [Test]
    procedure GetFilter_T_SetTableView_List()
    begin
        Assert.AreEqual('pre=6: set= g=Yes|No|A|B|First one|Second one|A|Added|A||Ay|Bee| id=6: R=Yes|No|A|B|First one|Second one|A|Added|A|1|Ay|Bee| Fs=Flag: Yes|No, Plain: A|B, Cap: First one|Second one, Ext: A|Added, Emp: A|1, Ml: Ay|Bee; ids=1,3,4,6,:', T('tableview', 'alllist', '', '', ''), 'T_SetTableView_List');
    end;

    [Test]
    procedure TestFilter_S_Caption()
    begin
        Assert.AreEqual('pre=1: set= g=||Second one|||| id=1: R=||Second one|||| Fs=Cap: Second one; ids=1,4,:', S('', '', '', 'cap', 'Second one'), 'S_Caption');
    end;

    [Test]
    procedure TestFilter_T_Caption()
    begin
        Assert.AreEqual('pre=6: set= g=||Second one|||| id=1: R=||Second one|||| Fs=Cap: Second one; ids=1,4,:', T('', '', '', 'cap', 'Second one'), 'T_Caption');
    end;

    [Test]
    procedure TestFilter_S_ExtensionValue()
    begin
        Assert.AreEqual('pre=1: set= g=|||Added||| id=1: R=|||Added||| Fs=Ext: Added; ids=1,4,:', S('', '', '', 'ext', 'Added'), 'S_ExtensionValue');
    end;

    [Test]
    procedure TestFilter_S_EmptyCaption()
    begin
        // The name of the member with an empty caption sets no filter.
        Assert.AreEqual('pre=1: set= g=|||||| id=1: R=|||||| Fs=; ids=1,2,3,4,5,6,:', S('', '', '', 'emp', 'B'), 'S_EmptyCaption');
    end;

    [Test]
    procedure TestFilter_S_CaptionML()
    begin
        Assert.AreEqual('pre=1: set= g=|||||Bee| id=1: R=|||||Bee| Fs=Ml: Bee; ids=1,4,:', S('', '', '', 'ml', 'Bee'), 'S_CaptionML');
    end;

    [Test]
    procedure TestFilter_S_OverCodeFilter()
    begin
        // A test filter on a field the code already filtered: GetFilter still reads the code filter's number.
        Assert.AreEqual('pre=1: set= g=1|1|1|50100|1|1| id=1: R=Yes|B|Second one|Added|1|Bee| Fs=Flag: Yes, Plain: B, Cap: Second one, Ext: Added, Emp: 1, Ml: Bee; ids=1,4,:', S('proc', 'all', '', 'cap', 'Second one'), 'S_OverCodeFilter');
    end;

    [Test]
    procedure Action_T_Filter()
    begin
        Assert.AreEqual('pre=4: set= g=|||||| id=2: R=|||||| Fs=Id: 2..4; ids=2,3,4,:', T('', '', 'f', 'flag', '=1'), 'T_Filter');
    end;

    [Test]
    procedure Action_T_Move()
    begin
        Assert.AreEqual('pre=6: set= g=|||||| id=1: R=|||||| Fs=; ids=1,2,3,4,5,6,:', T('', '', 'm', 'flag', '=1'), 'T_Move');
    end;

    [Test]
    procedure Action_T_FirstNoop()
    begin
        Assert.AreEqual('pre=1: set= g=|||||| id=1: R=|||||| Fs=; ids=1,2,3,4,5,6,:', T('', '', 'Fn', 'flag', '=1'), 'T_FirstNoop');
    end;

    [Test]
    procedure Action_T_FirstMove()
    begin
        Assert.AreEqual('pre=6: set= g=|||||| id=1: R=|||||| Fs=; ids=1,2,3,4,5,6,:', T('', '', 'Fm', 'flag', '=1'), 'T_FirstMove');
    end;

    [Test]
    procedure Action_T_NextNoop()
    begin
        Assert.AreEqual('pre=6: set= g=|||||| id=1: R=|||||| Fs=; ids=1,2,3,4,5,6,:', T('', '', 'Nn', 'flag', '=1'), 'T_NextNoop');
    end;

    [Test]
    procedure Action_T_MoveFilterNoop()
    begin
        Assert.AreEqual('pre=4: set= g=|||||| id=2: R=|||||| Fs=Id: 2..4; ids=2,3,4,:', T('', '', 'mfn', 'flag', '=1'), 'T_MoveFilterNoop');
    end;

    [Test]
    procedure Action_S_Filter()
    begin
        Assert.AreEqual('pre=2: set= g=|||||| id=2: R=|||||| Fs=Id: 2..4; ids=2,3,4,:', S('', '', 'f', 'flag', '=1'), 'S_Filter');
    end;

    [Test]
    procedure Action_S_Move()
    begin
        Assert.AreEqual('pre=6: set= g=|||||| id=1: R=|||||| Fs=; ids=1,2,3,4,5,6,:', S('', '', 'm', 'flag', '=1'), 'S_Move');
    end;

    [Test]
    procedure Action_S_FirstNoop()
    begin
        Assert.AreEqual('pre=1: set= g=|||||| id=1: R=|||||| Fs=; ids=1,2,3,4,5,6,:', S('', '', 'Fn', 'flag', '=1'), 'S_FirstNoop');
    end;

    [Test]
    procedure Action_S_FirstMove()
    begin
        Assert.AreEqual('pre=6: set= g=|||||| id=1: R=|||||| Fs=; ids=1,2,3,4,5,6,:', S('', '', 'Fm', 'flag', '=1'), 'S_FirstMove');
    end;

    [Test]
    procedure Action_S_NextNoop()
    begin
        Assert.AreEqual('pre=2: set= g=|||||| id=1: R=|||||| Fs=; ids=1,2,3,4,5,6,:', S('', '', 'Nn', 'flag', '=1'), 'S_NextNoop');
    end;

    [Test]
    procedure Action_S_MoveFilterNoop()
    begin
        Assert.AreEqual('pre=4: set= g=|||||| id=2: R=|||||| Fs=Id: 2..4; ids=2,3,4,:', S('', '', 'mfn', 'flag', '=1'), 'S_MoveFilterNoop');
    end;

    [Test]
    procedure FactBox_NoFilter()
    begin
        Assert.AreEqual('pre=1 box=1:box1; set= g= id=1 box=1: R=|||||| Fs=;box1;', Fb(''), 'FactBox_NoFilter');
    end;

    [Test]
    procedure FactBox_Single()
    begin
        Assert.AreEqual('pre=1 box=1:box1; set= g=1 id=1 box=1: R=Yes|||||| Fs=Flag: Yes;box1;', Fb('f1'), 'FactBox_Single');
    end;

    [Test]
    procedure PageExtension_NoFilter()
    begin
        Assert.AreEqual('pre=1:x1;x2;x3;x4;x5;x6;x1; set=x1;x2;x3;x4;x5;x6; g= id=1: x1;x1;R=|||||| Fs=;x1;x1;x2;x3;x4;x5;x6;x1;', Ext(''), 'PageExtension_NoFilter');
    end;

    [Test]
    procedure PageExtension_Single()
    begin
        Assert.AreEqual('pre=1:x1;x4;x1; set=x1;x4; g=1 id=1: x1;x1;R=Yes|||||| Fs=Flag: Yes;x1;x1;x4;x1;', Ext('f1'), 'PageExtension_Single');
    end;

    [Test]
    procedure View_T_NoText()
    begin
        Assert.AreEqual('pre=4: g=1|1|1|50100|1|1 id=4 R=|||||| Fs=;', TView(''), 'View_T_NoText');
    end;

    [Test]
    procedure View_T_Text()
    begin
        Assert.AreEqual('pre=4: g=1|1|1|50100|1|1 id=1 R=|||||| Fs=;', TView('=0'), 'View_T_Text');
    end;

    [Test]
    procedure View_S_NoText()
    begin
        Assert.AreEqual('pre=1: g=1|1|1|50100|1|1 id=1 R=|||||| Fs=;', SView(''), 'View_S_NoText');
    end;

    [Test]
    procedure View_S_Text()
    begin
        Assert.AreEqual('pre=1: g=1|1|1|50100|1|1 id=1 R=|||||| Fs=;', SView('=0'), 'View_S_Text');
    end;
}
