// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Extensions of XApp A's "XA XWO Wide" / "XA XWO Pair" in XApp B for the cross-app trigger order cells
// (tests/al-language/table-objects/extensions/xrec-insert-delete/XRecXwoOrderTests.al). See XApp A's XwoXaObjects.al.

tableextension 56306 "XB XWO Wide Ext" extends "XA XWO Wide"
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

    trigger OnBeforeModify()
    begin
        LogTrigger('B.BM');
    end;

    trigger OnModify()
    begin
        LogTrigger('B.M');
    end;

    trigger OnAfterModify()
    begin
        LogTrigger('B.AM');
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

    trigger OnBeforeRename()
    begin
        LogTrigger('B.BR');
    end;

    trigger OnRename()
    begin
        LogTrigger('B.R');
    end;

    trigger OnAfterRename()
    begin
        LogTrigger('B.AR');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}
