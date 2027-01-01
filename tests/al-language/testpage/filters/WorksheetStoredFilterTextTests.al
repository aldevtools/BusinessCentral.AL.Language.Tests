// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// On a trapped Worksheet page: what a =N text on a Boolean field does over a stored source table, what TestPage
// Filter.GetFilter reads for filters the code set, and whether actions before or after the text change that.
//   S = stored source table, T = temporary source table.
// The observed text:
//   pre=<row>:<log>   the row and the trigger log before the text
//   set=<log>         the trigger log of SetFilter
//   g=                TestPage GetFilter of Flag|Plain|Cap|Ext|Emp|Ml|D
//   id=<row>:<log>    the row after the text
//   R= Fs=            page-side Rec.GetFilter per field and Rec.GetFilters, from an action invoked after the text
//   ids=              the rows of First() and Next()

codeunit 89890 "XA R4F Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "XA R4F Log";
        Prep: Codeunit "XA R4F Prep";

    local procedure T(Route: Text; Kind: Text; Acts: Integer; Txt: Text; Act: Boolean) R: Text
    var
        P: TestPage "XA R4F Temp";
        H: Page "XA R4F Temp";
        Line: Record "XA R4F Line";
        I: Integer;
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
        for I := 1 to Acts do
            P.Noop.Invoke();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        if Txt <> '' then
            P.Filter.SetFilter(Flag, Txt);
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + '|' + P.Filter.GetFilter(Plain) + '|' + P.Filter.GetFilter(Cap) + '|' + P.Filter.GetFilter(Ext) + '|' + P.Filter.GetFilter(Emp) + '|' + P.Filter.GetFilter(Ml) + '|' + P.Filter.GetFilter(D);
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if Act then begin
            P.Rep.Invoke();
            R += ' ' + Log.Take() + Walk(P);
        end;
        P.Close();
    end;

    local procedure Walk(var P: TestPage "XA R4F Temp"): Text
    var
        Ids: Text;
        Guard: Integer;
    begin
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 8) or not P.Next();
        exit(' ids=' + Ids + ':' + Log.Take());
    end;

    local procedure S(Route: Text; Kind: Text; Acts: Integer; Fld: Text; Txt: Text; Act: Boolean) R: Text
    var
        P: TestPage "XA R4F Stored";
        H: Page "XA R4F Stored";
        Line: Record "XA R4F Line";
        I: Integer;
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
        for I := 1 to Acts do
            P.Noop.Invoke();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        case Fld of
            'flag':
                P.Filter.SetFilter(Flag, Txt);
            'plain':
                P.Filter.SetFilter(Plain, Txt);
            'd':
                P.Filter.SetFilter(D, Txt);
        end;
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + '|' + P.Filter.GetFilter(Plain) + '|' + P.Filter.GetFilter(Cap) + '|' + P.Filter.GetFilter(Ext) + '|' + P.Filter.GetFilter(Emp) + '|' + P.Filter.GetFilter(Ml) + '|' + P.Filter.GetFilter(D);
        R += ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if Act then begin
            P.Rep.Invoke();
            R += ' ' + Log.Take() + WalkStored(P);
        end;
        P.Close();
    end;

    local procedure WalkStored(var P: TestPage "XA R4F Stored"): Text
    var
        Ids: Text;
        Guard: Integer;
    begin
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 8) or not P.Next();
        exit(' ids=' + Ids + ':' + Log.Take());
    end;

    local procedure Seed(Empty: Boolean)
    var
        Line: Record "XA R4F Line";
    begin
        Prep.Fill(Line);
        if Empty then
            Line.DeleteAll();
        Log.Take();
    end;

    local procedure Ins(Kind: Text) R: Text
    var
        P: TestPage "XA R4F Ins";
        H: Page "XA R4F Ins";
    begin
        Seed(false);
        P.Trap();
        H.Prep(Kind);
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Close();
    end;

    local procedure NewRec(Kind: Text; Empty: Boolean) R: Text
    var
        P: TestPage "XA R4F New";
        H: Page "XA R4F New";
    begin
        Seed(Empty);
        P.Trap();
        H.Prep(Kind);
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Close();
    end;

    local procedure NewNo(Kind: Text; Empty: Boolean) R: Text
    var
        P: TestPage "XA R4F NewNo";
        H: Page "XA R4F NewNo";
    begin
        Seed(Empty);
        P.Trap();
        H.Prep(Kind);
        H.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Filter.SetFilter(Flag, '=0');
        R += ' set=' + Log.Take() + ' g=' + P.Filter.GetFilter(Flag) + ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        P.Close();
    end;

    local procedure DateText(): Text
    begin
        exit('=' + Format(20250102D));
    end;

    // A =N text on a stored source sets no filter and keeps the filter the code set, whatever its kind.
    [Test]
    procedure Text_S_NoFilter()
    begin
        Assert.AreEqual('pre=1: set= g=|||||| id=1:', S('proc', '', 0, 'flag', '=0', false), 'no earlier filter');
    end;

    [Test]
    procedure Text_S_Single1()
    begin
        Assert.AreEqual('pre=1: set= g=1|||||| id=1:', S('proc', 'f1', 0, 'flag', '=1', false), 'single value, text =1');
    end;

    [Test]
    procedure Text_S_Range()
    begin
        Assert.AreEqual('pre=1: set= g=0..1|||||| id=1:', S('proc', 'fr', 0, 'flag', '=0', false), 'range');
    end;

    [Test]
    procedure Text_S_List()
    begin
        Assert.AreEqual('pre=1: set= g=Yes|No|||||| id=1:', S('proc', 'fl', 0, 'flag', '=0', false), 'list');
    end;

    [Test]
    procedure Text_S_NotEqual()
    begin
        Assert.AreEqual('pre=2: set= g=<>1|||||| id=2:', S('proc', 'fn', 0, 'flag', '=0', false), 'not equal');
    end;

    [Test]
    procedure Text_S_EnumSingle()
    begin
        Assert.AreEqual('pre=1: set= g=|1||||| id=1:', S('proc', 'p1', 0, 'plain', '=0', false), 'Enum field');
    end;

    // A date text does set the filter.
    [Test]
    procedure Text_S_DateReplaces()
    begin
        Assert.AreEqual('pre=1: set= g=||||||01/02/25 id=1:', S('proc', 'd1', 0, 'd', DateText(), false), 'Date field');
    end;

    [Test]
    procedure Text_S_InsertAllowed()
    begin
        Assert.AreEqual('pre=1: set= g=1 id=1:', Ins('f1'), 'InsertAllowed page');
    end;

    [Test]
    procedure Text_S_OnNewRecord()
    begin
        Assert.AreEqual('pre=1: set= g=1 id=1:', NewRec('f1', false), 'page with OnNewRecord');
    end;

    [Test]
    procedure Text_S_OnNewRecordInsertNotAllowed()
    begin
        Assert.AreEqual('pre=1: set= g=1 id=1:', NewNo('f1', false), 'OnNewRecord, InsertAllowed false');
    end;

    // An empty page runs OnNewRecord again for the text.
    [Test]
    procedure Text_S_EmptyOnNewRecord()
    begin
        Assert.AreEqual('pre=0:new;new; set=new;new; g= id=0:', NewRec('', true), 'empty page, InsertAllowed');
    end;

    [Test]
    procedure Text_S_EmptyOnNewRecordInsertNotAllowed()
    begin
        Assert.AreEqual('pre=:new; set=new; g= id=:', NewNo('', true), 'empty page, InsertAllowed false');
    end;

    // An action invoked after the text: the filter the code set is still there.
    [Test]
    procedure ActionAfterText_S_Single()
    begin
        Assert.AreEqual('pre=1: set= g=1|||||| id=1: R=Yes|||||| Fs=Flag: Yes; ids=1,4,:', S('proc', 'f1', 0, 'flag', '=0', true), 'stored');
    end;

    [Test]
    procedure ActionAfterText_T_Single()
    begin
        Assert.AreEqual('pre=4: set= g=1|||||| id=1: R=Yes|||||| Fs=Flag: Yes; ids=1,4,:', T('proc', 'f1', 0, '=0', true), 'temporary');
    end;

    // TestPage GetFilter reads ordinals for a value, a range and a <>, and words and captions for a list.
    // Page-side Rec.GetFilter keeps words.
    [Test]
    procedure GetFilter_T_Procedure_Value()
    begin
        Assert.AreEqual('pre=4: set= g=1|1|1|50100|1|1| id=4: R=Yes|B|Second one|Added|1|Bee| Fs=Flag: Yes, Plain: B, Cap: Second one, Ext: Added, Emp: 1, Ml: Bee; ids=1,4,:', T('proc', 'all', 0, '', true), 'single values');
    end;

    [Test]
    procedure GetFilter_T_Procedure_NotEqual()
    begin
        Assert.AreEqual('pre=4: set= g=<>0|<>2|<>2|<>1|<>2|<>2| id=4: R=<>No|<>C|<>Third one|<>B|<>C|<>Cee| Fs=Flag: <>No, Plain: <>C, Cap: <>Third one, Ext: <>B, Emp: <>C, Ml: <>Cee; ids=1,4,:', T('proc', 'allne', 0, '', true), 'not equal');
    end;

    [Test]
    procedure GetFilter_T_Procedure_List()
    begin
        Assert.AreEqual('pre=6: set= g=Yes|No|A|B|First one|Second one|A|Added|A||Ay|Bee| id=6: R=Yes|No|A|B|First one|Second one|A|Added|A|1|Ay|Bee| Fs=Flag: Yes|No, Plain: A|B, Cap: First one|Second one, Ext: A|Added, Emp: A|1, Ml: Ay|Bee; ids=1,3,4,6,:', T('proc', 'alllist', 0, '', true), 'lists');
    end;

    [Test]
    procedure GetFilter_T_Procedure_SetByName()
    begin
        Assert.AreEqual('pre=4: set= g=1|1|1|50100|1|1| id=4: R=Yes|B|Second one|Added|1|Bee| Fs=Flag: Yes, Plain: B, Cap: Second one, Ext: Added, Emp: 1, Ml: Bee; ids=1,4,:', T('proc', 'allname', 0, '', true), 'SetFilter by name and caption');
    end;

    [Test]
    procedure GetFilter_T_SetTableView_Value()
    begin
        Assert.AreEqual('pre=4: set= g=1|1|1|50100|1|1| id=4: R=Yes|B|Second one|Added|1|Bee| Fs=Flag: Yes, Plain: B, Cap: Second one, Ext: Added, Emp: 1, Ml: Bee; ids=1,4,:', T('tableview', 'all', 0, '', true), 'single values');
    end;

    [Test]
    procedure GetFilter_T_SetTableView_NotEqual()
    begin
        Assert.AreEqual('pre=4: set= g=<>0|<>2|<>2|<>1|<>2|<>2| id=4: R=<>No|<>C|<>Third one|<>B|<>C|<>Cee| Fs=Flag: <>No, Plain: <>C, Cap: <>Third one, Ext: <>B, Emp: <>C, Ml: <>Cee; ids=1,4,:', T('tableview', 'allne', 0, '', true), 'not equal');
    end;

    [Test]
    procedure GetFilter_S_Procedure_Value()
    begin
        Assert.AreEqual('pre=1: set= g=1|1|1|50100|1|1| id=1: R=Yes|B|Second one|Added|1|Bee| Fs=Flag: Yes, Plain: B, Cap: Second one, Ext: Added, Emp: 1, Ml: Bee; ids=1,4,:', S('proc', 'all', 0, '', '', true), 'single values');
    end;

    [Test]
    procedure GetFilter_S_Procedure_NotEqual()
    begin
        Assert.AreEqual('pre=1: set= g=<>0|<>2|<>2|<>1|<>2|<>2| id=1: R=<>No|<>C|<>Third one|<>B|<>C|<>Cee| Fs=Flag: <>No, Plain: <>C, Cap: <>Third one, Ext: <>B, Emp: <>C, Ml: <>Cee; ids=1,4,:', S('proc', 'allne', 0, '', '', true), 'not equal');
    end;

    [Test]
    procedure GetFilter_S_Procedure_ListWithText()
    begin
        Assert.AreEqual('pre=1: set= g=Yes|No|A|B|First one|Second one|A|Added|A||Ay|Bee| id=1:', S('proc', 'alllist', 0, 'flag', '=0', false), 'lists');
    end;

    [Test]
    procedure GetFilter_S_Procedure_SetByNameWithText()
    begin
        Assert.AreEqual('pre=1: set= g=1|1|1|50100|1|1| id=1:', S('proc', 'allname', 0, 'flag', '=0', false), 'SetFilter by name and caption');
    end;

    [Test]
    procedure GetFilter_S_SetTableView_Value()
    begin
        Assert.AreEqual('pre=1: set= g=1|1|1|50100|1|1| id=1: R=Yes|B|Second one|Added|1|Bee| Fs=Flag: Yes, Plain: B, Cap: Second one, Ext: Added, Emp: 1, Ml: Bee; ids=1,4,:', S('tableview', 'all', 0, '', '', true), 'single values');
    end;

    [Test]
    procedure GetFilter_S_SetTableView_NotEqualWithText()
    begin
        Assert.AreEqual('pre=1: set= g=<>0|<>2|<>2|<>1|<>2|<>2| id=1:', S('tableview', 'allne', 0, 'flag', '=0', false), 'not equal');
    end;

    // Zero to three actions invoked before the text do not change what it does.
    [Test]
    procedure ActionsBeforeText_S_0()
    begin
        Assert.AreEqual('pre=1: set= g=|||||| id=1:', S('', '', 0, 'flag', '=1', false), 'no action');
    end;

    [Test]
    procedure ActionsBeforeText_S_1()
    begin
        Assert.AreEqual('pre=1: set= g=|||||| id=1:', S('', '', 1, 'flag', '=1', false), 'one action');
    end;

    [Test]
    procedure ActionsBeforeText_S_2()
    begin
        Assert.AreEqual('pre=1: set= g=|||||| id=1:', S('', '', 2, 'flag', '=1', false), 'two actions');
    end;

    [Test]
    procedure ActionsBeforeText_S_3()
    begin
        Assert.AreEqual('pre=1: set= g=|||||| id=1:', S('', '', 3, 'flag', '=1', false), 'three actions');
    end;

    [Test]
    procedure ActionsBeforeText_T_0()
    begin
        Assert.AreEqual('pre=6: set= g=|||||| id=1:', T('', '', 0, '=1', false), 'no action');
    end;

    [Test]
    procedure ActionsBeforeText_T_1()
    begin
        Assert.AreEqual('pre=6: set= g=|||||| id=1:', T('', '', 1, '=1', false), 'one action');
    end;

    [Test]
    procedure ActionsBeforeText_T_2()
    begin
        Assert.AreEqual('pre=6: set= g=|||||| id=1:', T('', '', 2, '=1', false), 'two actions');
    end;

    [Test]
    procedure ActionsBeforeText_T_3()
    begin
        Assert.AreEqual('pre=6: set= g=|||||| id=1:', T('', '', 3, '=1', false), 'three actions');
    end;
}
