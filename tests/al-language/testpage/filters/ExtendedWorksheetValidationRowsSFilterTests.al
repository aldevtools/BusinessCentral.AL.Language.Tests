// S: a subscriber to an event that the OnValidate raises. One result: what the call said, '>', the filters and the row after the '=' filter, ':', a walk from First.
// '*' = IsHist is Yes, '!' = an error, 'n' = the call answered No. The Enum text is written after '/' when it differs.

codeunit 88646 "XA HXR S Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA HXR Log";
        Shown: Text;

    [TryFunction]
    local procedure Write(var P: TestPage "XA HXR Host"; Body: Text)
    begin
        P.SubCtl.SetValue(Body);
    end;

    [TryFunction]
    local procedure Call(var P: TestPage "XA HXR Host"; Name: Text)
    var
        Line: Record "XA HXR Line";
        Good: Boolean;
    begin
        // A call of the page needs one action Invoke before it; an action is that Invoke itself.
        if Name in ['First', 'Last', 'Next', 'Prev', 'Key', 'Rec'] then
            P.Nop.Invoke();
        Good := true;
        case Name of
            'First': Good := P.First();
            'Last': Good := P.Last();
            'Next': Good := P.Next();
            'Prev': Good := P.Previous();
            'Key': Good := P.GoToKey(20);
            'Rec':
                begin
                    Line.Id := 20;
                    Good := P.GoToRecord(Line);
                end;
            'Empty': P.Nop.Invoke();
            'Show': P.ShowId.Invoke();
            'Modify': P.ModifyRec.Invoke();
            'Move': P.MoveRec.Invoke();
            'Update': P.UpdatePage.Invoke();
        end;
        if not Good then
            Shown += 'n';
    end;

    [TryFunction]
    local procedure SetOne(var P: TestPage "XA HXR Host"; OnEnum: Boolean)
    begin
        if OnEnum then
            P.Filter.SetFilter(DocType, '=Order')
        else
            P.Filter.SetFilter(IsHist, '=1');
    end;

    local procedure Star(Hist: Text): Text
    begin
        if Hist = 'Yes' then
            exit('*');
    end;

    [TryFunction]
    local procedure Cell(Body: Text; Name: Text; OnEnum: Boolean)
    var
        P: TestPage "XA HXR Host";
        Guard: Integer;
    begin
        P.OpenEdit();
        if not Write(P, Body) then
            Shown += '!';
        if not Call(P, Name) then
            Shown += '!';
        Shown += Log.Take() + '>';
        if not SetOne(P, OnEnum) then
            Shown += '!' + GetLastErrorText() + '!';
        Shown += P.Filter.GetFilter(DocType) + P.Filter.GetFilter(IsHist) + Log.Take();
        Shown += P.IdCtl.Value() + Star(P.HistCtl.Value()) + ':';
        if P.First() then
            repeat
                Shown += P.IdCtl.Value() + Star(P.HistCtl.Value()) + ' ';
                Guard += 1;
            until (Guard > 9) or not P.Next();
        P.Close();
    end;

    local procedure Take(Body: Text; Name: Text; OnEnum: Boolean): Text
    begin
        Shown := '';
        Log.Take();
        if not Cell(Body, Name, OnEnum) then
            Shown += '#' + GetLastErrorText();
        exit(Shown);
    end;

    local procedure Run(Body: Text; Name: Text)
    var
        Expected: Codeunit "XA HXR Expected";
        Observed: Text;
        OfEnum: Text;
    begin
        Observed := Take(Body, Name, false);
        OfEnum := Take(Body, Name, true);
        if OfEnum <> Observed then
            Observed += '/' + OfEnum;
        if Observed <> Expected.Get('S_' + Body + '_' + Name) then
            Error('OBS[%1]', Observed);
    end;

    [Test] procedure S_NoneB_None() begin Run('NoneB', 'None'); end;
    [Test] procedure S_NoneB_First() begin Run('NoneB', 'First'); end;
    [Test] procedure S_NoneB_Last() begin Run('NoneB', 'Last'); end;
    [Test] procedure S_NoneB_Next() begin Run('NoneB', 'Next'); end;
    [Test] procedure S_NoneB_Prev() begin Run('NoneB', 'Prev'); end;
    [Test] procedure S_NoneB_Key() begin Run('NoneB', 'Key'); end;
    [Test] procedure S_NoneB_Rec() begin Run('NoneB', 'Rec'); end;
    [Test] procedure S_NoneB_Empty() begin Run('NoneB', 'Empty'); end;
    [Test] procedure S_NoneB_Show() begin Run('NoneB', 'Show'); end;
    [Test] procedure S_NoneB_Modify() begin Run('NoneB', 'Modify'); end;
    [Test] procedure S_NoneB_Move() begin Run('NoneB', 'Move'); end;
    [Test] procedure S_NoneB_Update() begin Run('NoneB', 'Update'); end;
    [Test] procedure S_NoneM_None() begin Run('NoneM', 'None'); end;
    [Test] procedure S_NoneM_First() begin Run('NoneM', 'First'); end;
    [Test] procedure S_NoneM_Last() begin Run('NoneM', 'Last'); end;
    [Test] procedure S_NoneM_Next() begin Run('NoneM', 'Next'); end;
    [Test] procedure S_NoneM_Prev() begin Run('NoneM', 'Prev'); end;
    [Test] procedure S_NoneM_Key() begin Run('NoneM', 'Key'); end;
    [Test] procedure S_NoneM_Rec() begin Run('NoneM', 'Rec'); end;
    [Test] procedure S_NoneM_Empty() begin Run('NoneM', 'Empty'); end;
    [Test] procedure S_NoneM_Show() begin Run('NoneM', 'Show'); end;
    [Test] procedure S_NoneM_Modify() begin Run('NoneM', 'Modify'); end;
    [Test] procedure S_NoneM_Move() begin Run('NoneM', 'Move'); end;
    [Test] procedure S_NoneM_Update() begin Run('NoneM', 'Update'); end;
    [Test] procedure S_InsFrontB_None() begin Run('InsFrontB', 'None'); end;
    [Test] procedure S_InsFrontB_First() begin Run('InsFrontB', 'First'); end;
    [Test] procedure S_InsFrontB_Last() begin Run('InsFrontB', 'Last'); end;
    [Test] procedure S_InsFrontB_Next() begin Run('InsFrontB', 'Next'); end;
    [Test] procedure S_InsFrontB_Prev() begin Run('InsFrontB', 'Prev'); end;
    [Test] procedure S_InsFrontB_Key() begin Run('InsFrontB', 'Key'); end;
    [Test] procedure S_InsFrontB_Rec() begin Run('InsFrontB', 'Rec'); end;
    [Test] procedure S_InsFrontB_Empty() begin Run('InsFrontB', 'Empty'); end;
    [Test] procedure S_InsFrontB_Show() begin Run('InsFrontB', 'Show'); end;
    [Test] procedure S_InsFrontB_Modify() begin Run('InsFrontB', 'Modify'); end;
    [Test] procedure S_InsFrontB_Move() begin Run('InsFrontB', 'Move'); end;
    [Test] procedure S_InsFrontB_Update() begin Run('InsFrontB', 'Update'); end;
    [Test] procedure S_InsFrontM_None() begin Run('InsFrontM', 'None'); end;
    [Test] procedure S_InsFrontM_First() begin Run('InsFrontM', 'First'); end;
    [Test] procedure S_InsFrontM_Last() begin Run('InsFrontM', 'Last'); end;
    [Test] procedure S_InsFrontM_Next() begin Run('InsFrontM', 'Next'); end;
    [Test] procedure S_InsFrontM_Prev() begin Run('InsFrontM', 'Prev'); end;
    [Test] procedure S_InsFrontM_Key() begin Run('InsFrontM', 'Key'); end;
    [Test] procedure S_InsFrontM_Rec() begin Run('InsFrontM', 'Rec'); end;
    [Test] procedure S_InsFrontM_Empty() begin Run('InsFrontM', 'Empty'); end;
    [Test] procedure S_InsFrontM_Show() begin Run('InsFrontM', 'Show'); end;
    [Test] procedure S_InsFrontM_Modify() begin Run('InsFrontM', 'Modify'); end;
    [Test] procedure S_InsFrontM_Move() begin Run('InsFrontM', 'Move'); end;
    [Test] procedure S_InsFrontM_Update() begin Run('InsFrontM', 'Update'); end;
    [Test] procedure S_InsBeforeB_None() begin Run('InsBeforeB', 'None'); end;
    [Test] procedure S_InsBeforeB_First() begin Run('InsBeforeB', 'First'); end;
    [Test] procedure S_InsBeforeB_Last() begin Run('InsBeforeB', 'Last'); end;
    [Test] procedure S_InsBeforeB_Next() begin Run('InsBeforeB', 'Next'); end;
    [Test] procedure S_InsBeforeB_Prev() begin Run('InsBeforeB', 'Prev'); end;
    [Test] procedure S_InsBeforeB_Key() begin Run('InsBeforeB', 'Key'); end;
    [Test] procedure S_InsBeforeB_Rec() begin Run('InsBeforeB', 'Rec'); end;
    [Test] procedure S_InsBeforeB_Empty() begin Run('InsBeforeB', 'Empty'); end;
    [Test] procedure S_InsBeforeB_Show() begin Run('InsBeforeB', 'Show'); end;
    [Test] procedure S_InsBeforeB_Modify() begin Run('InsBeforeB', 'Modify'); end;
    [Test] procedure S_InsBeforeB_Move() begin Run('InsBeforeB', 'Move'); end;
    [Test] procedure S_InsBeforeB_Update() begin Run('InsBeforeB', 'Update'); end;
    [Test] procedure S_InsBeforeM_None() begin Run('InsBeforeM', 'None'); end;
    [Test] procedure S_InsBeforeM_First() begin Run('InsBeforeM', 'First'); end;
    [Test] procedure S_InsBeforeM_Last() begin Run('InsBeforeM', 'Last'); end;
    [Test] procedure S_InsBeforeM_Next() begin Run('InsBeforeM', 'Next'); end;
    [Test] procedure S_InsBeforeM_Prev() begin Run('InsBeforeM', 'Prev'); end;
    [Test] procedure S_InsBeforeM_Key() begin Run('InsBeforeM', 'Key'); end;
    [Test] procedure S_InsBeforeM_Rec() begin Run('InsBeforeM', 'Rec'); end;
    [Test] procedure S_InsBeforeM_Empty() begin Run('InsBeforeM', 'Empty'); end;
    [Test] procedure S_InsBeforeM_Show() begin Run('InsBeforeM', 'Show'); end;
    [Test] procedure S_InsBeforeM_Modify() begin Run('InsBeforeM', 'Modify'); end;
    [Test] procedure S_InsBeforeM_Move() begin Run('InsBeforeM', 'Move'); end;
    [Test] procedure S_InsBeforeM_Update() begin Run('InsBeforeM', 'Update'); end;
    [Test] procedure S_InsAfterB_None() begin Run('InsAfterB', 'None'); end;
    [Test] procedure S_InsAfterB_First() begin Run('InsAfterB', 'First'); end;
    [Test] procedure S_InsAfterB_Last() begin Run('InsAfterB', 'Last'); end;
    [Test] procedure S_InsAfterB_Next() begin Run('InsAfterB', 'Next'); end;
    [Test] procedure S_InsAfterB_Prev() begin Run('InsAfterB', 'Prev'); end;
    [Test] procedure S_InsAfterB_Key() begin Run('InsAfterB', 'Key'); end;
    [Test] procedure S_InsAfterB_Rec() begin Run('InsAfterB', 'Rec'); end;
    [Test] procedure S_InsAfterB_Empty() begin Run('InsAfterB', 'Empty'); end;
    [Test] procedure S_InsAfterB_Show() begin Run('InsAfterB', 'Show'); end;
    [Test] procedure S_InsAfterB_Modify() begin Run('InsAfterB', 'Modify'); end;
    [Test] procedure S_InsAfterB_Move() begin Run('InsAfterB', 'Move'); end;
    [Test] procedure S_InsAfterB_Update() begin Run('InsAfterB', 'Update'); end;
    [Test] procedure S_InsAfterM_None() begin Run('InsAfterM', 'None'); end;
    [Test] procedure S_InsAfterM_First() begin Run('InsAfterM', 'First'); end;
    [Test] procedure S_InsAfterM_Last() begin Run('InsAfterM', 'Last'); end;
    [Test] procedure S_InsAfterM_Next() begin Run('InsAfterM', 'Next'); end;
    [Test] procedure S_InsAfterM_Prev() begin Run('InsAfterM', 'Prev'); end;
    [Test] procedure S_InsAfterM_Key() begin Run('InsAfterM', 'Key'); end;
    [Test] procedure S_InsAfterM_Rec() begin Run('InsAfterM', 'Rec'); end;
    [Test] procedure S_InsAfterM_Empty() begin Run('InsAfterM', 'Empty'); end;
    [Test] procedure S_InsAfterM_Show() begin Run('InsAfterM', 'Show'); end;
    [Test] procedure S_InsAfterM_Modify() begin Run('InsAfterM', 'Modify'); end;
    [Test] procedure S_InsAfterM_Move() begin Run('InsAfterM', 'Move'); end;
    [Test] procedure S_InsAfterM_Update() begin Run('InsAfterM', 'Update'); end;
    [Test] procedure S_InsEndB_None() begin Run('InsEndB', 'None'); end;
    [Test] procedure S_InsEndB_First() begin Run('InsEndB', 'First'); end;
    [Test] procedure S_InsEndB_Last() begin Run('InsEndB', 'Last'); end;
    [Test] procedure S_InsEndB_Next() begin Run('InsEndB', 'Next'); end;
    [Test] procedure S_InsEndB_Prev() begin Run('InsEndB', 'Prev'); end;
    [Test] procedure S_InsEndB_Key() begin Run('InsEndB', 'Key'); end;
    [Test] procedure S_InsEndB_Rec() begin Run('InsEndB', 'Rec'); end;
    [Test] procedure S_InsEndB_Empty() begin Run('InsEndB', 'Empty'); end;
    [Test] procedure S_InsEndB_Show() begin Run('InsEndB', 'Show'); end;
    [Test] procedure S_InsEndB_Modify() begin Run('InsEndB', 'Modify'); end;
    [Test] procedure S_InsEndB_Move() begin Run('InsEndB', 'Move'); end;
    [Test] procedure S_InsEndB_Update() begin Run('InsEndB', 'Update'); end;
    [Test] procedure S_InsEndM_None() begin Run('InsEndM', 'None'); end;
    [Test] procedure S_InsEndM_First() begin Run('InsEndM', 'First'); end;
    [Test] procedure S_InsEndM_Last() begin Run('InsEndM', 'Last'); end;
    [Test] procedure S_InsEndM_Next() begin Run('InsEndM', 'Next'); end;
    [Test] procedure S_InsEndM_Prev() begin Run('InsEndM', 'Prev'); end;
    [Test] procedure S_InsEndM_Key() begin Run('InsEndM', 'Key'); end;
    [Test] procedure S_InsEndM_Rec() begin Run('InsEndM', 'Rec'); end;
    [Test] procedure S_InsEndM_Empty() begin Run('InsEndM', 'Empty'); end;
    [Test] procedure S_InsEndM_Show() begin Run('InsEndM', 'Show'); end;
    [Test] procedure S_InsEndM_Modify() begin Run('InsEndM', 'Modify'); end;
    [Test] procedure S_InsEndM_Move() begin Run('InsEndM', 'Move'); end;
    [Test] procedure S_InsEndM_Update() begin Run('InsEndM', 'Update'); end;
    [Test] procedure S_DelFirstB_None() begin Run('DelFirstB', 'None'); end;
    [Test] procedure S_DelFirstB_First() begin Run('DelFirstB', 'First'); end;
    [Test] procedure S_DelFirstB_Last() begin Run('DelFirstB', 'Last'); end;
    [Test] procedure S_DelFirstB_Next() begin Run('DelFirstB', 'Next'); end;
    [Test] procedure S_DelFirstB_Prev() begin Run('DelFirstB', 'Prev'); end;
    [Test] procedure S_DelFirstB_Key() begin Run('DelFirstB', 'Key'); end;
    [Test] procedure S_DelFirstB_Rec() begin Run('DelFirstB', 'Rec'); end;
    [Test] procedure S_DelFirstB_Empty() begin Run('DelFirstB', 'Empty'); end;
    [Test] procedure S_DelFirstB_Show() begin Run('DelFirstB', 'Show'); end;
    [Test] procedure S_DelFirstB_Modify() begin Run('DelFirstB', 'Modify'); end;
    [Test] procedure S_DelFirstB_Move() begin Run('DelFirstB', 'Move'); end;
    [Test] procedure S_DelFirstB_Update() begin Run('DelFirstB', 'Update'); end;
    [Test] procedure S_DelFirstM_None() begin Run('DelFirstM', 'None'); end;
    [Test] procedure S_DelFirstM_First() begin Run('DelFirstM', 'First'); end;
    [Test] procedure S_DelFirstM_Last() begin Run('DelFirstM', 'Last'); end;
    [Test] procedure S_DelFirstM_Next() begin Run('DelFirstM', 'Next'); end;
    [Test] procedure S_DelFirstM_Prev() begin Run('DelFirstM', 'Prev'); end;
    [Test] procedure S_DelFirstM_Key() begin Run('DelFirstM', 'Key'); end;
    [Test] procedure S_DelFirstM_Rec() begin Run('DelFirstM', 'Rec'); end;
    [Test] procedure S_DelFirstM_Empty() begin Run('DelFirstM', 'Empty'); end;
    [Test] procedure S_DelFirstM_Show() begin Run('DelFirstM', 'Show'); end;
    [Test] procedure S_DelFirstM_Modify() begin Run('DelFirstM', 'Modify'); end;
    [Test] procedure S_DelFirstM_Move() begin Run('DelFirstM', 'Move'); end;
    [Test] procedure S_DelFirstM_Update() begin Run('DelFirstM', 'Update'); end;
    [Test] procedure S_DelMidB_None() begin Run('DelMidB', 'None'); end;
    [Test] procedure S_DelMidB_First() begin Run('DelMidB', 'First'); end;
    [Test] procedure S_DelMidB_Last() begin Run('DelMidB', 'Last'); end;
    [Test] procedure S_DelMidB_Next() begin Run('DelMidB', 'Next'); end;
    [Test] procedure S_DelMidB_Prev() begin Run('DelMidB', 'Prev'); end;
    [Test] procedure S_DelMidB_Key() begin Run('DelMidB', 'Key'); end;
    [Test] procedure S_DelMidB_Rec() begin Run('DelMidB', 'Rec'); end;
    [Test] procedure S_DelMidB_Empty() begin Run('DelMidB', 'Empty'); end;
    [Test] procedure S_DelMidB_Show() begin Run('DelMidB', 'Show'); end;
    [Test] procedure S_DelMidB_Modify() begin Run('DelMidB', 'Modify'); end;
    [Test] procedure S_DelMidB_Move() begin Run('DelMidB', 'Move'); end;
    [Test] procedure S_DelMidB_Update() begin Run('DelMidB', 'Update'); end;
    [Test] procedure S_DelMidM_None() begin Run('DelMidM', 'None'); end;
    [Test] procedure S_DelMidM_First() begin Run('DelMidM', 'First'); end;
    [Test] procedure S_DelMidM_Last() begin Run('DelMidM', 'Last'); end;
    [Test] procedure S_DelMidM_Next() begin Run('DelMidM', 'Next'); end;
    [Test] procedure S_DelMidM_Prev() begin Run('DelMidM', 'Prev'); end;
    [Test] procedure S_DelMidM_Key() begin Run('DelMidM', 'Key'); end;
    [Test] procedure S_DelMidM_Rec() begin Run('DelMidM', 'Rec'); end;
    [Test] procedure S_DelMidM_Empty() begin Run('DelMidM', 'Empty'); end;
    [Test] procedure S_DelMidM_Show() begin Run('DelMidM', 'Show'); end;
    [Test] procedure S_DelMidM_Modify() begin Run('DelMidM', 'Modify'); end;
    [Test] procedure S_DelMidM_Move() begin Run('DelMidM', 'Move'); end;
    [Test] procedure S_DelMidM_Update() begin Run('DelMidM', 'Update'); end;
    [Test] procedure S_DelLastB_None() begin Run('DelLastB', 'None'); end;
    [Test] procedure S_DelLastB_First() begin Run('DelLastB', 'First'); end;
    [Test] procedure S_DelLastB_Last() begin Run('DelLastB', 'Last'); end;
    [Test] procedure S_DelLastB_Next() begin Run('DelLastB', 'Next'); end;
    [Test] procedure S_DelLastB_Prev() begin Run('DelLastB', 'Prev'); end;
    [Test] procedure S_DelLastB_Key() begin Run('DelLastB', 'Key'); end;
    [Test] procedure S_DelLastB_Rec() begin Run('DelLastB', 'Rec'); end;
    [Test] procedure S_DelLastB_Empty() begin Run('DelLastB', 'Empty'); end;
    [Test] procedure S_DelLastB_Show() begin Run('DelLastB', 'Show'); end;
    [Test] procedure S_DelLastB_Modify() begin Run('DelLastB', 'Modify'); end;
    [Test] procedure S_DelLastB_Move() begin Run('DelLastB', 'Move'); end;
    [Test] procedure S_DelLastB_Update() begin Run('DelLastB', 'Update'); end;
    [Test] procedure S_DelLastM_None() begin Run('DelLastM', 'None'); end;
    [Test] procedure S_DelLastM_First() begin Run('DelLastM', 'First'); end;
    [Test] procedure S_DelLastM_Last() begin Run('DelLastM', 'Last'); end;
    [Test] procedure S_DelLastM_Next() begin Run('DelLastM', 'Next'); end;
    [Test] procedure S_DelLastM_Prev() begin Run('DelLastM', 'Prev'); end;
    [Test] procedure S_DelLastM_Key() begin Run('DelLastM', 'Key'); end;
    [Test] procedure S_DelLastM_Rec() begin Run('DelLastM', 'Rec'); end;
    [Test] procedure S_DelLastM_Empty() begin Run('DelLastM', 'Empty'); end;
    [Test] procedure S_DelLastM_Show() begin Run('DelLastM', 'Show'); end;
    [Test] procedure S_DelLastM_Modify() begin Run('DelLastM', 'Modify'); end;
    [Test] procedure S_DelLastM_Move() begin Run('DelLastM', 'Move'); end;
    [Test] procedure S_DelLastM_Update() begin Run('DelLastM', 'Update'); end;
    [Test] procedure S_DelOwnS_None() begin Run('DelOwnS', 'None'); end;
    [Test] procedure S_DelOwnS_First() begin Run('DelOwnS', 'First'); end;
    [Test] procedure S_DelOwnS_Last() begin Run('DelOwnS', 'Last'); end;
    [Test] procedure S_DelOwnS_Next() begin Run('DelOwnS', 'Next'); end;
    [Test] procedure S_DelOwnS_Prev() begin Run('DelOwnS', 'Prev'); end;
    [Test] procedure S_DelOwnS_Key() begin Run('DelOwnS', 'Key'); end;
    [Test] procedure S_DelOwnS_Rec() begin Run('DelOwnS', 'Rec'); end;
    [Test] procedure S_DelOwnS_Empty() begin Run('DelOwnS', 'Empty'); end;
    [Test] procedure S_DelOwnS_Show() begin Run('DelOwnS', 'Show'); end;
    [Test] procedure S_DelOwnS_Modify() begin Run('DelOwnS', 'Modify'); end;
    [Test] procedure S_DelOwnS_Move() begin Run('DelOwnS', 'Move'); end;
    [Test] procedure S_DelOwnS_Update() begin Run('DelOwnS', 'Update'); end;
    [Test] procedure S_DelOwnM_None() begin Run('DelOwnM', 'None'); end;
    [Test] procedure S_DelOwnM_First() begin Run('DelOwnM', 'First'); end;
    [Test] procedure S_DelOwnM_Last() begin Run('DelOwnM', 'Last'); end;
    [Test] procedure S_DelOwnM_Next() begin Run('DelOwnM', 'Next'); end;
    [Test] procedure S_DelOwnM_Prev() begin Run('DelOwnM', 'Prev'); end;
    [Test] procedure S_DelOwnM_Key() begin Run('DelOwnM', 'Key'); end;
    [Test] procedure S_DelOwnM_Rec() begin Run('DelOwnM', 'Rec'); end;
    [Test] procedure S_DelOwnM_Empty() begin Run('DelOwnM', 'Empty'); end;
    [Test] procedure S_DelOwnM_Show() begin Run('DelOwnM', 'Show'); end;
    [Test] procedure S_DelOwnM_Modify() begin Run('DelOwnM', 'Modify'); end;
    [Test] procedure S_DelOwnM_Move() begin Run('DelOwnM', 'Move'); end;
    [Test] procedure S_DelOwnM_Update() begin Run('DelOwnM', 'Update'); end;
    [Test] procedure S_ReplB_None() begin Run('ReplB', 'None'); end;
    [Test] procedure S_ReplB_First() begin Run('ReplB', 'First'); end;
    [Test] procedure S_ReplB_Last() begin Run('ReplB', 'Last'); end;
    [Test] procedure S_ReplB_Next() begin Run('ReplB', 'Next'); end;
    [Test] procedure S_ReplB_Prev() begin Run('ReplB', 'Prev'); end;
    [Test] procedure S_ReplB_Key() begin Run('ReplB', 'Key'); end;
    [Test] procedure S_ReplB_Rec() begin Run('ReplB', 'Rec'); end;
    [Test] procedure S_ReplB_Empty() begin Run('ReplB', 'Empty'); end;
    [Test] procedure S_ReplB_Show() begin Run('ReplB', 'Show'); end;
    [Test] procedure S_ReplB_Modify() begin Run('ReplB', 'Modify'); end;
    [Test] procedure S_ReplB_Move() begin Run('ReplB', 'Move'); end;
    [Test] procedure S_ReplB_Update() begin Run('ReplB', 'Update'); end;
    [Test] procedure S_ReplM_None() begin Run('ReplM', 'None'); end;
    [Test] procedure S_ReplM_First() begin Run('ReplM', 'First'); end;
    [Test] procedure S_ReplM_Last() begin Run('ReplM', 'Last'); end;
    [Test] procedure S_ReplM_Next() begin Run('ReplM', 'Next'); end;
    [Test] procedure S_ReplM_Prev() begin Run('ReplM', 'Prev'); end;
    [Test] procedure S_ReplM_Key() begin Run('ReplM', 'Key'); end;
    [Test] procedure S_ReplM_Rec() begin Run('ReplM', 'Rec'); end;
    [Test] procedure S_ReplM_Empty() begin Run('ReplM', 'Empty'); end;
    [Test] procedure S_ReplM_Show() begin Run('ReplM', 'Show'); end;
    [Test] procedure S_ReplM_Modify() begin Run('ReplM', 'Modify'); end;
    [Test] procedure S_ReplM_Move() begin Run('ReplM', 'Move'); end;
    [Test] procedure S_ReplM_Update() begin Run('ReplM', 'Update'); end;
}
