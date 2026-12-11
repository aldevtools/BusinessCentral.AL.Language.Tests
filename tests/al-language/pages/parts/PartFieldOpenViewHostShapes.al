// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 67379 and 67380, pages 67379 to 67385, test codeunit 67379
// local object: the host's page type, source table and part link are what the tests measure.
// Probe (al-runner, found while measuring issue 10709 in corpus PR 2143): on a Card without a source table opened with
//   OpenView, a field of a ListPart with no Editable on its part control read Editable() Yes on BC (PartEditableExprSources.al
//   Plain_OpenView). testpage/TestPageControlEditableRoutes.al Part_HostOpenView measured No on a Card with a source table and a
//   linked part. This file measures the hosts between the two, each opened with OpenView: no source table, a source table with
//   an unlinked part, a source table with a linked part (the control), a Document, a CardPart; and the Card without a source
//   table opened with OpenEdit, and SetValue through its part under OpenView. Each read is written
//   host=<host Editable()>;note=<host page-variable control Editable()>;part=<TestPart Editable()>;qty=<Quantity Editable()>/
//   <Quantity Enabled()>;no=<"No." Editable()>.
// Result: observe round.
// BC versions: 27-29

table 67379 "LT POV Line"
{
    Caption = 'LT POV Line';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
        }
        field(2; Quantity; Decimal)
        {
            Caption = 'Quantity';
        }
        field(3; Head; Code[10])
        {
            Caption = 'Head';
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}

table 67380 "LT POV Head"
{
    Caption = 'LT POV Head';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10])
        {
            Caption = 'No.';
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }
}

page 67379 "LT POV Lines"
{
    ApplicationArea = All;
    Caption = 'LT POV Lines';
    PageType = ListPart;
    SourceTable = "LT POV Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

page 67385 "LT POV Line Card"
{
    ApplicationArea = All;
    Caption = 'LT POV Line Card';
    PageType = CardPart;
    SourceTable = "LT POV Line";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.")
            {
                ApplicationArea = All;
                Editable = false;
            }
            field(Quantity; Rec.Quantity)
            {
                ApplicationArea = All;
            }
        }
    }
}

// A Card without a source table (the shape of al-runner issue 10709's probe, corpus PR 2143 Plain_OpenView).
page 67380 "LT POV Card"
{
    ApplicationArea = All;
    Caption = 'LT POV Card';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT POV Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Note: Text[100];
}

// A Card with a source table, the part unlinked.
page 67381 "LT POV Card Src"
{
    ApplicationArea = All;
    Caption = 'LT POV Card Src';
    PageType = Card;
    SourceTable = "LT POV Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT POV Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Note: Text[100];
}

// A Card with a source table and a linked part (the shape of testpage/TestPageControlEditableRoutes.al Part_HostOpenView).
page 67382 "LT POV Card Linked"
{
    ApplicationArea = All;
    Caption = 'LT POV Card Linked';
    PageType = Card;
    SourceTable = "LT POV Head";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT POV Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    var
        Note: Text[100];
}

// A Document without a source table.
page 67383 "LT POV Doc"
{
    ApplicationArea = All;
    Caption = 'LT POV Doc';
    PageType = Document;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT POV Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Note: Text[100];
}

// A Card without a source table showing a CardPart.
page 67384 "LT POV Card CardPart"
{
    ApplicationArea = All;
    Caption = 'LT POV Card CardPart';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoteField; Note)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "LT POV Line Card")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Note: Text[100];
}

codeunit 67379 "LT POV Part OpenView Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Line: Record "LT POV Line";
        Head: Record "LT POV Head";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Line."No." := 'L1';
        Line.Quantity := 8;
        Line.Head := 'H1';
        Line.Insert();
    end;

    local procedure Read(HostEditable: Boolean; NoteEditable: Boolean; PartEditable: Boolean; QtyEditable: Boolean; QtyEnabled: Boolean; NoEditable: Boolean): Text
    begin
        exit('host=' + Format(HostEditable) + ';note=' + Format(NoteEditable) + ';part=' + Format(PartEditable) + ';qty=' +
            Format(QtyEditable) + '/' + Format(QtyEnabled) + ';no=' + Format(NoEditable));
    end;

    local procedure Stored(): Text
    var
        Line: Record "LT POV Line";
    begin
        Line.Get('L1');
        exit(Format(Line.Quantity));
    end;

    [Test]
    procedure Sourceless_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Card";
    begin
        Seed();
        TP.OpenView();
        Observer.Observe('read', Read(TP.Editable(), TP.NoteField.Editable(), TP.Lines.Editable(), TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable()));
        TP.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Sourceless_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Card";
    begin
        Seed();
        TP.OpenEdit();
        Observer.Observe('read', Read(TP.Editable(), TP.NoteField.Editable(), TP.Lines.Editable(), TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable()));
        TP.Close();
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TrySetQuantity(var TP: TestPage "LT POV Card"; NewValue: Decimal)
    begin
        TP.Lines.Quantity.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryClose(var TP: TestPage "LT POV Card")
    begin
        TP.Close();
    end;

    [Test]
    procedure Sourceless_OpenView_SetValueThroughPart()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Card";
        Ok: Boolean;
    begin
        Seed();
        TP.OpenView();
        Ok := TrySetQuantity(TP, 9);
        Observer.Observe('set', Format(Ok));
        if not Ok then
            Observer.ObserveError('set-err');
        Observer.Observe('value', TP.Lines.Quantity.Value());
        if not TryClose(TP) then
            Observer.ObserveError('close');
        Observer.Observe('stored', Stored());
        Observer.Finish();
    end;

    [Test]
    procedure SrcUnlinked_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Card Src";
    begin
        Seed();
        TP.OpenView();
        Observer.Observe('at', TP."No.".Value());
        Observer.Observe('read', Read(TP.Editable(), TP.NoteField.Editable(), TP.Lines.Editable(), TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable()));
        TP.Close();
        Observer.Finish();
    end;

    [Test]
    procedure SrcLinked_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Card Linked";
    begin
        Seed();
        TP.OpenView();
        Observer.Observe('at', TP."No.".Value() + '|' + TP.Lines."No.".Value());
        Observer.Observe('read', Read(TP.Editable(), TP.NoteField.Editable(), TP.Lines.Editable(), TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable()));
        TP.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Document_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Doc";
    begin
        Seed();
        TP.OpenView();
        Observer.Observe('read', Read(TP.Editable(), TP.NoteField.Editable(), TP.Lines.Editable(), TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable()));
        TP.Close();
        Observer.Finish();
    end;

    [Test]
    procedure CardPart_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Card CardPart";
    begin
        Seed();
        TP.OpenView();
        Observer.Observe('read', Read(TP.Editable(), TP.NoteField.Editable(), TP.Lines.Editable(), TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable()));
        TP.Close();
        Observer.Finish();
    end;
}
