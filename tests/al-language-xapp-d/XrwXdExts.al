// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table extensions of the xRec probe on extensions that declare only some insert and delete triggers (main app tests
// XRecPartialDepTests.al and XRecPartialMsTests.al, al-runner issue 6924): XApp D's extensions of "XA XRW Mix3", "XA XRW Same3"
// and Customer (OnBeforeInsert and OnAfterDelete). OnBeforeInsert and OnBeforeDelete write Rec after they log (Serial + 300;
// Customer: "Name 2" := 'D'). Nothing logs or writes while the log's mode is empty.

tableextension 78265 "XD XRW Mix3 Ext" extends "XA XRW Mix3"
{
    trigger OnInsert()
    begin
        LogTrigger('D.I');
    end;

    trigger OnDelete()
    begin
        LogTrigger('D.D');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

tableextension 78267 "XD XRW Same3 Ext" extends "XA XRW Same3"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('D.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('D.BD');
        WriteStep();
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Format("Entry No."), Format(Serial), Name) + ' x=' + Log.Fmt(Format(xRec."Entry No."), Format(xRec.Serial), xRec.Name) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;

    // Writes Rec after the trigger logged it (only while a test of the probe runs).
    local procedure WriteStep()
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Serial += 300;
    end;
}

tableextension 78266 "XD XRW Cust Ext" extends "Customer"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('D.BI');
        WriteStep();
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('D.AD');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRW Ms Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt("No.", Name, "Name 2") + ' rd=' + "Invoice Disc. Code" + ' x=' + Log.Fmt(xRec."No.", xRec.Name, xRec."Name 2") + ' xd=' + xRec."Invoice Disc. Code" +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;

    // Writes Rec after the trigger logged it (only while a test of the probe runs).
    local procedure WriteStep()
    var
        Log: Codeunit "XA XRW Ms Log";
    begin
        if Log.GetMode() = '' then
            exit;
        "Name 2" := 'D';
    end;
}
