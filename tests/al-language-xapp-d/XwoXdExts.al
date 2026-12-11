// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Extensions of XApp A's "XA XWO Wide" / "XA XWO Pair" in XApp D for the cross-app trigger order cells
// (tests/al-language/table-objects/extensions/xrec-insert-delete/XRecXwoOrderTests.al). See XApp A's XwoXaObjects.al.

tableextension 56308 "XD XWO Wide Ext" extends "XA XWO Wide"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('D.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D.AI');
    end;

    trigger OnBeforeModify()
    begin
        LogTrigger('D.BM');
    end;

    trigger OnModify()
    begin
        LogTrigger('D.M');
    end;

    trigger OnAfterModify()
    begin
        LogTrigger('D.AM');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('D.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('D.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D.AD');
    end;

    trigger OnBeforeRename()
    begin
        LogTrigger('D.BR');
    end;

    trigger OnRename()
    begin
        LogTrigger('D.R');
    end;

    trigger OnAfterRename()
    begin
        LogTrigger('D.AR');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}

tableextension 56309 "XD XWO Pair Ext" extends "XA XWO Pair"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('D.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('D.AI');
    end;

    trigger OnBeforeModify()
    begin
        LogTrigger('D.BM');
    end;

    trigger OnModify()
    begin
        LogTrigger('D.M');
    end;

    trigger OnAfterModify()
    begin
        LogTrigger('D.AM');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('D.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('D.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D.AD');
    end;

    trigger OnBeforeRename()
    begin
        LogTrigger('D.BR');
    end;

    trigger OnRename()
    begin
        LogTrigger('D.R');
    end;

    trigger OnAfterRename()
    begin
        LogTrigger('D.AR');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}
