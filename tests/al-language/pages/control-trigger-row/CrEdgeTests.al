// The moves and steps at the edges of a list or card after a control trigger changed, assigned or did not change its
// row (al-runner 12761, 12759). Each test compares the whole trace, or the error BC raised.
// Steps: DD drill-down with Rec.Modify(true), DA assigns only, D0 changes nothing, AE AssistEdit and LU Lookup with Modify;
// a step that starts with '-' is not followed by a read of the page.
codeunit 79030 "LT CRE Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT CRE Log";

    local procedure V(Cell: Text; Expected: Text)
    begin
        if L.Trace() <> Expected then
            Error('%1: expected <%2> but the trace was <%3>', Cell, Expected, L.Trace());
    end;

    local procedure Start(Ops: Text; var Steps: List of [Text])
    begin
        L.Start(); Steps := Ops.Split(',');
    end;

    local procedure Next_(var O: Text; var Quiet: Boolean)
    begin
        Quiet := O.StartsWith('-'); O := O.TrimStart('-'); L.Add(O);
        case O of 'DD', 'AE', 'LU': L.Mode('M'); 'DA': L.Mode('A'); 'D0': L.Mode('0'); end;
    end;

    local procedure GS(Ops: Text)
    var P: TestPage "LT CRE GS"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps);
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure GR(Ops: Text)
    var P: TestPage "LT CRE GR"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps);
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure GX(Ops: Text)
    var P: TestPage "LT CRE GX"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps);
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure TS(Ops: Text)
    var P: TestPage "LT CRE TS"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps);
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'AE': P.V.AssistEdit(); 'LU': P.V.Lookup();
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure TX(Ops: Text)
    var P: TestPage "LT CRE TX"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps);
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure DS(Ops: Text)
    var P: TestPage "LT CRE DS"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps); L.FillDb();
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure DR(Ops: Text)
    var P: TestPage "LT CRE DR"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps); L.FillDb();
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure DX(Ops: Text)
    var P: TestPage "LT CRE DX"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps); L.FillDb();
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure FS(Ops: Text)
    var P: TestPage "LT CRE FS"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps); L.FillDb();
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure CX(Ops: Text)
    var P: TestPage "LT CRE CX"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps);
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure CS(Ops: Text)
    var P: TestPage "LT CRE CS"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps);
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure BX(Ops: Text)
    var P: TestPage "LT CRE BX"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps); L.FillDb();
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure QR(Ops: Text)
    var P: TestPage "LT CRE QR"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps);
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure QS(Ops: Text)
    var P: TestPage "LT CRE QS"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps);
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    local procedure ES(Ops: Text)
    var P: TestPage "LT CRE ES"; Steps: List of [Text]; O: Text; Q: Boolean;
    begin
        Start(Ops, Steps);
        foreach O in Steps do begin
            Next_(O, Q);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            if not Q then begin L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value() + ':' + P.V.Value()); L.Err(); end;
        end;
    end;

    // 1: Last on the last row, and the other moves without a row that way, with code in OnAfterGetRecord.
    [Test] procedure GS_Base_LastLast() begin GS('O,LAST,LAST,CLOSE'); V('GS_Base_LastLast', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|LAST|Yes|3:new3:vnew3|CLOSE|g3|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure GS_Last() begin GS('O,LAST,DD,LAST,CLOSE'); V('GS_Last', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|LAST|Yes|3:changed:vnew3|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure GS_Last_NoRead() begin GS('O,LAST,-DD,LAST,CLOSE'); V('GS_Last_NoRead', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|LAST|Yes|3:changed:vnew3|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure GS_Last_Twice() begin GS('O,LAST,DD,LAST,LAST,CLOSE'); V('GS_Last_Twice', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|LAST|Yes|3:changed:vnew3|LAST|Yes|3:changed:vnew3|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure GS_Last_Prev_Next() begin GS('O,LAST,DD,LAST,PREV,NEXT,CLOSE'); V('GS_Last_Prev_Next', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|LAST|Yes|3:changed:vnew3|PREV|TM3=changed|Yes|2:new2:vnew2|NEXT|Yes|3:changed:vnew3|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure GS_Next() begin GS('O,LAST,DD,NEXT,CLOSE'); V('GS_Next', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|NEXT|No|3:changed:vnew3|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure GS_Prev() begin GS('O,DD,PREV,CLOSE'); V('GS_Prev', 'O|g1|g2|g3|g1|1:new1:vnew1|DD|t|TM1=changed|1:changed:vnew1|PREV|No|1:changed:vnew1|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure GS_First() begin GS('O,DD,FIRST,CLOSE'); V('GS_First', 'O|g1|g2|g3|g1|1:new1:vnew1|DD|t|TM1=changed|1:changed:vnew1|FIRST|Yes|1:changed:vnew1|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure GS_Mid_Last() begin GS('O,DD,LAST,CLOSE'); V('GS_Mid_Last', 'O|g1|g2|g3|g1|1:new1:vnew1|DD|t|TM1=changed|1:changed:vnew1|LAST|TM1=changed|Yes|3:new3:vnew3|CLOSE|g3|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure GS_K2_DD_Next() begin GS('O,K2,DD,NEXT,CLOSE'); V('GS_K2_DD_Next', 'O|g1|g2|g3|g1|1:new1:vnew1|K2|Yes|2:new2:vnew2|DD|g2|t|TM2=changed|2:changed:vnew2|NEXT|TM2=changed|Yes|3:new3:vnew3|CLOSE|g3|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure GS_K2_DD_Close() begin GS('O,K2,DD,CLOSE'); V('GS_K2_DD_Close', 'O|g1|g2|g3|g1|1:new1:vnew1|K2|Yes|2:new2:vnew2|DD|g2|t|TM2=changed|2:changed:vnew2|CLOSE|TM2=changed|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure GS_K2_D0_Next() begin GS('O,K2,D0,NEXT,CLOSE'); V('GS_K2_D0_Next', 'O|g1|g2|g3|g1|1:new1:vnew1|K2|Yes|2:new2:vnew2|D0|g2|t|2:new2:vnew2|NEXT|Yes|3:new3:vnew3|CLOSE|g3|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure GR_Last() begin GR('O,LAST,DD,LAST,CLOSE'); V('GR_Last', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|LAST|Yes|3:changed:vnew3|CLOSE|RAISE Page cannot be saved.|3:changed:vnew3|'); end;
    [Test] procedure GR_Next() begin GR('O,LAST,DD,NEXT,CLOSE'); V('GR_Next', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|NEXT|No|3:changed:vnew3|CLOSE|RAISE Page cannot be saved.|3:changed:vnew3|'); end;
    [Test] procedure GX_Last() begin GX('O,LAST,DD,LAST,CLOSE'); V('GX_Last', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|LAST|Yes|3:changed:vnew3|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure GX_Last_NoRead() begin GX('O,LAST,-DD,LAST,CLOSE'); V('GX_Last_NoRead', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|LAST|Yes|3:changed:vnew3|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure GX_Last_Prev_Next() begin GX('O,LAST,DD,LAST,PREV,NEXT,CLOSE'); V('GX_Last_Prev_Next', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|LAST|Yes|3:changed:vnew3|PREV|Yes|2:new2:vnew2|NEXT|Yes|3:changed:vnew3|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure GX_Next() begin GX('O,LAST,DD,NEXT,CLOSE'); V('GX_Next', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|NEXT|No|3:changed:vnew3|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure QS_Last() begin QS('O,LAST,DD,LAST,CLOSE'); V('QS_Last', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|3:changed:vnew3|LAST|Yes|3:changed:vnew3|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure QS_Next() begin QS('O,LAST,DD,NEXT,CLOSE'); V('QS_Next', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|3:changed:vnew3|NEXT|No|3:changed:vnew3|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure FS_Base_LastLast() begin FS('O,LAST,LAST,CLOSE'); V('FS_Base_LastLast', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|LAST|Yes|3:new3:vnew3|CLOSE|g3|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure FS_Last() begin FS('O,LAST,DD,LAST,CLOSE'); V('FS_Last', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|LAST|Yes|3:changed:vnew3|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure FS_Last_NoRead() begin FS('O,LAST,-DD,LAST,CLOSE'); V('FS_Last_NoRead', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|LAST|Yes|3:changed:vnew3|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure FS_Next() begin FS('O,LAST,DD,NEXT,CLOSE'); V('FS_Next', 'O|g1|g2|g3|g1|1:new1:vnew1|LAST|Yes|3:new3:vnew3|DD|g3|t|TM3=changed|3:changed:vnew3|NEXT|No|3:changed:vnew3|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure FS_Prev() begin FS('O,DD,PREV,CLOSE'); V('FS_Prev', 'O|g1|g2|g3|g1|1:new1:vnew1|DD|t|TM1=changed|1:changed:vnew1|PREV|No|1:changed:vnew1|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;

    // 2: a card that refuses the save, over a table without Modify code.
    [Test] procedure QR_Next() begin QR('O,DD,NEXT,CLOSE'); V('QR_Next', 'O|1:new1:|DD|t|1:changed:|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed:|CLOSE|'); end;
    [Test] procedure QR_Close() begin QR('O,DD,CLOSE'); V('QR_Close', 'O|1:new1:|DD|t|1:changed:|CLOSE|RAISE Page cannot be saved.|1:changed:|'); end;
    [Test] procedure QR_Mid_First() begin QR('O,NEXT,DD,FIRST,CLOSE'); V('QR_Mid_First', 'O|1:new1:|NEXT|Yes|2:new2:|DD|t|2:changed:|FIRST|Yes|E SaveAbort: Page cannot be saved.|2:changed:|CLOSE|'); end;
    [Test] procedure QR_K2() begin QR('O,DD,K2,CLOSE'); V('QR_K2', 'O|1:new1:|DD|t|1:changed:|K2|No|E SaveAbort: Page cannot be saved.|1:changed:|CLOSE|'); end;
    [Test] procedure QR_X() begin QR('O,DD,X,CLOSE'); V('QR_X', 'O|1:new1:|DD|t|1:changed:|X|E SaveAbort: Page cannot be saved.|1:changed:|CLOSE|'); end;
    [Test] procedure QR_Assign_Next() begin QR('O,DA,NEXT,CLOSE'); V('QR_Assign_Next', 'O|1:new1:|DA|t|1:changed:|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed:|CLOSE|'); end;

    // 3: moves without a row that way over the database table.
    [Test] procedure DS_Next() begin DS('O,LAST,DD,NEXT,CLOSE'); V('DS_Next', 'O|1:new1:|LAST|Yes|3:new3:|DD|t|TM3=changed|3:changed:|NEXT|No|3:changed:|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure DS_Last() begin DS('O,LAST,DD,LAST,CLOSE'); V('DS_Last', 'O|1:new1:|LAST|Yes|3:new3:|DD|t|TM3=changed|3:changed:|LAST|Yes|3:changed:|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure DS_Last_NoRead() begin DS('O,LAST,-DD,LAST,CLOSE'); V('DS_Last_NoRead', 'O|1:new1:|LAST|Yes|3:new3:|DD|t|TM3=changed|LAST|Yes|3:changed:|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure DS_Prev() begin DS('O,DD,PREV,CLOSE'); V('DS_Prev', 'O|1:new1:|DD|t|TM1=changed|1:changed:|PREV|No|1:changed:|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure DS_X() begin DS('O,DD,X,CLOSE'); V('DS_X', 'O|1:new1:|DD|t|TM1=changed|1:changed:|X|TM1=changed|xchanged|1:changed:|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure DR_Next() begin DR('O,LAST,DD,NEXT,CLOSE'); V('DR_Next', 'O|1:new1:|LAST|Yes|3:new3:|DD|t|TM3=changed|3:changed:|NEXT|No|3:changed:|CLOSE|RAISE Page cannot be saved.|3:changed:|'); end;
    [Test] procedure DR_Last() begin DR('O,LAST,DD,LAST,CLOSE'); V('DR_Last', 'O|1:new1:|LAST|Yes|3:new3:|DD|t|TM3=changed|3:changed:|LAST|Yes|3:changed:|CLOSE|RAISE Page cannot be saved.|3:changed:|'); end;
    [Test] procedure DR_Prev() begin DR('O,DD,PREV,CLOSE'); V('DR_Prev', 'O|1:new1:|DD|t|TM1=changed|1:changed:|PREV|No|1:changed:|CLOSE|RAISE Page cannot be saved.|1:changed:|'); end;
    [Test] procedure DX_Next() begin DX('O,LAST,DD,NEXT,CLOSE'); V('DX_Next', 'O|1:new1:|LAST|Yes|3:new3:|DD|t|TM3=changed|3:changed:|NEXT|No|3:changed:|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure DX_Last() begin DX('O,LAST,DD,LAST,CLOSE'); V('DX_Last', 'O|1:new1:|LAST|Yes|3:new3:|DD|t|TM3=changed|3:changed:|LAST|Yes|3:changed:|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure DX_Prev() begin DX('O,DD,PREV,CLOSE'); V('DX_Prev', 'O|1:new1:|DD|t|TM1=changed|1:changed:|PREV|No|1:changed:|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure BX_Next() begin BX('O,LAST,DD,NEXT,CLOSE'); V('BX_Next', 'O|1:new1:|LAST|Yes|3:new3:|DD|t|TM3=changed|3:changed:|NEXT|No|3:changed:|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure BX_Prev() begin BX('O,DD,PREV,CLOSE'); V('BX_Prev', 'O|1:new1:|DD|t|TM1=changed|1:changed:|PREV|No|1:changed:|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;

    // 4: a row that was only assigned.
    [Test] procedure TS_Assign_Next() begin TS('O,LAST,DA,NEXT,CLOSE'); V('TS_Assign_Next', 'O|1:new1:|LAST|Yes|3:new3:|DA|t|3:changed:|NEXT|No|3:changed:|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure TS_Assign_Last() begin TS('O,LAST,DA,LAST,CLOSE'); V('TS_Assign_Last', 'O|1:new1:|LAST|Yes|3:new3:|DA|t|3:changed:|LAST|Yes|3:changed:|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure TS_Assign_Prev() begin TS('O,DA,PREV,CLOSE'); V('TS_Assign_Prev', 'O|1:new1:|DA|t|1:changed:|PREV|No|1:changed:|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure TS_Assign_X() begin TS('O,DA,X,CLOSE'); V('TS_Assign_X', 'O|1:new1:|DA|t|1:changed:|X|TM1=changed|xchanged|1:changed:|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure TS_Assign_FILX() begin TS('O,DA,FILX,CLOSE'); V('TS_Assign_FILX', 'O|1:new1:|DA|t|1:changed:|FILX|TM1=changed|2:new2:|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure TX_Assign_Next() begin TX('O,LAST,DA,NEXT,CLOSE'); V('TX_Assign_Next', 'O|1:new1:|LAST|Yes|3:new3:|DA|t|3:changed:|NEXT|No|3:changed:|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure TX_Assign_Last() begin TX('O,LAST,DA,LAST,CLOSE'); V('TX_Assign_Last', 'O|1:new1:|LAST|Yes|3:new3:|DA|t|3:changed:|LAST|Yes|3:changed:|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure TX_Assign_X() begin TX('O,DA,X,CLOSE'); V('TX_Assign_X', 'O|1:new1:|DA|t|1:changed:|X|E SaveAbort: Page cannot be saved.|1:changed:|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CS_Assign_X() begin CS('O,DA,X,CLOSE'); V('CS_Assign_X', 'O|1:new1:|DA|t|1:changed:|X|TM1=changed|xchanged|1:changed:|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Assign_FILX() begin CS('O,DA,FILX,CLOSE'); V('CS_Assign_FILX', 'O|1:new1:|DA|t|1:changed:|FILX|TM1=changed|2:new2:|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Edge_Next() begin CS('O,LAST,DD,NEXT,CLOSE'); V('CS_Edge_Next', 'O|1:new1:|LAST|Yes|3:new3:|DD|t|TM3=changed|3:changed:|NEXT|TM3=changed|No|3:changed:|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure CS_Edge_Prev() begin CS('O,DD,PREV,CLOSE'); V('CS_Edge_Prev', 'O|1:new1:|DD|t|TM1=changed|1:changed:|PREV|TM1=changed|No|1:changed:|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CX_Assign_X() begin CX('O,DA,X,CLOSE'); V('CX_Assign_X', 'O|1:new1:|DA|t|1:changed:|X|E SaveAbort: Page cannot be saved.|1:changed:|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CX_Assign_EdgeNext() begin CX('O,LAST,DA,NEXT,CLOSE'); V('CX_Assign_EdgeNext', 'O|1:new1:|LAST|Yes|3:new3:|DA|t|3:changed:|NEXT|No|3:changed:|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Edge_Prev() begin CX('O,DD,PREV,CLOSE'); V('CX_Edge_Prev', 'O|1:new1:|DD|t|TM1=changed|1:changed:|PREV|No|1:changed:|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Edge_Last() begin CX('O,LAST,DD,LAST,CLOSE'); V('CX_Edge_Last', 'O|1:new1:|LAST|Yes|3:new3:|DD|t|TM3=changed|3:changed:|LAST|No|3:changed:|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;

    // 5: a control trigger right after GoToKey moved a list.
    [Test] procedure TS_K2_DD_Next() begin TS('O,K2,DD,NEXT,CLOSE'); V('TS_K2_DD_Next', 'O|1:new1:|K2|Yes|2:new2:|DD|t|TM2=changed|2:changed:|NEXT|TM2=changed|Yes|3:new3:|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure TS_K2_DA_Next() begin TS('O,K2,DA,NEXT,CLOSE'); V('TS_K2_DA_Next', 'O|1:new1:|K2|Yes|2:new2:|DA|t|2:changed:|NEXT|TM2=changed|Yes|3:new3:|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure TS_K2_D0_Next() begin TS('O,K2,D0,NEXT,CLOSE'); V('TS_K2_D0_Next', 'O|1:new1:|K2|Yes|2:new2:|D0|t|2:new2:|NEXT|Yes|3:new3:|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure TS_K2_NoRead() begin TS('O,-K2,DD,NEXT,CLOSE'); V('TS_K2_NoRead', 'O|1:new1:|K2|Yes|DD|t|TM2=changed|2:changed:|NEXT|TM2=changed|Yes|3:new3:|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure TS_K2_AE_Next() begin TS('O,K2,AE,NEXT,CLOSE'); V('TS_K2_AE_Next', 'O|1:new1:|K2|Yes|2:new2:|AE|t|TM2=changed|2:changed:|NEXT|TM2=changed|Yes|3:new3:|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure TS_K2_LU_Next() begin TS('O,K2,LU,NEXT,CLOSE'); V('TS_K2_LU_Next', 'O|1:new1:|K2|Yes|2:new2:|LU|t|TM2=changed|2:changed:|NEXT|TM2=changed|Yes|3:new3:|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure DS_K2_DD_Next() begin DS('O,K2,DD,NEXT,CLOSE'); V('DS_K2_DD_Next', 'O|1:new1:|K2|Yes|2:new2:|DD|t|TM2=changed|2:changed:|NEXT|TM2=changed|Yes|3:new3:|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure TX_K2_DD_Close() begin TX('O,K2,DD,CLOSE'); V('TX_K2_DD_Close', 'O|1:new1:|K2|Yes|2:new2:|DD|t|TM2=changed|2:changed:|CLOSE|rows 1=new1 2=changed 3=new3 |E SaveAbort: Page cannot be saved.|'); end;

    // 6: OnAfterGetCurrRecord of an extension at a move, with and without a change before it.
    [Test] procedure ES_Next() begin ES('O,NEXT,NEXT,CLOSE'); V('ES_Next', 'O|PC1=new1|1:new1:|NEXT|PC2=new2|Yes|2:new2:|NEXT|PC3=new3|Yes|3:new3:|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure ES_D0_Next() begin ES('O,D0,NEXT,CLOSE'); V('ES_D0_Next', 'O|PC1=new1|1:new1:|D0|t|1:new1:|NEXT|PC2=new2|Yes|2:new2:|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure ES_DD_Next() begin ES('O,DD,NEXT,CLOSE'); V('ES_DD_Next', 'O|PC1=new1|1:new1:|DD|t|TM1=changed|1:changed:|NEXT|TM1=changed|PC2=new2|Yes|2:new2:|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure ES_DA_Next() begin ES('O,DA,NEXT,CLOSE'); V('ES_DA_Next', 'O|PC1=new1|1:new1:|DA|t|1:changed:|NEXT|TM1=changed|PC2=new2|Yes|2:new2:|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure ES_DD_Last() begin ES('O,DD,LAST,CLOSE'); V('ES_DD_Last', 'O|PC1=new1|1:new1:|DD|t|TM1=changed|1:changed:|LAST|TM1=changed|PC3=new3|Yes|3:new3:|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure ES_X_Next() begin ES('O,X,NEXT,CLOSE'); V('ES_X_Next', 'O|PC1=new1|1:new1:|X|xnew1|PC1=new1|1:new1:|NEXT|PC2=new2|Yes|2:new2:|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
}
