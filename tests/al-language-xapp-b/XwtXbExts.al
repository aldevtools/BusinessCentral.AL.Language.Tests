// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of XApp B in the probe of the xRec of a temporary record write and of the extension validate triggers (main app test XWtTests.al, al-runner issue 6924, runner PR 10933 review round 1 and plan 10433 cell XT):
// the table extension "XB XWT Line Ext" (94462) adds the field ExtF (with an OnValidate) and logs into "XA XWT Log" in all six insert and delete triggers; the table extension
// "XB XWT Line Validate Ext" (94463) has an OnBeforeValidate and an OnAfterValidate on Description (the before trigger assigns Rec.Val); "XB XWT Reader" (94466) reads an xRec passed by value;
// "XB XWT Subs" (94465) subscribes to the validate events of ExtF.
// local object: the definition is under test (extension triggers and subscribers of another app that read xRec).

tableextension 94462 "XB XWT Line Ext" extends "XA XWT Line"
{
    fields
    {
        field(94464; ExtF; Code[20])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "XA XWT Log";
            begin
                Log.Add('E.F.V x=' + Log.View(xRec) + ' | r=' + Log.View(Rec));
                Log.Add('E.F.V proc x=' + Rec.ReadXView());
            end;
        }
    }

    trigger OnBeforeInsert()
    begin
        LogTrigger('B.BI');
        ActOfMode('B.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('B.I');
        ActOfMode('B.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('B.AI');
        ActOfMode('B.AI');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('B.BD');
        ActOfMode('B.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('B.D');
        ActOfMode('B.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('B.AD');
        ActOfMode('B.AD');
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "XA XWT Log";
        Reader: Codeunit "XB XWT Reader";
    begin
        Log.Add(Tag + ' r=' + Format("Entry No.") + '|' + Kind + '|' + Val + '|' + "No." + '|' + Description + '|' + Extra + '|' + Aux +
            ' x=' + Format(xRec."Entry No.") + '|' + xRec.Kind + '|' + xRec.Val + '|' + xRec."No." + '|' + xRec.Description + '|' + xRec.Extra + '|' + xRec.Aux +
            ' v=' + Reader.ReadByValue(xRec));
    end;

    local procedure ActOfMode(Tag: Text)
    var
        Log: Codeunit "XA XWT Log";
        Mode: Text;
    begin
        Mode := Log.Mode();
        if not (Tag in ['B.I', 'B.D']) then
            exit;
        if Mode = 'PROC' then
            Log.Add(Tag + ' proc=' + Rec.ReadX());
    end;
}

tableextension 94463 "XB XWT Line Validate Ext" extends "XA XWT Line"
{
    fields
    {
        modify(Description)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "XA XWT Log";
            begin
                Log.Add('E.BV x=' + Log.View(xRec) + ' | r=' + Log.View(Rec));
                Rec.Val := 'x';
                Log.Add('E.BV set x=' + Log.View(xRec) + ' | r=' + Log.View(Rec));
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "XA XWT Log";
            begin
                Log.Add('E.AV x=' + Log.View(xRec) + ' | r=' + Log.View(Rec));
                Log.Add('E.AV proc x=' + Rec.ReadXView());
            end;
        }
    }
}

codeunit 94466 "XB XWT Reader"
{
    procedure ReadByValue(XRecByValue: Record "XA XWT Line"): Text
    begin
        exit(Format(XRecByValue."Entry No.") + '|' + XRecByValue.Kind + '|' + XRecByValue.Val + '|' + XRecByValue."No." + '|' +
            XRecByValue.Description + '|' + XRecByValue.Extra + '|' + XRecByValue.Aux);
    end;
}

codeunit 94465 "XB XWT Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XA XWT Line", 'OnBeforeValidateEvent', 'ExtF', false, false)]
    local procedure BeforeExtF(var Rec: Record "XA XWT Line"; var xRec: Record "XA XWT Line"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XA XWT Log";
    begin
        Log.Add('S.BV x=' + Log.View(xRec) + ' | r=' + Log.View(Rec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XWT Line", 'OnAfterValidateEvent', 'ExtF', false, false)]
    local procedure AfterExtF(var Rec: Record "XA XWT Line"; var xRec: Record "XA XWT Line"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XA XWT Log";
    begin
        Log.Add('S.AV x=' + Log.View(xRec) + ' | r=' + Log.View(Rec));
        Log.Add('S.AV proc x=' + Rec.ReadXView());
    end;
}
