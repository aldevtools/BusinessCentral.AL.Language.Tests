// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// One of the three extensions of "LT XRM Order" (see XRecMsOrderObjects.al): object id 81801, name "LT XRM Order Ext C", this file.

tableextension 81801 "LT XRM Order Ext C" extends "LT XRM Order"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('C.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('C.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('C.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('C.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('C.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        Log.Add(TriggerName + ' x=' + xRec.Name);
    end;
}
