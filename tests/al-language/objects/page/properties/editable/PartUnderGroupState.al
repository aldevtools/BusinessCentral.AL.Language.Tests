// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 79830 and 79831, pages 79830 to 79834, codeunit 79835
// local object: the hosts' groups around their part controls and the properties of those groups are what the tests measure.
// Probe (out of slice of al-runner issue 10709, seen in corpus objects/page/properties/editable/PartEditableMatrix.al GrpEdOff_Action and
//   GrpEnOff_Action): what a group's Editable and Enabled on the host say about the part controls inside it: TestField.Editable()
//   and Enabled() of a field of the part, TestAction.Enabled() of an action of the part, TestPart.Editable() and Enabled().
//   Hosts: a Card with a source table and ListParts linked by SubPageLink = Head = field("No."), a Card without a source
//   table with unlinked ListParts, a Document with a source table and linked CardParts. Groups: Editable = false,
//   Enabled = false (every host); on the Card also Editable = Flag, Enabled = Flag (a page variable the OnValidate of a host
//   field sets), a group without the property inside a group with Editable = false, and a group with Editable = false
//   around a part control that says Enabled = Flag. Each read writes one row per phase: per part control its name and one
//   letter per value (Y or N): <Quantity Editable()><Quantity Enabled()><"No." Editable()><"No." Enabled()><Mark Enabled()>
//   <TestPart Editable()><TestPart Enabled()>. "No." says Editable = false itself; Mark is an action of the part page without
//   properties.
// Result (BC 27.5, 28.5 and 29.0 the same, observe run 48808943086): a group's Editable decides Editable() of every field of a
//   part control inside it, also through a group without the property: false reads No, true leaves the field's own answer;
//   its Enabled decides Enabled() the same way. An expression is evaluated at the read. Neither property changes the other
//   read, nor Enabled() of the part's action (Mark reads Yes everywhere). TestPart.Editable() does not follow the group;
//   TestPart.Enabled() follows its Enabled. A part control's own Enabled inside a group with Editable = false decides
//   Enabled(), the group Editable(). The same on the Card without a source table and on the Document with CardParts.
//   Opened with OpenView, every part field reads Editable() No and TestPart.Editable() No.
// BC versions: 27, 28, 29

table 79830 "LT PGS Line"
{
    Caption = 'LT PGS Line';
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

table 79831 "LT PGS Head"
{
    Caption = 'LT PGS Head';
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

page 79830 "LT PGS Lines"
{
    ApplicationArea = All;
    Caption = 'LT PGS Lines';
    PageType = ListPart;
    SourceTable = "LT PGS Line";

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

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;
                Caption = 'Mark';

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 79831 "LT PGS Line Card"
{
    ApplicationArea = All;
    Caption = 'LT PGS Line Card';
    PageType = CardPart;
    SourceTable = "LT PGS Line";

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

    actions
    {
        area(Processing)
        {
            action(Mark)
            {
                ApplicationArea = All;
                Caption = 'Mark';

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

page 79832 "LT PGS Card"
{
    ApplicationArea = All;
    Caption = 'LT PGS Card';
    PageType = Card;
    SourceTable = "LT PGS Head";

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
                field(SwitchField; Switch)
                {
                    ApplicationArea = All;
                    Caption = 'Switch';

                    trigger OnValidate()
                    begin
                        Flag := Switch;
                    end;
                }
            }
            part(Plain; "LT PGS Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            group(EdOff)
            {
                Editable = false;
                part(EdOffPart; "LT PGS Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(EnOff)
            {
                Enabled = false;
                part(EnOffPart; "LT PGS Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(EdVar)
            {
                Editable = Flag;
                part(EdVarPart; "LT PGS Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(EnVar)
            {
                Enabled = Flag;
                part(EnVarPart; "LT PGS Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(Outer)
            {
                Editable = false;
                group(Inner)
                {
                    part(NestedPart; "LT PGS Lines")
                    {
                        ApplicationArea = All;
                        SubPageLink = Head = field("No.");
                    }
                }
            }
            group(EdOffEn)
            {
                Editable = false;
                part(EdOffEnPart; "LT PGS Lines")
                {
                    ApplicationArea = All;
                    Enabled = Flag;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }

    var
        Switch: Boolean;
        Flag: Boolean;
}

page 79833 "LT PGS Card NoSrc"
{
    ApplicationArea = All;
    Caption = 'LT PGS Card NoSrc';
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Plain; "LT PGS Lines")
            {
                ApplicationArea = All;
            }
            group(EdOff)
            {
                Editable = false;
                part(EdOffPart; "LT PGS Lines")
                {
                    ApplicationArea = All;
                }
            }
            group(EnOff)
            {
                Enabled = false;
                part(EnOffPart; "LT PGS Lines")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

page 79834 "LT PGS Doc"
{
    ApplicationArea = All;
    Caption = 'LT PGS Doc';
    PageType = Document;
    SourceTable = "LT PGS Head";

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
            }
            part(Plain; "LT PGS Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            group(EdOff)
            {
                Editable = false;
                part(EdOffPart; "LT PGS Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
            group(EnOff)
            {
                Enabled = false;
                part(EnOffPart; "LT PGS Line Card")
                {
                    ApplicationArea = All;
                    SubPageLink = Head = field("No.");
                }
            }
        }
    }
}

codeunit 79835 "LT PGS Group Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Line: Record "LT PGS Line";
        Head: Record "LT PGS Head";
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

    local procedure L(Value: Boolean): Text
    begin
        exit(CopyStr(Format(Value), 1, 1));
    end;

    local procedure ReadCard(var TP: TestPage "LT PGS Card"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable()) + L(TP.Plain.Enabled());
        Row += ' EdOffPart ' + L(TP.EdOffPart.Quantity.Editable()) + L(TP.EdOffPart.Quantity.Enabled()) + L(TP.EdOffPart."No.".Editable()) + L(TP.EdOffPart."No.".Enabled()) + L(TP.EdOffPart.Mark.Enabled()) + L(TP.EdOffPart.Editable()) + L(TP.EdOffPart.Enabled());
        Row += ' EnOffPart ' + L(TP.EnOffPart.Quantity.Editable()) + L(TP.EnOffPart.Quantity.Enabled()) + L(TP.EnOffPart."No.".Editable()) + L(TP.EnOffPart."No.".Enabled()) + L(TP.EnOffPart.Mark.Enabled()) + L(TP.EnOffPart.Editable()) + L(TP.EnOffPart.Enabled());
        Row += ' EdVarPart ' + L(TP.EdVarPart.Quantity.Editable()) + L(TP.EdVarPart.Quantity.Enabled()) + L(TP.EdVarPart."No.".Editable()) + L(TP.EdVarPart."No.".Enabled()) + L(TP.EdVarPart.Mark.Enabled()) + L(TP.EdVarPart.Editable()) + L(TP.EdVarPart.Enabled());
        Row += ' EnVarPart ' + L(TP.EnVarPart.Quantity.Editable()) + L(TP.EnVarPart.Quantity.Enabled()) + L(TP.EnVarPart."No.".Editable()) + L(TP.EnVarPart."No.".Enabled()) + L(TP.EnVarPart.Mark.Enabled()) + L(TP.EnVarPart.Editable()) + L(TP.EnVarPart.Enabled());
        Row += ' NestedPart ' + L(TP.NestedPart.Quantity.Editable()) + L(TP.NestedPart.Quantity.Enabled()) + L(TP.NestedPart."No.".Editable()) + L(TP.NestedPart."No.".Enabled()) + L(TP.NestedPart.Mark.Enabled()) + L(TP.NestedPart.Editable()) + L(TP.NestedPart.Enabled());
        Row += ' EdOffEnPart ' + L(TP.EdOffEnPart.Quantity.Editable()) + L(TP.EdOffEnPart.Quantity.Enabled()) + L(TP.EdOffEnPart."No.".Editable()) + L(TP.EdOffEnPart."No.".Enabled()) + L(TP.EdOffEnPart.Mark.Enabled()) + L(TP.EdOffEnPart.Editable()) + L(TP.EdOffEnPart.Enabled());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadNoSrc(var TP: TestPage "LT PGS Card NoSrc"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable()) + L(TP.Plain.Enabled());
        Row += ' EdOffPart ' + L(TP.EdOffPart.Quantity.Editable()) + L(TP.EdOffPart.Quantity.Enabled()) + L(TP.EdOffPart."No.".Editable()) + L(TP.EdOffPart."No.".Enabled()) + L(TP.EdOffPart.Mark.Enabled()) + L(TP.EdOffPart.Editable()) + L(TP.EdOffPart.Enabled());
        Row += ' EnOffPart ' + L(TP.EnOffPart.Quantity.Editable()) + L(TP.EnOffPart.Quantity.Enabled()) + L(TP.EnOffPart."No.".Editable()) + L(TP.EnOffPart."No.".Enabled()) + L(TP.EnOffPart.Mark.Enabled()) + L(TP.EnOffPart.Editable()) + L(TP.EnOffPart.Enabled());
        Observer.Observe(Phase, Row);
    end;

    local procedure ReadDoc(var TP: TestPage "LT PGS Doc"; Phase: Text)
    var
        Row: Text;
    begin
        Row := 'Plain ' + L(TP.Plain.Quantity.Editable()) + L(TP.Plain.Quantity.Enabled()) + L(TP.Plain."No.".Editable()) + L(TP.Plain."No.".Enabled()) + L(TP.Plain.Mark.Enabled()) + L(TP.Plain.Editable()) + L(TP.Plain.Enabled());
        Row += ' EdOffPart ' + L(TP.EdOffPart.Quantity.Editable()) + L(TP.EdOffPart.Quantity.Enabled()) + L(TP.EdOffPart."No.".Editable()) + L(TP.EdOffPart."No.".Enabled()) + L(TP.EdOffPart.Mark.Enabled()) + L(TP.EdOffPart.Editable()) + L(TP.EdOffPart.Enabled());
        Row += ' EnOffPart ' + L(TP.EnOffPart.Quantity.Editable()) + L(TP.EnOffPart.Quantity.Enabled()) + L(TP.EnOffPart."No.".Editable()) + L(TP.EnOffPart."No.".Enabled()) + L(TP.EnOffPart.Mark.Enabled()) + L(TP.EnOffPart.Editable()) + L(TP.EnOffPart.Enabled());
        Observer.Observe(Phase, Row);
    end;

    [Test]
    procedure Card_Edit()
    var
        TP: TestPage "LT PGS Card";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadCard(TP, '1');
        TP.SwitchField.SetValue(true);
        ReadCard(TP, '2');
        TP.Close();
        Observer.Expect('1', 'Plain YYNYYYY EdOffPart NYNYYYY EnOffPart YNNNYYN EdVarPart NYNYYYY EnVarPart YNNNYYN ' +
            'NestedPart NYNYYYY EdOffEnPart NNNNYYN');
        Observer.Expect('2', 'Plain YYNYYYY EdOffPart NYNYYYY EnOffPart YNNNYYN EdVarPart YYNYYYY EnVarPart YYNYYYY ' +
            'NestedPart NYNYYYY EdOffEnPart NYNYYYY');
        Observer.Verify();
    end;

    [Test]
    procedure Card_View()
    var
        TP: TestPage "LT PGS Card";
    begin
        Seed();
        TP.OpenView();
        TP.GoToKey('H1');
        ReadCard(TP, '1');
        TP.Close();
        Observer.Expect('1', 'Plain NYNYYNY EdOffPart NYNYYNY EnOffPart NNNNYNN EdVarPart NYNYYNY EnVarPart NNNNYNN ' +
            'NestedPart NYNYYNY EdOffEnPart NNNNYNN');
        Observer.Verify();
    end;

    [Test]
    procedure NoSrc_Edit()
    var
        TP: TestPage "LT PGS Card NoSrc";
    begin
        Seed();
        TP.OpenEdit();
        ReadNoSrc(TP, '1');
        TP.Close();
        Observer.Expect('1', 'Plain YYNYYYY EdOffPart NYNYYYY EnOffPart YNNNYYN');
        Observer.Verify();
    end;

    [Test]
    procedure Doc_Edit()
    var
        TP: TestPage "LT PGS Doc";
    begin
        Seed();
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadDoc(TP, '1');
        TP.Close();
        Observer.Expect('1', 'Plain YYNYYYY EdOffPart NYNYYYY EnOffPart YNNNYYN');
        Observer.Verify();
    end;
}
