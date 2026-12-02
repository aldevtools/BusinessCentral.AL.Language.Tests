// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// One of the three extensions of "LT XRM Order" (see XRecMsOrderObjects.al): object id 81803, name "LT XRM Order Ext A", this file.

tableextension 81803 "LT XRM Order Ext A" extends "LT XRM Order"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('A.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('A.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('A.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('A.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('A.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('A.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        Log.Add(TriggerName + ' x=' + xRec.Name);
    end;
}
