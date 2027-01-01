// The step that follows a drill-down which changed and saved its row (the "held" row): another action, a filter,
// a typed value, a move, or Close. S, R and X pages are described in CrStepObjects.al.
// The trace holds each step, its answer, the row shown after it, errors, table OnModify (TM) and the rows at close.
codeunit 79025 "LT CR Step Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT CR Step Log";

    // The step right after the drill-down, on the first row.
    [Test] procedure LS_Held_X() begin LS('O,DD,X,CLOSE'); V('LS_Held_X', 'O|1:new1|DD|t|TM1=changed|1:changed|X|TM1=changed|xchanged|TM1=acted|1:acted|CLOSE|rows 1=acted 2=new2 3=new3 |'); end;
    [Test] procedure LS_Held_NOP() begin LS('O,DD,NOP,CLOSE'); V('LS_Held_NOP', 'O|1:new1|DD|t|TM1=changed|1:changed|NOP|TM1=changed|n|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LS_Held_FIL() begin LS('O,DD,FIL,CLOSE'); V('LS_Held_FIL', 'O|1:new1|DD|t|TM1=changed|1:changed|FIL|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LS_Held_FILX() begin LS('O,DD,FILX,CLOSE'); V('LS_Held_FILX', 'O|1:new1|DD|t|TM1=changed|1:changed|FILX|TM1=changed|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LS_Held_SV() begin LS('O,DD,SV,CLOSE'); V('LS_Held_SV', 'O|1:new1|DD|t|TM1=changed|1:changed|SV|1:typed|CLOSE|TM1=typed|rows 1=typed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Held_X() begin CS('O,DD,X,CLOSE'); V('CS_Held_X', 'O|1:new1|DD|t|TM1=changed|1:changed|X|TM1=changed|xchanged|TM1=acted|1:acted|CLOSE|rows 1=acted 2=new2 3=new3 |'); end;
    [Test] procedure CS_Held_NOP() begin CS('O,DD,NOP,CLOSE'); V('CS_Held_NOP', 'O|1:new1|DD|t|TM1=changed|1:changed|NOP|TM1=changed|n|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Held_FIL() begin CS('O,DD,FIL,CLOSE'); V('CS_Held_FIL', 'O|1:new1|DD|t|TM1=changed|1:changed|FIL|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Held_FILX() begin CS('O,DD,FILX,CLOSE'); V('CS_Held_FILX', 'O|1:new1|DD|t|TM1=changed|1:changed|FILX|TM1=changed|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Held_SV() begin CS('O,DD,SV,CLOSE'); V('CS_Held_SV', 'O|1:new1|DD|t|TM1=changed|1:changed|SV|1:typed|CLOSE|TM1=typed|rows 1=typed 2=new2 3=new3 |'); end;
    [Test] procedure CR_Held_X() begin CR('O,DD,X,CLOSE'); V('CR_Held_X', 'O|1:new1|DD|t|TM1=changed|1:changed|X|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure CR_Held_NOP() begin CR('O,DD,NOP,CLOSE'); V('CR_Held_NOP', 'O|1:new1|DD|t|TM1=changed|1:changed|NOP|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure CR_Held_FIL() begin CR('O,DD,FIL,CLOSE'); V('CR_Held_FIL', 'O|1:new1|DD|t|TM1=changed|1:changed|FIL|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure CR_Held_FILX() begin CR('O,DD,FILX,CLOSE'); V('CR_Held_FILX', 'O|1:new1|DD|t|TM1=changed|1:changed|FILX|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure CR_Held_SV() begin CR('O,DD,SV,CLOSE'); V('CR_Held_SV', 'O|1:new1|DD|t|TM1=changed|1:changed|SV|1:typed|CLOSE|RAISE Page cannot be saved.|1:typed|'); end;
    [Test] procedure LR_Held_FILX() begin LR('O,DD,FILX,CLOSE'); V('LR_Held_FILX', 'O|1:new1|DD|t|TM1=changed|1:changed|FILX|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure LX_Held_X() begin LX('O,DD,X,CLOSE'); V('LX_Held_X', 'O|1:new1|DD|t|TM1=changed|1:changed|X|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LX_Held_NOP() begin LX('O,DD,NOP,CLOSE'); V('LX_Held_NOP', 'O|1:new1|DD|t|TM1=changed|1:changed|NOP|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LX_Held_FIL() begin LX('O,DD,FIL,CLOSE'); V('LX_Held_FIL', 'O|1:new1|DD|t|TM1=changed|1:changed|FIL|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LX_Held_FILX() begin LX('O,DD,FILX,CLOSE'); V('LX_Held_FILX', 'O|1:new1|DD|t|TM1=changed|1:changed|FILX|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LX_Held_SV() begin LX('O,DD,SV,CLOSE'); V('LX_Held_SV', 'O|1:new1|DD|t|TM1=changed|1:changed|SV|1:typed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Held_X() begin CX('O,DD,X,CLOSE'); V('CX_Held_X', 'O|1:new1|DD|t|TM1=changed|1:changed|X|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CX_Held_NOP() begin CX('O,DD,NOP,CLOSE'); V('CX_Held_NOP', 'O|1:new1|DD|t|TM1=changed|1:changed|NOP|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CX_Held_FIL() begin CX('O,DD,FIL,CLOSE'); V('CX_Held_FIL', 'O|1:new1|DD|t|TM1=changed|1:changed|FIL|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CX_Held_FILX() begin CX('O,DD,FILX,CLOSE'); V('CX_Held_FILX', 'O|1:new1|DD|t|TM1=changed|1:changed|FILX|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CX_Held_SV() begin CX('O,DD,SV,CLOSE'); V('CX_Held_SV', 'O|1:new1|DD|t|TM1=changed|1:changed|SV|1:typed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;

    // After a refused move.
    [Test] procedure CR_Refused_X() begin CR('O,DD,NEXT,X,CLOSE'); V('CR_Refused_X', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|X|1:changed|CLOSE|'); end;
    [Test] procedure CR_Refused_FIL() begin CR('O,DD,NEXT,FIL,CLOSE'); V('CR_Refused_FIL', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FIL|1:changed|CLOSE|'); end;
    [Test] procedure CR_Refused_FILX() begin CR('O,DD,NEXT,FILX,CLOSE'); V('CR_Refused_FILX', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|FILX|1:changed|CLOSE|'); end;
    [Test] procedure CR_Refused_SV() begin CR('O,DD,NEXT,SV,CLOSE'); V('CR_Refused_SV', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|SV|1:typed|CLOSE|'); end;
    [Test] procedure CR_Refused_K2() begin CR('O,DD,NEXT,K2,CLOSE'); V('CR_Refused_K2', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K2|No|1:changed|CLOSE|'); end;
    [Test] procedure LR_HeldX_Next() begin LR('O,DD,X,NEXT,CLOSE'); V('LR_HeldX_Next', 'O|1:new1|DD|t|TM1=changed|1:changed|X|E SaveAbort: Page cannot be saved.|1:changed|NEXT|No|1:changed|CLOSE|'); end;
    [Test] procedure LR_HeldFIL_First() begin LR('O,DD,FIL,FIRST,CLOSE'); V('LR_HeldFIL_First', 'O|1:new1|DD|t|TM1=changed|1:changed|FIL|E SaveAbort: Page cannot be saved.|1:changed|FIRST|Yes|1:changed|CLOSE|'); end;

    // The first move off a refusing page's row, not from the first row.
    [Test] procedure CR_Mid_First() begin CR('O,K2,DD,FIRST,CLOSE'); V('CR_Mid_First', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|2:changed|CLOSE|'); end;
    [Test] procedure CR_Mid_Last() begin CR('O,K2,DD,LAST,CLOSE'); V('CR_Mid_Last', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|2:changed|CLOSE|'); end;
    [Test] procedure CR_Mid_Prev() begin CR('O,K2,DD,PREV,CLOSE'); V('CR_Mid_Prev', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|PREV|No|E SaveAbort: Page cannot be saved.|2:changed|CLOSE|'); end;
    [Test] procedure CR_Mid_K3() begin CR('O,K2,DD,K3,CLOSE'); V('CR_Mid_K3', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|K3|No|E SaveAbort: Page cannot be saved.|2:changed|CLOSE|'); end;
    [Test] procedure CR_Mid_K2() begin CR('O,K2,DD,K2,CLOSE'); V('CR_Mid_K2', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|K2|Yes|E SaveAbort: Page cannot be saved.|2:changed|CLOSE|'); end;
    [Test] procedure LR_Mid_First() begin LR('O,NEXT,DD,FIRST,CLOSE'); V('LR_Mid_First', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|FIRST|No|E SaveAbort: Page cannot be saved.|2:changed|CLOSE|'); end;
    [Test] procedure LR_Mid_Last() begin LR('O,NEXT,DD,LAST,CLOSE'); V('LR_Mid_Last', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|2:changed|CLOSE|'); end;
    [Test] procedure LR_Mid_Prev() begin LR('O,NEXT,DD,PREV,CLOSE'); V('LR_Mid_Prev', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|PREV|No|E SaveAbort: Page cannot be saved.|2:changed|CLOSE|'); end;
    [Test] procedure LR_Mid_K2() begin LR('O,NEXT,DD,K2,CLOSE'); V('LR_Mid_K2', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|K2|Yes|E SaveAbort: Page cannot be saved.|2:changed|CLOSE|'); end;

    // A move with no row on that side.
    [Test] procedure CR_Edge_First() begin CR('O,DD,FIRST,CLOSE'); V('CR_Edge_First', 'O|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure CR_Edge_Last() begin CR('O,K3,DD,LAST,CLOSE'); V('CR_Edge_Last', 'O|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|'); end;
    [Test] procedure CR_Edge_Next() begin CR('O,K3,DD,NEXT,CLOSE'); V('CR_Edge_Next', 'O|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|'); end;
    [Test] procedure CR_Edge_Prev() begin CR('O,DD,PREV,CLOSE'); V('CR_Edge_Prev', 'O|1:new1|DD|t|TM1=changed|1:changed|PREV|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure LR_Edge_Prev() begin LR('O,DD,PREV,CLOSE'); V('LR_Edge_Prev', 'O|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure LS_Edge_Prev() begin LS('O,DD,PREV,CLOSE'); V('LS_Edge_Prev', 'O|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LS_Edge_Next() begin LS('O,LAST,DD,NEXT,CLOSE'); V('LS_Edge_Next', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure LS_Edge_Last() begin LS('O,LAST,DD,LAST,CLOSE'); V('LS_Edge_Last', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|3:changed|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure LX_Edge_Prev() begin LX('O,DD,PREV,CLOSE'); V('LX_Edge_Prev', 'O|1:new1|DD|t|TM1=changed|1:changed|PREV|No|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LX_Edge_Next() begin LX('O,LAST,DD,NEXT,CLOSE'); V('LX_Edge_Next', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LX_Edge_Last() begin LX('O,LAST,DD,LAST,CLOSE'); V('LX_Edge_Last', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Edge_Next() begin CX('O,K3,DD,NEXT,CLOSE'); V('CX_Edge_Next', 'O|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Edge_First() begin CX('O,DD,FIRST,CLOSE'); V('CX_Edge_First', 'O|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;

    // After a page that records at Close left the row.
    [Test] procedure LX_Left_X() begin LX('O,DD,NEXT,X,CLOSE'); V('LX_Left_X', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|X|xnew2|TM2=acted|2:acted|CLOSE|rows 1=changed 2=acted 3=new3 |'); end;
    [Test] procedure CX_Left_X() begin CX('O,DD,NEXT,X,CLOSE'); V('CX_Left_X', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|X|xnew2|TM2=acted|2:acted|CLOSE|rows 1=changed 2=acted 3=new3 |'); end;

    local procedure V(Cell: Text; Expected: Text)
    begin
        if L.Trace() <> Expected then
            Error('%1: expected <%2> but the trace was <%3>', Cell, Expected, L.Trace());
    end;

    local procedure LS(Ops: Text)
    var
        P: TestPage "LT CR Step LS";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'X': P.X.Invoke();
                'NOP': P.NOP.Invoke();
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'K2': L.Add(Format(P.GoToKey(2)));
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIL': P.Filter.SetFilter("No.", '1..2');
                'FILX': P.Filter.SetFilter("No.", '2..3');
                'SV': begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure LR(Ops: Text)
    var
        P: TestPage "LT CR Step LR";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'X': P.X.Invoke();
                'NOP': P.NOP.Invoke();
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'K2': L.Add(Format(P.GoToKey(2)));
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIL': P.Filter.SetFilter("No.", '1..2');
                'FILX': P.Filter.SetFilter("No.", '2..3');
                'SV': begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure LX(Ops: Text)
    var
        P: TestPage "LT CR Step LX";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'X': P.X.Invoke();
                'NOP': P.NOP.Invoke();
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'K2': L.Add(Format(P.GoToKey(2)));
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIL': P.Filter.SetFilter("No.", '1..2');
                'FILX': P.Filter.SetFilter("No.", '2..3');
                'SV': begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CS(Ops: Text)
    var
        P: TestPage "LT CR Step CS";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'X': P.X.Invoke();
                'NOP': P.NOP.Invoke();
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'K2': L.Add(Format(P.GoToKey(2)));
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIL': P.Filter.SetFilter("No.", '1..2');
                'FILX': P.Filter.SetFilter("No.", '2..3');
                'SV': begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CR(Ops: Text)
    var
        P: TestPage "LT CR Step CR";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'X': P.X.Invoke();
                'NOP': P.NOP.Invoke();
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'K2': L.Add(Format(P.GoToKey(2)));
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIL': P.Filter.SetFilter("No.", '1..2');
                'FILX': P.Filter.SetFilter("No.", '2..3');
                'SV': begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CX(Ops: Text)
    var
        P: TestPage "LT CR Step CX";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'X': P.X.Invoke();
                'NOP': P.NOP.Invoke();
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'K2': L.Add(Format(P.GoToKey(2)));
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIL': P.Filter.SetFilter("No.", '1..2');
                'FILX': P.Filter.SetFilter("No.", '2..3');
                'SV': begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;
}
