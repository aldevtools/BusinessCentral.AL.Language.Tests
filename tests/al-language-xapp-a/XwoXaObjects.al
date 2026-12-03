// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of the cross-app trigger order cells of the xRec probe for al-runner PR 10203 (al-runner issue 6924), main app test
// tests/al-language/table-objects/extensions/xrec-insert-delete/XRecXwoOrderTests.al:
// - "XA XWO Wide" (56300): a table of XApp A extended by XApp A itself (56303), B (56306), C (56307, insert and modify triggers
//   only), D (56308), M (56310), F (56311) and the main app (56312): seven apps, the table's own app among them.
// - "XA XWO Pair" (56301): extended twice by XApp A (56304 "XA XWO Pair Z" and 56305 "XA XWO Pair A": name order differs from
//   id order), by XApp D (56309; the main app does not depend on D) and by the main app (56313).
// - "XA XWO Log" (50310, SingleInstance): the log of both tables and their extensions; used only by "LT XWO Order Tests".
// Every trigger logs '<app>.<trigger> x=<xRec Entry No.>/<xRec Name> r=<Rec Entry No.>/<Rec Name>'.

table 56300 "XA XWO Wide"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        LogTable('T.I');
    end;

    trigger OnModify()
    begin
        LogTable('T.M');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    trigger OnRename()
    begin
        LogTable('T.R');
    end;

    local procedure LogTable(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}

table 56301 "XA XWO Pair"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        LogTable('T.I');
    end;

    trigger OnModify()
    begin
        LogTable('T.M');
    end;

    trigger OnDelete()
    begin
        LogTable('T.D');
    end;

    trigger OnRename()
    begin
        LogTable('T.R');
    end;

    local procedure LogTable(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}

codeunit 50310 "XA XWO Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

    procedure Reset()
    begin
        Clear(Lines);
    end;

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
}
