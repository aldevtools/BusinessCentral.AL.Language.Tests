// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

codeunit 65145 "LT TX C SUB Subs"
{
    var
        Log: Codeunit "LT TX Count Log";

    [EventSubscriber(ObjectType::Table, Database::"LT TX C0", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI_C0(var Rec: Record "LT TX C0"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C0", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI_C0(var Rec: Record "LT TX C0"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C0", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_C0(var Rec: Record "LT TX C0"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C0", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_C0(var Rec: Record "LT TX C0"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C0", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_C0(var Rec: Record "LT TX C0"; var xRec: Record "LT TX C0"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C0", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_C0(var Rec: Record "LT TX C0"; var xRec: Record "LT TX C0"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C0", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BR_C0(var Rec: Record "LT TX C0"; var xRec: Record "LT TX C0"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C0", 'OnAfterRenameEvent', '', false, false)]
    local procedure AR_C0(var Rec: Record "LT TX C0"; var xRec: Record "LT TX C0"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C0", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BV_C0(var Rec: Record "LT TX C0"; var xRec: Record "LT TX C0"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.BV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C0", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AV_C0(var Rec: Record "LT TX C0"; var xRec: Record "LT TX C0"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.AV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C1", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI_C1(var Rec: Record "LT TX C1"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C1", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI_C1(var Rec: Record "LT TX C1"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C1", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_C1(var Rec: Record "LT TX C1"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C1", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_C1(var Rec: Record "LT TX C1"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C1", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_C1(var Rec: Record "LT TX C1"; var xRec: Record "LT TX C1"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C1", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_C1(var Rec: Record "LT TX C1"; var xRec: Record "LT TX C1"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C1", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BR_C1(var Rec: Record "LT TX C1"; var xRec: Record "LT TX C1"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C1", 'OnAfterRenameEvent', '', false, false)]
    local procedure AR_C1(var Rec: Record "LT TX C1"; var xRec: Record "LT TX C1"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C1", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BV_C1(var Rec: Record "LT TX C1"; var xRec: Record "LT TX C1"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.BV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C1", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AV_C1(var Rec: Record "LT TX C1"; var xRec: Record "LT TX C1"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.AV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C2", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI_C2(var Rec: Record "LT TX C2"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C2", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI_C2(var Rec: Record "LT TX C2"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C2", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_C2(var Rec: Record "LT TX C2"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C2", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_C2(var Rec: Record "LT TX C2"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C2", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_C2(var Rec: Record "LT TX C2"; var xRec: Record "LT TX C2"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C2", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_C2(var Rec: Record "LT TX C2"; var xRec: Record "LT TX C2"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C2", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BR_C2(var Rec: Record "LT TX C2"; var xRec: Record "LT TX C2"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C2", 'OnAfterRenameEvent', '', false, false)]
    local procedure AR_C2(var Rec: Record "LT TX C2"; var xRec: Record "LT TX C2"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C2", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BV_C2(var Rec: Record "LT TX C2"; var xRec: Record "LT TX C2"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.BV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C2", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AV_C2(var Rec: Record "LT TX C2"; var xRec: Record "LT TX C2"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.AV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C3", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI_C3(var Rec: Record "LT TX C3"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C3", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI_C3(var Rec: Record "LT TX C3"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C3", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_C3(var Rec: Record "LT TX C3"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C3", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_C3(var Rec: Record "LT TX C3"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C3", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_C3(var Rec: Record "LT TX C3"; var xRec: Record "LT TX C3"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C3", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_C3(var Rec: Record "LT TX C3"; var xRec: Record "LT TX C3"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C3", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BR_C3(var Rec: Record "LT TX C3"; var xRec: Record "LT TX C3"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C3", 'OnAfterRenameEvent', '', false, false)]
    local procedure AR_C3(var Rec: Record "LT TX C3"; var xRec: Record "LT TX C3"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C3", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BV_C3(var Rec: Record "LT TX C3"; var xRec: Record "LT TX C3"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.BV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C3", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AV_C3(var Rec: Record "LT TX C3"; var xRec: Record "LT TX C3"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.AV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C4", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI_C4(var Rec: Record "LT TX C4"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C4", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI_C4(var Rec: Record "LT TX C4"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C4", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_C4(var Rec: Record "LT TX C4"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C4", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_C4(var Rec: Record "LT TX C4"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C4", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_C4(var Rec: Record "LT TX C4"; var xRec: Record "LT TX C4"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C4", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_C4(var Rec: Record "LT TX C4"; var xRec: Record "LT TX C4"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C4", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BR_C4(var Rec: Record "LT TX C4"; var xRec: Record "LT TX C4"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C4", 'OnAfterRenameEvent', '', false, false)]
    local procedure AR_C4(var Rec: Record "LT TX C4"; var xRec: Record "LT TX C4"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C4", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BV_C4(var Rec: Record "LT TX C4"; var xRec: Record "LT TX C4"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.BV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C4", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AV_C4(var Rec: Record "LT TX C4"; var xRec: Record "LT TX C4"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.AV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C5", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI_C5(var Rec: Record "LT TX C5"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C5", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI_C5(var Rec: Record "LT TX C5"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C5", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_C5(var Rec: Record "LT TX C5"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C5", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_C5(var Rec: Record "LT TX C5"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C5", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_C5(var Rec: Record "LT TX C5"; var xRec: Record "LT TX C5"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C5", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_C5(var Rec: Record "LT TX C5"; var xRec: Record "LT TX C5"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C5", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BR_C5(var Rec: Record "LT TX C5"; var xRec: Record "LT TX C5"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C5", 'OnAfterRenameEvent', '', false, false)]
    local procedure AR_C5(var Rec: Record "LT TX C5"; var xRec: Record "LT TX C5"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C5", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BV_C5(var Rec: Record "LT TX C5"; var xRec: Record "LT TX C5"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.BV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C5", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AV_C5(var Rec: Record "LT TX C5"; var xRec: Record "LT TX C5"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.AV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C6", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI_C6(var Rec: Record "LT TX C6"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C6", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI_C6(var Rec: Record "LT TX C6"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C6", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BD_C6(var Rec: Record "LT TX C6"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C6", 'OnAfterDeleteEvent', '', false, false)]
    local procedure AD_C6(var Rec: Record "LT TX C6"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C6", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM_C6(var Rec: Record "LT TX C6"; var xRec: Record "LT TX C6"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C6", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM_C6(var Rec: Record "LT TX C6"; var xRec: Record "LT TX C6"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AM');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C6", 'OnBeforeRenameEvent', '', false, false)]
    local procedure BR_C6(var Rec: Record "LT TX C6"; var xRec: Record "LT TX C6"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.BR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C6", 'OnAfterRenameEvent', '', false, false)]
    local procedure AR_C6(var Rec: Record "LT TX C6"; var xRec: Record "LT TX C6"; RunTrigger: Boolean)
    begin
        Log.Add('SUBs.AR');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C6", 'OnBeforeValidateEvent', 'Name', false, false)]
    local procedure BV_C6(var Rec: Record "LT TX C6"; var xRec: Record "LT TX C6"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.BV');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TX C6", 'OnAfterValidateEvent', 'Name', false, false)]
    local procedure AV_C6(var Rec: Record "LT TX C6"; var xRec: Record "LT TX C6"; CurrFieldNo: Integer)
    begin
        Log.Add('SUBs.AV');
    end;

}
