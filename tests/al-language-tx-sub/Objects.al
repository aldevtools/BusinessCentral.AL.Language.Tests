// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

codeunit 53050 "LT TX SUB Subs"
{
    var
        Log: Codeunit "LT TX Bulk Log";

    [EventSubscriber(ObjectType::Table, Database::"LT TX B1", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_B1(var Rec: Record "LT TX B1"; var xRec: Record "LT TX B1"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.BM ' + 'rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B1", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_B1(var Rec: Record "LT TX B1"; var xRec: Record "LT TX B1"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.AM ' + 'rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B1", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_B1(var Rec: Record "LT TX B1"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.BD rf=' + Rec.GetFilters + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B1", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_B1(var Rec: Record "LT TX B1"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.AD rf=' + Rec.GetFilters + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B2", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_B2(var Rec: Record "LT TX B2"; var xRec: Record "LT TX B2"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.BM ' + 'rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B2", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_B2(var Rec: Record "LT TX B2"; var xRec: Record "LT TX B2"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.AM ' + 'rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B2", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_B2(var Rec: Record "LT TX B2"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.BD rf=' + Rec.GetFilters + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B2", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_B2(var Rec: Record "LT TX B2"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.AD rf=' + Rec.GetFilters + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B3", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_B3(var Rec: Record "LT TX B3"; var xRec: Record "LT TX B3"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.BM ' + 'rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey + ' rt=' + Format(RunTrigger));
        Rec.Note := CopyStr('rk=' + Rec.CurrentKey + '|xk=' + xRec.CurrentKey, 1, 80);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B3", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_B3(var Rec: Record "LT TX B3"; var xRec: Record "LT TX B3"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.AM ' + 'rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B3", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_B3(var Rec: Record "LT TX B3"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.BD rf=' + Rec.GetFilters + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B3", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_B3(var Rec: Record "LT TX B3"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.AD rf=' + Rec.GetFilters + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B7", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_B7(var Rec: Record "LT TX B7"; var xRec: Record "LT TX B7"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.BM ' + 'rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B7", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_B7(var Rec: Record "LT TX B7"; var xRec: Record "LT TX B7"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.AM ' + 'rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B7", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_B7(var Rec: Record "LT TX B7"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.BD rf=' + Rec.GetFilters + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B7", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_B7(var Rec: Record "LT TX B7"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.AD rf=' + Rec.GetFilters + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B8", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_B8(var Rec: Record "LT TX B8"; var xRec: Record "LT TX B8"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.BM ' + 'rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B8", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_B8(var Rec: Record "LT TX B8"; var xRec: Record "LT TX B8"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.AM ' + 'rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B8", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_B8(var Rec: Record "LT TX B8"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.BD rf=' + Rec.GetFilters + ' rt=' + Format(RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX B8", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_B8(var Rec: Record "LT TX B8"; RunTrigger: Boolean)
    begin
        Log.Add('SUB.AD rf=' + Rec.GetFilters + ' rt=' + Format(RunTrigger));
    end;

}
