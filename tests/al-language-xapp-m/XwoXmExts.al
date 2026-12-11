// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Extensions of XApp A's "XA XWO Wide" / "XA XWO Pair" in XApp M for the cross-app trigger order cells
// (tests/al-language/table-objects/extensions/xrec-insert-delete/XRecXwoOrderTests.al). See XApp A's XwoXaObjects.al.

tableextension 56310 "XM XWO Wide Ext" extends "XA XWO Wide"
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

    trigger OnBeforeModify()
    begin
        LogTrigger('M.BM');
    end;

    trigger OnModify()
    begin
        LogTrigger('M.M');
    end;

    trigger OnAfterModify()
    begin
        LogTrigger('M.AM');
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

    trigger OnBeforeRename()
    begin
        LogTrigger('M.BR');
    end;

    trigger OnRename()
    begin
        LogTrigger('M.R');
    end;

    trigger OnAfterRename()
    begin
        LogTrigger('M.AR');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}
