// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// The extension of "XA XRM Order" (XApp A) in XApp F, for the cross-app order cells of the xRec probe
// (tests/al-language/table-objects/extensions/xrec-insert-delete/XRecMsMultiAppsTests.al). See XApp A's XrmXaObjects.al.

tableextension 81808 "XF XRM Order Ext" extends "XA XRM Order"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('F.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('F.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('F.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('F.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('F.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('F.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRM Log";
    begin
        Log.Add(TriggerName + ' x=' + xRec.Name);
    end;
}
