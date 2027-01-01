// Further steps after a control trigger changed or only assigned its row (al-runner 12761, 12759). Each test compares
// the whole trace, or the error BC raised.
// Steps: DD drill-down with Rec.Modify(true), DA assigns only, D0 changes nothing, AE AssistEdit and LU Lookup with Modify.
codeunit 79032 "LT CRF Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT CRF Log";

    local procedure V(Cell: Text; Expected: Text)
    begin
        if L.Trace() <> Expected then
            Error('%1: expected <%2> but the trace was <%3>', Cell, Expected, L.Trace());
    end;

    local procedure Next_(O: Text)
    begin
        L.Add(O);
        case O of 'DD', 'AE', 'LU': L.Mode('M'); 'DA': L.Mode('A'); 'D0': L.Mode('0'); end;
    end;

    local procedure TX(Ops: Text)
    var P: TestPage "LT CRF TX"; O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            Next_(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FIL': P.Filter.SetFilter("No.", '1..2'); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'SV': begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure CX(Ops: Text)
    var P: TestPage "LT CRF CX"; O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            Next_(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke(); 'FIL': P.Filter.SetFilter("No.", '1..2'); 'FILX': P.Filter.SetFilter("No.", '2..3');
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'SV': begin asserterror begin P.Status.SetValue('typed'); L.Err(); Error('~'); end; L.After_(false); end;
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure EL(Ops: Text)
    var P: TestPage "LT CRF EL"; O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            Next_(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'AE': P.DD.AssistEdit(); 'LU': P.DD.Lookup(); 'X': P.X.Invoke();
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    local procedure EE(Ops: Text)
    var P: TestPage "LT CRF EE"; O: Text;
    begin
        L.Start();
        foreach O in Ops.Split(',') do begin
            Next_(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end; 'DD', 'DA', 'D0': P.DD.Drilldown(); 'X': P.X.Invoke();
                'FIRST': L.Add(Format(P.First())); 'LAST': L.Add(Format(P.Last())); 'NEXT': L.Add(Format(P.Next())); 'PREV': L.Add(Format(P.Previous())); 'K2': L.Add(Format(P.GoToKey(2)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.After_(true); end;
            end;
            L.Err(); if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value()); L.Err();
        end;
    end;

    // A row that was only assigned, on a page that records at Close.
    [Test] procedure TX_Assign_Prev() begin TX('O,DA,PREV,CLOSE'); V('TX_Assign_Prev', 'O|1:new1|DA|t|1:changed|PREV|No|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure TX_Assign_FIL() begin TX('O,DA,FIL,CLOSE'); V('TX_Assign_FIL', 'O|1:new1|DA|t|1:changed|FIL|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure TX_Assign_FILX() begin TX('O,DA,FILX,CLOSE'); V('TX_Assign_FILX', 'O|1:new1|DA|t|1:changed|FILX|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure TX_Assign_SV() begin TX('O,DA,SV,CLOSE'); V('TX_Assign_SV', 'O|1:new1|DA|t|1:changed|SV|1:typed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure TX_Assign_X_Next() begin TX('O,DA,X,NEXT,CLOSE'); V('TX_Assign_X_Next', 'O|1:new1|DA|t|1:changed|X|E SaveAbort: Page cannot be saved.|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure TX_K2_DA_Close() begin TX('O,K2,DA,CLOSE'); V('TX_K2_DA_Close', 'O|1:new1|K2|Yes|2:new2|DA|t|2:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Assign_Prev() begin CX('O,DA,PREV,CLOSE'); V('CX_Assign_Prev', 'O|1:new1|DA|t|1:changed|PREV|No|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Assign_Last() begin CX('O,LAST,DA,LAST,CLOSE'); V('CX_Assign_Last', 'O|1:new1|LAST|Yes|3:new3|DA|t|3:changed|LAST|No|3:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Assign_First() begin CX('O,DA,FIRST,CLOSE'); V('CX_Assign_First', 'O|1:new1|DA|t|1:changed|FIRST|Yes|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CX_Assign_FIL() begin CX('O,DA,FIL,CLOSE'); V('CX_Assign_FIL', 'O|1:new1|DA|t|1:changed|FIL|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CX_Assign_FILX() begin CX('O,DA,FILX,CLOSE'); V('CX_Assign_FILX', 'O|1:new1|DA|t|1:changed|FILX|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CX_Assign_SV() begin CX('O,DA,SV,CLOSE'); V('CX_Assign_SV', 'O|1:new1|DA|t|1:changed|SV|1:typed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CX_Assign_X_Next() begin CX('O,DA,X,NEXT,CLOSE'); V('CX_Assign_X_Next', 'O|1:new1|DA|t|1:changed|X|E SaveAbort: Page cannot be saved.|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CX_Last_Prev_Next() begin CX('O,LAST,DD,LAST,PREV,NEXT,CLOSE'); V('CX_Last_Prev_Next', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|No|3:changed|PREV|Yes|2:new2|NEXT|Yes|3:changed|CLOSE|rows 1=new1 2=new2 3=changed |'); end;
    [Test] procedure CX_Base_LastLast() begin CX('O,LAST,LAST,CLOSE'); V('CX_Base_LastLast', 'O|1:new1|LAST|Yes|3:new3|LAST|No|3:new3|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;

    // A control trigger right after GoToKey moved a list whose OnAfterGetRecord is empty.
    [Test] procedure EL_K2_DD_Next() begin EL('O,K2,DD,NEXT,CLOSE'); V('EL_K2_DD_Next', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure EL_K2_DA_Next() begin EL('O,K2,DA,NEXT,CLOSE'); V('EL_K2_DA_Next', 'O|1:new1|K2|Yes|2:new2|DA|t|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure EL_K2_D0_Next() begin EL('O,K2,D0,NEXT,CLOSE'); V('EL_K2_D0_Next', 'O|1:new1|K2|Yes|2:new2|D0|t|2:new2|NEXT|Yes|3:new3|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure EL_K2_AE_Next() begin EL('O,K2,AE,NEXT,CLOSE'); V('EL_K2_AE_Next', 'O|1:new1|K2|Yes|2:new2|AE|t|TM2=changed|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure EL_K2_LU_Next() begin EL('O,K2,LU,NEXT,CLOSE'); V('EL_K2_LU_Next', 'O|1:new1|K2|Yes|2:new2|LU|t|TM2=changed|2:changed|NEXT|TM2=changed|Yes|3:new3|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure EL_K2_DD_X() begin EL('O,K2,DD,X,CLOSE'); V('EL_K2_DD_X', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|X|TM2=changed|xchanged|2:changed|CLOSE|rows 1=new1 2=changed 3=new3 |'); end;
    [Test] procedure EL_K2_D0_X() begin EL('O,K2,D0,X,CLOSE'); V('EL_K2_D0_X', 'O|1:new1|K2|Yes|2:new2|D0|t|2:new2|X|xnew2|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;

    // OnAfterGetCurrRecord of an extension at a move, the page has an empty OnAfterGetRecord.
    [Test] procedure EE_Next() begin EE('O,NEXT,NEXT,PREV,CLOSE'); V('EE_Next', 'O|PC1=new1|1:new1|NEXT|PC2=new2|Yes|2:new2|NEXT|PC3=new3|Yes|3:new3|PREV|PC2=new2|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure EE_D0_Next() begin EE('O,D0,NEXT,CLOSE'); V('EE_D0_Next', 'O|PC1=new1|1:new1|D0|t|1:new1|NEXT|PC2=new2|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure EE_DD_Next() begin EE('O,DD,NEXT,CLOSE'); V('EE_DD_Next', 'O|PC1=new1|1:new1|DD|t|TM1=changed|1:changed|NEXT|TM1=changed|PC2=new2|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure EE_DD_Last() begin EE('O,DD,LAST,CLOSE'); V('EE_DD_Last', 'O|PC1=new1|1:new1|DD|t|TM1=changed|1:changed|LAST|TM1=changed|PC3=new3|Yes|3:new3|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure EE_X_Next() begin EE('O,X,NEXT,CLOSE'); V('EE_X_Next', 'O|PC1=new1|1:new1|X|xnew1|PC1=new1|1:new1|NEXT|PC2=new2|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
}
