// A control trigger changes the row (drill-down with Rec.Modify(true)), then the test moves, refuses or closes.
// Each test compares the whole trace. Not asserted, because BC raises a NullReferenceException: Edit().Invoke
// after a refused move on a list and a card, and View().Invoke on the list.
// Steps: O OpenView, OE OpenEdit, OL OpenView on a page that opens on its last row, DD drill-down, Q stop reading the
// controls after each step, GRn GoToRecord of row n, GKn GoToKey(n), FF2/FFC FindFirstField 'new2'/'changed', FN3
// FindNextField 'new3', EXP Expand, FL23/FL13 Filter.SetFilter, VIEW/EDIT/OK/CANCEL invoke that action, READ reads
// Status, SV SetValue, ACT a page action, NEW New(), KEY Filter.SetCurrentKey, LAST/PREV move, FP1/FPC/FP9
// FindPreviousField 'new1'/'changed'/'none', FP1U/FN3U FindPreviousField 'new1'/FindNextField 'new3', result unused.
codeunit 95001 "LT CRN Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT CRN Log";

    // Removes the fixture rows first, so no committed row stays after the last test; the trace is already recorded.
    local procedure V(Cell: Text; Expected: Text)
    var
        Row: Record "LT CRN Row";
    begin
        Row.DeleteAll();
        Commit();
        if L.Trace() <> Expected then
            Error('%1: expected <%2> but the trace was <%3>', Cell, Expected, L.Trace());
    end;

    local procedure HLR(Ops: Text)
    var
        P: TestPage "LT CRN LR";
        Row: Record "LT CRN Row";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'GR1':
                    begin asserterror begin Row."No." := 1; L.Add(Format(P.GoToRecord(Row))); L.Err(); Error('~'); end; L.After_(false); end;
                'GR3':
                    begin asserterror begin Row."No." := 3; L.Add(Format(P.GoToRecord(Row))); L.Err(); Error('~'); end; L.After_(false); end;
                'GK1':
                    begin asserterror begin L.Add(Format(P.GoToKey(1))); L.Err(); Error('~'); end; L.After_(false); end;
                'GK3':
                    begin asserterror begin L.Add(Format(P.GoToKey(3))); L.Err(); Error('~'); end; L.After_(false); end;
                'FF2':
                    begin asserterror begin L.Add(Format(P.FindFirstField(P.Status, 'new2'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FFC':
                    begin asserterror begin L.Add(Format(P.FindFirstField(P.Status, 'changed'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FN3':
                    begin asserterror begin L.Add(Format(P.FindNextField(P.Status, 'new3'))); L.Err(); Error('~'); end; L.After_(false); end;
                'EXP':
                    begin asserterror begin P.Expand(true); L.Err(); Error('~'); end; L.After_(false); end;
                'FL23':
                    begin asserterror begin P.Filter.SetFilter("No.", '2..3'); L.Err(); Error('~'); end; L.After_(false); end;
                'FL13':
                    begin asserterror begin P.Filter.SetFilter("No.", '1..3'); L.Err(); Error('~'); end; L.After_(false); end;
                'Q':
                    Quiet := true;
                'READ':
                    begin asserterror begin L.Add(P.Status.Value()); L.Err(); Error('~'); end; L.After_(false); end;
                'OE':
                    begin P.OpenEdit(); L.SetOpen(true); end;
                'SV':
                    begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'ACT':
                    begin asserterror begin P.X.Invoke(); L.Err(); Error('~'); end; L.After_(false); end;
                'PREV':
                    L.Add(Format(P.Previous()));
                'DM':
                    begin asserterror begin P.DM.Drilldown(); L.Err(); Error('~'); end; L.After_(false); end;
                'DN':
                    begin asserterror begin P.DN.Drilldown(); L.Err(); Error('~'); end; L.After_(false); end;
                'DU':
                    begin asserterror begin P.DU.Drilldown(); L.Err(); Error('~'); end; L.After_(false); end;
                'AM':
                    begin asserterror begin P.AM.AssistEdit(); L.Err(); Error('~'); end; L.After_(false); end;
                'AN':
                    begin asserterror begin P.AN.AssistEdit(); L.Err(); Error('~'); end; L.After_(false); end;
                'AU':
                    begin asserterror begin P.AU.AssistEdit(); L.Err(); Error('~'); end; L.After_(false); end;
                'KM':
                    begin asserterror begin P.KM.Lookup(); L.Err(); Error('~'); end; L.After_(false); end;
                'KN':
                    begin asserterror begin P.KN.Lookup(); L.Err(); Error('~'); end; L.After_(false); end;
                'KU':
                    begin asserterror begin P.KU.Lookup(); L.Err(); Error('~'); end; L.After_(false); end;
                'ASC':
                    begin asserterror begin P.Filter.Ascending(false); L.Err(); Error('~'); end; L.After_(false); end;
                'FFU2':
                    begin asserterror begin P.FindFirstField(P.No, 2); L.Err(); Error('~'); end; L.After_(false); end;
                'FFUX':
                    begin asserterror begin P.FindFirstField(P.Status, 'none'); L.Err(); Error('~'); end; L.After_(false); end;
                'FFUC':
                    begin asserterror begin P.FindFirstField(P.Status, 'changed'); L.Err(); Error('~'); end; L.After_(false); end;
                'GRU1':
                    begin asserterror begin Row."No." := 1; P.GoToRecord(Row); L.Err(); Error('~'); end; L.After_(false); end;
                'GRU2':
                    begin asserterror begin Row."No." := 2; P.GoToRecord(Row); L.Err(); Error('~'); end; L.After_(false); end;
                'GRU9':
                    begin asserterror begin Row."No." := 9; P.GoToRecord(Row); L.Err(); Error('~'); end; L.After_(false); end;
                'GKU2':
                    begin asserterror begin P.GoToKey(2); L.Err(); Error('~'); end; L.After_(false); end;
                'GKU9':
                    begin asserterror begin P.GoToKey(9); L.Err(); Error('~'); end; L.After_(false); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HCR(Ops: Text)
    var
        P: TestPage "LT CRN CR";
        Row: Record "LT CRN Row";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'GR1':
                    begin asserterror begin Row."No." := 1; L.Add(Format(P.GoToRecord(Row))); L.Err(); Error('~'); end; L.After_(false); end;
                'GR3':
                    begin asserterror begin Row."No." := 3; L.Add(Format(P.GoToRecord(Row))); L.Err(); Error('~'); end; L.After_(false); end;
                'GK1':
                    begin asserterror begin L.Add(Format(P.GoToKey(1))); L.Err(); Error('~'); end; L.After_(false); end;
                'GK3':
                    begin asserterror begin L.Add(Format(P.GoToKey(3))); L.Err(); Error('~'); end; L.After_(false); end;
                'FF2':
                    begin asserterror begin L.Add(Format(P.FindFirstField(P.Status, 'new2'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FFC':
                    begin asserterror begin L.Add(Format(P.FindFirstField(P.Status, 'changed'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FN3':
                    begin asserterror begin L.Add(Format(P.FindNextField(P.Status, 'new3'))); L.Err(); Error('~'); end; L.After_(false); end;
                'EXP':
                    begin asserterror begin P.Expand(true); L.Err(); Error('~'); end; L.After_(false); end;
                'FL23':
                    begin asserterror begin P.Filter.SetFilter("No.", '2..3'); L.Err(); Error('~'); end; L.After_(false); end;
                'FL13':
                    begin asserterror begin P.Filter.SetFilter("No.", '1..3'); L.Err(); Error('~'); end; L.After_(false); end;
                'VIEW':
                    begin asserterror begin P.View().Invoke(); L.Err(); Error('~'); end; L.After_(false); end;
                'Q':
                    Quiet := true;
                'READ':
                    begin asserterror begin L.Add(P.Status.Value()); L.Err(); Error('~'); end; L.After_(false); end;
                'OE':
                    begin P.OpenEdit(); L.SetOpen(true); end;
                'SV':
                    begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'ACT':
                    begin asserterror begin P.X.Invoke(); L.Err(); Error('~'); end; L.After_(false); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'OL':
                    begin L.OpenOnLast(); P.OpenView(); L.SetOpen(true); end;
                'PREV':
                    L.Add(Format(P.Previous()));
                'DM':
                    begin asserterror begin P.DM.Drilldown(); L.Err(); Error('~'); end; L.After_(false); end;
                'DN':
                    begin asserterror begin P.DN.Drilldown(); L.Err(); Error('~'); end; L.After_(false); end;
                'DU':
                    begin asserterror begin P.DU.Drilldown(); L.Err(); Error('~'); end; L.After_(false); end;
                'AM':
                    begin asserterror begin P.AM.AssistEdit(); L.Err(); Error('~'); end; L.After_(false); end;
                'AN':
                    begin asserterror begin P.AN.AssistEdit(); L.Err(); Error('~'); end; L.After_(false); end;
                'AU':
                    begin asserterror begin P.AU.AssistEdit(); L.Err(); Error('~'); end; L.After_(false); end;
                'KM':
                    begin asserterror begin P.KM.Lookup(); L.Err(); Error('~'); end; L.After_(false); end;
                'KN':
                    begin asserterror begin P.KN.Lookup(); L.Err(); Error('~'); end; L.After_(false); end;
                'KU':
                    begin asserterror begin P.KU.Lookup(); L.Err(); Error('~'); end; L.After_(false); end;
                'ASC':
                    begin asserterror begin P.Filter.Ascending(false); L.Err(); Error('~'); end; L.After_(false); end;
                'FFU2':
                    begin asserterror begin P.FindFirstField(P.No, 2); L.Err(); Error('~'); end; L.After_(false); end;
                'FFUX':
                    begin asserterror begin P.FindFirstField(P.Status, 'none'); L.Err(); Error('~'); end; L.After_(false); end;
                'FFUC':
                    begin asserterror begin P.FindFirstField(P.Status, 'changed'); L.Err(); Error('~'); end; L.After_(false); end;
                'GRU1':
                    begin asserterror begin Row."No." := 1; P.GoToRecord(Row); L.Err(); Error('~'); end; L.After_(false); end;
                'GRU2':
                    begin asserterror begin Row."No." := 2; P.GoToRecord(Row); L.Err(); Error('~'); end; L.After_(false); end;
                'GRU9':
                    begin asserterror begin Row."No." := 9; P.GoToRecord(Row); L.Err(); Error('~'); end; L.After_(false); end;
                'GKU2':
                    begin asserterror begin P.GoToKey(2); L.Err(); Error('~'); end; L.After_(false); end;
                'GKU9':
                    begin asserterror begin P.GoToKey(9); L.Err(); Error('~'); end; L.After_(false); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HBR(Ops: Text)
    var
        P: TestPage "LT CRN BR";
        Row: Record "LT CRN Row";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        L.FillDb();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'GR3':
                    begin asserterror begin Row."No." := 3; L.Add(Format(P.GoToRecord(Row))); L.Err(); Error('~'); end; L.After_(false); end;
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'GK3':
                    begin asserterror begin L.Add(Format(P.GoToKey(3))); L.Err(); Error('~'); end; L.After_(false); end;
                'FF2':
                    begin asserterror begin L.Add(Format(P.FindFirstField(P.Status, 'new2'))); L.Err(); Error('~'); end; L.After_(false); end;
                'LAST':
                    L.Add(Format(P.Last()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
        L.Db();
    end;

    local procedure HAS(Ops: Text)
    var
        P: TestPage "LT CRN AS";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HAR(Ops: Text)
    var
        P: TestPage "LT CRN AR";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
                'OK':
                    begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEW':
                    begin asserterror begin P.New(); L.Err(); Error('~'); end; L.After_(false); end;
                'KEY':
                    begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); Error('~'); end; L.After_(false); end;
                'CANCEL':
                    begin asserterror begin P.Cancel().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HAX(Ops: Text)
    var
        P: TestPage "LT CRN AX";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HGS(Ops: Text)
    var
        P: TestPage "LT CRN GS";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HGR(Ops: Text)
    var
        P: TestPage "LT CRN GR";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
                'OK':
                    begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEW':
                    begin asserterror begin P.New(); L.Err(); Error('~'); end; L.After_(false); end;
                'KEY':
                    begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); Error('~'); end; L.After_(false); end;
                'CANCEL':
                    begin asserterror begin P.Cancel().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HGX(Ops: Text)
    var
        P: TestPage "LT CRN GX";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HES(Ops: Text)
    var
        P: TestPage "LT CRN ES";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HER(Ops: Text)
    var
        P: TestPage "LT CRN ER";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
                'OK':
                    begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEW':
                    begin asserterror begin P.New(); L.Err(); Error('~'); end; L.After_(false); end;
                'KEY':
                    begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); Error('~'); end; L.After_(false); end;
                'CANCEL':
                    begin asserterror begin P.Cancel().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HEX(Ops: Text)
    var
        P: TestPage "LT CRN EX";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HPS(Ops: Text)
    var
        P: TestPage "LT CRN PS";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HPR(Ops: Text)
    var
        P: TestPage "LT CRN PR";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
                'OK':
                    begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEW':
                    begin asserterror begin P.New(); L.Err(); Error('~'); end; L.After_(false); end;
                'KEY':
                    begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); Error('~'); end; L.After_(false); end;
                'CANCEL':
                    begin asserterror begin P.Cancel().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'PNEXT':
                    begin asserterror begin L.Add(Format(P.Lines.Next())); L.Add('part ' + P.Lines.No.Value() + ':' + P.Lines.Status.Value()); L.Err(); Error('~'); end; L.After_(false); end;
                'PLAST':
                    begin asserterror begin L.Add(Format(P.Lines.Last())); L.Add('part ' + P.Lines.No.Value() + ':' + P.Lines.Status.Value()); L.Err(); Error('~'); end; L.After_(false); end;
                'PSV':
                    begin asserterror begin P.Lines.Status.SetValue('typed'); L.Add('part ' + P.Lines.No.Value() + ':' + P.Lines.Status.Value()); L.Err(); Error('~'); end; L.After_(false); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HPX(Ops: Text)
    var
        P: TestPage "LT CRN PX";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HCS(Ops: Text)
    var
        P: TestPage "LT CRN CS";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'OL':
                    begin L.OpenOnLast(); P.OpenView(); L.SetOpen(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HBS(Ops: Text)
    var
        P: TestPage "LT CRN BS";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        L.FillDb();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
        L.Db();
    end;

    local procedure HCX(Ops: Text)
    var
        P: TestPage "LT CRN CX";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'OL':
                    begin L.OpenOnLast(); P.OpenView(); L.SetOpen(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HBX(Ops: Text)
    var
        P: TestPage "LT CRN BX";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        L.FillDb();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
        L.Db();
    end;

    local procedure HLRN(Ops: Text)
    var
        P: TestPage "LT CRN LRN";
        Row: Record "LT CRN Row";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'GR1':
                    begin asserterror begin Row."No." := 1; L.Add(Format(P.GoToRecord(Row))); L.Err(); Error('~'); end; L.After_(false); end;
                'GR3':
                    begin asserterror begin Row."No." := 3; L.Add(Format(P.GoToRecord(Row))); L.Err(); Error('~'); end; L.After_(false); end;
                'GK1':
                    begin asserterror begin L.Add(Format(P.GoToKey(1))); L.Err(); Error('~'); end; L.After_(false); end;
                'GK3':
                    begin asserterror begin L.Add(Format(P.GoToKey(3))); L.Err(); Error('~'); end; L.After_(false); end;
                'FF2':
                    begin asserterror begin L.Add(Format(P.FindFirstField(P.Status, 'new2'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FFC':
                    begin asserterror begin L.Add(Format(P.FindFirstField(P.Status, 'changed'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FN3':
                    begin asserterror begin L.Add(Format(P.FindNextField(P.Status, 'new3'))); L.Err(); Error('~'); end; L.After_(false); end;
                'EXP':
                    begin asserterror begin P.Expand(true); L.Err(); Error('~'); end; L.After_(false); end;
                'FL23':
                    begin asserterror begin P.Filter.SetFilter("No.", '2..3'); L.Err(); Error('~'); end; L.After_(false); end;
                'FL13':
                    begin asserterror begin P.Filter.SetFilter("No.", '1..3'); L.Err(); Error('~'); end; L.After_(false); end;
                'Q':
                    Quiet := true;
                'READ':
                    begin asserterror begin L.Add(P.Status.Value()); L.Err(); Error('~'); end; L.After_(false); end;
                'OE':
                    begin P.OpenEdit(); L.SetOpen(true); end;
                'SV':
                    begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'ACT':
                    begin asserterror begin P.X.Invoke(); L.Err(); Error('~'); end; L.After_(false); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'PREV':
                    L.Add(Format(P.Previous()));
                'FP1':
                    begin asserterror begin L.Add(Format(P.FindPreviousField(P.Status, 'new1'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FPC':
                    begin asserterror begin L.Add(Format(P.FindPreviousField(P.Status, 'changed'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FP9':
                    begin asserterror begin L.Add(Format(P.FindPreviousField(P.Status, 'none'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FP1U':
                    begin asserterror begin P.FindPreviousField(P.Status, 'new1'); L.Err(); Error('~'); end; L.After_(false); end;
                'FN3U':
                    begin asserterror begin P.FindNextField(P.Status, 'new3'); L.Err(); Error('~'); end; L.After_(false); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HCRN(Ops: Text)
    var
        P: TestPage "LT CRN CRN";
        Row: Record "LT CRN Row";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'GR1':
                    begin asserterror begin Row."No." := 1; L.Add(Format(P.GoToRecord(Row))); L.Err(); Error('~'); end; L.After_(false); end;
                'GR3':
                    begin asserterror begin Row."No." := 3; L.Add(Format(P.GoToRecord(Row))); L.Err(); Error('~'); end; L.After_(false); end;
                'GK1':
                    begin asserterror begin L.Add(Format(P.GoToKey(1))); L.Err(); Error('~'); end; L.After_(false); end;
                'GK3':
                    begin asserterror begin L.Add(Format(P.GoToKey(3))); L.Err(); Error('~'); end; L.After_(false); end;
                'FF2':
                    begin asserterror begin L.Add(Format(P.FindFirstField(P.Status, 'new2'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FFC':
                    begin asserterror begin L.Add(Format(P.FindFirstField(P.Status, 'changed'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FN3':
                    begin asserterror begin L.Add(Format(P.FindNextField(P.Status, 'new3'))); L.Err(); Error('~'); end; L.After_(false); end;
                'EXP':
                    begin asserterror begin P.Expand(true); L.Err(); Error('~'); end; L.After_(false); end;
                'FL23':
                    begin asserterror begin P.Filter.SetFilter("No.", '2..3'); L.Err(); Error('~'); end; L.After_(false); end;
                'FL13':
                    begin asserterror begin P.Filter.SetFilter("No.", '1..3'); L.Err(); Error('~'); end; L.After_(false); end;
                'VIEW':
                    begin asserterror begin P.View().Invoke(); L.Err(); Error('~'); end; L.After_(false); end;
                'Q':
                    Quiet := true;
                'READ':
                    begin asserterror begin L.Add(P.Status.Value()); L.Err(); Error('~'); end; L.After_(false); end;
                'OE':
                    begin P.OpenEdit(); L.SetOpen(true); end;
                'SV':
                    begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'ACT':
                    begin asserterror begin P.X.Invoke(); L.Err(); Error('~'); end; L.After_(false); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'OL':
                    begin L.OpenOnLast(); P.OpenView(); L.SetOpen(true); end;
                'PREV':
                    L.Add(Format(P.Previous()));
                'FP1':
                    begin asserterror begin L.Add(Format(P.FindPreviousField(P.Status, 'new1'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FPC':
                    begin asserterror begin L.Add(Format(P.FindPreviousField(P.Status, 'changed'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FP9':
                    begin asserterror begin L.Add(Format(P.FindPreviousField(P.Status, 'none'))); L.Err(); Error('~'); end; L.After_(false); end;
                'FP1U':
                    begin asserterror begin P.FindPreviousField(P.Status, 'new1'); L.Err(); Error('~'); end; L.After_(false); end;
                'FN3U':
                    begin asserterror begin P.FindNextField(P.Status, 'new3'); L.Err(); Error('~'); end; L.After_(false); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HBRN(Ops: Text)
    var
        P: TestPage "LT CRN BRN";
        Row: Record "LT CRN Row";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        L.FillDb();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'GR3':
                    begin asserterror begin Row."No." := 3; L.Add(Format(P.GoToRecord(Row))); L.Err(); Error('~'); end; L.After_(false); end;
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'GK3':
                    begin asserterror begin L.Add(Format(P.GoToKey(3))); L.Err(); Error('~'); end; L.After_(false); end;
                'FF2':
                    begin asserterror begin L.Add(Format(P.FindFirstField(P.Status, 'new2'))); L.Err(); Error('~'); end; L.After_(false); end;
                'LAST':
                    L.Add(Format(P.Last()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
        L.Db();
    end;

    local procedure HASN(Ops: Text)
    var
        P: TestPage "LT CRN ASN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HARN(Ops: Text)
    var
        P: TestPage "LT CRN ARN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
                'OK':
                    begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEW':
                    begin asserterror begin P.New(); L.Err(); Error('~'); end; L.After_(false); end;
                'KEY':
                    begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); Error('~'); end; L.After_(false); end;
                'CANCEL':
                    begin asserterror begin P.Cancel().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HAXN(Ops: Text)
    var
        P: TestPage "LT CRN AXN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HGSN(Ops: Text)
    var
        P: TestPage "LT CRN GSN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HGRN(Ops: Text)
    var
        P: TestPage "LT CRN GRN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
                'OK':
                    begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEW':
                    begin asserterror begin P.New(); L.Err(); Error('~'); end; L.After_(false); end;
                'KEY':
                    begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); Error('~'); end; L.After_(false); end;
                'CANCEL':
                    begin asserterror begin P.Cancel().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HGXN(Ops: Text)
    var
        P: TestPage "LT CRN GXN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HESN(Ops: Text)
    var
        P: TestPage "LT CRN ESN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HERN(Ops: Text)
    var
        P: TestPage "LT CRN ERN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
                'OK':
                    begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEW':
                    begin asserterror begin P.New(); L.Err(); Error('~'); end; L.After_(false); end;
                'KEY':
                    begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); Error('~'); end; L.After_(false); end;
                'CANCEL':
                    begin asserterror begin P.Cancel().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HEXN(Ops: Text)
    var
        P: TestPage "LT CRN EXN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HPSN(Ops: Text)
    var
        P: TestPage "LT CRN PSN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HPRN(Ops: Text)
    var
        P: TestPage "LT CRN PRN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
                'OK':
                    begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEW':
                    begin asserterror begin P.New(); L.Err(); Error('~'); end; L.After_(false); end;
                'KEY':
                    begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); Error('~'); end; L.After_(false); end;
                'CANCEL':
                    begin asserterror begin P.Cancel().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HPXN(Ops: Text)
    var
        P: TestPage "LT CRN PXN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEXT':
                    L.Add(Format(P.Next()));
                'FIRST':
                    L.Add(Format(P.First()));
                'PREV':
                    L.Add(Format(P.Previous()));
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HCSN(Ops: Text)
    var
        P: TestPage "LT CRN CSN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'OL':
                    begin L.OpenOnLast(); P.OpenView(); L.SetOpen(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HBSN(Ops: Text)
    var
        P: TestPage "LT CRN BSN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        L.FillDb();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
        L.Db();
    end;

    local procedure HCXN(Ops: Text)
    var
        P: TestPage "LT CRN CXN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
                'OL':
                    begin L.OpenOnLast(); P.OpenView(); L.SetOpen(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure HBXN(Ops: Text)
    var
        P: TestPage "LT CRN BXN";
        O: Text;
        Quiet: Boolean;
    begin
        L.Start();
        L.FillDb();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O':
                    begin P.OpenView(); L.SetOpen(true); end;
                'LAST':
                    L.Add(Format(P.Last()));
                'DD':
                    P.DD.Drilldown();
                'NEXT':
                    L.Add(Format(P.Next()));
                'CLOSE':
                    begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() and not Quiet then
                L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
        L.Db();
    end;

    [Test]
    procedure LR_NONE_Next()
    begin
        HLR('O,DD,NEXT,NEXT');
        V('LR_NONE_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_NONE_Close()
    begin
        HLR('O,DD,NEXT,CLOSE');
        V('LR_NONE_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_GR1_Next()
    begin
        HLR('O,DD,NEXT,GR1,NEXT');
        V('LR_GR1_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR1|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_GR1_Close()
    begin
        HLR('O,DD,NEXT,GR1,CLOSE');
        V('LR_GR1_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR1|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_GR3_Next()
    begin
        HLR('O,DD,NEXT,GR3,NEXT');
        V('LR_GR3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_GR3_Close()
    begin
        HLR('O,DD,NEXT,GR3,CLOSE');
        V('LR_GR3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_GK1_Next()
    begin
        HLR('O,DD,NEXT,GK1,NEXT');
        V('LR_GK1_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK1|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_GK1_Close()
    begin
        HLR('O,DD,NEXT,GK1,CLOSE');
        V('LR_GK1_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK1|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_GK3_Next()
    begin
        HLR('O,DD,NEXT,GK3,NEXT');
        V('LR_GK3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_GK3_Close()
    begin
        HLR('O,DD,NEXT,GK3,CLOSE');
        V('LR_GK3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_FF2_Next()
    begin
        HLR('O,DD,NEXT,FF2,NEXT');
        V('LR_FF2_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_FF2_Close()
    begin
        HLR('O,DD,NEXT,FF2,CLOSE');
        V('LR_FF2_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_FFC_Next()
    begin
        HLR('O,DD,NEXT,FFC,NEXT');
        V('LR_FFC_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FFC|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_FFC_Close()
    begin
        HLR('O,DD,NEXT,FFC,CLOSE');
        V('LR_FFC_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FFC|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_FN3_Next()
    begin
        HLR('O,DD,NEXT,FN3,NEXT');
        V('LR_FN3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FN3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_FN3_Close()
    begin
        HLR('O,DD,NEXT,FN3,CLOSE');
        V('LR_FN3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FN3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_EXP_Next()
    begin
        HLR('O,DD,NEXT,EXP,NEXT');
        V('LR_EXP_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|EXP|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_EXP_Close()
    begin
        HLR('O,DD,NEXT,EXP,CLOSE');
        V('LR_EXP_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|EXP|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_FL23_Next()
    begin
        HLR('O,DD,NEXT,FL23,NEXT');
        V('LR_FL23_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL23|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_FL23_Close()
    begin
        HLR('O,DD,NEXT,FL23,CLOSE');
        V('LR_FL23_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL23|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_FL13_Next()
    begin
        HLR('O,DD,NEXT,FL13,NEXT');
        V('LR_FL13_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL13|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_FL13_Close()
    begin
        HLR('O,DD,NEXT,FL13,CLOSE');
        V('LR_FL13_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL13|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_READ_Next()
    begin
        HLR('Q,O,DD,NEXT,READ,NEXT');
        V('LR_READ_Next', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|READ|changed|NEXT|No|');
    end;

    [Test]
    procedure LR_READ_Close()
    begin
        HLR('Q,O,DD,NEXT,READ,CLOSE');
        V('LR_READ_Close', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|READ|changed|CLOSE|');
    end;

    [Test]
    procedure LR_SV_Next()
    begin
        HLR('OE,DD,NEXT,SV,NEXT');
        V('LR_SV_Next', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|SV|1:typed|NEXT|No|1:typed|');
    end;

    [Test]
    procedure LR_SV_Close()
    begin
        HLR('OE,DD,NEXT,SV,CLOSE');
        V('LR_SV_Close', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|SV|1:typed|CLOSE|');
    end;

    [Test]
    procedure LR_ACT_Next()
    begin
        HLR('O,DD,NEXT,ACT,NEXT');
        V('LR_ACT_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|ACT|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LR_ACT_Close()
    begin
        HLR('O,DD,NEXT,ACT,CLOSE');
        V('LR_ACT_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|ACT|1:changed|CLOSE|');
    end;

    [Test]
    procedure LR_QUIET_Next()
    begin
        HLR('Q,O,DD,NEXT,NEXT');
        V('LR_QUIET_Next', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|NEXT|No|');
    end;

    [Test]
    procedure LR_QUIET_Close()
    begin
        HLR('Q,O,DD,NEXT,CLOSE');
        V('LR_QUIET_Close', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|CLOSE|');
    end;

    [Test]
    procedure CR_NONE_Next()
    begin
        HCR('O,DD,NEXT,NEXT');
        V('CR_NONE_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_NONE_Close()
    begin
        HCR('O,DD,NEXT,CLOSE');
        V('CR_NONE_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_GR1_Next()
    begin
        HCR('O,DD,NEXT,GR1,NEXT');
        V('CR_GR1_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR1|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_GR1_Close()
    begin
        HCR('O,DD,NEXT,GR1,CLOSE');
        V('CR_GR1_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR1|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_GR3_Next()
    begin
        HCR('O,DD,NEXT,GR3,NEXT');
        V('CR_GR3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_GR3_Close()
    begin
        HCR('O,DD,NEXT,GR3,CLOSE');
        V('CR_GR3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_GK1_Next()
    begin
        HCR('O,DD,NEXT,GK1,NEXT');
        V('CR_GK1_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK1|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_GK1_Close()
    begin
        HCR('O,DD,NEXT,GK1,CLOSE');
        V('CR_GK1_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK1|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_GK3_Next()
    begin
        HCR('O,DD,NEXT,GK3,NEXT');
        V('CR_GK3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_GK3_Close()
    begin
        HCR('O,DD,NEXT,GK3,CLOSE');
        V('CR_GK3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_FF2_Next()
    begin
        HCR('O,DD,NEXT,FF2,NEXT');
        V('CR_FF2_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_FF2_Close()
    begin
        HCR('O,DD,NEXT,FF2,CLOSE');
        V('CR_FF2_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_FFC_Next()
    begin
        HCR('O,DD,NEXT,FFC,NEXT');
        V('CR_FFC_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FFC|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_FFC_Close()
    begin
        HCR('O,DD,NEXT,FFC,CLOSE');
        V('CR_FFC_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FFC|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_FN3_Next()
    begin
        HCR('O,DD,NEXT,FN3,NEXT');
        V('CR_FN3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FN3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_FN3_Close()
    begin
        HCR('O,DD,NEXT,FN3,CLOSE');
        V('CR_FN3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FN3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_EXP_Next()
    begin
        HCR('O,DD,NEXT,EXP,NEXT');
        V('CR_EXP_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|EXP|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_EXP_Close()
    begin
        HCR('O,DD,NEXT,EXP,CLOSE');
        V('CR_EXP_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|EXP|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_FL23_Next()
    begin
        HCR('O,DD,NEXT,FL23,NEXT');
        V('CR_FL23_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL23|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_FL23_Close()
    begin
        HCR('O,DD,NEXT,FL23,CLOSE');
        V('CR_FL23_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL23|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_FL13_Next()
    begin
        HCR('O,DD,NEXT,FL13,NEXT');
        V('CR_FL13_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL13|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_FL13_Close()
    begin
        HCR('O,DD,NEXT,FL13,CLOSE');
        V('CR_FL13_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL13|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_VIEW_Next()
    begin
        HCR('O,DD,NEXT,VIEW,NEXT');
        V('CR_VIEW_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|VIEW|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_VIEW_Close()
    begin
        HCR('O,DD,NEXT,VIEW,CLOSE');
        V('CR_VIEW_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|VIEW|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_READ_Next()
    begin
        HCR('Q,O,DD,NEXT,READ,NEXT');
        V('CR_READ_Next', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|READ|changed|NEXT|No|');
    end;

    [Test]
    procedure CR_READ_Close()
    begin
        HCR('Q,O,DD,NEXT,READ,CLOSE');
        V('CR_READ_Close', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|READ|changed|CLOSE|');
    end;

    [Test]
    procedure CR_SV_Next()
    begin
        HCR('OE,DD,NEXT,SV,NEXT');
        V('CR_SV_Next', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|SV|1:typed|NEXT|No|1:typed|');
    end;

    [Test]
    procedure CR_SV_Close()
    begin
        HCR('OE,DD,NEXT,SV,CLOSE');
        V('CR_SV_Close', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|SV|1:typed|CLOSE|');
    end;

    [Test]
    procedure CR_ACT_Next()
    begin
        HCR('O,DD,NEXT,ACT,NEXT');
        V('CR_ACT_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|ACT|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CR_ACT_Close()
    begin
        HCR('O,DD,NEXT,ACT,CLOSE');
        V('CR_ACT_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|ACT|1:changed|CLOSE|');
    end;

    [Test]
    procedure CR_QUIET_Next()
    begin
        HCR('Q,O,DD,NEXT,NEXT');
        V('CR_QUIET_Next', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|NEXT|No|');
    end;

    [Test]
    procedure CR_QUIET_Close()
    begin
        HCR('Q,O,DD,NEXT,CLOSE');
        V('CR_QUIET_Close', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|CLOSE|');
    end;

    [Test]
    procedure BR_GR3_Next()
    begin
        HBR('O,DD,NEXT,GR3,NEXT');
        V('BR_GR3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|NEXT|No|1:changed|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure BR_GR3_Close()
    begin
        HBR('O,DD,NEXT,GR3,CLOSE');
        V('BR_GR3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|CLOSE|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure BR_GK3_Next()
    begin
        HBR('O,DD,NEXT,GK3,NEXT');
        V('BR_GK3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|NEXT|No|1:changed|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure BR_GK3_Close()
    begin
        HBR('O,DD,NEXT,GK3,CLOSE');
        V('BR_GK3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|CLOSE|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure BR_FF2_Next()
    begin
        HBR('O,DD,NEXT,FF2,NEXT');
        V('BR_FF2_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|NEXT|No|1:changed|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure BR_FF2_Close()
    begin
        HBR('O,DD,NEXT,FF2,CLOSE');
        V('BR_FF2_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|CLOSE|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure AS_Edge_LastLL()
    begin
        HAS('O,LAST,DD,LAST,CLOSE');
        V('AS_Edge_LastLL', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|TM3=changed|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure AS_Edge_LastNN()
    begin
        HAS('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('AS_Edge_LastNN', 'O|GR1|1:new1|NEXT|GR2|Yes|2:new2|NEXT|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|GR3|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure AS_Edge_First()
    begin
        HAS('O,DD,FIRST,CLOSE');
        V('AS_Edge_First', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|GR1|Yes|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure AS_Edge_Prev()
    begin
        HAS('O,DD,PREV,CLOSE');
        V('AS_Edge_Prev', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure AS_Edge_Next()
    begin
        HAS('O,LAST,DD,NEXT,CLOSE');
        V('AS_Edge_Next', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure AR_Edge_LastLL()
    begin
        HAR('O,LAST,DD,LAST,CLOSE');
        V('AR_Edge_LastLL', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|');
    end;

    [Test]
    procedure AR_Edge_LastNN()
    begin
        HAR('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('AR_Edge_LastNN', 'O|GR1|1:new1|NEXT|GR2|Yes|2:new2|NEXT|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure AR_Edge_First()
    begin
        HAR('O,DD,FIRST,CLOSE');
        V('AR_Edge_First', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure AR_Edge_Prev()
    begin
        HAR('O,DD,PREV,CLOSE');
        V('AR_Edge_Prev', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure AR_Edge_Next()
    begin
        HAR('O,LAST,DD,NEXT,CLOSE');
        V('AR_Edge_Next', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure AX_Edge_LastLL()
    begin
        HAX('O,LAST,DD,LAST,CLOSE');
        V('AX_Edge_LastLL', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure AX_Edge_LastNN()
    begin
        HAX('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('AX_Edge_LastNN', 'O|GR1|1:new1|NEXT|GR2|Yes|2:new2|NEXT|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|GR3|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure AX_Edge_First()
    begin
        HAX('O,DD,FIRST,CLOSE');
        V('AX_Edge_First', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|FIRST|GR1|Yes|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure AX_Edge_Prev()
    begin
        HAX('O,DD,PREV,CLOSE');
        V('AX_Edge_Prev', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure AX_Edge_Next()
    begin
        HAX('O,LAST,DD,NEXT,CLOSE');
        V('AX_Edge_Next', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure GS_Edge_LastLL()
    begin
        HGS('O,LAST,DD,LAST,CLOSE');
        V('GS_Edge_LastLL', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|TM3=changed|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure GS_Edge_LastNN()
    begin
        HGS('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('GS_Edge_LastNN', 'O|GC1|1:new1|NEXT|GC2|Yes|2:new2|NEXT|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|GC3|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure GS_Edge_First()
    begin
        HGS('O,DD,FIRST,CLOSE');
        V('GS_Edge_First', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|GC1|Yes|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure GS_Edge_Prev()
    begin
        HGS('O,DD,PREV,CLOSE');
        V('GS_Edge_Prev', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure GS_Edge_Next()
    begin
        HGS('O,LAST,DD,NEXT,CLOSE');
        V('GS_Edge_Next', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure GR_Edge_LastLL()
    begin
        HGR('O,LAST,DD,LAST,CLOSE');
        V('GR_Edge_LastLL', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|');
    end;

    [Test]
    procedure GR_Edge_LastNN()
    begin
        HGR('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('GR_Edge_LastNN', 'O|GC1|1:new1|NEXT|GC2|Yes|2:new2|NEXT|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure GR_Edge_First()
    begin
        HGR('O,DD,FIRST,CLOSE');
        V('GR_Edge_First', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure GR_Edge_Prev()
    begin
        HGR('O,DD,PREV,CLOSE');
        V('GR_Edge_Prev', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure GR_Edge_Next()
    begin
        HGR('O,LAST,DD,NEXT,CLOSE');
        V('GR_Edge_Next', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure GX_Edge_LastLL()
    begin
        HGX('O,LAST,DD,LAST,CLOSE');
        V('GX_Edge_LastLL', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure GX_Edge_LastNN()
    begin
        HGX('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('GX_Edge_LastNN', 'O|GC1|1:new1|NEXT|GC2|Yes|2:new2|NEXT|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|GC3|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure GX_Edge_First()
    begin
        HGX('O,DD,FIRST,CLOSE');
        V('GX_Edge_First', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|GC1|Yes|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure GX_Edge_Prev()
    begin
        HGX('O,DD,PREV,CLOSE');
        V('GX_Edge_Prev', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure GX_Edge_Next()
    begin
        HGX('O,LAST,DD,NEXT,CLOSE');
        V('GX_Edge_Next', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure ES_Edge_LastLL()
    begin
        HES('O,LAST,DD,LAST,CLOSE');
        V('ES_Edge_LastLL', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|TM3=changed|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure ES_Edge_LastNN()
    begin
        HES('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('ES_Edge_LastNN', 'O|XR1|XC1|1:new1|NEXT|XR2|XC2|Yes|2:new2|NEXT|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|XR3|XC3|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure ES_Edge_First()
    begin
        HES('O,DD,FIRST,CLOSE');
        V('ES_Edge_First', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|XR1|XC1|Yes|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure ES_Edge_Prev()
    begin
        HES('O,DD,PREV,CLOSE');
        V('ES_Edge_Prev', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure ES_Edge_Next()
    begin
        HES('O,LAST,DD,NEXT,CLOSE');
        V('ES_Edge_Next', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure ER_Edge_LastLL()
    begin
        HER('O,LAST,DD,LAST,CLOSE');
        V('ER_Edge_LastLL', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|');
    end;

    [Test]
    procedure ER_Edge_LastNN()
    begin
        HER('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('ER_Edge_LastNN', 'O|XR1|XC1|1:new1|NEXT|XR2|XC2|Yes|2:new2|NEXT|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure ER_Edge_First()
    begin
        HER('O,DD,FIRST,CLOSE');
        V('ER_Edge_First', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure ER_Edge_Prev()
    begin
        HER('O,DD,PREV,CLOSE');
        V('ER_Edge_Prev', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure ER_Edge_Next()
    begin
        HER('O,LAST,DD,NEXT,CLOSE');
        V('ER_Edge_Next', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure EX_Edge_LastLL()
    begin
        HEX('O,LAST,DD,LAST,CLOSE');
        V('EX_Edge_LastLL', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure EX_Edge_LastNN()
    begin
        HEX('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('EX_Edge_LastNN', 'O|XR1|XC1|1:new1|NEXT|XR2|XC2|Yes|2:new2|NEXT|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|XR3|XC3|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure EX_Edge_First()
    begin
        HEX('O,DD,FIRST,CLOSE');
        V('EX_Edge_First', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|XR1|XC1|Yes|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure EX_Edge_Prev()
    begin
        HEX('O,DD,PREV,CLOSE');
        V('EX_Edge_Prev', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure EX_Edge_Next()
    begin
        HEX('O,LAST,DD,NEXT,CLOSE');
        V('EX_Edge_Next', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure PS_Edge_LastLL()
    begin
        HPS('O,LAST,DD,LAST,CLOSE');
        V('PS_Edge_LastLL', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|TM3=changed|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure PS_Edge_LastNN()
    begin
        HPS('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('PS_Edge_LastNN', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|NEXT|Yes|2:new2|NEXT|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure PS_Edge_First()
    begin
        HPS('O,DD,FIRST,CLOSE');
        V('PS_Edge_First', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|Yes|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure PS_Edge_Prev()
    begin
        HPS('O,DD,PREV,CLOSE');
        V('PS_Edge_Prev', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure PS_Edge_Next()
    begin
        HPS('O,LAST,DD,NEXT,CLOSE');
        V('PS_Edge_Next', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure PR_Edge_LastLL()
    begin
        HPR('O,LAST,DD,LAST,CLOSE');
        V('PR_Edge_LastLL', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|');
    end;

    [Test]
    procedure PR_Edge_LastNN()
    begin
        HPR('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('PR_Edge_LastNN', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|NEXT|Yes|2:new2|NEXT|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure PR_Edge_First()
    begin
        HPR('O,DD,FIRST,CLOSE');
        V('PR_Edge_First', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure PR_Edge_Prev()
    begin
        HPR('O,DD,PREV,CLOSE');
        V('PR_Edge_Prev', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure PR_Edge_Next()
    begin
        HPR('O,LAST,DD,NEXT,CLOSE');
        V('PR_Edge_Next', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure PX_Edge_LastLL()
    begin
        HPX('O,LAST,DD,LAST,CLOSE');
        V('PX_Edge_LastLL', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure PX_Edge_LastNN()
    begin
        HPX('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('PX_Edge_LastNN', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|NEXT|Yes|2:new2|NEXT|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure PX_Edge_First()
    begin
        HPX('O,DD,FIRST,CLOSE');
        V('PX_Edge_First', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure PX_Edge_Prev()
    begin
        HPX('O,DD,PREV,CLOSE');
        V('PX_Edge_Prev', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|qc1:OK|closed1|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure PX_Edge_Next()
    begin
        HPX('O,LAST,DD,NEXT,CLOSE');
        V('PX_Edge_Next', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure AR_Ref_Ok()
    begin
        HAR('O,DD,NEXT,OK,NEXT,CLOSE');
        V('AR_Ref_Ok', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|NEXT|No|CLOSE|');
    end;

    [Test]
    procedure AR_Ref_New()
    begin
        HAR('O,DD,NEXT,NEW,NEXT,CLOSE');
        V('AR_Ref_New', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure AR_Ref_Key()
    begin
        HAR('O,DD,NEXT,KEY,NEXT,CLOSE');
        V('AR_Ref_Key', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure AR_Ref_Cancel()
    begin
        HAR('O,DD,NEXT,CANCEL,NEXT,CLOSE');
        V('AR_Ref_Cancel', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure GR_Ref_Ok()
    begin
        HGR('O,DD,NEXT,OK,NEXT,CLOSE');
        V('GR_Ref_Ok', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|NEXT|No|CLOSE|');
    end;

    [Test]
    procedure GR_Ref_New()
    begin
        HGR('O,DD,NEXT,NEW,NEXT,CLOSE');
        V('GR_Ref_New', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure GR_Ref_Key()
    begin
        HGR('O,DD,NEXT,KEY,NEXT,CLOSE');
        V('GR_Ref_Key', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure GR_Ref_Cancel()
    begin
        HGR('O,DD,NEXT,CANCEL,NEXT,CLOSE');
        V('GR_Ref_Cancel', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure ER_Ref_Ok()
    begin
        HER('O,DD,NEXT,OK,NEXT,CLOSE');
        V('ER_Ref_Ok', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|NEXT|No|CLOSE|');
    end;

    [Test]
    procedure ER_Ref_New()
    begin
        HER('O,DD,NEXT,NEW,NEXT,CLOSE');
        V('ER_Ref_New', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure ER_Ref_Key()
    begin
        HER('O,DD,NEXT,KEY,NEXT,CLOSE');
        V('ER_Ref_Key', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure ER_Ref_Cancel()
    begin
        HER('O,DD,NEXT,CANCEL,NEXT,CLOSE');
        V('ER_Ref_Cancel', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure PR_Ref_Ok()
    begin
        HPR('O,DD,NEXT,OK,NEXT,CLOSE');
        V('PR_Ref_Ok', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|NEXT|No|CLOSE|');
    end;

    [Test]
    procedure PR_Ref_New()
    begin
        HPR('O,DD,NEXT,NEW,NEXT,CLOSE');
        V('PR_Ref_New', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure PR_Ref_Key()
    begin
        HPR('O,DD,NEXT,KEY,NEXT,CLOSE');
        V('PR_Ref_Key', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure PR_Ref_Cancel()
    begin
        HPR('O,DD,NEXT,CANCEL,NEXT,CLOSE');
        V('PR_Ref_Cancel', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CS_Last_NextEnd()
    begin
        HCS('O,LAST,DD,NEXT,LAST,CLOSE');
        V('CS_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|LAST|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure CS_OpenLast()
    begin
        HCS('OL,DD,LAST,CLOSE');
        V('CS_OpenLast', 'OL|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure CS_OpenLast_Next()
    begin
        HCS('OL,DD,NEXT,LAST,CLOSE');
        V('CS_OpenLast_Next', 'OL|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|LAST|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure BS_Last_NextEnd()
    begin
        HBS('O,LAST,DD,NEXT,LAST,CLOSE');
        V('BS_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|LAST|No|3:changed|CLOSE|qc3:OK|closed3|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure CR_Last_NextEnd()
    begin
        HCR('O,LAST,DD,NEXT,LAST,CLOSE');
        V('CR_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|LAST|No|3:changed|CLOSE|');
    end;

    [Test]
    procedure CR_OpenLast()
    begin
        HCR('OL,DD,LAST,CLOSE');
        V('CR_OpenLast', 'OL|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure CR_OpenLast_Next()
    begin
        HCR('OL,DD,NEXT,LAST,CLOSE');
        V('CR_OpenLast_Next', 'OL|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|LAST|Yes|3:changed|CLOSE|');
    end;

    [Test]
    procedure BR_Last_NextEnd()
    begin
        HBR('O,LAST,DD,NEXT,LAST,CLOSE');
        V('BR_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|LAST|No|3:changed|CLOSE|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure CX_Last_NextEnd()
    begin
        HCX('O,LAST,DD,NEXT,LAST,CLOSE');
        V('CX_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|LAST|No|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure CX_OpenLast()
    begin
        HCX('OL,DD,LAST,CLOSE');
        V('CX_OpenLast', 'OL|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure CX_OpenLast_Next()
    begin
        HCX('OL,DD,NEXT,LAST,CLOSE');
        V('CX_OpenLast_Next', 'OL|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|LAST|Yes|3:changed|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure BX_Last_NextEnd()
    begin
        HBX('O,LAST,DD,NEXT,LAST,CLOSE');
        V('BX_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|LAST|No|3:changed|CLOSE|qc3:OK|closed3|E SaveAbort: Page cannot be saved.|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure LRN_NONE_Next()
    begin
        HLRN('O,DD,NEXT,NEXT');
        V('LRN_NONE_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_NONE_Close()
    begin
        HLRN('O,DD,NEXT,CLOSE');
        V('LRN_NONE_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_GR1_Next()
    begin
        HLRN('O,DD,NEXT,GR1,NEXT');
        V('LRN_GR1_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR1|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_GR1_Close()
    begin
        HLRN('O,DD,NEXT,GR1,CLOSE');
        V('LRN_GR1_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR1|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_GR3_Next()
    begin
        HLRN('O,DD,NEXT,GR3,NEXT');
        V('LRN_GR3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_GR3_Close()
    begin
        HLRN('O,DD,NEXT,GR3,CLOSE');
        V('LRN_GR3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_GK1_Next()
    begin
        HLRN('O,DD,NEXT,GK1,NEXT');
        V('LRN_GK1_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK1|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_GK1_Close()
    begin
        HLRN('O,DD,NEXT,GK1,CLOSE');
        V('LRN_GK1_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK1|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_GK3_Next()
    begin
        HLRN('O,DD,NEXT,GK3,NEXT');
        V('LRN_GK3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_GK3_Close()
    begin
        HLRN('O,DD,NEXT,GK3,CLOSE');
        V('LRN_GK3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FF2_Next()
    begin
        HLRN('O,DD,NEXT,FF2,NEXT');
        V('LRN_FF2_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_FF2_Close()
    begin
        HLRN('O,DD,NEXT,FF2,CLOSE');
        V('LRN_FF2_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FFC_Next()
    begin
        HLRN('O,DD,NEXT,FFC,NEXT');
        V('LRN_FFC_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FFC|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_FFC_Close()
    begin
        HLRN('O,DD,NEXT,FFC,CLOSE');
        V('LRN_FFC_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FFC|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FN3_Next()
    begin
        HLRN('O,DD,NEXT,FN3,NEXT');
        V('LRN_FN3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FN3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_FN3_Close()
    begin
        HLRN('O,DD,NEXT,FN3,CLOSE');
        V('LRN_FN3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FN3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_EXP_Next()
    begin
        HLRN('O,DD,NEXT,EXP,NEXT');
        V('LRN_EXP_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|EXP|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_EXP_Close()
    begin
        HLRN('O,DD,NEXT,EXP,CLOSE');
        V('LRN_EXP_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|EXP|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FL23_Next()
    begin
        HLRN('O,DD,NEXT,FL23,NEXT');
        V('LRN_FL23_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL23|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_FL23_Close()
    begin
        HLRN('O,DD,NEXT,FL23,CLOSE');
        V('LRN_FL23_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL23|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FL13_Next()
    begin
        HLRN('O,DD,NEXT,FL13,NEXT');
        V('LRN_FL13_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL13|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_FL13_Close()
    begin
        HLRN('O,DD,NEXT,FL13,CLOSE');
        V('LRN_FL13_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL13|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_READ_Next()
    begin
        HLRN('Q,O,DD,NEXT,READ,NEXT');
        V('LRN_READ_Next', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|READ|changed|NEXT|No|');
    end;

    [Test]
    procedure LRN_READ_Close()
    begin
        HLRN('Q,O,DD,NEXT,READ,CLOSE');
        V('LRN_READ_Close', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|READ|changed|CLOSE|');
    end;

    [Test]
    procedure LRN_SV_Next()
    begin
        HLRN('OE,DD,NEXT,SV,NEXT');
        V('LRN_SV_Next', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|SV|1:typed|NEXT|No|1:typed|');
    end;

    [Test]
    procedure LRN_SV_Close()
    begin
        HLRN('OE,DD,NEXT,SV,CLOSE');
        V('LRN_SV_Close', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|SV|1:typed|CLOSE|');
    end;

    [Test]
    procedure LRN_ACT_Next()
    begin
        HLRN('O,DD,NEXT,ACT,NEXT');
        V('LRN_ACT_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|ACT|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure LRN_ACT_Close()
    begin
        HLRN('O,DD,NEXT,ACT,CLOSE');
        V('LRN_ACT_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|ACT|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_QUIET_Next()
    begin
        HLRN('Q,O,DD,NEXT,NEXT');
        V('LRN_QUIET_Next', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|NEXT|No|');
    end;

    [Test]
    procedure LRN_QUIET_Close()
    begin
        HLRN('Q,O,DD,NEXT,CLOSE');
        V('LRN_QUIET_Close', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|CLOSE|');
    end;

    [Test]
    procedure CRN_NONE_Next()
    begin
        HCRN('O,DD,NEXT,NEXT');
        V('CRN_NONE_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_NONE_Close()
    begin
        HCRN('O,DD,NEXT,CLOSE');
        V('CRN_NONE_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_GR1_Next()
    begin
        HCRN('O,DD,NEXT,GR1,NEXT');
        V('CRN_GR1_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR1|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_GR1_Close()
    begin
        HCRN('O,DD,NEXT,GR1,CLOSE');
        V('CRN_GR1_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR1|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_GR3_Next()
    begin
        HCRN('O,DD,NEXT,GR3,NEXT');
        V('CRN_GR3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_GR3_Close()
    begin
        HCRN('O,DD,NEXT,GR3,CLOSE');
        V('CRN_GR3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_GK1_Next()
    begin
        HCRN('O,DD,NEXT,GK1,NEXT');
        V('CRN_GK1_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK1|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_GK1_Close()
    begin
        HCRN('O,DD,NEXT,GK1,CLOSE');
        V('CRN_GK1_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK1|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_GK3_Next()
    begin
        HCRN('O,DD,NEXT,GK3,NEXT');
        V('CRN_GK3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_GK3_Close()
    begin
        HCRN('O,DD,NEXT,GK3,CLOSE');
        V('CRN_GK3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FF2_Next()
    begin
        HCRN('O,DD,NEXT,FF2,NEXT');
        V('CRN_FF2_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_FF2_Close()
    begin
        HCRN('O,DD,NEXT,FF2,CLOSE');
        V('CRN_FF2_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FFC_Next()
    begin
        HCRN('O,DD,NEXT,FFC,NEXT');
        V('CRN_FFC_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FFC|Yes|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_FFC_Close()
    begin
        HCRN('O,DD,NEXT,FFC,CLOSE');
        V('CRN_FFC_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FFC|Yes|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FN3_Next()
    begin
        HCRN('O,DD,NEXT,FN3,NEXT');
        V('CRN_FN3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FN3|No|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_FN3_Close()
    begin
        HCRN('O,DD,NEXT,FN3,CLOSE');
        V('CRN_FN3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FN3|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_EXP_Next()
    begin
        HCRN('O,DD,NEXT,EXP,NEXT');
        V('CRN_EXP_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|EXP|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_EXP_Close()
    begin
        HCRN('O,DD,NEXT,EXP,CLOSE');
        V('CRN_EXP_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|EXP|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FL23_Next()
    begin
        HCRN('O,DD,NEXT,FL23,NEXT');
        V('CRN_FL23_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL23|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_FL23_Close()
    begin
        HCRN('O,DD,NEXT,FL23,CLOSE');
        V('CRN_FL23_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL23|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FL13_Next()
    begin
        HCRN('O,DD,NEXT,FL13,NEXT');
        V('CRN_FL13_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL13|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_FL13_Close()
    begin
        HCRN('O,DD,NEXT,FL13,CLOSE');
        V('CRN_FL13_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FL13|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_VIEW_Next()
    begin
        HCRN('O,DD,NEXT,VIEW,NEXT');
        V('CRN_VIEW_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|VIEW|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_VIEW_Close()
    begin
        HCRN('O,DD,NEXT,VIEW,CLOSE');
        V('CRN_VIEW_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|VIEW|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_READ_Next()
    begin
        HCRN('Q,O,DD,NEXT,READ,NEXT');
        V('CRN_READ_Next', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|READ|changed|NEXT|No|');
    end;

    [Test]
    procedure CRN_READ_Close()
    begin
        HCRN('Q,O,DD,NEXT,READ,CLOSE');
        V('CRN_READ_Close', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|READ|changed|CLOSE|');
    end;

    [Test]
    procedure CRN_SV_Next()
    begin
        HCRN('OE,DD,NEXT,SV,NEXT');
        V('CRN_SV_Next', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|SV|1:typed|NEXT|No|1:typed|');
    end;

    [Test]
    procedure CRN_SV_Close()
    begin
        HCRN('OE,DD,NEXT,SV,CLOSE');
        V('CRN_SV_Close', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|SV|1:typed|CLOSE|');
    end;

    [Test]
    procedure CRN_ACT_Next()
    begin
        HCRN('O,DD,NEXT,ACT,NEXT');
        V('CRN_ACT_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|ACT|1:changed|NEXT|No|1:changed|');
    end;

    [Test]
    procedure CRN_ACT_Close()
    begin
        HCRN('O,DD,NEXT,ACT,CLOSE');
        V('CRN_ACT_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|ACT|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_QUIET_Next()
    begin
        HCRN('Q,O,DD,NEXT,NEXT');
        V('CRN_QUIET_Next', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|NEXT|No|');
    end;

    [Test]
    procedure CRN_QUIET_Close()
    begin
        HCRN('Q,O,DD,NEXT,CLOSE');
        V('CRN_QUIET_Close', 'Q|O|DD|t|TM1=changed|NEXT|No|E SaveAbort: Page cannot be saved.|CLOSE|');
    end;

    [Test]
    procedure BRN_GR3_Next()
    begin
        HBRN('O,DD,NEXT,GR3,NEXT');
        V('BRN_GR3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|NEXT|No|1:changed|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure BRN_GR3_Close()
    begin
        HBRN('O,DD,NEXT,GR3,CLOSE');
        V('BRN_GR3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GR3|No|1:changed|CLOSE|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure BRN_GK3_Next()
    begin
        HBRN('O,DD,NEXT,GK3,NEXT');
        V('BRN_GK3_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|NEXT|No|1:changed|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure BRN_GK3_Close()
    begin
        HBRN('O,DD,NEXT,GK3,CLOSE');
        V('BRN_GK3_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|GK3|No|1:changed|CLOSE|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure BRN_FF2_Next()
    begin
        HBRN('O,DD,NEXT,FF2,NEXT');
        V('BRN_FF2_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|NEXT|No|1:changed|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure BRN_FF2_Close()
    begin
        HBRN('O,DD,NEXT,FF2,CLOSE');
        V('BRN_FF2_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FF2|No|1:changed|CLOSE|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure ASN_Edge_LastLL()
    begin
        HASN('O,LAST,DD,LAST,CLOSE');
        V('ASN_Edge_LastLL', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|TM3=changed|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure ASN_Edge_LastNN()
    begin
        HASN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('ASN_Edge_LastNN', 'O|GR1|1:new1|NEXT|GR2|Yes|2:new2|NEXT|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|GR3|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure ASN_Edge_First()
    begin
        HASN('O,DD,FIRST,CLOSE');
        V('ASN_Edge_First', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|GR1|Yes|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure ASN_Edge_Prev()
    begin
        HASN('O,DD,PREV,CLOSE');
        V('ASN_Edge_Prev', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure ASN_Edge_Next()
    begin
        HASN('O,LAST,DD,NEXT,CLOSE');
        V('ASN_Edge_Next', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure ARN_Edge_LastLL()
    begin
        HARN('O,LAST,DD,LAST,CLOSE');
        V('ARN_Edge_LastLL', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|');
    end;

    [Test]
    procedure ARN_Edge_LastNN()
    begin
        HARN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('ARN_Edge_LastNN', 'O|GR1|1:new1|NEXT|GR2|Yes|2:new2|NEXT|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure ARN_Edge_First()
    begin
        HARN('O,DD,FIRST,CLOSE');
        V('ARN_Edge_First', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure ARN_Edge_Prev()
    begin
        HARN('O,DD,PREV,CLOSE');
        V('ARN_Edge_Prev', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure ARN_Edge_Next()
    begin
        HARN('O,LAST,DD,NEXT,CLOSE');
        V('ARN_Edge_Next', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure AXN_Edge_LastLL()
    begin
        HAXN('O,LAST,DD,LAST,CLOSE');
        V('AXN_Edge_LastLL', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure AXN_Edge_LastNN()
    begin
        HAXN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('AXN_Edge_LastNN', 'O|GR1|1:new1|NEXT|GR2|Yes|2:new2|NEXT|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|GR3|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure AXN_Edge_First()
    begin
        HAXN('O,DD,FIRST,CLOSE');
        V('AXN_Edge_First', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|FIRST|GR1|Yes|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure AXN_Edge_Prev()
    begin
        HAXN('O,DD,PREV,CLOSE');
        V('AXN_Edge_Prev', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure AXN_Edge_Next()
    begin
        HAXN('O,LAST,DD,NEXT,CLOSE');
        V('AXN_Edge_Next', 'O|GR1|1:new1|LAST|GR3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure GSN_Edge_LastLL()
    begin
        HGSN('O,LAST,DD,LAST,CLOSE');
        V('GSN_Edge_LastLL', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|TM3=changed|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure GSN_Edge_LastNN()
    begin
        HGSN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('GSN_Edge_LastNN', 'O|GC1|1:new1|NEXT|GC2|Yes|2:new2|NEXT|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|GC3|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure GSN_Edge_First()
    begin
        HGSN('O,DD,FIRST,CLOSE');
        V('GSN_Edge_First', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|GC1|Yes|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure GSN_Edge_Prev()
    begin
        HGSN('O,DD,PREV,CLOSE');
        V('GSN_Edge_Prev', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure GSN_Edge_Next()
    begin
        HGSN('O,LAST,DD,NEXT,CLOSE');
        V('GSN_Edge_Next', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure GRN_Edge_LastLL()
    begin
        HGRN('O,LAST,DD,LAST,CLOSE');
        V('GRN_Edge_LastLL', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|');
    end;

    [Test]
    procedure GRN_Edge_LastNN()
    begin
        HGRN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('GRN_Edge_LastNN', 'O|GC1|1:new1|NEXT|GC2|Yes|2:new2|NEXT|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure GRN_Edge_First()
    begin
        HGRN('O,DD,FIRST,CLOSE');
        V('GRN_Edge_First', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure GRN_Edge_Prev()
    begin
        HGRN('O,DD,PREV,CLOSE');
        V('GRN_Edge_Prev', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure GRN_Edge_Next()
    begin
        HGRN('O,LAST,DD,NEXT,CLOSE');
        V('GRN_Edge_Next', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure GXN_Edge_LastLL()
    begin
        HGXN('O,LAST,DD,LAST,CLOSE');
        V('GXN_Edge_LastLL', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure GXN_Edge_LastNN()
    begin
        HGXN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('GXN_Edge_LastNN', 'O|GC1|1:new1|NEXT|GC2|Yes|2:new2|NEXT|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|GC3|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure GXN_Edge_First()
    begin
        HGXN('O,DD,FIRST,CLOSE');
        V('GXN_Edge_First', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|GC1|Yes|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure GXN_Edge_Prev()
    begin
        HGXN('O,DD,PREV,CLOSE');
        V('GXN_Edge_Prev', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure GXN_Edge_Next()
    begin
        HGXN('O,LAST,DD,NEXT,CLOSE');
        V('GXN_Edge_Next', 'O|GC1|1:new1|LAST|GC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure ESN_Edge_LastLL()
    begin
        HESN('O,LAST,DD,LAST,CLOSE');
        V('ESN_Edge_LastLL', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|TM3=changed|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure ESN_Edge_LastNN()
    begin
        HESN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('ESN_Edge_LastNN', 'O|XR1|XC1|1:new1|NEXT|XR2|XC2|Yes|2:new2|NEXT|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|XR3|XC3|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure ESN_Edge_First()
    begin
        HESN('O,DD,FIRST,CLOSE');
        V('ESN_Edge_First', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|XR1|XC1|Yes|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure ESN_Edge_Prev()
    begin
        HESN('O,DD,PREV,CLOSE');
        V('ESN_Edge_Prev', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure ESN_Edge_Next()
    begin
        HESN('O,LAST,DD,NEXT,CLOSE');
        V('ESN_Edge_Next', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure ERN_Edge_LastLL()
    begin
        HERN('O,LAST,DD,LAST,CLOSE');
        V('ERN_Edge_LastLL', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|');
    end;

    [Test]
    procedure ERN_Edge_LastNN()
    begin
        HERN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('ERN_Edge_LastNN', 'O|XR1|XC1|1:new1|NEXT|XR2|XC2|Yes|2:new2|NEXT|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure ERN_Edge_First()
    begin
        HERN('O,DD,FIRST,CLOSE');
        V('ERN_Edge_First', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure ERN_Edge_Prev()
    begin
        HERN('O,DD,PREV,CLOSE');
        V('ERN_Edge_Prev', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure ERN_Edge_Next()
    begin
        HERN('O,LAST,DD,NEXT,CLOSE');
        V('ERN_Edge_Next', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure EXN_Edge_LastLL()
    begin
        HEXN('O,LAST,DD,LAST,CLOSE');
        V('EXN_Edge_LastLL', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure EXN_Edge_LastNN()
    begin
        HEXN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('EXN_Edge_LastNN', 'O|XR1|XC1|1:new1|NEXT|XR2|XC2|Yes|2:new2|NEXT|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|XR3|XC3|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure EXN_Edge_First()
    begin
        HEXN('O,DD,FIRST,CLOSE');
        V('EXN_Edge_First', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|XR1|XC1|Yes|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure EXN_Edge_Prev()
    begin
        HEXN('O,DD,PREV,CLOSE');
        V('EXN_Edge_Prev', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure EXN_Edge_Next()
    begin
        HEXN('O,LAST,DD,NEXT,CLOSE');
        V('EXN_Edge_Next', 'O|XR1|XC1|1:new1|LAST|XR3|XC3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure PSN_Edge_LastLL()
    begin
        HPSN('O,LAST,DD,LAST,CLOSE');
        V('PSN_Edge_LastLL', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|TM3=changed|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure PSN_Edge_LastNN()
    begin
        HPSN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('PSN_Edge_LastNN', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|NEXT|Yes|2:new2|NEXT|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure PSN_Edge_First()
    begin
        HPSN('O,DD,FIRST,CLOSE');
        V('PSN_Edge_First', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|Yes|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure PSN_Edge_Prev()
    begin
        HPSN('O,DD,PREV,CLOSE');
        V('PSN_Edge_Prev', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|PREV|TM1=changed|No|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure PSN_Edge_Next()
    begin
        HPSN('O,LAST,DD,NEXT,CLOSE');
        V('PSN_Edge_Next', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure PRN_Edge_LastLL()
    begin
        HPRN('O,LAST,DD,LAST,CLOSE');
        V('PRN_Edge_LastLL', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|');
    end;

    [Test]
    procedure PRN_Edge_LastNN()
    begin
        HPRN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('PRN_Edge_LastNN', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|NEXT|Yes|2:new2|NEXT|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure PRN_Edge_First()
    begin
        HPRN('O,DD,FIRST,CLOSE');
        V('PRN_Edge_First', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure PRN_Edge_Prev()
    begin
        HPRN('O,DD,PREV,CLOSE');
        V('PRN_Edge_Prev', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|');
    end;

    [Test]
    procedure PRN_Edge_Next()
    begin
        HPRN('O,LAST,DD,NEXT,CLOSE');
        V('PRN_Edge_Next', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure PXN_Edge_LastLL()
    begin
        HPXN('O,LAST,DD,LAST,CLOSE');
        V('PXN_Edge_LastLL', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure PXN_Edge_LastNN()
    begin
        HPXN('O,NEXT,NEXT,DD,LAST,CLOSE');
        V('PXN_Edge_LastNN', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|NEXT|Yes|2:new2|NEXT|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure PXN_Edge_First()
    begin
        HPXN('O,DD,FIRST,CLOSE');
        V('PXN_Edge_First', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure PXN_Edge_Prev()
    begin
        HPXN('O,DD,PREV,CLOSE');
        V('PXN_Edge_Prev', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|closed1|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure PXN_Edge_Next()
    begin
        HPXN('O,LAST,DD,NEXT,CLOSE');
        V('PXN_Edge_Next', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure ARN_Ref_Ok()
    begin
        HARN('O,DD,NEXT,OK,NEXT,CLOSE');
        V('ARN_Ref_Ok', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|NEXT|No|CLOSE|');
    end;

    [Test]
    procedure ARN_Ref_New()
    begin
        HARN('O,DD,NEXT,NEW,NEXT,CLOSE');
        V('ARN_Ref_New', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure ARN_Ref_Key()
    begin
        HARN('O,DD,NEXT,KEY,NEXT,CLOSE');
        V('ARN_Ref_Key', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure ARN_Ref_Cancel()
    begin
        HARN('O,DD,NEXT,CANCEL,NEXT,CLOSE');
        V('ARN_Ref_Cancel', 'O|GR1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure GRN_Ref_Ok()
    begin
        HGRN('O,DD,NEXT,OK,NEXT,CLOSE');
        V('GRN_Ref_Ok', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|NEXT|No|CLOSE|');
    end;

    [Test]
    procedure GRN_Ref_New()
    begin
        HGRN('O,DD,NEXT,NEW,NEXT,CLOSE');
        V('GRN_Ref_New', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure GRN_Ref_Key()
    begin
        HGRN('O,DD,NEXT,KEY,NEXT,CLOSE');
        V('GRN_Ref_Key', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure GRN_Ref_Cancel()
    begin
        HGRN('O,DD,NEXT,CANCEL,NEXT,CLOSE');
        V('GRN_Ref_Cancel', 'O|GC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure ERN_Ref_Ok()
    begin
        HERN('O,DD,NEXT,OK,NEXT,CLOSE');
        V('ERN_Ref_Ok', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|NEXT|No|CLOSE|');
    end;

    [Test]
    procedure ERN_Ref_New()
    begin
        HERN('O,DD,NEXT,NEW,NEXT,CLOSE');
        V('ERN_Ref_New', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure ERN_Ref_Key()
    begin
        HERN('O,DD,NEXT,KEY,NEXT,CLOSE');
        V('ERN_Ref_Key', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure ERN_Ref_Cancel()
    begin
        HERN('O,DD,NEXT,CANCEL,NEXT,CLOSE');
        V('ERN_Ref_Cancel', 'O|XR1|XC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure PRN_Ref_Ok()
    begin
        HPRN('O,DD,NEXT,OK,NEXT,CLOSE');
        V('PRN_Ref_Ok', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|NEXT|No|CLOSE|');
    end;

    [Test]
    procedure PRN_Ref_New()
    begin
        HPRN('O,DD,NEXT,NEW,NEXT,CLOSE');
        V('PRN_Ref_New', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure PRN_Ref_Key()
    begin
        HPRN('O,DD,NEXT,KEY,NEXT,CLOSE');
        V('PRN_Ref_Key', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure PRN_Ref_Cancel()
    begin
        HPRN('O,DD,NEXT,CANCEL,NEXT,CLOSE');
        V('PRN_Ref_Cancel', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CSN_Last_NextEnd()
    begin
        HCSN('O,LAST,DD,NEXT,LAST,CLOSE');
        V('CSN_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|LAST|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure CSN_OpenLast()
    begin
        HCSN('OL,DD,LAST,CLOSE');
        V('CSN_OpenLast', 'OL|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure CSN_OpenLast_Next()
    begin
        HCSN('OL,DD,NEXT,LAST,CLOSE');
        V('CSN_OpenLast_Next', 'OL|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|LAST|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure BSN_Last_NextEnd()
    begin
        HBSN('O,LAST,DD,NEXT,LAST,CLOSE');
        V('BSN_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|TM3=changed|No|3:changed|LAST|No|3:changed|CLOSE|closed3|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure CRN_Last_NextEnd()
    begin
        HCRN('O,LAST,DD,NEXT,LAST,CLOSE');
        V('CRN_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|LAST|No|3:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_OpenLast()
    begin
        HCRN('OL,DD,LAST,CLOSE');
        V('CRN_OpenLast', 'OL|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_OpenLast_Next()
    begin
        HCRN('OL,DD,NEXT,LAST,CLOSE');
        V('CRN_OpenLast_Next', 'OL|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|LAST|Yes|3:changed|CLOSE|');
    end;

    [Test]
    procedure BRN_Last_NextEnd()
    begin
        HBRN('O,LAST,DD,NEXT,LAST,CLOSE');
        V('BRN_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|LAST|No|3:changed|CLOSE|db 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure CXN_Last_NextEnd()
    begin
        HCXN('O,LAST,DD,NEXT,LAST,CLOSE');
        V('CXN_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|LAST|No|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure CXN_OpenLast()
    begin
        HCXN('OL,DD,LAST,CLOSE');
        V('CXN_OpenLast', 'OL|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure CXN_OpenLast_Next()
    begin
        HCXN('OL,DD,NEXT,LAST,CLOSE');
        V('CXN_OpenLast_Next', 'OL|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|LAST|Yes|3:changed|CLOSE|closed3|rows 1=new1 2=new2 3=changed |');
    end;

    [Test]
    procedure BXN_Last_NextEnd()
    begin
        HBXN('O,LAST,DD,NEXT,LAST,CLOSE');
        V('BXN_Last_NextEnd', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|LAST|No|3:changed|CLOSE|closed3|E SaveAbort: Page cannot be saved.|db 1=new1 2=new2 3=new3 |');
    end;

    // FindPreviousField, and the unused result of both field searches, after a move the page refused off its changed row.
    // FP1/FPC/FP9 FindPreviousField 'new1'/'changed'/'none', FP1U the same with its result unused, FN3U FindNextField
    // 'new3' unused. The held row is row 1: no row before it.
    [Test]
    procedure LRN_FP1_First_Next()
    begin
        HLRN('O,DD,NEXT,FP1,NEXT,CLOSE');
        V('LRN_FP1_First_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FP1|No|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FP1_First_Next()
    begin
        HCRN('O,DD,NEXT,FP1,NEXT,CLOSE');
        V('CRN_FP1_First_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FP1|No|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FPC_First_Next()
    begin
        HLRN('O,DD,NEXT,FPC,NEXT,CLOSE');
        V('LRN_FPC_First_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FPC|No|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FPC_First_Next()
    begin
        HCRN('O,DD,NEXT,FPC,NEXT,CLOSE');
        V('CRN_FPC_First_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FPC|No|1:changed|NEXT|No|1:changed|CLOSE|');
    end;

    // The held row is row 2: row 1 has the value FP1 searches for.
    [Test]
    procedure LRN_FP1_Mid_Next()
    begin
        HLRN('O,NEXT,DD,NEXT,FP1,NEXT,CLOSE');
        V('LRN_FP1_Mid_Next', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FP1|No|2:changed|NEXT|No|2:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FP1_Mid_Next()
    begin
        HCRN('O,NEXT,DD,NEXT,FP1,NEXT,CLOSE');
        V('CRN_FP1_Mid_Next', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FP1|No|2:changed|NEXT|No|2:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FP1_Mid_Close()
    begin
        HLRN('O,NEXT,DD,NEXT,FP1,CLOSE');
        V('LRN_FP1_Mid_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FP1|No|2:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FP1_Mid_Close()
    begin
        HCRN('O,NEXT,DD,NEXT,FP1,CLOSE');
        V('CRN_FP1_Mid_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FP1|No|2:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FPC_Mid_Close()
    begin
        HLRN('O,NEXT,DD,NEXT,FPC,CLOSE');
        V('LRN_FPC_Mid_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FPC|No|2:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FPC_Mid_Close()
    begin
        HCRN('O,NEXT,DD,NEXT,FPC,CLOSE');
        V('CRN_FPC_Mid_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FPC|No|2:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FP9_Mid_Close()
    begin
        HLRN('O,NEXT,DD,NEXT,FP9,CLOSE');
        V('LRN_FP9_Mid_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FP9|No|2:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FP9_Mid_Close()
    begin
        HCRN('O,NEXT,DD,NEXT,FP9,CLOSE');
        V('CRN_FP9_Mid_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FP9|No|2:changed|CLOSE|');
    end;

    // After a refused Previous, on the middle row and on the last row.
    [Test]
    procedure LRN_FP1_Prev_Close()
    begin
        HLRN('O,NEXT,DD,PREV,FP1,CLOSE');
        V('LRN_FP1_Prev_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|PREV|No|E SaveAbort: Page cannot be saved.|2:changed|FP1|No|2:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FP1_Prev_Close()
    begin
        HCRN('O,NEXT,DD,PREV,FP1,CLOSE');
        V('CRN_FP1_Prev_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|PREV|No|E SaveAbort: Page cannot be saved.|2:changed|FP1|No|2:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FP1_Last_Close()
    begin
        HLRN('O,LAST,DD,PREV,FP1,CLOSE');
        V('LRN_FP1_Last_Close', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|PREV|No|E SaveAbort: Page cannot be saved.|3:changed|FP1|No|3:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FP1_Last_Close()
    begin
        HCRN('O,LAST,DD,PREV,FP1,CLOSE');
        V('CRN_FP1_Last_Close', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|PREV|No|E SaveAbort: Page cannot be saved.|3:changed|FP1|No|3:changed|CLOSE|');
    end;

    // The result is not used.
    [Test]
    procedure LRN_FP1U_Mid_Close()
    begin
        HLRN('O,NEXT,DD,NEXT,FP1U,CLOSE');
        V('LRN_FP1U_Mid_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FP1U|2:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FP1U_Mid_Close()
    begin
        HCRN('O,NEXT,DD,NEXT,FP1U,CLOSE');
        V('CRN_FP1U_Mid_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FP1U|2:changed|CLOSE|');
    end;

    [Test]
    procedure LRN_FN3U_Mid_Close()
    begin
        HLRN('O,NEXT,DD,NEXT,FN3U,CLOSE');
        V('LRN_FN3U_Mid_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FN3U|2:changed|CLOSE|');
    end;

    [Test]
    procedure CRN_FN3U_Mid_Close()
    begin
        HCRN('O,NEXT,DD,NEXT,FN3U,CLOSE');
        V('CRN_FN3U_Mid_Close', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FN3U|2:changed|CLOSE|');
    end;

    [Test]
    procedure CR_OpenEdit_ViewAfterRefusedNext()
    var
        P: TestPage "LT CRN CR";
        Assert: Codeunit Assert;
    begin
        // View on a temporary card opened for edit, after a refused Next: no visible effect.
        L.Start();
        P.OpenEdit();
        P.DD.Drilldown();
        Assert.IsFalse(P.Next(), 'the first Next is refused');
        P.View().Invoke();
        Assert.AreEqual('1', P.No.Value(), 'row after View');
        Assert.AreEqual('changed', P.Status.Value(), 'value after View');
        Assert.IsFalse(P.Next(), 'Next after View');
        Assert.AreEqual('1', P.No.Value(), 'row after the second Next');
        P.Close();
    end;

    [Test]
    procedure BR_OpenEdit_ViewAfterRefusedNext()
    var
        P: TestPage "LT CRN BR";
        Row: Record "LT CRN Row";
        Assert: Codeunit Assert;
    begin
        // The same on a card over a database table.
        L.Start();
        L.FillDb();
        P.OpenEdit();
        P.DD.Drilldown();
        Assert.IsFalse(P.Next(), 'the first Next is refused');
        P.View().Invoke();
        Assert.AreEqual('1', P.No.Value(), 'row after View');
        Assert.AreEqual('changed', P.Status.Value(), 'value after View');
        Assert.IsFalse(P.Next(), 'Next after View');
        Assert.AreEqual('1', P.No.Value(), 'row after the second Next');
        P.Close();
        Row.DeleteAll();
        Commit();
    end;

    // More steps after a refused move, on the list and the card over temporary rows and on the card with a ListPart.
    // DM/AM/KM drill-down, AssistEdit and Lookup that store a new value, DN/AN/KN that change nothing, DU/AU/KU that
    // assign without storing, ASC Filter.Ascending(false), FFU2/FFUX/FFUC FindFirstField and GRU1/GRU2/GRU9 GoToRecord
    // and GKU2/GKU9 GoToKey with the result unused, PNEXT/PLAST/PSV a move or a SetValue on the part. A Ctl test runs
    // the same step without a refused move before it.
    local procedure Held(): Text
    begin
        exit('O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|');
    end;

    local procedure HeldPart(): Text
    begin
        exit('O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|');
    end;

    [Test] procedure LR_DM_Ctl() begin HLR('O,DM,NEXT,CLOSE'); V('LR_DM_Ctl', 'O|1:new1|DM|t|TM1=again|1:again|NEXT|No|E SaveAbort: Page cannot be saved.|1:again|CLOSE|'); end;
    [Test] procedure LR_DM_Next() begin HLR('O,DD,NEXT,DM,NEXT'); V('LR_DM_Next', Held() + 'DM|t|TM1=again|1:again|NEXT|No|1:again|'); end;
    [Test] procedure LR_DM_Close() begin HLR('O,DD,NEXT,DM,CLOSE'); V('LR_DM_Close', Held() + 'DM|t|TM1=again|1:again|CLOSE|'); end;
    [Test] procedure LR_DN_Ctl() begin HLR('O,DN,NEXT,CLOSE'); V('LR_DN_Ctl', 'O|1:new1|DN|t|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_DN_Next() begin HLR('O,DD,NEXT,DN,NEXT'); V('LR_DN_Next', Held() + 'DN|t|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_DN_Close() begin HLR('O,DD,NEXT,DN,CLOSE'); V('LR_DN_Close', Held() + 'DN|t|1:changed|CLOSE|'); end;
    [Test] procedure LR_DU_Ctl() begin HLR('O,DU,NEXT,CLOSE'); V('LR_DU_Ctl', 'O|1:new1|DU|t|1:unsaved|NEXT|No|E SaveAbort: Page cannot be saved.|1:unsaved|CLOSE|'); end;
    [Test] procedure LR_DU_Next() begin HLR('O,DD,NEXT,DU,NEXT'); V('LR_DU_Next', Held() + 'DU|t|1:unsaved|NEXT|No|1:unsaved|'); end;
    [Test] procedure LR_DU_Close() begin HLR('O,DD,NEXT,DU,CLOSE'); V('LR_DU_Close', Held() + 'DU|t|1:unsaved|CLOSE|'); end;
    [Test] procedure LR_AM_Ctl() begin HLR('O,AM,NEXT,CLOSE'); V('LR_AM_Ctl', 'O|1:new1|AM|t|TM1=again|1:again|NEXT|No|E SaveAbort: Page cannot be saved.|1:again|CLOSE|'); end;
    [Test] procedure LR_AM_Next() begin HLR('O,DD,NEXT,AM,NEXT'); V('LR_AM_Next', Held() + 'AM|t|TM1=again|1:again|NEXT|No|1:again|'); end;
    [Test] procedure LR_AM_Close() begin HLR('O,DD,NEXT,AM,CLOSE'); V('LR_AM_Close', Held() + 'AM|t|TM1=again|1:again|CLOSE|'); end;
    [Test] procedure LR_AN_Ctl() begin HLR('O,AN,NEXT,CLOSE'); V('LR_AN_Ctl', 'O|1:new1|AN|t|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_AN_Next() begin HLR('O,DD,NEXT,AN,NEXT'); V('LR_AN_Next', Held() + 'AN|t|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_AN_Close() begin HLR('O,DD,NEXT,AN,CLOSE'); V('LR_AN_Close', Held() + 'AN|t|1:changed|CLOSE|'); end;
    [Test] procedure LR_AU_Ctl() begin HLR('O,AU,NEXT,CLOSE'); V('LR_AU_Ctl', 'O|1:new1|AU|t|1:unsaved|NEXT|No|E SaveAbort: Page cannot be saved.|1:unsaved|CLOSE|'); end;
    [Test] procedure LR_AU_Next() begin HLR('O,DD,NEXT,AU,NEXT'); V('LR_AU_Next', Held() + 'AU|t|1:unsaved|NEXT|No|1:unsaved|'); end;
    [Test] procedure LR_AU_Close() begin HLR('O,DD,NEXT,AU,CLOSE'); V('LR_AU_Close', Held() + 'AU|t|1:unsaved|CLOSE|'); end;
    [Test] procedure LR_KM_Ctl() begin HLR('O,KM,NEXT,CLOSE'); V('LR_KM_Ctl', 'O|1:new1|KM|t|TM1=again|1:again|NEXT|No|E SaveAbort: Page cannot be saved.|1:again|CLOSE|'); end;
    [Test] procedure LR_KM_Next() begin HLR('O,DD,NEXT,KM,NEXT'); V('LR_KM_Next', Held() + 'KM|t|TM1=again|1:again|NEXT|No|1:again|'); end;
    [Test] procedure LR_KM_Close() begin HLR('O,DD,NEXT,KM,CLOSE'); V('LR_KM_Close', Held() + 'KM|t|TM1=again|1:again|CLOSE|'); end;
    [Test] procedure LR_KN_Ctl() begin HLR('O,KN,NEXT,CLOSE'); V('LR_KN_Ctl', 'O|1:new1|KN|t|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_KN_Next() begin HLR('O,DD,NEXT,KN,NEXT'); V('LR_KN_Next', Held() + 'KN|t|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_KN_Close() begin HLR('O,DD,NEXT,KN,CLOSE'); V('LR_KN_Close', Held() + 'KN|t|1:changed|CLOSE|'); end;
    [Test] procedure LR_KU_Ctl() begin HLR('O,KU,NEXT,CLOSE'); V('LR_KU_Ctl', 'O|1:new1|KU|t|1:unsaved|NEXT|No|E SaveAbort: Page cannot be saved.|1:unsaved|CLOSE|'); end;
    [Test] procedure LR_KU_Next() begin HLR('O,DD,NEXT,KU,NEXT'); V('LR_KU_Next', Held() + 'KU|t|1:unsaved|NEXT|No|1:unsaved|'); end;
    [Test] procedure LR_KU_Close() begin HLR('O,DD,NEXT,KU,CLOSE'); V('LR_KU_Close', Held() + 'KU|t|1:unsaved|CLOSE|'); end;
    [Test] procedure LR_ASC_Ctl() begin HLR('O,ASC,NEXT,CLOSE'); V('LR_ASC_Ctl', 'O|1:new1|ASC|3:new3|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_ASC_Next() begin HLR('O,DD,NEXT,ASC,NEXT'); V('LR_ASC_Next', Held() + 'ASC|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_ASC_Close() begin HLR('O,DD,NEXT,ASC,CLOSE'); V('LR_ASC_Close', Held() + 'ASC|1:changed|CLOSE|'); end;
    [Test] procedure LR_ASC_Prev() begin HLR('O,DD,NEXT,ASC,PREV'); V('LR_ASC_Prev', Held() + 'ASC|1:changed|PREV|No|1:changed|'); end;
    [Test] procedure LR_FFU2_Ctl() begin HLR('O,FFU2,NEXT,CLOSE'); V('LR_FFU2_Ctl', 'O|1:new1|FFU2|2:new2|NEXT|Yes|3:new3|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_FFU2_Next() begin HLR('O,DD,NEXT,FFU2,NEXT'); V('LR_FFU2_Next', Held() + 'FFU2|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_FFU2_Close() begin HLR('O,DD,NEXT,FFU2,CLOSE'); V('LR_FFU2_Close', Held() + 'FFU2|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;
    [Test] procedure LR_FFUX_Ctl() begin HLR('O,FFUX,NEXT,CLOSE'); V('LR_FFUX_Ctl', 'O|1:new1|FFUX|RAISE The row does not exist on the TestPage.|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_FFUX_Next() begin HLR('O,DD,NEXT,FFUX,NEXT'); V('LR_FFUX_Next', Held() + 'FFUX|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_FFUX_Close() begin HLR('O,DD,NEXT,FFUX,CLOSE'); V('LR_FFUX_Close', Held() + 'FFUX|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;
    [Test] procedure LR_FFUC_Ctl() begin HLR('O,FFUC,NEXT,CLOSE'); V('LR_FFUC_Ctl', 'O|1:new1|FFUC|RAISE The row does not exist on the TestPage.|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_FFUC_Next() begin HLR('O,DD,NEXT,FFUC,NEXT'); V('LR_FFUC_Next', Held() + 'FFUC|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_FFUC_Close() begin HLR('O,DD,NEXT,FFUC,CLOSE'); V('LR_FFUC_Close', Held() + 'FFUC|1:changed|CLOSE|'); end;
    [Test] procedure LR_GRU1_Ctl() begin HLR('O,GRU1,NEXT,CLOSE'); V('LR_GRU1_Ctl', 'O|1:new1|GRU1|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_GRU1_Next() begin HLR('O,DD,NEXT,GRU1,NEXT'); V('LR_GRU1_Next', Held() + 'GRU1|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_GRU1_Close() begin HLR('O,DD,NEXT,GRU1,CLOSE'); V('LR_GRU1_Close', Held() + 'GRU1|1:changed|CLOSE|'); end;
    [Test] procedure LR_GRU2_Ctl() begin HLR('O,GRU2,NEXT,CLOSE'); V('LR_GRU2_Ctl', 'O|1:new1|GRU2|2:new2|NEXT|Yes|3:new3|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_GRU2_Next() begin HLR('O,DD,NEXT,GRU2,NEXT'); V('LR_GRU2_Next', Held() + 'GRU2|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_GRU2_Close() begin HLR('O,DD,NEXT,GRU2,CLOSE'); V('LR_GRU2_Close', Held() + 'GRU2|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;
    [Test] procedure LR_GRU9_Ctl() begin HLR('O,GRU9,NEXT,CLOSE'); V('LR_GRU9_Ctl', 'O|1:new1|GRU9|RAISE The row does not exist on the TestPage.|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_GRU9_Next() begin HLR('O,DD,NEXT,GRU9,NEXT'); V('LR_GRU9_Next', Held() + 'GRU9|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_GRU9_Close() begin HLR('O,DD,NEXT,GRU9,CLOSE'); V('LR_GRU9_Close', Held() + 'GRU9|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;
    [Test] procedure LR_GKU2_Ctl() begin HLR('O,GKU2,NEXT,CLOSE'); V('LR_GKU2_Ctl', 'O|1:new1|GKU2|2:new2|NEXT|Yes|3:new3|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_GKU2_Next() begin HLR('O,DD,NEXT,GKU2,NEXT'); V('LR_GKU2_Next', Held() + 'GKU2|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_GKU2_Close() begin HLR('O,DD,NEXT,GKU2,CLOSE'); V('LR_GKU2_Close', Held() + 'GKU2|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;
    [Test] procedure LR_GKU9_Ctl() begin HLR('O,GKU9,NEXT,CLOSE'); V('LR_GKU9_Ctl', 'O|1:new1|GKU9|RAISE The row does not exist on the TestPage.|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_GKU9_Next() begin HLR('O,DD,NEXT,GKU9,NEXT'); V('LR_GKU9_Next', Held() + 'GKU9|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure LR_GKU9_Close() begin HLR('O,DD,NEXT,GKU9,CLOSE'); V('LR_GKU9_Close', Held() + 'GKU9|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;

    [Test] procedure CR_DM_Ctl() begin HCR('O,DM,NEXT,CLOSE'); V('CR_DM_Ctl', 'O|1:new1|DM|t|TM1=again|1:again|NEXT|No|E SaveAbort: Page cannot be saved.|1:again|CLOSE|'); end;
    [Test] procedure CR_DM_Next() begin HCR('O,DD,NEXT,DM,NEXT'); V('CR_DM_Next', Held() + 'DM|t|TM1=again|1:again|NEXT|No|1:again|'); end;
    [Test] procedure CR_DM_Close() begin HCR('O,DD,NEXT,DM,CLOSE'); V('CR_DM_Close', Held() + 'DM|t|TM1=again|1:again|CLOSE|'); end;
    [Test] procedure CR_DN_Ctl() begin HCR('O,DN,NEXT,CLOSE'); V('CR_DN_Ctl', 'O|1:new1|DN|t|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_DN_Next() begin HCR('O,DD,NEXT,DN,NEXT'); V('CR_DN_Next', Held() + 'DN|t|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_DN_Close() begin HCR('O,DD,NEXT,DN,CLOSE'); V('CR_DN_Close', Held() + 'DN|t|1:changed|CLOSE|'); end;
    [Test] procedure CR_DU_Ctl() begin HCR('O,DU,NEXT,CLOSE'); V('CR_DU_Ctl', 'O|1:new1|DU|t|1:unsaved|NEXT|No|E SaveAbort: Page cannot be saved.|1:unsaved|CLOSE|'); end;
    [Test] procedure CR_DU_Next() begin HCR('O,DD,NEXT,DU,NEXT'); V('CR_DU_Next', Held() + 'DU|t|1:unsaved|NEXT|No|1:unsaved|'); end;
    [Test] procedure CR_DU_Close() begin HCR('O,DD,NEXT,DU,CLOSE'); V('CR_DU_Close', Held() + 'DU|t|1:unsaved|CLOSE|'); end;
    [Test] procedure CR_AM_Ctl() begin HCR('O,AM,NEXT,CLOSE'); V('CR_AM_Ctl', 'O|1:new1|AM|t|TM1=again|1:again|NEXT|No|E SaveAbort: Page cannot be saved.|1:again|CLOSE|'); end;
    [Test] procedure CR_AM_Next() begin HCR('O,DD,NEXT,AM,NEXT'); V('CR_AM_Next', Held() + 'AM|t|TM1=again|1:again|NEXT|No|1:again|'); end;
    [Test] procedure CR_AM_Close() begin HCR('O,DD,NEXT,AM,CLOSE'); V('CR_AM_Close', Held() + 'AM|t|TM1=again|1:again|CLOSE|'); end;
    [Test] procedure CR_AN_Ctl() begin HCR('O,AN,NEXT,CLOSE'); V('CR_AN_Ctl', 'O|1:new1|AN|t|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_AN_Next() begin HCR('O,DD,NEXT,AN,NEXT'); V('CR_AN_Next', Held() + 'AN|t|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_AN_Close() begin HCR('O,DD,NEXT,AN,CLOSE'); V('CR_AN_Close', Held() + 'AN|t|1:changed|CLOSE|'); end;
    [Test] procedure CR_AU_Ctl() begin HCR('O,AU,NEXT,CLOSE'); V('CR_AU_Ctl', 'O|1:new1|AU|t|1:unsaved|NEXT|No|E SaveAbort: Page cannot be saved.|1:unsaved|CLOSE|'); end;
    [Test] procedure CR_AU_Next() begin HCR('O,DD,NEXT,AU,NEXT'); V('CR_AU_Next', Held() + 'AU|t|1:unsaved|NEXT|No|1:unsaved|'); end;
    [Test] procedure CR_AU_Close() begin HCR('O,DD,NEXT,AU,CLOSE'); V('CR_AU_Close', Held() + 'AU|t|1:unsaved|CLOSE|'); end;
    [Test] procedure CR_KM_Ctl() begin HCR('O,KM,NEXT,CLOSE'); V('CR_KM_Ctl', 'O|1:new1|KM|t|TM1=again|1:again|NEXT|No|E SaveAbort: Page cannot be saved.|1:again|CLOSE|'); end;
    [Test] procedure CR_KM_Next() begin HCR('O,DD,NEXT,KM,NEXT'); V('CR_KM_Next', Held() + 'KM|t|TM1=again|1:again|NEXT|No|1:again|'); end;
    [Test] procedure CR_KM_Close() begin HCR('O,DD,NEXT,KM,CLOSE'); V('CR_KM_Close', Held() + 'KM|t|TM1=again|1:again|CLOSE|'); end;
    [Test] procedure CR_KN_Ctl() begin HCR('O,KN,NEXT,CLOSE'); V('CR_KN_Ctl', 'O|1:new1|KN|t|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_KN_Next() begin HCR('O,DD,NEXT,KN,NEXT'); V('CR_KN_Next', Held() + 'KN|t|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_KN_Close() begin HCR('O,DD,NEXT,KN,CLOSE'); V('CR_KN_Close', Held() + 'KN|t|1:changed|CLOSE|'); end;
    [Test] procedure CR_KU_Ctl() begin HCR('O,KU,NEXT,CLOSE'); V('CR_KU_Ctl', 'O|1:new1|KU|t|1:unsaved|NEXT|No|E SaveAbort: Page cannot be saved.|1:unsaved|CLOSE|'); end;
    [Test] procedure CR_KU_Next() begin HCR('O,DD,NEXT,KU,NEXT'); V('CR_KU_Next', Held() + 'KU|t|1:unsaved|NEXT|No|1:unsaved|'); end;
    [Test] procedure CR_KU_Close() begin HCR('O,DD,NEXT,KU,CLOSE'); V('CR_KU_Close', Held() + 'KU|t|1:unsaved|CLOSE|'); end;
    [Test] procedure CR_ASC_Ctl() begin HCR('O,ASC,NEXT,CLOSE'); V('CR_ASC_Ctl', 'O|1:new1|ASC|3:new3|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_ASC_Next() begin HCR('O,DD,NEXT,ASC,NEXT'); V('CR_ASC_Next', Held() + 'ASC|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_ASC_Close() begin HCR('O,DD,NEXT,ASC,CLOSE'); V('CR_ASC_Close', Held() + 'ASC|1:changed|CLOSE|'); end;
    [Test] procedure CR_ASC_Prev() begin HCR('O,DD,NEXT,ASC,PREV'); V('CR_ASC_Prev', Held() + 'ASC|1:changed|PREV|No|1:changed|'); end;
    [Test] procedure CR_FFU2_Ctl() begin HCR('O,FFU2,NEXT,CLOSE'); V('CR_FFU2_Ctl', 'O|1:new1|FFU2|2:new2|NEXT|Yes|3:new3|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_FFU2_Next() begin HCR('O,DD,NEXT,FFU2,NEXT'); V('CR_FFU2_Next', Held() + 'FFU2|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_FFU2_Close() begin HCR('O,DD,NEXT,FFU2,CLOSE'); V('CR_FFU2_Close', Held() + 'FFU2|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;
    [Test] procedure CR_FFUX_Ctl() begin HCR('O,FFUX,NEXT,CLOSE'); V('CR_FFUX_Ctl', 'O|1:new1|FFUX|RAISE The row does not exist on the TestPage.|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_FFUX_Next() begin HCR('O,DD,NEXT,FFUX,NEXT'); V('CR_FFUX_Next', Held() + 'FFUX|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_FFUX_Close() begin HCR('O,DD,NEXT,FFUX,CLOSE'); V('CR_FFUX_Close', Held() + 'FFUX|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;
    [Test] procedure CR_FFUC_Ctl() begin HCR('O,FFUC,NEXT,CLOSE'); V('CR_FFUC_Ctl', 'O|1:new1|FFUC|RAISE The row does not exist on the TestPage.|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_FFUC_Next() begin HCR('O,DD,NEXT,FFUC,NEXT'); V('CR_FFUC_Next', Held() + 'FFUC|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_FFUC_Close() begin HCR('O,DD,NEXT,FFUC,CLOSE'); V('CR_FFUC_Close', Held() + 'FFUC|1:changed|CLOSE|'); end;
    [Test] procedure CR_GRU1_Ctl() begin HCR('O,GRU1,NEXT,CLOSE'); V('CR_GRU1_Ctl', 'O|1:new1|GRU1|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_GRU1_Next() begin HCR('O,DD,NEXT,GRU1,NEXT'); V('CR_GRU1_Next', Held() + 'GRU1|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_GRU1_Close() begin HCR('O,DD,NEXT,GRU1,CLOSE'); V('CR_GRU1_Close', Held() + 'GRU1|1:changed|CLOSE|'); end;
    [Test] procedure CR_GRU2_Ctl() begin HCR('O,GRU2,NEXT,CLOSE'); V('CR_GRU2_Ctl', 'O|1:new1|GRU2|2:new2|NEXT|Yes|3:new3|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_GRU2_Next() begin HCR('O,DD,NEXT,GRU2,NEXT'); V('CR_GRU2_Next', Held() + 'GRU2|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_GRU2_Close() begin HCR('O,DD,NEXT,GRU2,CLOSE'); V('CR_GRU2_Close', Held() + 'GRU2|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;
    [Test] procedure CR_GRU9_Ctl() begin HCR('O,GRU9,NEXT,CLOSE'); V('CR_GRU9_Ctl', 'O|1:new1|GRU9|RAISE The row does not exist on the TestPage.|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_GRU9_Next() begin HCR('O,DD,NEXT,GRU9,NEXT'); V('CR_GRU9_Next', Held() + 'GRU9|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_GRU9_Close() begin HCR('O,DD,NEXT,GRU9,CLOSE'); V('CR_GRU9_Close', Held() + 'GRU9|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;
    [Test] procedure CR_GKU2_Ctl() begin HCR('O,GKU2,NEXT,CLOSE'); V('CR_GKU2_Ctl', 'O|1:new1|GKU2|2:new2|NEXT|Yes|3:new3|CLOSE|qc3:OK|closed3|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_GKU2_Next() begin HCR('O,DD,NEXT,GKU2,NEXT'); V('CR_GKU2_Next', Held() + 'GKU2|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_GKU2_Close() begin HCR('O,DD,NEXT,GKU2,CLOSE'); V('CR_GKU2_Close', Held() + 'GKU2|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;
    [Test] procedure CR_GKU9_Ctl() begin HCR('O,GKU9,NEXT,CLOSE'); V('CR_GKU9_Ctl', 'O|1:new1|GKU9|RAISE The row does not exist on the TestPage.|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_GKU9_Next() begin HCR('O,DD,NEXT,GKU9,NEXT'); V('CR_GKU9_Next', Held() + 'GKU9|RAISE The row does not exist on the TestPage.|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure CR_GKU9_Close() begin HCR('O,DD,NEXT,GKU9,CLOSE'); V('CR_GKU9_Close', Held() + 'GKU9|RAISE The row does not exist on the TestPage.|1:changed|CLOSE|'); end;

    [Test] procedure PR_PNEXT_Ctl() begin HPR('O,PNEXT,NEXT,CLOSE'); V('PR_PNEXT_Ctl', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|PNEXT|PR2|PR2|PC2|Yes|part 2:new2|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure PR_PNEXT_Next() begin HPR('O,DD,NEXT,PNEXT,NEXT'); V('PR_PNEXT_Next', HeldPart() + 'PNEXT|PR2|PR2|PC2|Yes|part 2:new2|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure PR_PNEXT_Close() begin HPR('O,DD,NEXT,PNEXT,CLOSE'); V('PR_PNEXT_Close', HeldPart() + 'PNEXT|PR2|PR2|PC2|Yes|part 2:new2|1:changed|CLOSE|'); end;
    [Test] procedure PR_PLAST_Ctl() begin HPR('O,PLAST,NEXT,CLOSE'); V('PR_PLAST_Ctl', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|PLAST|PR3|PR3|PC3|Yes|part 3:new3|1:new1|NEXT|Yes|2:new2|CLOSE|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure PR_PLAST_Next() begin HPR('O,DD,NEXT,PLAST,NEXT'); V('PR_PLAST_Next', HeldPart() + 'PLAST|PR3|PR3|PC3|Yes|part 3:new3|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure PR_PLAST_Close() begin HPR('O,DD,NEXT,PLAST,CLOSE'); V('PR_PLAST_Close', HeldPart() + 'PLAST|PR3|PR3|PC3|Yes|part 3:new3|1:changed|CLOSE|'); end;
    [Test] procedure PR_PSV_Ctl() begin HPR('O,PSV,NEXT,CLOSE'); V('PR_PSV_Ctl', 'O|PR1|PR2|PR3|PR1|PR1|PC1|1:new1|PSV|part 1:typed|1:new1|NEXT|Yes|2:new2|CLOSE|TM1=typed|qc2:OK|closed2|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure PR_PSV_Next() begin HPR('O,DD,NEXT,PSV,NEXT'); V('PR_PSV_Next', HeldPart() + 'PSV|part 1:typed|1:changed|NEXT|No|1:changed|'); end;
    [Test] procedure PR_PSV_Close() begin HPR('O,DD,NEXT,PSV,CLOSE'); V('PR_PSV_Close', HeldPart() + 'PSV|part 1:typed|1:changed|CLOSE|TM1=typed|'); end;
}
