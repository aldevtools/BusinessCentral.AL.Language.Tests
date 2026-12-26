// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 67379 and 67380, pages 67379 to 67385, test codeunit 67379
// local object: the host's page type, source table and part link are what the tests measure.
// Probe (al-runner, found while measuring issue 10709 in corpus PR 2143, not yet merged): on a Card without a source table
//   opened with OpenView, a field of a ListPart with no Editable on its part control read Editable() Yes on BC (PR 2143,
//   PartEditableExprSources.al Plain_OpenView). datatypes/testfield/editable/TestPageControlEditableRoutes.al Part_HostOpenView measured No on a
//   Card with a source table and a linked part, read after Lines.First() on a part page of its own. This file measures the hosts
//   between the two, each opened with OpenView: no source table, a source table with an unlinked part, a source table with a
//   linked part, a Document, a CardPart. The read position is its own variable: the Sourceless and SrcLinked hosts are read
//   once as opened and once after TP.Lines.First(). SetValue through the part is measured on the Sourceless host and on the
//   SrcLinked host, and both hosts are also opened with OpenEdit (Part_HostOpenEdit of TestPageControlEditableRoutes.al
//   covers the CER host under OpenEdit). Each read is written
//   host=<host Editable()>;note=<host page-variable control Editable()>;part=<TestPart Editable()>;qty=<Quantity Editable()>/
//   <Quantity Enabled()>;no=<"No." Editable()>.
// Result (BC 27.5, 28.5 and 29.0 alike, observe run 48773936171): under OpenView a field of the part reads Editable() as the
//   host's source table decides, not its page type, its part link or the read position: on a host without a source table
//   (Card, Document, a Card showing a CardPart) Quantity reads Editable() Yes; on a Card with a source table, its part
//   linked or not, Quantity reads No. Read after TP.Lines.First() the answers are the same. Enabled() is Yes, the host's
//   Editable() No, its page-variable control Yes, the TestPart's Editable() No on every OpenView host. Under OpenEdit every
//   read is Yes ("No." No, its own Editable = false). SetValue of Quantity through the part writes and stores 9 under
//   OpenView on both the host that reads Yes and the one that reads No.
// BC versions: 27, 28, 29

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

// A Card with a source table and a linked part (the host shape of datatypes/testfield/editable/TestPageControlEditableRoutes.al Part_HostOpenView;
// its part page and read position differ, see the header).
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
        Observer.Expect('read', 'host=No;note=Yes;part=No;qty=Yes/Yes;no=No');
        Observer.Verify();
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
        Observer.Expect('read', 'host=Yes;note=Yes;part=Yes;qty=Yes/Yes;no=No');
        Observer.Verify();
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
        Observer.Expect('set', 'Yes');
        Observer.Expect('value', '9.00');
        Observer.Expect('stored', '9');
        Observer.Verify();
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
        Observer.Expect('at', 'H1');
        Observer.Expect('read', 'host=No;note=Yes;part=No;qty=No/Yes;no=No');
        Observer.Verify();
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
        Observer.Expect('at', 'H1|L1');
        Observer.Expect('read', 'host=No;note=Yes;part=No;qty=No/Yes;no=No');
        Observer.Verify();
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
        Observer.Expect('read', 'host=No;note=Yes;part=No;qty=Yes/Yes;no=No');
        Observer.Verify();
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
        Observer.Expect('read', 'host=No;note=Yes;part=No;qty=Yes/Yes;no=No');
        Observer.Verify();
    end;

    [Test]
    procedure Sourceless_OpenView_AfterFirst()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Card";
    begin
        Seed();
        TP.OpenView();
        Observer.Observe('first', Format(TP.Lines.First()));
        Observer.Observe('read', Read(TP.Editable(), TP.NoteField.Editable(), TP.Lines.Editable(), TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable()));
        TP.Close();
        Observer.Expect('first', 'Yes');
        Observer.Expect('read', 'host=No;note=Yes;part=No;qty=Yes/Yes;no=No');
        Observer.Verify();
    end;

    [Test]
    procedure SrcLinked_OpenView_AfterFirst()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Card Linked";
    begin
        Seed();
        TP.OpenView();
        Observer.Observe('first', Format(TP.Lines.First()));
        Observer.Observe('at', TP."No.".Value() + '|' + TP.Lines."No.".Value());
        Observer.Observe('read', Read(TP.Editable(), TP.NoteField.Editable(), TP.Lines.Editable(), TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable()));
        TP.Close();
        Observer.Expect('first', 'Yes');
        Observer.Expect('at', 'H1|L1');
        Observer.Expect('read', 'host=No;note=Yes;part=No;qty=No/Yes;no=No');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetQuantityLinked(var TP: TestPage "LT POV Card Linked"; NewValue: Decimal)
    begin
        TP.Lines.Quantity.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryCloseLinked(var TP: TestPage "LT POV Card Linked")
    begin
        TP.Close();
    end;

    [Test]
    procedure SrcLinked_OpenView_SetValueThroughPart()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Card Linked";
        Ok: Boolean;
    begin
        Seed();
        TP.OpenView();
        Ok := TrySetQuantityLinked(TP, 9);
        Observer.Observe('set', Format(Ok));
        if not Ok then
            Observer.ObserveError('set-err');
        Observer.Observe('value', TP.Lines.Quantity.Value());
        if not TryCloseLinked(TP) then
            Observer.ObserveError('close');
        Observer.Observe('stored', Stored());
        Observer.Expect('set', 'Yes');
        Observer.Expect('value', '9.00');
        Observer.Expect('stored', '9');
        Observer.Verify();
    end;

    [Test]
    procedure SrcLinked_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT POV Card Linked";
    begin
        Seed();
        TP.OpenEdit();
        Observer.Observe('at', TP."No.".Value() + '|' + TP.Lines."No.".Value());
        Observer.Observe('read', Read(TP.Editable(), TP.NoteField.Editable(), TP.Lines.Editable(), TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable()));
        TP.Close();
        Observer.Expect('at', 'H1|L1');
        Observer.Expect('read', 'host=Yes;note=Yes;part=Yes;qty=Yes/Yes;no=No');
        Observer.Verify();
    end;
}
