// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 67251 and 67252, pages 67251 to 67268, test codeunit 67251
// local object: the part control's Editable and Enabled property, the expression it holds and what sets the page variable it
//   reads are what the tests measure.
// Probe (al-runner issue 10709): a Card without a source table shows a ListPart in a part control that says
//   Editable = Reason <> '', with Reason a page variable the test types into a field of the Card. The tests read Editable() and
//   Enabled() of two fields of the part (Quantity, which has no property, and "No.", which says Editable = false) while the
//   expression is false, once it is true, and once it is false again. pages/parts/BePartEditableExpr.al measured a bare Boolean
//   variable set in the host's OnAfterGetRecord on a Card with a source table and a linked part. This file measures the
//   reporter's shape and its neighbors, each host differing from the reporter's Card ("LT PEX Card") in one fact:
//     the expression: a bare Boolean variable (Flag), `not Locked`, a field of the host's Rec (Rec.Reason <> '');
//     the property: Enabled = Reason <> '', both Editable and Enabled = Reason <> '', the literals Enabled = false and
//       Editable = false, no property;
//     what sets the variable: the field's OnValidate (into another variable), an action, OnOpenPage;
//     the host: a Card with a source table (a page variable Why as before), the same with a SubPageLink, a Document;
//     the part: a CardPart instead of a ListPart;
//     the open: OpenView (with the plain part control as its control).
//   SetValue through the part while the expression is false and while it is true. Each read is written
//   <Quantity Editable>/<Quantity Enabled>/<"No." Editable>/<"No." Enabled>.
// Result (BC 27.5, 28.5 and 29.0 alike, observe run 48756239575): on every host, the part control's Editable decides Editable() of
//   a field of the part as the expression stands at the read: false reads No, true leaves the field's own answer (Quantity Yes,
//   "No." No), also when the expression turns false again; its Enabled (an expression, or the literal Enabled = false) decides
//   Enabled() the same way. Neither changes the other read: Enabled() is Yes behind a false Editable, Editable() is the field's
//   own behind a false Enabled. The expression form, what sets the variable, the source table, the SubPageLink, Card or
//   Document, ListPart or CardPart change nothing. OpenView: Quantity reads No behind a false expression and Yes behind a true
//   one, as without the property (Plain_OpenView, run 48762100737). SetValue through the part writes and stores the value
//   while the expression is false and while it is true. The literal Editable = false reads Editable() No and Enabled() Yes
//   (EditableLiteral_Sequence, run 48762100737).
// BC versions: 27-29

table 67251 "LT PEX Line"
{
    Caption = 'LT PEX Line';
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

table 67252 "LT PEX Head"
{
    Caption = 'LT PEX Head';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10])
        {
            Caption = 'No.';
        }
        field(2; Reason; Text[100])
        {
            Caption = 'Reason';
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

// The reporter's ListPart.
page 67251 "LT PEX Lines"
{
    ApplicationArea = All;
    Caption = 'LT PEX Lines';
    DeleteAllowed = false;
    InsertAllowed = false;
    PageType = ListPart;
    SourceTable = "LT PEX Line";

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

// The same fields on a CardPart.
page 67252 "LT PEX Line Card"
{
    ApplicationArea = All;
    Caption = 'LT PEX Line Card';
    DeleteAllowed = false;
    InsertAllowed = false;
    PageType = CardPart;
    SourceTable = "LT PEX Line";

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

// The reporter's Card: no source table, Editable = Reason <> ''.
page 67253 "LT PEX Card"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
        }
    }

    var
        Reason: Text[100];
}

// The expression is a bare Boolean variable the test types.
page 67254 "LT PEX Card Flag"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Flag';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(FlagField; Flag)
                {
                    ApplicationArea = All;
                    Caption = 'Flag';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
            }
        }
    }

    var
        Flag: Boolean;
}

// The expression is `not Locked`, a Boolean variable the test types (true at the open).
page 67255 "LT PEX Card Not"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Not';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(LockedField; Locked)
                {
                    ApplicationArea = All;
                    Caption = 'Locked';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = not Locked;
            }
        }
    }

    var
        Locked: Boolean;
}

// Enabled = Reason <> '' instead of Editable.
page 67256 "LT PEX Card Enabled"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Enabled';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Enabled = Reason <> '';
            }
        }
    }

    var
        Reason: Text[100];
}

// Editable and Enabled both say Reason <> ''.
page 67257 "LT PEX Card Both"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Both';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
                Enabled = Reason <> '';
            }
        }
    }

    var
        Reason: Text[100];
}

// The field's OnValidate sets the variable the part control reads.
page 67258 "LT PEX Card Validate"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Validate';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';

                    trigger OnValidate()
                    begin
                        LinesEditable := Reason <> '';
                    end;
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = LinesEditable;
            }
        }
    }

    var
        Reason: Text[100];
        LinesEditable: Boolean;
}

// Two actions set and clear the variable.
page 67259 "LT PEX Card Action"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Action';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SetReason)
            {
                ApplicationArea = All;
                Caption = 'Set Reason';

                trigger OnAction()
                begin
                    Reason := 'Winter break';
                end;
            }
            action(ClearReason)
            {
                ApplicationArea = All;
                Caption = 'Clear Reason';

                trigger OnAction()
                begin
                    Reason := '';
                end;
            }
        }
    }

    var
        Reason: Text[100];
}

// OnOpenPage sets the variable (true at the open).
page 67260 "LT PEX Card OnOpen"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card OnOpen';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
        }
    }

    trigger OnOpenPage()
    begin
        Reason := 'Winter break';
    end;

    var
        Reason: Text[100];
}

// A Card with a source table; the expression reads a page variable as before (named Why, as the table has a field Reason).
page 67261 "LT PEX Card Src"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Src';
    PageType = Card;
    SourceTable = "LT PEX Head";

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
                field(ReasonField; Why)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = Why <> '';
            }
        }
    }

    var
        Why: Text[100];
}

// A Card with a source table; the expression reads a field of its Rec.
page 67262 "LT PEX Card Rec Expr"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Rec Expr';
    PageType = Card;
    SourceTable = "LT PEX Head";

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
                field(ReasonField; Rec.Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = Rec.Reason <> '';
            }
        }
    }
}

// LT PEX Card Src with a SubPageLink on the part.
page 67263 "LT PEX Card Linked"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Linked';
    PageType = Card;
    SourceTable = "LT PEX Head";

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
                field(ReasonField; Why)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
                Editable = Why <> '';
            }
        }
    }

    var
        Why: Text[100];
}

// The literal Enabled = false.
page 67264 "LT PEX Card En Lit"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card En Lit';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Enabled = false;
            }
        }
    }

    var
        Reason: Text[100];
}

// No Editable or Enabled on the part control.
page 67265 "LT PEX Card Plain"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Plain';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Reason: Text[100];
}

// The reporter's Card as a Document.
page 67266 "LT PEX Doc"
{
    ApplicationArea = All;
    Caption = 'LT PEX Doc';
    PageType = Document;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
        }
    }

    var
        Reason: Text[100];
}

// The reporter's Card with the CardPart.
page 67267 "LT PEX Card CardPart"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card CardPart';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Line Card")
            {
                ApplicationArea = All;
                Editable = Reason <> '';
            }
        }
    }

    var
        Reason: Text[100];
}

// The literal Editable = false (added after the observe round: Enabled() behind it on the reporter's Card).
page 67268 "LT PEX Card Ed Lit"
{
    ApplicationArea = All;
    Caption = 'LT PEX Card Ed Lit';
    PageType = Card;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ReasonField; Reason)
                {
                    ApplicationArea = All;
                    Caption = 'Reason';
                }
            }
            part(Lines; "LT PEX Lines")
            {
                ApplicationArea = All;
                Editable = false;
            }
        }
    }

    var
        Reason: Text[100];
}

codeunit 67251 "LT PEX Part Editable Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Line: Record "LT PEX Line";
        Head: Record "LT PEX Head";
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

    // One read: <Quantity Editable>/<Quantity Enabled>/<"No." Editable>/<"No." Enabled>.
    local procedure Note(var Observer: Codeunit "Probe Observer"; Tag: Text; QtyEditable: Boolean; QtyEnabled: Boolean; NoEditable: Boolean; NoEnabled: Boolean)
    begin
        Observer.Observe(Tag, Format(QtyEditable) + '/' + Format(QtyEnabled) + '/' + Format(NoEditable) + '/' + Format(NoEnabled));
    end;

    local procedure Stored(): Text
    var
        Line: Record "LT PEX Line";
    begin
        Line.Get('L1');
        exit(Format(Line.Quantity));
    end;

    // The reporter's three tests, each read observed.
    [Test]
    procedure Repro_ReadWhileFalse()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Repro_ReadOnceTrue()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card";
    begin
        Seed();
        TP.OpenEdit();
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Repro_ReadOnceCleared()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card";
    begin
        Seed();
        TP.OpenEdit();
        TP.ReasonField.SetValue('Winter break');
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    // The reporter's Card, read after each step.
    [Test]
    procedure Card_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card";
    begin
        Seed();
        TP.OpenView();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetQuantity(var TP: TestPage "LT PEX Card"; NewValue: Decimal)
    begin
        TP.Lines.Quantity.SetValue(NewValue);
    end;

    [TryFunction]
    local procedure TryClose(var TP: TestPage "LT PEX Card")
    begin
        TP.Close();
    end;

    local procedure SetThroughPart(var Observer: Codeunit "Probe Observer"; NewReason: Text)
    var
        TP: TestPage "LT PEX Card";
        Ok: Boolean;
    begin
        Seed();
        TP.OpenEdit();
        if NewReason <> '' then
            TP.ReasonField.SetValue(NewReason);
        Ok := TrySetQuantity(TP, 9);
        Observer.Observe('set', Format(Ok));
        if not Ok then
            Observer.ObserveError('set-err');
        Observer.Observe('value', TP.Lines.Quantity.Value());
        if not TryClose(TP) then
            Observer.ObserveError('close');
        Observer.Observe('stored', Stored());
    end;

    [Test]
    procedure Card_SetValueThroughPartWhileFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SetThroughPart(Observer, '');
        Observer.Expect('set', 'Yes');
        Observer.Expect('value', '9.00');
        Observer.Expect('stored', '9');
        Observer.Verify();
    end;

    [Test]
    procedure Card_SetValueThroughPartWhileTrue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SetThroughPart(Observer, 'Winter break');
        Observer.Expect('set', 'Yes');
        Observer.Expect('value', '9.00');
        Observer.Expect('stored', '9');
        Observer.Verify();
    end;

    [Test]
    procedure Flag_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Flag";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.FlagField.SetValue(true);
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.FlagField.SetValue(false);
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Not_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Not";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.LockedField.SetValue(true);
        Note(Observer, 'locked', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.LockedField.SetValue(false);
        Note(Observer, 'unlocked', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'Yes/Yes/No/Yes');
        Observer.Expect('locked', 'No/Yes/No/Yes');
        Observer.Expect('unlocked', 'Yes/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Enabled_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Enabled";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'Yes/No/No/No');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'Yes/No/No/No');
        Observer.Verify();
    end;

    [Test]
    procedure Both_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Both";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'No/No/No/No');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/No/No/No');
        Observer.Verify();
    end;

    [Test]
    procedure Validate_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Validate";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Action_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Action";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.SetReason.Invoke();
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ClearReason.Invoke();
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpen_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card OnOpen";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OnOpen_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card OnOpen";
    begin
        Seed();
        TP.OpenView();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'Yes/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Src_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Src";
    begin
        Seed();
        TP.OpenEdit();
        Observer.Observe('at', TP."No.".Value());
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('at', 'H1');
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RecExpr_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Rec Expr";
    begin
        Seed();
        TP.OpenEdit();
        Observer.Observe('at', TP."No.".Value());
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('at', 'H1');
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Linked_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Linked";
    begin
        Seed();
        TP.OpenEdit();
        Observer.Observe('at', TP."No.".Value() + '|' + TP.Lines."No.".Value());
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('at', 'H1|L1');
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure EnabledLiteral_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card En Lit";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'Yes/No/No/No');
        Observer.Expect('set', 'Yes/No/No/No');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Plain";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'Yes/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'Yes/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Doc";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure CardPart_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card CardPart";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('');
        Note(Observer, 'cleared', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Expect('set', 'Yes/Yes/No/Yes');
        Observer.Expect('cleared', 'No/Yes/No/Yes');
        Observer.Verify();
    end;

    // Added after the observe round: the control of OnOpen_OpenView (a part control without the property, OpenView).
    [Test]
    procedure Plain_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Plain";
    begin
        Seed();
        TP.OpenView();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'Yes/Yes/No/Yes');
        Observer.Verify();
    end;

    // Added after the observe round: the literal Editable = false on the reporter's Card, read with Editable() and Enabled().
    [Test]
    procedure EditableLiteral_Sequence()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "LT PEX Card Ed Lit";
    begin
        Seed();
        TP.OpenEdit();
        Note(Observer, 'open', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.ReasonField.SetValue('Winter break');
        Note(Observer, 'set', TP.Lines.Quantity.Editable(), TP.Lines.Quantity.Enabled(), TP.Lines."No.".Editable(), TP.Lines."No.".Enabled());
        TP.Close();
        Observer.Expect('open', 'No/Yes/No/Yes');
        Observer.Expect('set', 'No/Yes/No/Yes');
        Observer.Verify();
    end;
}
