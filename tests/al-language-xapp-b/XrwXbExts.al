// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table extensions of the xRec probe on extensions that declare only some insert and delete triggers (main app tests
// XRecPartialDepTests.al and XRecPartialMsTests.al, al-runner issue 6924): extensions of XApp A's "XA XRW ..." tables with one,
// none, some or all six insert and delete triggers; extensions of Base Application's Customer (only OnAfterInsert), Payment Terms
// (only OnAfterInsert) and Payment Method (only OnBeforeDelete); OnBeforeInsertEvent and OnBeforeDeleteEvent subscribers of the
// single-trigger, no-trigger and six-trigger tables that add 1000 to Rec.Serial in mode subw. Every trigger logs Rec and xRec;
// OnBeforeInsert and OnBeforeDelete then write Rec (Serial + 100; Customer and Payment Method: a text field). Nothing logs or
// writes while the log's mode is empty.

tableextension 78245 "XB XRW BI Ext" extends "XA XRW BI"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.BI');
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
        Serial += 100;
    end;
}

tableextension 78246 "XB XRW I Ext" extends "XA XRW I"
{
    trigger OnInsert()
    begin
        LogTrigger('B.I');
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

tableextension 78247 "XB XRW AI Ext" extends "XA XRW AI"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('B.AI');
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

tableextension 78248 "XB XRW BD Ext" extends "XA XRW BD"
{
    trigger OnBeforeDelete()
    begin
        LogTrigger('B.BD');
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
        Serial += 100;
    end;
}

tableextension 78249 "XB XRW D Ext" extends "XA XRW D"
{
    trigger OnDelete()
    begin
        LogTrigger('B.D');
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

tableextension 78250 "XB XRW AD Ext" extends "XA XRW AD"
{
    trigger OnAfterDelete()
    begin
        LogTrigger('B.AD');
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

tableextension 78251 "XB XRW None Ext" extends "XA XRW None"
{
    fields
    {
        field(78251; "XB Note"; Text[30]) { DataClassification = SystemMetadata; }
    }
}

tableextension 78252 "XB XRW Six Ext" extends "XA XRW Six"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.BI');
        WriteStep();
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
        WriteStep();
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
        Serial += 100;
    end;
}

tableextension 78253 "XB XRW Mix2 Ext" extends "XA XRW Mix2"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('B.AI');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.AD');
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

tableextension 78254 "XB XRW Mix3 Ext" extends "XA XRW Mix3"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('B.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.BD');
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
        Serial += 100;
    end;
}

tableextension 78255 "XB XRW MixDM Ext" extends "XA XRW MixDM"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('B.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.BD');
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
        Serial += 100;
    end;
}

tableextension 78295 "XB XRW Same3 Ext" extends "XA XRW Same3"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('B.BI');
        WriteStep();
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.BD');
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
        Serial += 100;
    end;
}

tableextension 78257 "XB XRW Cust Ext" extends "Customer"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('B.AI');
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
}

tableextension 78258 "XB XRW PT Ext" extends "Payment Terms"
{
    trigger OnAfterInsert()
    begin
        LogTrigger('B.AI');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRW Ms Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Code, Description, Format("Last Modified Date Time" = 0DT)) + ' x=' + Log.Fmt(xRec.Code, xRec.Description, Format(xRec."Last Modified Date Time" = 0DT)) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;
}

tableextension 78259 "XB XRW PM Ext" extends "Payment Method"
{
    trigger OnBeforeDelete()
    begin
        LogTrigger('B.BD');
        WriteStep();
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XRW Ms Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Log.Add(TriggerName + ' r=' + Log.Fmt(Code, Description, Format("Last Modified Date Time" = 0DT)) + ' x=' + Log.Fmt(xRec.Code, xRec.Description, Format(xRec."Last Modified Date Time" = 0DT)) +
            ' xf=[' + xRec.GetFilters() + '] xk=' + xRec.CurrentKey() + ' xc=' + Format(xRec.Count()));
    end;

    // Writes Rec after the trigger logged it (only while a test of the probe runs).
    local procedure WriteStep()
    var
        Log: Codeunit "XA XRW Ms Log";
    begin
        if Log.GetMode() = '' then
            exit;
        Description := 'BW';
    end;
}

codeunit 78256 "XB XRW Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XA XRW BI", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BIOnBeforeInsertEvent(var Rec: Record "XA XRW BI"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW BI", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BIOnBeforeDeleteEvent(var Rec: Record "XA XRW BI"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW I", 'OnBeforeInsertEvent', '', false, false)]
    local procedure IOnBeforeInsertEvent(var Rec: Record "XA XRW I"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW I", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure IOnBeforeDeleteEvent(var Rec: Record "XA XRW I"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW AI", 'OnBeforeInsertEvent', '', false, false)]
    local procedure AIOnBeforeInsertEvent(var Rec: Record "XA XRW AI"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW AI", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure AIOnBeforeDeleteEvent(var Rec: Record "XA XRW AI"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW BD", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BDOnBeforeInsertEvent(var Rec: Record "XA XRW BD"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW BD", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure BDOnBeforeDeleteEvent(var Rec: Record "XA XRW BD"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW D", 'OnBeforeInsertEvent', '', false, false)]
    local procedure DOnBeforeInsertEvent(var Rec: Record "XA XRW D"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW D", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure DOnBeforeDeleteEvent(var Rec: Record "XA XRW D"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW AD", 'OnBeforeInsertEvent', '', false, false)]
    local procedure ADOnBeforeInsertEvent(var Rec: Record "XA XRW AD"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW AD", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure ADOnBeforeDeleteEvent(var Rec: Record "XA XRW AD"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW None", 'OnBeforeInsertEvent', '', false, false)]
    local procedure NoneOnBeforeInsertEvent(var Rec: Record "XA XRW None"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW None", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure NoneOnBeforeDeleteEvent(var Rec: Record "XA XRW None"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW Six", 'OnBeforeInsertEvent', '', false, false)]
    local procedure SixOnBeforeInsertEvent(var Rec: Record "XA XRW Six"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BIE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XRW Six", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure SixOnBeforeDeleteEvent(var Rec: Record "XA XRW Six"; RunTrigger: Boolean)
    var
        Log: Codeunit "XA XRW Log";
    begin
        if Log.GetMode() <> 'subw' then
            exit;
        Log.Add('S.BDE r=' + Log.Fmt(Format(Rec."Entry No."), Format(Rec.Serial), Rec.Name) + ' rt=' + Format(RunTrigger));
        Rec.Serial += 1000;
    end;
}
