// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// The extension of "XA XRM Order" (XApp A) in XApp M, for the cross-app order cells of the xRec probe
// (tests/al-language/table-objects/extensions/xrec-insert-delete/XRecMsMultiAppsTests.al). See XApp A's XrmXaObjects.al.

tableextension 81807 "XM XRM Order Ext" extends "XA XRM Order"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('M.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('M.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('M.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('M.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('M.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('M.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
    begin
        Log.Add(TriggerName + ' x=' + xRec.Name);
    end;
}
