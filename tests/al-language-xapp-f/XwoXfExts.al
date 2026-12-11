// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Extensions of XApp A's "XA XWO Wide" / "XA XWO Pair" in XApp F for the cross-app trigger order cells
// (tests/al-language/table-objects/extensions/xrec-insert-delete/XRecXwoOrderTests.al). See XApp A's XwoXaObjects.al.

tableextension 56311 "XF XWO Wide Ext" extends "XA XWO Wide"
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

    trigger OnBeforeModify()
    begin
        LogTrigger('F.BM');
    end;

    trigger OnModify()
    begin
        LogTrigger('F.M');
    end;

    trigger OnAfterModify()
    begin
        LogTrigger('F.AM');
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

    trigger OnBeforeRename()
    begin
        LogTrigger('F.BR');
    end;

    trigger OnRename()
    begin
        LogTrigger('F.R');
    end;

    trigger OnAfterRename()
    begin
        LogTrigger('F.AR');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}
