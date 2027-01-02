// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 68482..68488 (PAG RV Box, PAG RV Stock, PAG RV Row,
//   PAG RV Log, PAG RV Row Part, PAG RV Box Card, PAG RV Tests)
// local object: a host record with a FlowField, a host OnAfterGetRecord that fills a temporary ListPart, and a part field
//   whose OnValidate calls CurrPage.Update() are what is under test.
// Probe (al-runner issue 13066): which row of the part stands after that update, by the part's row count and the row's
//   place, without a TestPage filter.
// Cells: the host's FlowField 5: three rows on the first, middle and last row, a part action after the update on the
//   middle row, and a single row. FlowField 0: three rows on the middle and last row.
// Not measured: Update(false), a stored part, another host page type, another FlowField type, a FlowField value that
//   changes between the open and the update, more rows than one page load, no rows. With FlowField 0: the first row of
//   three and a single row. A part action after the update on a row other than the middle one.
// The cells do not show what CurrPage.Update() itself did: they show that the host's OnAfterGetRecord did not run
//   again (no "Fill") and which row the part stands on.
// BC versions: measured by the pull request's CI.

table 68482 "PAG RV Box"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("PAG RV Stock".Qty where("Box No." = field("No.")));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 68483 "PAG RV Stock"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Box No."; Code[10]) { }
        field(2; Qty; Integer) { }
    }

    keys
    {
        key(PK; "Box No.") { Clustered = true; }
    }
}

table 68484 "PAG RV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Box No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Grp; Code[10]) { }
        field(4; Qty; Integer) { }
    }

    keys
    {
        key(PK; "Box No.", "Line No.") { Clustered = true; }
    }
}

codeunit 68485 "PAG RV Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Rows: Integer;

    procedure SetRows(NewRows: Integer)
    begin
        Rows := NewRows;
    end;

    procedure RowCount(): Integer
    begin
        exit(Rows);
    end;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}

page 68486 "PAG RV Row Part"
{
    PageType = ListPart;
    SourceTable = "PAG RV Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('validate ' + Rec.Grp);
                        CurrPage.Update();
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Which)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('action on ' + Rec.Grp);
                end;
            }
        }
    }

    procedure Fill()
    begin
        Log.Add('Fill');
        Rec.Reset();
        Rec.DeleteAll(false);
        AddRow(10000, 'A', 4);
        if Log.RowCount() > 1 then
            AddRow(20000, 'B', 6);
        if Log.RowCount() > 2 then
            AddRow(30000, 'C', 8);
        if Rec.FindSet() then;
    end;

    local procedure AddRow(LineNo: Integer; Grp: Code[10]; Qty: Integer)
    begin
        Rec.Init();
        Rec."Box No." := 'H';
        Rec."Line No." := LineNo;
        Rec.Grp := Grp;
        Rec.Qty := Qty;
        Rec.Insert(false);
    end;

    var
        Log: Codeunit "PAG RV Log";
}

page 68487 "PAG RV Box Card"
{
    PageType = Card;
    SourceTable = "PAG RV Box";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Total; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "PAG RV Row Part")
            {
                ApplicationArea = All;
                SubPageLink = "Box No." = field("No.");
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Fill();
    end;
}

codeunit 68488 "PAG RV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PAG RV Log";

    // CLAIM: a part field's CurrPage.Update with a host FlowField of 5 keeps the part on the first row of three and does not fill it again.
    [Test]
    procedure TotalNotZero_ThreeRows_FirstRowKept()
    begin
        PartUpdate(5, 3, 0, 'A');
    end;

    // CLAIM: a part field's CurrPage.Update with a host FlowField of 5 keeps the part on the middle row of three and does not fill it again.
    [Test]
    procedure TotalNotZero_ThreeRows_MiddleRowKept()
    begin
        PartUpdate(5, 3, 1, 'B');
    end;

    // CLAIM: a part field's CurrPage.Update with a host FlowField of 5 keeps the part on the last row of three and does not fill it again.
    [Test]
    procedure TotalNotZero_ThreeRows_LastRowKept()
    begin
        PartUpdate(5, 3, 2, 'C');
    end;

    // CLAIM: a part field's CurrPage.Update with a host FlowField of 0 keeps the part on the middle row of three and does not fill it again.
    [Test]
    procedure TotalZero_ThreeRows_MiddleRowKept()
    begin
        PartUpdate(0, 3, 1, 'B');
    end;

    // CLAIM: a part field's CurrPage.Update with a host FlowField of 0 keeps the part on the last row of three and does not fill it again.
    [Test]
    procedure TotalZero_ThreeRows_LastRowKept()
    begin
        PartUpdate(0, 3, 2, 'C');
    end;

    // CLAIM: a part field's CurrPage.Update with a host FlowField of 5 keeps the part on its only row and does not fill it again.
    [Test]
    procedure TotalNotZero_OneRow_RowKept()
    begin
        PartUpdate(5, 1, 0, 'A');
    end;

    // CLAIM: a part action after that update runs on the middle row of three.
    [Test]
    procedure TotalNotZero_ThreeRows_ActionAfterUpdate_MiddleRow()
    var
        Card: TestPage "PAG RV Box Card";
    begin
        Open(Card, 5, 3, 1);
        Observer.Observe('total', Format(Card.Total.AsInteger()));
        Observer.Expect('total', '5');
        Log.Clear();
        Card.Lines.Qty.SetValue(9);
        Card.Lines.Which.Invoke();
        Observer.Observe('calls', Log.Get());
        Observer.Expect('calls', 'validate B;action on B;');
        Observer.Verify();
    end;

    local procedure PartUpdate(Stock: Integer; Rows: Integer; Moves: Integer; Grp: Text)
    var
        Card: TestPage "PAG RV Box Card";
    begin
        Open(Card, Stock, Rows, Moves);
        Observer.Observe('total', Format(Card.Total.AsInteger()));
        Observer.Expect('total', Format(Stock));
        Log.Clear();
        Card.Lines.Qty.SetValue(9);
        // One observation, so a difference reports the calls and the row together.
        Observer.Observe('calls|row', Log.Get() + '|' + Card.Lines.Grp.Value() + '=' + Card.Lines.Qty.Value());
        Observer.Expect('calls|row', 'validate ' + Grp + ';|' + Grp + '=9');
        Observer.Verify();
    end;

    // Opens the card and stands the part on the row that many Next calls below the first.
    local procedure Open(var Card: TestPage "PAG RV Box Card"; Stock: Integer; Rows: Integer; Moves: Integer)
    var
        Box: Record "PAG RV Box";
        BoxStock: Record "PAG RV Stock";
        Move: Integer;
    begin
        Box.DeleteAll();
        BoxStock.DeleteAll();
        Box."No." := 'H';
        Box.Insert();
        BoxStock."Box No." := 'H';
        BoxStock.Qty := Stock;
        BoxStock.Insert();
        Commit();
        Log.SetRows(Rows);
        Card.OpenEdit();
        Card.Lines.First();
        for Move := 1 to Moves do
            Card.Lines.Next();
    end;
}
