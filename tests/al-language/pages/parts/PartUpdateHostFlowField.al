// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 52766..52772 (PAG RU Box, PAG RU Stock, PAG RU Row,
//   PAG RU Log, PAG RU Row Part, PAG RU Box Card, PAG RU Tests)
// local object: a host record with a FlowField, a host OnAfterGetRecord that fills a temporary ListPart, and a part field
//   whose OnValidate calls CurrPage.Update() are what is under test.
// Probe (al-runner issue 13066): after the part field's OnValidate calls CurrPage.Update(), does the host's OnAfterGetRecord run again (the log
//   shows "Fill" and the part's rows are new), and on which row does the part stand, as read from the TestPage and from a
//   part action? The part stands on row B before the change.
// Cells: the host's FlowField 0 and 5, times: the row read after the change with B as the only row a TestPage filter
//   leaves (the fill's Rec.Reset removes that filter); a part action invoked after it, same setup; the row read after the
//   change with B reached by Next on the unfiltered part.
// Not measured: Update(false), a stored part, a host without a FlowField, another FlowField type, a FlowField no control
//   shows, a FlowField value that changes between the open and the update, a host OnAfterGetCurrRecord, a part without a
//   SubPageLink, the part on its unfiltered first row, a part action after the change with B reached by Next.
// BC versions: measured by the pull request's CI on 27.5, 28.5 and 29.0, with the same values on each.

table 52766 "PAG RU Box"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("PAG RU Stock".Qty where("Box No." = field("No.")));
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 52767 "PAG RU Stock"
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

table 52768 "PAG RU Row"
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

codeunit 52769 "PAG RU Log"
{
    SingleInstance = true;

    var
        Entries: Text;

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

page 52770 "PAG RU Row Part"
{
    PageType = ListPart;
    SourceTable = "PAG RU Row";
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
        AddRow(20000, 'B', 6);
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
        Log: Codeunit "PAG RU Log";
}

page 52771 "PAG RU Box Card"
{
    PageType = Card;
    SourceTable = "PAG RU Box";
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
            part(Lines; "PAG RU Row Part")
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

codeunit 52772 "PAG RU Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PAG RU Log";

    [Test]
    procedure TotalZero_PartUpdate_RowKept()
    begin
        PartUpdate(0, true);
    end;

    [Test]
    procedure TotalNotZero_PartUpdate_RowKept()
    begin
        PartUpdate(5, true);
    end;

    [Test]
    procedure TotalZero_ActionAfterUpdate_SameRow()
    begin
        ActionAfterPartUpdate(0);
    end;

    [Test]
    procedure TotalNotZero_ActionAfterUpdate_SameRow()
    begin
        ActionAfterPartUpdate(5);
    end;

    [Test]
    procedure TotalZero_PartUpdate_SecondRowKept()
    begin
        PartUpdate(0, false);
    end;

    [Test]
    procedure TotalNotZero_PartUpdate_SecondRowKept()
    begin
        PartUpdate(5, false);
    end;

    local procedure PartUpdate(Stock: Integer; Filtered: Boolean)
    var
        Card: TestPage "PAG RU Box Card";
    begin
        Open(Card, Stock, Filtered);
        Log.Clear();
        Card.Lines.Qty.SetValue(9);
        // One observation, so a difference reports the calls and the row together.
        Observer.Observe('calls|row', Log.Get() + '|' + Card.Lines.Grp.Value() + '=' + Card.Lines.Qty.Value());
        Observer.Expect('calls|row', 'validate B;|B=9');
        Observer.Verify();
    end;

    local procedure ActionAfterPartUpdate(Stock: Integer)
    var
        Card: TestPage "PAG RU Box Card";
    begin
        Open(Card, Stock, true);
        Card.Lines.Qty.SetValue(9);
        Log.Clear();
        Card.Lines.Which.Invoke();
        Observer.Observe('calls', Log.Get());
        Observer.Expect('calls', 'action on B;');
        Observer.Verify();
    end;

    // Opens the card and stands the part on row B: filtered to it, or by Next.
    local procedure Open(var Card: TestPage "PAG RU Box Card"; Stock: Integer; Filtered: Boolean)
    var
        Box: Record "PAG RU Box";
        BoxStock: Record "PAG RU Stock";
    begin
        Box.DeleteAll();
        BoxStock.DeleteAll();
        Box."No." := 'H';
        Box.Insert();
        BoxStock."Box No." := 'H';
        BoxStock.Qty := Stock;
        BoxStock.Insert();
        Commit();
        Card.OpenEdit();
        if Filtered then begin
            Card.Lines.Filter.SetFilter(Grp, 'B');
            Card.Lines.First();
        end else begin
            Card.Lines.First();
            Card.Lines.Next();
        end;
    end;
}
