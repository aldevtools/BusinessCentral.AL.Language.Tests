// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// One of the three extensions of "LT XRM Order" (see XRecMsOrderObjects.al): object id 81802, name "LT XRM Order Ext B", this file.

tableextension 81802 "LT XRM Order Ext B" extends "LT XRM Order"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        Log.Add(TriggerName + ' x=' + xRec.Name);
    end;
}
