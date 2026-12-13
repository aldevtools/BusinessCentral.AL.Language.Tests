// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table extensions of the xRec probe on extensions that declare only some insert and delete triggers (main app tests
// XRecPartialDepTests.al and XRecPartialMsTests.al, al-runner issue 6924): XApp C's extensions of "XA XRW Mix2", "XA XRW Mix3",
// "XA XRW Same3" and Customer (only OnBeforeDelete). OnBeforeInsert and OnBeforeDelete write Rec after they log (Serial + 200;
// Customer: "Name 2" := 'C'). Nothing logs or writes while the log's mode is empty.

tableextension 78260 "XC XRW Mix2 Ext" extends "XA XRW Mix2"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('C.BI');
        WriteStep();
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('C.BD');
        WriteStep();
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
        Serial += 200;
    end;
}

tableextension 78261 "XC XRW Mix3 Ext" extends "XA XRW Mix3"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('C.BI');
        WriteStep();
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C.AD');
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
        Serial += 200;
    end;
}

tableextension 78263 "XC XRW Same3 Ext" extends "XA XRW Same3"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('C.BI');
        WriteStep();
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('C.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('C.AD');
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
        Serial += 200;
    end;
}

tableextension 78262 "XC XRW Cust Ext" extends "Customer"
{
    trigger OnBeforeDelete()
    begin
        LogTrigger('C.BD');
        WriteStep();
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
        "Name 2" := 'C';
    end;
}
