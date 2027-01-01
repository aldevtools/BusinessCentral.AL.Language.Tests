// Edges of a card, steps after a refused move and reads after a control trigger (al-runner 12761, 12759).
// Each test compares the whole trace. Steps: O OpenView, OE OpenEdit, DD drill-down with Rec.Modify(true), CM Commit,
// OK/CANCEL invoke that action, OKK the same without closing the trace's page, NEW New(), KEY Filter.SetCurrentKey,
// GF Filter.GetFilter, VC/GE ValidationErrorCount/GetValidationError of the page, FVC/FGE the same of the Status field.
codeunit 88552 "LT CRM Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT CRM Log";

    local procedure V(Cell: Text; Expected: Text)
    begin
        if L.Trace() <> Expected then
            Error('%1: expected <%2> but the trace was <%3>', Cell, Expected, L.Trace());
    end;

    local procedure LR(Ops: Text)
    var
        P: TestPage "LT CRM LR";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'OKK': begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(false); end;
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'OE': begin P.OpenEdit(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'OK': begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'CANCEL': begin asserterror begin P.Cancel().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEW': begin asserterror begin P.New(); L.Err(); Error('~'); end; L.After_(false); end;
                'KEY': begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); Error('~'); end; L.After_(false); end;
                'GF': L.Add(P.Filter.GetFilter("No."));
                'VC': L.Add(Format(P.ValidationErrorCount()));
                'GE': begin asserterror begin L.Add(P.GetValidationError()); Error('~'); end; L.After_(false); end;
                'FVC': L.Add(Format(P.Status.ValidationErrorCount()));
                'FGE': begin asserterror begin L.Add(P.Status.GetValidationError()); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure CR(Ops: Text)
    var
        P: TestPage "LT CRM CR";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'OKK': begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(false); end;
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'OE': begin P.OpenEdit(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'OK': begin asserterror begin P.OK().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'CANCEL': begin asserterror begin P.Cancel().Invoke(); L.Err(); Error('~'); end; L.After_(true); end;
                'NEW': begin asserterror begin P.New(); L.Err(); Error('~'); end; L.After_(false); end;
                'KEY': begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); Error('~'); end; L.After_(false); end;
                'GF': L.Add(P.Filter.GetFilter("No."));
                'VC': L.Add(Format(P.ValidationErrorCount()));
                'GE': begin asserterror begin L.Add(P.GetValidationError()); Error('~'); end; L.After_(false); end;
                'FVC': L.Add(Format(P.Status.ValidationErrorCount()));
                'FGE': begin asserterror begin L.Add(P.Status.GetValidationError()); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure CS(Ops: Text)
    var
        P: TestPage "LT CRM CS";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'GF': L.Add(P.Filter.GetFilter("No."));
                'VC': L.Add(Format(P.ValidationErrorCount()));
                'GE': begin asserterror begin L.Add(P.GetValidationError()); Error('~'); end; L.After_(false); end;
                'FVC': L.Add(Format(P.Status.ValidationErrorCount()));
                'FGE': begin asserterror begin L.Add(P.Status.GetValidationError()); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure CX(Ops: Text)
    var
        P: TestPage "LT CRM CX";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'GF': L.Add(P.Filter.GetFilter("No."));
                'VC': L.Add(Format(P.ValidationErrorCount()));
                'GE': begin asserterror begin L.Add(P.GetValidationError()); Error('~'); end; L.After_(false); end;
                'FVC': L.Add(Format(P.Status.ValidationErrorCount()));
                'FGE': begin asserterror begin L.Add(P.Status.GetValidationError()); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure LS(Ops: Text)
    var
        P: TestPage "LT CRM LS";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'GF': L.Add(P.Filter.GetFilter("No."));
                'VC': L.Add(Format(P.ValidationErrorCount()));
                'GE': begin asserterror begin L.Add(P.GetValidationError()); Error('~'); end; L.After_(false); end;
                'FVC': L.Add(Format(P.Status.ValidationErrorCount()));
                'FGE': begin asserterror begin L.Add(P.Status.GetValidationError()); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure LX(Ops: Text)
    var
        P: TestPage "LT CRM LX";
        O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'GF': L.Add(P.Filter.GetFilter("No."));
                'VC': L.Add(Format(P.ValidationErrorCount()));
                'GE': begin asserterror begin L.Add(P.GetValidationError()); Error('~'); end; L.After_(false); end;
                'FVC': L.Add(Format(P.Status.ValidationErrorCount()));
                'FGE': begin asserterror begin L.Add(P.Status.GetValidationError()); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure BS(Ops: Text)
    var
        P: TestPage "LT CRM BS";
        O: Text;
    begin
        L.Start();
        L.FillDb();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'GF': L.Add(P.Filter.GetFilter("No."));
                'VC': L.Add(Format(P.ValidationErrorCount()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); L.Db(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then begin L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err(); L.Db(); end;
        end;
    end;

    local procedure BR(Ops: Text)
    var
        P: TestPage "LT CRM BR";
        O: Text;
    begin
        L.Start();
        L.FillDb();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'OKK': begin asserterror begin P.OK().Invoke(); L.Err(); L.Db(); Error('~'); end; L.After_(false); end;
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'CM': Commit();
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'OK': begin asserterror begin P.OK().Invoke(); L.Err(); L.Db(); Error('~'); end; L.After_(true); end;
                'CANCEL': begin asserterror begin P.Cancel().Invoke(); L.Err(); L.Db(); Error('~'); end; L.After_(true); end;
                'NEW': begin asserterror begin P.New(); L.Err(); L.Db(); Error('~'); end; L.After_(false); end;
                'KEY': begin asserterror begin P.Filter.SetCurrentKey("No."); L.Err(); L.Db(); Error('~'); end; L.After_(false); end;
                'GF': L.Add(P.Filter.GetFilter("No."));
                'VC': L.Add(Format(P.ValidationErrorCount()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); L.Db(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then begin L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err(); L.Db(); end;
        end;
    end;

    local procedure BX(Ops: Text)
    var
        P: TestPage "LT CRM BX";
        O: Text;
    begin
        L.Start();
        L.FillDb();
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'K3': L.Add(Format(P.GoToKey(3)));
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'GF': L.Add(P.Filter.GetFilter("No."));
                'VC': L.Add(Format(P.ValidationErrorCount()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); L.Db(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then begin L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err(); L.Db(); end;
        end;
    end;

    // 1: moves with no row on that side.
    [Test] procedure CS_Edge_First() begin CS('O,DD,FIRST,CLOSE'); V('CS_Edge_First', 'O|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Edge_Last() begin CS('O,K3,DD,LAST,CLOSE'); V('CS_Edge_Last', 'O|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|TM3=changed|Yes|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure CRE_Edge_First() begin CR('OE,DD,FIRST,CLOSE'); V('CRE_Edge_First', 'OE|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure CRE_Edge_Last() begin CR('OE,K3,DD,LAST,CLOSE'); V('CRE_Edge_Last', 'OE|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|'); end;
    [Test] procedure CRE_Edge_Next() begin CR('OE,K3,DD,NEXT,CLOSE'); V('CRE_Edge_Next', 'OE|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|CLOSE|'); end;
    [Test] procedure CRE_Edge_Prev() begin CR('OE,DD,PREV,CLOSE'); V('CRE_Edge_Prev', 'OE|1:new1|DD|t|TM1=changed|1:changed|PREV|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure BS_Edge_First() begin BS('O,DD,FIRST,CLOSE'); V('BS_Edge_First', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |FIRST|TM1=changed|Yes|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|closed|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BS_Edge_Last() begin BS('O,K3,DD,LAST,CLOSE'); V('BS_Edge_Last', 'O|1:new1|db 1=new1 2=new2 3=new3 |K3|Yes|3:new3|db 1=new1 2=new2 3=new3 |DD|t|TM3=changed|3:changed|db 1=new1 2=new2 3=changed |LAST|TM3=changed|Yes|3:changed|db 1=new1 2=new2 3=changed |CLOSE|closed|db 1=new1 2=new2 3=changed |'); end;
    [Test] procedure BS_Edge_Next() begin BS('O,K3,DD,NEXT,CLOSE'); V('BS_Edge_Next', 'O|1:new1|db 1=new1 2=new2 3=new3 |K3|Yes|3:new3|db 1=new1 2=new2 3=new3 |DD|t|TM3=changed|3:changed|db 1=new1 2=new2 3=changed |NEXT|TM3=changed|No|3:changed|db 1=new1 2=new2 3=changed |CLOSE|closed|db 1=new1 2=new2 3=changed |'); end;
    [Test] procedure BS_Edge_Prev() begin BS('O,DD,PREV,CLOSE'); V('BS_Edge_Prev', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |PREV|TM1=changed|No|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|closed|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BR_Edge_First() begin BR('O,DD,FIRST,CLOSE'); V('BR_Edge_First', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BR_Edge_Last() begin BR('O,K3,DD,LAST,CLOSE'); V('BR_Edge_Last', 'O|1:new1|db 1=new1 2=new2 3=new3 |K3|Yes|3:new3|db 1=new1 2=new2 3=new3 |DD|t|TM3=changed|3:changed|db 1=new1 2=new2 3=changed |LAST|Yes|E SaveAbort: Page cannot be saved.|3:changed|db 1=new1 2=new2 3=changed |CLOSE|db 1=new1 2=new2 3=changed |'); end;
    [Test] procedure BR_Edge_Next() begin BR('O,K3,DD,NEXT,CLOSE'); V('BR_Edge_Next', 'O|1:new1|db 1=new1 2=new2 3=new3 |K3|Yes|3:new3|db 1=new1 2=new2 3=new3 |DD|t|TM3=changed|3:changed|db 1=new1 2=new2 3=changed |NEXT|No|E SaveAbort: Page cannot be saved.|3:changed|db 1=new1 2=new2 3=changed |CLOSE|db 1=new1 2=new2 3=changed |'); end;
    [Test] procedure BR_Edge_Prev() begin BR('O,DD,PREV,CLOSE'); V('BR_Edge_Prev', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |PREV|No|E SaveAbort: Page cannot be saved.|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BX_Edge_First() begin BX('O,DD,FIRST,CLOSE'); V('BX_Edge_First', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |FIRST|Yes|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|closed|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BX_Edge_Last() begin BX('O,K3,DD,LAST,CLOSE'); V('BX_Edge_Last', 'O|1:new1|db 1=new1 2=new2 3=new3 |K3|Yes|3:new3|db 1=new1 2=new2 3=new3 |DD|t|TM3=changed|3:changed|db 1=new1 2=new2 3=changed |LAST|Yes|3:changed|db 1=new1 2=new2 3=changed |CLOSE|closed|db 1=new1 2=new2 3=changed |'); end;
    [Test] procedure BX_Edge_Next() begin BX('O,K3,DD,NEXT,CLOSE'); V('BX_Edge_Next', 'O|1:new1|db 1=new1 2=new2 3=new3 |K3|Yes|3:new3|db 1=new1 2=new2 3=new3 |DD|t|TM3=changed|3:changed|db 1=new1 2=new2 3=changed |NEXT|No|3:changed|db 1=new1 2=new2 3=changed |CLOSE|closed|E SaveAbort: Page cannot be saved.|db 1=new1 2=new2 3=changed |'); end;
    [Test] procedure BX_Edge_Prev() begin BX('O,DD,PREV,CLOSE'); V('BX_Edge_Prev', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |PREV|No|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|closed|E SaveAbort: Page cannot be saved.|db 1=changed 2=new2 3=new3 |'); end;

    // 2: steps after a refused move, each with a control that holds no row.
    [Test] procedure LR_Ref_OK() begin LR('O,DD,NEXT,OK,CLOSE'); V('LR_Ref_OK', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|CLOSE|'); end;
    [Test] procedure LR_Ctl_OK() begin LR('O,OK,CLOSE'); V('LR_Ctl_OK', 'O|1:new1|OK|rows 1=new1 2=new2 3=new3 |CLOSE|RAISE The TestPage is not open.|'); end;
    [Test] procedure LR_Ref_Cancel() begin LR('O,DD,NEXT,CANCEL,CLOSE'); V('LR_Ref_Cancel', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|CLOSE|'); end;
    [Test] procedure LR_Ctl_Cancel() begin LR('O,CANCEL,CLOSE'); V('LR_Ctl_Cancel', 'O|1:new1|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_Ref_New() begin LR('O,DD,NEXT,NEW,CLOSE'); V('LR_Ref_New', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|CLOSE|'); end;
    [Test] procedure LR_Ctl_New() begin LR('O,NEW,CLOSE'); V('LR_Ctl_New', 'O|1:new1|NEW|0:|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LR_Ref_Key() begin LR('O,DD,NEXT,KEY,CLOSE'); V('LR_Ref_Key', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|CLOSE|'); end;
    [Test] procedure LR_Ctl_Key() begin LR('O,KEY,CLOSE'); V('LR_Ctl_Key', 'O|1:new1|KEY|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_Ref_OK() begin CR('O,DD,NEXT,OK,CLOSE'); V('CR_Ref_OK', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|CLOSE|'); end;
    [Test] procedure CR_Ctl_OK() begin CR('O,OK,CLOSE'); V('CR_Ctl_OK', 'O|1:new1|OK|rows 1=new1 2=new2 3=new3 |CLOSE|RAISE The TestPage is not open.|'); end;
    [Test] procedure CR_Ref_Cancel() begin CR('O,DD,NEXT,CANCEL,CLOSE'); V('CR_Ref_Cancel', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|CLOSE|'); end;
    [Test] procedure CR_Ctl_Cancel() begin CR('O,CANCEL,CLOSE'); V('CR_Ctl_Cancel', 'O|1:new1|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_Ref_New() begin CR('O,DD,NEXT,NEW,CLOSE'); V('CR_Ref_New', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|CLOSE|'); end;
    [Test] procedure CR_Ctl_New() begin CR('O,NEW,CLOSE'); V('CR_Ctl_New', 'O|1:new1|NEW|0:|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CR_Ref_Key() begin CR('O,DD,NEXT,KEY,CLOSE'); V('CR_Ref_Key', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|CLOSE|'); end;
    [Test] procedure CR_Ctl_Key() begin CR('O,KEY,CLOSE'); V('CR_Ctl_Key', 'O|1:new1|KEY|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LRE_Ref_OK() begin LR('OE,DD,NEXT,OK,CLOSE'); V('LRE_Ref_OK', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|CLOSE|'); end;
    [Test] procedure LRE_Ctl_OK() begin LR('OE,OK,CLOSE'); V('LRE_Ctl_OK', 'OE|1:new1|OK|rows 1=new1 2=new2 3=new3 |CLOSE|RAISE The TestPage is not open.|'); end;
    [Test] procedure LRE_Ref_Cancel() begin LR('OE,DD,NEXT,CANCEL,CLOSE'); V('LRE_Ref_Cancel', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|CLOSE|'); end;
    [Test] procedure LRE_Ctl_Cancel() begin LR('OE,CANCEL,CLOSE'); V('LRE_Ctl_Cancel', 'OE|1:new1|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LRE_Ref_New() begin LR('OE,DD,NEXT,NEW,CLOSE'); V('LRE_Ref_New', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|CLOSE|'); end;
    [Test] procedure LRE_Ctl_New() begin LR('OE,NEW,CLOSE'); V('LRE_Ctl_New', 'OE|1:new1|NEW|0:|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LRE_Ref_Key() begin LR('OE,DD,NEXT,KEY,CLOSE'); V('LRE_Ref_Key', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|CLOSE|'); end;
    [Test] procedure LRE_Ctl_Key() begin LR('OE,KEY,CLOSE'); V('LRE_Ctl_Key', 'OE|1:new1|KEY|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CRE_Ref_OK() begin CR('OE,DD,NEXT,OK,CLOSE'); V('CRE_Ref_OK', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OK|CLOSE|'); end;
    [Test] procedure CRE_Ctl_OK() begin CR('OE,OK,CLOSE'); V('CRE_Ctl_OK', 'OE|1:new1|OK|rows 1=new1 2=new2 3=new3 |CLOSE|RAISE The TestPage is not open.|'); end;
    [Test] procedure CRE_Ref_Cancel() begin CR('OE,DD,NEXT,CANCEL,CLOSE'); V('CRE_Ref_Cancel', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|CLOSE|'); end;
    [Test] procedure CRE_Ctl_Cancel() begin CR('OE,CANCEL,CLOSE'); V('CRE_Ctl_Cancel', 'OE|1:new1|CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CRE_Ref_New() begin CR('OE,DD,NEXT,NEW,CLOSE'); V('CRE_Ref_New', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|NEW|1:changed|CLOSE|'); end;
    [Test] procedure CRE_Ctl_New() begin CR('OE,NEW,CLOSE'); V('CRE_Ctl_New', 'OE|1:new1|NEW|0:|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CRE_Ref_Key() begin CR('OE,DD,NEXT,KEY,CLOSE'); V('CRE_Ref_Key', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|KEY|1:changed|CLOSE|'); end;
    [Test] procedure CRE_Ctl_Key() begin CR('OE,KEY,CLOSE'); V('CRE_Ctl_Key', 'OE|1:new1|KEY|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure BR_Ref_OK() begin BR('O,DD,NEXT,CM,OK,CLOSE'); V('BR_Ref_OK', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|db 1=changed 2=new2 3=new3 |CM|1:changed|db 1=changed 2=new2 3=new3 |OK|db 1=changed 2=new2 3=new3 |CLOSE|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BR_Ctl_OK() begin BR('O,OK,CLOSE'); V('BR_Ctl_OK', 'O|1:new1|db 1=new1 2=new2 3=new3 |OK|closed|db 1=new1 2=new2 3=new3 |CLOSE|RAISE The TestPage is not open.|'); end;
    [Test] procedure BR_Ref_Cancel() begin BR('O,DD,NEXT,CM,CANCEL,CLOSE'); V('BR_Ref_Cancel', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|db 1=changed 2=new2 3=new3 |CM|1:changed|db 1=changed 2=new2 3=new3 |CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BR_Ctl_Cancel() begin BR('O,CANCEL,CLOSE'); V('BR_Ctl_Cancel', 'O|1:new1|db 1=new1 2=new2 3=new3 |CANCEL|RAISE The built-in action = Cancel is not found on the page.|1:new1|db 1=new1 2=new2 3=new3 |CLOSE|closed|db 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure BR_Ref_New() begin BR('O,DD,NEXT,CM,NEW,CLOSE'); V('BR_Ref_New', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|db 1=changed 2=new2 3=new3 |CM|1:changed|db 1=changed 2=new2 3=new3 |NEW|db 1=changed 2=new2 3=new3 |1:changed|db 1=changed 2=new2 3=new3 |CLOSE|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BR_Ctl_New() begin BR('O,NEW,CLOSE'); V('BR_Ctl_New', 'O|1:new1|db 1=new1 2=new2 3=new3 |NEW|db 1=new1 2=new2 3=new3 |0:|db 1=new1 2=new2 3=new3 |CLOSE|closed|db 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure BR_Ref_Key() begin BR('O,DD,NEXT,CM,KEY,CLOSE'); V('BR_Ref_Key', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|db 1=changed 2=new2 3=new3 |CM|1:changed|db 1=changed 2=new2 3=new3 |KEY|db 1=changed 2=new2 3=new3 |1:changed|db 1=changed 2=new2 3=new3 |CLOSE|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BR_Ctl_Key() begin BR('O,KEY,CLOSE'); V('BR_Ctl_Key', 'O|1:new1|db 1=new1 2=new2 3=new3 |KEY|db 1=new1 2=new2 3=new3 |1:new1|db 1=new1 2=new2 3=new3 |CLOSE|closed|db 1=new1 2=new2 3=new3 |'); end;

    // OK then a read: does OK close the page.
    [Test] procedure LR_Ref_OKOpen() begin LR('O,DD,NEXT,OKK,NEXT,CLOSE'); V('LR_Ref_OKOpen', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OKK|1:changed|NEXT|No|1:changed|CLOSE|'); end;
    [Test] procedure CR_Ref_OKOpen() begin CR('O,DD,NEXT,OKK,NEXT,CLOSE'); V('CR_Ref_OKOpen', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OKK|1:changed|NEXT|No|1:changed|CLOSE|'); end;
    [Test] procedure LRE_Ref_OKOpen() begin LR('OE,DD,NEXT,OKK,NEXT,CLOSE'); V('LRE_Ref_OKOpen', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OKK|1:changed|NEXT|No|1:changed|CLOSE|'); end;
    [Test] procedure CRE_Ref_OKOpen() begin CR('OE,DD,NEXT,OKK,NEXT,CLOSE'); V('CRE_Ref_OKOpen', 'OE|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|OKK|1:changed|NEXT|No|1:changed|CLOSE|'); end;
    [Test] procedure BR_Ref_OKOpen() begin BR('O,DD,NEXT,CM,OKK,NEXT,CLOSE'); V('BR_Ref_OKOpen', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|db 1=changed 2=new2 3=new3 |CM|1:changed|db 1=changed 2=new2 3=new3 |OKK|db 1=changed 2=new2 3=new3 |1:changed|db 1=changed 2=new2 3=new3 |NEXT|No|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|db 1=changed 2=new2 3=new3 |'); end;

    // How the page reached the row with nothing on that side.
    [Test] procedure CX_Edge_Last_K3() begin CX('O,K3,DD,LAST,CLOSE'); V('CX_Edge_Last_K3', 'O|1:new1|K3|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure CX_Edge_Last_LL() begin CX('O,LAST,DD,LAST,CLOSE'); V('CX_Edge_Last_LL', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure BX_Edge_Last_LL() begin BX('O,LAST,DD,LAST,CLOSE'); V('BX_Edge_Last_LL', 'O|1:new1|db 1=new1 2=new2 3=new3 |LAST|Yes|3:new3|db 1=new1 2=new2 3=new3 |DD|t|TM3=changed|3:changed|db 1=new1 2=new2 3=changed |LAST|No|3:changed|db 1=new1 2=new2 3=changed |CLOSE|closed|E SaveAbort: Page cannot be saved.|db 1=new1 2=new2 3=changed |'); end;
    [Test] procedure CS_Edge_Last_LL() begin CS('O,LAST,DD,LAST,CLOSE'); V('CS_Edge_Last_LL', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|TM3=changed|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure BS_Edge_Last_LL() begin BS('O,LAST,DD,LAST,CLOSE'); V('BS_Edge_Last_LL', 'O|1:new1|db 1=new1 2=new2 3=new3 |LAST|Yes|3:new3|db 1=new1 2=new2 3=new3 |DD|t|TM3=changed|3:changed|db 1=new1 2=new2 3=changed |LAST|No|3:changed|db 1=new1 2=new2 3=changed |CLOSE|TM3=changed|closed|db 1=new1 2=new2 3=changed |'); end;
    [Test] procedure CR_Edge_Last_LL() begin CR('O,LAST,DD,LAST,CLOSE'); V('CR_Edge_Last_LL', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|'); end;
    [Test] procedure BR_Edge_Last_LL() begin BR('O,LAST,DD,LAST,CLOSE'); V('BR_Edge_Last_LL', 'O|1:new1|db 1=new1 2=new2 3=new3 |LAST|Yes|3:new3|db 1=new1 2=new2 3=new3 |DD|t|TM3=changed|3:changed|db 1=new1 2=new2 3=changed |LAST|No|3:changed|db 1=new1 2=new2 3=changed |CLOSE|RAISE Page cannot be saved.|3:changed|db 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CX_Edge_Last_NN() begin CX('O,NEXT,NEXT,DD,LAST,CLOSE'); V('CX_Edge_Last_NN', 'O|1:new1|NEXT|Yes|2:new2|NEXT|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure BX_Edge_Last_NN() begin BX('O,NEXT,NEXT,DD,LAST,CLOSE'); V('BX_Edge_Last_NN', 'O|1:new1|db 1=new1 2=new2 3=new3 |NEXT|Yes|2:new2|db 1=new1 2=new2 3=new3 |NEXT|Yes|3:new3|db 1=new1 2=new2 3=new3 |DD|t|TM3=changed|3:changed|db 1=new1 2=new2 3=changed |LAST|Yes|3:changed|db 1=new1 2=new2 3=changed |CLOSE|closed|db 1=new1 2=new2 3=changed |'); end;
    [Test] procedure CX_Edge_First_F() begin CX('O,K3,FIRST,DD,FIRST,CLOSE'); V('CX_Edge_First_F', 'O|1:new1|K3|Yes|3:new3|FIRST|Yes|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BX_Edge_First_F() begin BX('O,K3,FIRST,DD,FIRST,CLOSE'); V('BX_Edge_First_F', 'O|1:new1|db 1=new1 2=new2 3=new3 |K3|Yes|3:new3|db 1=new1 2=new2 3=new3 |FIRST|Yes|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |FIRST|Yes|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|closed|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Edge_First_F() begin CS('O,K3,FIRST,DD,FIRST,CLOSE'); V('CS_Edge_First_F', 'O|1:new1|K3|Yes|3:new3|FIRST|Yes|1:new1|DD|t|TM1=changed|1:changed|FIRST|TM1=changed|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BS_Edge_First_F() begin BS('O,K3,FIRST,DD,FIRST,CLOSE'); V('BS_Edge_First_F', 'O|1:new1|db 1=new1 2=new2 3=new3 |K3|Yes|3:new3|db 1=new1 2=new2 3=new3 |FIRST|Yes|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |FIRST|TM1=changed|Yes|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|closed|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CR_Edge_First_F() begin CR('O,K3,FIRST,DD,FIRST,CLOSE'); V('CR_Edge_First_F', 'O|1:new1|K3|Yes|3:new3|FIRST|Yes|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure BR_Edge_First_F() begin BR('O,K3,FIRST,DD,FIRST,CLOSE'); V('BR_Edge_First_F', 'O|1:new1|db 1=new1 2=new2 3=new3 |K3|Yes|3:new3|db 1=new1 2=new2 3=new3 |FIRST|Yes|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |FIRST|Yes|E SaveAbort: Page cannot be saved.|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CX_Edge_First_PP() begin CX('O,K3,PREV,PREV,DD,FIRST,CLOSE'); V('CX_Edge_First_PP', 'O|1:new1|K3|Yes|3:new3|PREV|Yes|2:new2|PREV|Yes|1:new1|DD|t|TM1=changed|1:changed|FIRST|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BX_Edge_First_PP() begin BX('O,K3,PREV,PREV,DD,FIRST,CLOSE'); V('BX_Edge_First_PP', 'O|1:new1|db 1=new1 2=new2 3=new3 |K3|Yes|3:new3|db 1=new1 2=new2 3=new3 |PREV|Yes|2:new2|db 1=new1 2=new2 3=new3 |PREV|Yes|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |FIRST|Yes|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|closed|db 1=changed 2=new2 3=new3 |'); end;

    // 3: reads between the drill-down and Close.
    [Test] procedure LS_Rd_None() begin LS('O,DD,CLOSE'); V('LS_Rd_None', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LS_Rd_GF() begin LS('O,DD,GF,CLOSE'); V('LS_Rd_GF', 'O|1:new1|DD|t|TM1=changed|1:changed|GF||1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LS_Rd_VC() begin LS('O,DD,VC,CLOSE'); V('LS_Rd_VC', 'O|1:new1|DD|t|TM1=changed|1:changed|VC|0|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LS_Rd_GE() begin LS('O,DD,GE,CLOSE'); V('LS_Rd_GE', 'O|1:new1|DD|t|TM1=changed|1:changed|GE||1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LS_Rd_FVC() begin LS('O,DD,FVC,CLOSE'); V('LS_Rd_FVC', 'O|1:new1|DD|t|TM1=changed|1:changed|FVC|0|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LS_Rd_FGE() begin LS('O,DD,FGE,CLOSE'); V('LS_Rd_FGE', 'O|1:new1|DD|t|TM1=changed|1:changed|FGE||1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure LR_Rd_None() begin LR('O,DD,CLOSE'); V('LR_Rd_None', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure LR_Rd_GF() begin LR('O,DD,GF,CLOSE'); V('LR_Rd_GF', 'O|1:new1|DD|t|TM1=changed|1:changed|GF||1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure LR_Rd_VC() begin LR('O,DD,VC,CLOSE'); V('LR_Rd_VC', 'O|1:new1|DD|t|TM1=changed|1:changed|VC|0|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure LR_Rd_GE() begin LR('O,DD,GE,CLOSE'); V('LR_Rd_GE', 'O|1:new1|DD|t|TM1=changed|1:changed|GE||1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure LR_Rd_FVC() begin LR('O,DD,FVC,CLOSE'); V('LR_Rd_FVC', 'O|1:new1|DD|t|TM1=changed|1:changed|FVC|0|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure LR_Rd_FGE() begin LR('O,DD,FGE,CLOSE'); V('LR_Rd_FGE', 'O|1:new1|DD|t|TM1=changed|1:changed|FGE||1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure LX_Rd_None() begin LX('O,DD,CLOSE'); V('LX_Rd_None', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LX_Rd_GF() begin LX('O,DD,GF,CLOSE'); V('LX_Rd_GF', 'O|1:new1|DD|t|TM1=changed|1:changed|GF||1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LX_Rd_VC() begin LX('O,DD,VC,CLOSE'); V('LX_Rd_VC', 'O|1:new1|DD|t|TM1=changed|1:changed|VC|0|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LX_Rd_GE() begin LX('O,DD,GE,CLOSE'); V('LX_Rd_GE', 'O|1:new1|DD|t|TM1=changed|1:changed|GE||1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LX_Rd_FVC() begin LX('O,DD,FVC,CLOSE'); V('LX_Rd_FVC', 'O|1:new1|DD|t|TM1=changed|1:changed|FVC|0|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LX_Rd_FGE() begin LX('O,DD,FGE,CLOSE'); V('LX_Rd_FGE', 'O|1:new1|DD|t|TM1=changed|1:changed|FGE||1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CS_Rd_None() begin CS('O,DD,CLOSE'); V('CS_Rd_None', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Rd_GF() begin CS('O,DD,GF,CLOSE'); V('CS_Rd_GF', 'O|1:new1|DD|t|TM1=changed|1:changed|GF||1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Rd_VC() begin CS('O,DD,VC,CLOSE'); V('CS_Rd_VC', 'O|1:new1|DD|t|TM1=changed|1:changed|VC|0|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Rd_GE() begin CS('O,DD,GE,CLOSE'); V('CS_Rd_GE', 'O|1:new1|DD|t|TM1=changed|1:changed|GE||1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Rd_FVC() begin CS('O,DD,FVC,CLOSE'); V('CS_Rd_FVC', 'O|1:new1|DD|t|TM1=changed|1:changed|FVC|0|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CS_Rd_FGE() begin CS('O,DD,FGE,CLOSE'); V('CS_Rd_FGE', 'O|1:new1|DD|t|TM1=changed|1:changed|FGE||1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CR_Rd_None() begin CR('O,DD,CLOSE'); V('CR_Rd_None', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CR_Rd_GF() begin CR('O,DD,GF,CLOSE'); V('CR_Rd_GF', 'O|1:new1|DD|t|TM1=changed|1:changed|GF||1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CR_Rd_VC() begin CR('O,DD,VC,CLOSE'); V('CR_Rd_VC', 'O|1:new1|DD|t|TM1=changed|1:changed|VC|0|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CR_Rd_GE() begin CR('O,DD,GE,CLOSE'); V('CR_Rd_GE', 'O|1:new1|DD|t|TM1=changed|1:changed|GE||1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CR_Rd_FVC() begin CR('O,DD,FVC,CLOSE'); V('CR_Rd_FVC', 'O|1:new1|DD|t|TM1=changed|1:changed|FVC|0|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CR_Rd_FGE() begin CR('O,DD,FGE,CLOSE'); V('CR_Rd_FGE', 'O|1:new1|DD|t|TM1=changed|1:changed|FGE||1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CX_Rd_None() begin CX('O,DD,CLOSE'); V('CX_Rd_None', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Rd_GF() begin CX('O,DD,GF,CLOSE'); V('CX_Rd_GF', 'O|1:new1|DD|t|TM1=changed|1:changed|GF||1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Rd_VC() begin CX('O,DD,VC,CLOSE'); V('CX_Rd_VC', 'O|1:new1|DD|t|TM1=changed|1:changed|VC|0|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Rd_GE() begin CX('O,DD,GE,CLOSE'); V('CX_Rd_GE', 'O|1:new1|DD|t|TM1=changed|1:changed|GE||1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Rd_FVC() begin CX('O,DD,FVC,CLOSE'); V('CX_Rd_FVC', 'O|1:new1|DD|t|TM1=changed|1:changed|FVC|0|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Rd_FGE() begin CX('O,DD,FGE,CLOSE'); V('CX_Rd_FGE', 'O|1:new1|DD|t|TM1=changed|1:changed|FGE||1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure BS_Rd_GF() begin BS('O,DD,GF,CLOSE'); V('BS_Rd_GF', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |GF||1:changed|db 1=changed 2=new2 3=new3 |CLOSE|TM1=changed|closed|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BS_Rd_VC() begin BS('O,DD,VC,CLOSE'); V('BS_Rd_VC', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |VC|0|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|TM1=changed|closed|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BR_Rd_GF() begin BR('O,DD,GF,CLOSE'); V('BR_Rd_GF', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |GF||1:changed|db 1=changed 2=new2 3=new3 |CLOSE|RAISE Page cannot be saved.|1:changed|db 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure BR_Rd_VC() begin BR('O,DD,VC,CLOSE'); V('BR_Rd_VC', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |VC|0|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|RAISE Page cannot be saved.|1:changed|db 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure BX_Rd_GF() begin BX('O,DD,GF,CLOSE'); V('BX_Rd_GF', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |GF||1:changed|db 1=changed 2=new2 3=new3 |CLOSE|closed|E SaveAbort: Page cannot be saved.|db 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure BX_Rd_VC() begin BX('O,DD,VC,CLOSE'); V('BX_Rd_VC', 'O|1:new1|db 1=new1 2=new2 3=new3 |DD|t|TM1=changed|1:changed|db 1=changed 2=new2 3=new3 |VC|0|1:changed|db 1=changed 2=new2 3=new3 |CLOSE|closed|E SaveAbort: Page cannot be saved.|db 1=changed 2=new2 3=new3 |'); end;
}
