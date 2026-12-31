// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// What a =N text on a Boolean or Enum field of a Worksheet page does, by one axis per test:
//   Kept*: a filter the field (or another field) has before the text.
//   Row*: the row Rec stands on before Run().
//   New*: OnNewRecord, InsertAllowed, subscriber, open mode, empty page.
//   Member_*: the members of the Enum.
// Measured: the text sets no filter and removes none, and the page then stands on the first row of its view.

codeunit 83172 "XA R3 WFM Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "XA R3 Log";
        NoFilterTok: Label ' set= get= id=1: ids=1,2,3,4,5,6,:', Locked = true;
        HistTok: Label 'pre=6 had=1: set= get=1 id=3: ids=3,6,:', Locked = true;
        NotHistTok: Label 'pre=5 had=0: set= get=0 id=1: ids=1,2,4,5,:', Locked = true;
        NotEqualTok: Label 'pre=5 had=<>1: set= get=<>1 id=1: ids=1,2,4,5,:', Locked = true;
        RangeTok: Label 'pre=6 had=0..1: set= get=0..1 id=1: ids=1,2,3,4,5,6,:', Locked = true;
        ReplacedTok: Label 'pre=6 had=1: act=5 had=0: set= get=0 id=1: ids=1,2,4,5,:', Locked = true;
        OtherIdTok: Label 'pre=5 had=: set= get= id=2: ids=2,3,4,5,:', Locked = true;
        OtherFieldTok: Label 'pre=6 had=: set= get= id=3: ids=3,6,:', Locked = true;
        ViewTok: Label ' set= get= id=2: ids=2,3,4,5,:', Locked = true;
        InsTok: Label 'pre=99/new2:new;new; open=3/new2: set= get= id=1/new2: ids=1,2,3,4,5,6,99, var=new3:new;', Locked = true;
        NoInsTok: Label 'pre=/new1:new; open=3/new1: set= get= id=1/new1: ids=1,2,3,4,5,6, var=new1:', Locked = true;
        EmptyInsTok: Label 'pre=99/new2:new;new; set=new;new; get= id=99/new4: ids= var=new4:', Locked = true;
        EmptyNoInsTok: Label 'pre=/new1:new; set=new; get= id=/new2: ids= var=new2:', Locked = true;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('Expected <%1>, actual <%2>', Expected, Actual);
    end;

    // The same observation for =0 and for =1.
    local procedure Same(One: Text): Text
    begin
        exit('0[' + One + '] 1[' + One + ']');
    end;

    // The row the page opened on, then the same observation for =0 and for =1.
    local procedure Row(Pre: Text; Tail: Text): Text
    begin
        exit('n[pre=' + Pre + ':] ' + Same('pre=' + Pre + ':' + Tail));
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "XA R3 Run"; Fld: Text; FilterText: Text)
    begin
        case Fld of
            'hist':
                P.Filter.SetFilter(IsHist, FilterText);
            'kind':
                P.Filter.SetFilter(Kind, FilterText);
            'two':
                P.Filter.SetFilter(Two, FilterText);
            'many':
                P.Filter.SetFilter(Many, FilterText);
            'gap':
                P.Filter.SetFilter(Gap, FilterText);
            'nozero':
                P.Filter.SetFilter(NoZero, FilterText);
        end;
    end;

    local procedure Get(var P: TestPage "XA R3 Run"; Fld: Text): Text
    begin
        case Fld of
            'hist':
                exit(P.Filter.GetFilter(IsHist));
            'kind':
                exit(P.Filter.GetFilter(Kind));
            'two':
                exit(P.Filter.GetFilter(Two));
            'many':
                exit(P.Filter.GetFilter(Many));
            'gap':
                exit(P.Filter.GetFilter(Gap));
            'nozero':
                exit(P.Filter.GetFilter(NoZero));
        end;
    end;

    local procedure Apply(var P: TestPage "XA R3 Run"; Fld: Text; FilterText: Text) R: Text
    var
        Ids: Text;
        Guard: Integer;
    begin
        if TrySet(P, Fld, FilterText) then
            R := ' set=' + Log.Take()
        else
            R := ' err=' + GetLastErrorText() + ' ' + Log.Take();
        R += ' get=' + Get(P, Fld) + ' id=' + P.IdCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ':' + Log.Take();
    end;

    // An earlier filter on the page variable, then an action of the open page, then the text.
    local procedure Kept(Prep: Text; Act: Text; Fld: Text; FilterText: Text) R: Text
    var
        P: TestPage "XA R3 Run";
        Host: Page "XA R3 Run";
    begin
        Log.Take();
        P.Trap();
        Host.Prep('fill');
        Host.Prep(Prep);
        Host.Run();
        R := 'pre=' + P.IdCtl.Value() + ' had=' + Get(P, Fld) + ':' + Log.Take();
        case Act of
            'replace':
                P.Replace.Invoke();
            'remove':
                P.Remove.Invoke();
        end;
        if Act <> '' then
            R += ' act=' + P.IdCtl.Value() + ' had=' + Get(P, Fld) + ':' + Log.Take();
        R += Apply(P, Fld, FilterText);
        P.Close();
    end;

    local procedure Kept01(Prep: Text; Act: Text; Fld: Text): Text
    begin
        exit('0[' + Kept(Prep, Act, Fld, '=0') + '] 1[' + Kept(Prep, Act, Fld, '=1') + ']');
    end;

    // The row Rec stood on before Run().
    local procedure RowTemp(Pos: Text; Fld: Text; FilterText: Text) R: Text
    var
        P: TestPage "XA R3 Run";
        Host: Page "XA R3 Run";
        Line: Record "XA R3 Line";
    begin
        Log.Take();
        P.Trap();
        Host.Prep('fill');
        case Pos of
            'setrecord':
                begin
                    Line.Id := 4;
                    Host.SetRecord(Line);
                end;
            'tableview':
                begin
                    Line.SetRange(Id, 2, 5);
                    Host.SetTableView(Line);
                end;
            else
                Host.Prep(Pos);
        end;
        Host.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        if FilterText <> '' then
            R += Apply(P, Fld, FilterText);
        P.Close();
    end;

    local procedure RowStored(Pos: Text; FilterText: Text) R: Text
    var
        P: TestPage "XA R3 Stored";
        Host: Page "XA R3 Stored";
        Line: Record "XA R3 Line";
        Ids: Text;
        Guard: Integer;
    begin
        Line.Seed();
        Log.Take();
        P.Trap();
        case Pos of
            'setrecord':
                begin
                    Line.Get(4);
                    Host.SetRecord(Line);
                end;
            'tableview':
                begin
                    Line.SetRange(Id, 2, 5);
                    Host.SetTableView(Line);
                end;
            'tvlast':
                begin
                    Line.SetRange(Id, 2, 5);
                    Host.SetTableView(Line);
                    Line.FindLast();
                    Host.SetRecord(Line);
                end;
            else
                Host.Prep(Pos);
        end;
        Host.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take();
        if FilterText <> '' then begin
            P.Filter.SetFilter(IsHist, FilterText);
            R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist) + ' id=' + P.IdCtl.Value() + ':' + Log.Take();
            if P.First() then
                repeat
                    Ids += P.IdCtl.Value() + ',';
                    Guard += 1;
                until (Guard > 9) or not P.Next();
            R += ' ids=' + Ids + ':' + Log.Take();
        end;
        P.Close();
    end;

    local procedure Temp01(Pos: Text): Text
    begin
        exit('n[' + RowTemp(Pos, 'hist', '') + '] 0[' + RowTemp(Pos, 'hist', '=0') + '] 1[' + RowTemp(Pos, 'hist', '=1') + ']');
    end;

    local procedure Stored01(Pos: Text): Text
    begin
        exit('n[' + RowStored(Pos, '') + '] 0[' + RowStored(Pos, '=0') + '] 1[' + RowStored(Pos, '=1') + ']');
    end;

    local procedure Member(Fld: Text; FilterText: Text) R: Text
    var
        P: TestPage "XA R3 Run";
        Host: Page "XA R3 Run";
    begin
        Log.Take();
        P.Trap();
        Host.Prep('fill');
        Host.Run();
        R := 'pre=' + P.IdCtl.Value() + ':' + Log.Take() + Apply(P, Fld, FilterText);
        P.Close();
    end;

    // OnNewRecord pages: Trapped or OpenEdit; Fill says whether the page has rows.
    local procedure InsSub(Trapped: Boolean; Fill: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R3 New Ins Sub";
        Host: Page "XA R3 New Ins Sub";
        Ids: Text;
        Guard: Integer;
    begin
        Log.Take();
        if Trapped then begin
            P.Trap();
            Host.Run();
        end else
            P.OpenEdit();
        R := 'pre=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        if Fill then begin
            P.Fill.Invoke();
            P.GoToKey(3);
            R += ' open=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        end;
        P.Filter.SetFilter(IsHist, FilterText);
        R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist) + ' id=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ' var=' + P.VarCtl.Value() + ':' + Log.Take();
        P.Close();
    end;

    local procedure InsNoSub(Trapped: Boolean; Fill: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R3 New Ins NoSub";
        Host: Page "XA R3 New Ins NoSub";
        Ids: Text;
        Guard: Integer;
    begin
        Log.Take();
        if Trapped then begin
            P.Trap();
            Host.Run();
        end else
            P.OpenEdit();
        R := 'pre=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        if Fill then begin
            P.Fill.Invoke();
            P.GoToKey(3);
            R += ' open=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        end;
        P.Filter.SetFilter(IsHist, FilterText);
        R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist) + ' id=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ' var=' + P.VarCtl.Value() + ':' + Log.Take();
        P.Close();
    end;

    local procedure NoInsSub(Trapped: Boolean; Fill: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R3 New NoIns Sub";
        Host: Page "XA R3 New NoIns Sub";
        Ids: Text;
        Guard: Integer;
    begin
        Log.Take();
        if Trapped then begin
            P.Trap();
            Host.Run();
        end else
            P.OpenEdit();
        R := 'pre=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        if Fill then begin
            P.Fill.Invoke();
            P.GoToKey(3);
            R += ' open=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        end;
        P.Filter.SetFilter(IsHist, FilterText);
        R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist) + ' id=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ' var=' + P.VarCtl.Value() + ':' + Log.Take();
        P.Close();
    end;

    local procedure NoInsNoSub(Trapped: Boolean; Fill: Boolean; FilterText: Text) R: Text
    var
        P: TestPage "XA R3 New NoIns NoSub";
        Host: Page "XA R3 New NoIns NoSub";
        Ids: Text;
        Guard: Integer;
    begin
        Log.Take();
        if Trapped then begin
            P.Trap();
            Host.Run();
        end else
            P.OpenEdit();
        R := 'pre=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        if Fill then begin
            P.Fill.Invoke();
            P.GoToKey(3);
            R += ' open=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        end;
        P.Filter.SetFilter(IsHist, FilterText);
        R += ' set=' + Log.Take() + ' get=' + P.Filter.GetFilter(IsHist) + ' id=' + P.IdCtl.Value() + '/' + P.VarCtl.Value() + ':' + Log.Take();
        if P.First() then
            repeat
                Ids += P.IdCtl.Value() + ',';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        R += ' ids=' + Ids + ' var=' + P.VarCtl.Value() + ':' + Log.Take();
        P.Close();
    end;

    [Test] procedure Kept_None_Bool() begin Check(Same('pre=6 had=:' + NoFilterTok), Kept01('fill', '', 'hist')); end;
    [Test] procedure Kept_True_Bool() begin Check(Same(HistTok), Kept01('true', '', 'hist')); end;
    [Test] procedure Kept_False_Bool() begin Check(Same(NotHistTok), Kept01('false', '', 'hist')); end;
    [Test] procedure Kept_Text_Bool() begin Check(Same(HistTok), Kept01('text', '', 'hist')); end;
    [Test] procedure Kept_NotEqual_Bool() begin Check(Same(NotEqualTok), Kept01('ne', '', 'hist')); end;
    [Test] procedure Kept_Or_Bool() begin Check(Same('pre=6 had=Yes|No: set= get=Yes|No id=1: ids=1,2,3,4,5,6,:'), Kept01('or', '', 'hist')); end;
    [Test] procedure Kept_Range_Bool() begin Check(Same(RangeTok), Kept01('range', '', 'hist')); end;
    [Test] procedure Kept_Replaced_Bool() begin Check(Same(ReplacedTok), Kept01('true', 'replace', 'hist')); end;
    [Test] procedure Kept_Removed_Bool() begin Check(Same('pre=6 had=1: act=6 had=:' + NoFilterTok), Kept01('true', 'remove', 'hist')); end;
    [Test] procedure Kept_AddedByAction_Bool() begin Check(Same('pre=6 had=: act=5 had=0: set= get=0 id=1: ids=1,2,4,5,:'), Kept01('fill', 'replace', 'hist')); end;
    [Test] procedure Kept_Beta_Enum() begin Check(Same(HistTok), Kept01('kbeta', '', 'kind')); end;
    [Test] procedure Kept_Alpha_Enum() begin Check(Same(NotHistTok), Kept01('kalpha', '', 'kind')); end;
    [Test] procedure Kept_Text_Enum() begin Check(Same(HistTok), Kept01('ktext', '', 'kind')); end;
    [Test] procedure Kept_NotEqual_Enum() begin Check(Same(NotEqualTok), Kept01('kne', '', 'kind')); end;
    [Test] procedure Kept_Or_Enum() begin Check(Same('pre=6 had=Alpha|Beta: set= get=Alpha|Beta id=1: ids=1,2,3,4,5,6,:'), Kept01('kor', '', 'kind')); end;
    [Test] procedure Kept_Range_Enum() begin Check(Same(RangeTok), Kept01('krange', '', 'kind')); end;
    [Test] procedure Kept_Replaced_Enum() begin Check(Same(ReplacedTok), Kept01('kbeta', 'replace', 'kind')); end;
    [Test] procedure Kept_Removed_Enum() begin Check(Same('pre=6 had=1: act=6 had=:' + NoFilterTok), Kept01('kbeta', 'remove', 'kind')); end;
    [Test] procedure KeptOther_Id_Bool() begin Check(Same(OtherIdTok), Kept01('idrange', '', 'hist')); end;
    [Test] procedure KeptOther_Id_Enum() begin Check(Same(OtherIdTok), Kept01('idrange', '', 'kind')); end;
    [Test] procedure KeptOther_Kind_Bool() begin Check(Same(OtherFieldTok), Kept01('kbeta', '', 'hist')); end;
    [Test] procedure KeptOther_Hist_Enum() begin Check(Same(OtherFieldTok), Kept01('true', '', 'kind')); end;

    [Test] procedure RowTemp_None() begin Check(Row('6', NoFilterTok), Temp01('fill')); end;
    [Test] procedure RowTemp_First() begin Check(Row('1', NoFilterTok), Temp01('first')); end;
    [Test] procedure RowTemp_Middle() begin Check(Row('3', NoFilterTok), Temp01('mid')); end;
    [Test] procedure RowTemp_Fourth() begin Check(Row('4', NoFilterTok), Temp01('mid4')); end;
    [Test] procedure RowTemp_FindLast() begin Check(Row('6', NoFilterTok), Temp01('findlast')); end;
    [Test] procedure RowTemp_Outside() begin Check(Row('5', ViewTok), Temp01('outside')); end;
    [Test] procedure RowTemp_SetRecord() begin Check(Row('4', NoFilterTok), Temp01('setrecord')); end;
    [Test] procedure RowTemp_SetTableView() begin Check(Row('5', ViewTok), Temp01('tableview')); end;
    [Test] procedure RowStored_None() begin Check(Row('1', NoFilterTok), Stored01('')); end;
    [Test] procedure RowStored_First() begin Check(Row('1', NoFilterTok), Stored01('first')); end;
    [Test] procedure RowStored_Middle() begin Check(Row('3', NoFilterTok), Stored01('mid')); end;
    [Test] procedure RowStored_Fourth() begin Check(Row('4', NoFilterTok), Stored01('mid4')); end;
    [Test] procedure RowStored_FindLast() begin Check(Row('6', NoFilterTok), Stored01('findlast')); end;
    [Test] procedure RowStored_Outside() begin Check(Row('5', ViewTok), Stored01('outside')); end;
    [Test] procedure RowStored_SetRecord() begin Check(Row('4', NoFilterTok), Stored01('setrecord')); end;
    [Test] procedure RowStored_SetTableView() begin Check(Row('2', ViewTok), Stored01('tableview')); end;
    [Test] procedure RowStored_TableViewAndRecord() begin Check(Row('5', ViewTok), Stored01('tvlast')); end;

    [Test] procedure New_InsSub_Edit() begin Check(Same(InsTok), '0[' + InsSub(false, true, '=0') + '] 1[' + InsSub(false, true, '=1') + ']'); end;
    [Test] procedure New_InsSub_Trap() begin Check(Same(InsTok), '0[' + InsSub(true, true, '=0') + '] 1[' + InsSub(true, true, '=1') + ']'); end;
    [Test] procedure New_InsNoSub_Edit() begin Check(Same(InsTok), '0[' + InsNoSub(false, true, '=0') + '] 1[' + InsNoSub(false, true, '=1') + ']'); end;
    [Test] procedure New_InsNoSub_Trap() begin Check(Same(InsTok), '0[' + InsNoSub(true, true, '=0') + '] 1[' + InsNoSub(true, true, '=1') + ']'); end;
    [Test] procedure New_NoInsSub_Edit() begin Check(Same(NoInsTok), '0[' + NoInsSub(false, true, '=0') + '] 1[' + NoInsSub(false, true, '=1') + ']'); end;
    [Test] procedure New_NoInsSub_Trap() begin Check(Same(NoInsTok), '0[' + NoInsSub(true, true, '=0') + '] 1[' + NoInsSub(true, true, '=1') + ']'); end;
    [Test] procedure New_NoInsNoSub_Edit() begin Check(Same(NoInsTok), '0[' + NoInsNoSub(false, true, '=0') + '] 1[' + NoInsNoSub(false, true, '=1') + ']'); end;
    [Test] procedure New_NoInsNoSub_Trap() begin Check(Same(NoInsTok), '0[' + NoInsNoSub(true, true, '=0') + '] 1[' + NoInsNoSub(true, true, '=1') + ']'); end;
    [Test] procedure NewEmpty_InsSub_Edit() begin Check(EmptyInsTok, InsSub(false, false, '=1')); end;
    [Test] procedure NewEmpty_InsSub_Trap() begin Check(EmptyInsTok, InsSub(true, false, '=1')); end;
    [Test] procedure NewEmpty_InsNoSub_Edit() begin Check(EmptyInsTok, InsNoSub(false, false, '=1')); end;
    [Test] procedure NewEmpty_InsNoSub_Trap() begin Check(EmptyInsTok, InsNoSub(true, false, '=1')); end;
    [Test] procedure NewEmpty_NoInsSub_Edit() begin Check(EmptyNoInsTok, NoInsSub(false, false, '=1')); end;
    [Test] procedure NewEmpty_NoInsSub_Trap() begin Check(EmptyNoInsTok, NoInsSub(true, false, '=1')); end;
    [Test] procedure NewEmpty_NoInsNoSub_Edit() begin Check(EmptyNoInsTok, NoInsNoSub(false, false, '=1')); end;
    [Test] procedure NewEmpty_NoInsNoSub_Trap() begin Check(EmptyNoInsTok, NoInsNoSub(true, false, '=1')); end;

    [Test] procedure Member_Two_0() begin Check('pre=6:' + NoFilterTok, Member('two', '=0')); end;
    [Test] procedure Member_Two_1() begin Check('pre=6:' + NoFilterTok, Member('two', '=1')); end;
    [Test] procedure Member_Two_7() begin Check('pre=6:' + NoFilterTok, Member('two', '=7')); end;
    [Test] procedure Member_Three_0() begin Check('pre=6:' + NoFilterTok, Member('kind', '=0')); end;
    [Test] procedure Member_Three_1() begin Check('pre=6:' + NoFilterTok, Member('kind', '=1')); end;
    [Test] procedure Member_Three_2() begin Check('pre=6:' + NoFilterTok, Member('kind', '=2')); end;
    [Test] procedure Member_Three_7() begin Check('pre=6:' + NoFilterTok, Member('kind', '=7')); end;
    [Test] procedure Member_Many_0() begin Check('pre=6:' + NoFilterTok, Member('many', '=0')); end;
    [Test] procedure Member_Many_1() begin Check('pre=6:' + NoFilterTok, Member('many', '=1')); end;
    [Test] procedure Member_Many_5() begin Check('pre=6:' + NoFilterTok, Member('many', '=5')); end;
    [Test] procedure Member_Many_9() begin Check('pre=6:' + NoFilterTok, Member('many', '=9')); end;
    [Test] procedure Member_Gap_0() begin Check('pre=6:' + NoFilterTok, Member('gap', '=0')); end;
    [Test] procedure Member_Gap_1() begin Check('pre=6:' + NoFilterTok, Member('gap', '=1')); end;
    [Test] procedure Member_Gap_5() begin Check('pre=6:' + NoFilterTok, Member('gap', '=5')); end;
    [Test] procedure Member_Gap_2() begin Check('pre=6:' + NoFilterTok, Member('gap', '=2')); end;
    [Test] procedure Member_NoZero_0() begin Check('pre=6:' + NoFilterTok, Member('nozero', '=0')); end;
    [Test] procedure Member_NoZero_1() begin Check('pre=6:' + NoFilterTok, Member('nozero', '=1')); end;
}
