// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table of XApp A in the probe of the xRec of a temporary record write and of the extension validate triggers (main app test XWtTests.al, al-runner issue 6924, runner PR 10933 review round 1 and plan 10433 cell XT): "XA XWT Line"
// (94453), its log "XA XWT Log" (94454, SingleInstance, used only by the test codeunit "LT XWT Tests") and the subscribers "XA XWT Subs" (94455) of the OnBeforeValidateEvent and
// OnAfterValidateEvent of Description and Aux. The table has a table procedure ReadX (the xRec fields) and ReadXView (the view of the xRec). XApp B extends the table.
// local object: the definition is under test (a table procedure and subscribers that read xRec, extended by another app); the log is SingleInstance and owned by one test codeunit.

table 94453 "XA XWT Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Kind; Code[20]) { }
        field(3; Val; Code[20]) { }
        field(4; "No."; Code[20]) { }
        field(5; Description; Text[50]) { }
        field(6; Extra; Text[30]) { }
        field(7; Aux; Code[20]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ByVal; Val) { }
    }

    procedure ReadX(): Text
    begin
        exit(Format(xRec."Entry No.") + '|' + xRec.Kind + '|' + xRec.Val + '|' + xRec."No." + '|' + xRec.Description + '|' + xRec.Extra + '|' + xRec.Aux);
    end;

    procedure ReadXView(): Text
    var
        Log: Codeunit "XA XWT Log";
    begin
        exit(Log.View(xRec));
    end;
}

codeunit 94454 "XA XWT Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        CurrentMode: Text;

    procedure Add(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;

    procedure Reset()
    begin
        Clear(Lines);
    end;

    procedure SetMode(NewMode: Text)
    begin
        CurrentMode := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(CurrentMode);
    end;

    procedure View(var R: Record "XA XWT Line"): Text
    begin
        exit('[' + R.GetFilters() + '] k=' + R.CurrentKey() + ' asc=' + Format(R.Ascending()) + ' mo=' + Format(R.MarkedOnly()) +
            ' mk=' + Format(R.Mark()) + ' n=' + Format(R.Count()) + ' ' + Format(R."Entry No.") + '/' + R.Val + '/' + R.Description + '/' + R.Aux);
    end;
}

codeunit 94455 "XA XWT Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"XA XWT Line", 'OnBeforeValidateEvent', 'Description', false, false)]
    local procedure BeforeDescription(var Rec: Record "XA XWT Line"; var xRec: Record "XA XWT Line"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XA XWT Log";
    begin
        Log.Add('S.BV x=' + Log.View(xRec) + ' | r=' + Log.View(Rec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XWT Line", 'OnAfterValidateEvent', 'Description', false, false)]
    local procedure AfterDescription(var Rec: Record "XA XWT Line"; var xRec: Record "XA XWT Line"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XA XWT Log";
    begin
        Log.Add('S.AV x=' + Log.View(xRec) + ' | r=' + Log.View(Rec));
        Log.Add('S.AV proc x=' + Rec.ReadXView());
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XWT Line", 'OnBeforeValidateEvent', 'Aux', false, false)]
    local procedure BeforeAux(var Rec: Record "XA XWT Line"; var xRec: Record "XA XWT Line"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XA XWT Log";
    begin
        Log.Add('S.BV x=' + Log.View(xRec) + ' | r=' + Log.View(Rec));
    end;

    [EventSubscriber(ObjectType::Table, Database::"XA XWT Line", 'OnAfterValidateEvent', 'Aux', false, false)]
    local procedure AfterAux(var Rec: Record "XA XWT Line"; var xRec: Record "XA XWT Line"; CurrFieldNo: Integer)
    var
        Log: Codeunit "XA XWT Log";
    begin
        Log.Add('S.AV x=' + Log.View(xRec) + ' | r=' + Log.View(Rec));
        Log.Add('S.AV proc x=' + Rec.ReadXView());
    end;
}
