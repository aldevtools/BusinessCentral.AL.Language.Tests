// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-editable-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 80085 and 80086, pages 80085 to 80088, codeunit 80089 (the tests)
// local object: the part page type (CardPart or ListPart), the host's source table and link, and which rows the part
//   shows are what the tests measure.
// Probe (found by corpus objects/page/properties/editable/PartEditableFlips.al, al-runner issue 10709): TestField.Editable() and Enabled() of a
//   field of a part that shows no row, a CardPart beside a ListPart, no Editable or Enabled on the part controls:
//     a Card with a source table whose parts are linked by SubPageLink = Head = field("No."), on a row with lines, on a row
//       without lines, and back (CardLnk_Moves); the same host on no row (CardLnk_HostOnNoRow);
//     a Card without a source table whose parts show a table with rows and without (NoSrc_Rows, NoSrc_Empty);
//   each opened with OpenEdit. Each read writes one row per phase: per part its name and one letter per value (Y or N):
//   <Quantity Editable()><Quantity Enabled()><"No." Editable()><TestPart Editable()>. "No." says Editable = false itself.
// Result (BC 27.5, 28.5 and 29.0 the same): a CardPart that shows no row reads Editable() No for its fields, on a linked
//   host on a row without lines, on a host on no row and on a host without a source table over an empty table. Its
//   Enabled() stays Yes, and TestPart.Editable() Yes. A ListPart that shows no row reads Editable() Yes. Once the CardPart
//   shows a row again (the host moves back to a row with lines), its fields read Editable() Yes. No read raised.
// BC versions: 27, 28, 29

table 80085 "LT PCN Line"
{
    Caption = 'LT PCN Line';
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

table 80086 "LT PCN Head"
{
    Caption = 'LT PCN Head';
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

page 80085 "LT PCN Line Card"
{
    ApplicationArea = All;
    Caption = 'LT PCN Line Card';
    PageType = CardPart;
    SourceTable = "LT PCN Line";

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

page 80086 "LT PCN Lines"
{
    ApplicationArea = All;
    Caption = 'LT PCN Lines';
    PageType = ListPart;
    SourceTable = "LT PCN Line";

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

page 80087 "LT PCN Card Lnk"
{
    ApplicationArea = All;
    Caption = 'LT PCN Card Lnk';
    PageType = Card;
    SourceTable = "LT PCN Head";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.")
            {
                ApplicationArea = All;
            }
            part(CP; "LT PCN Line Card")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
            part(LP; "LT PCN Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }
}

page 80088 "LT PCN Card NoSrc"
{
    ApplicationArea = All;
    Caption = 'LT PCN Card NoSrc';
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(CP; "LT PCN Line Card")
            {
                ApplicationArea = All;
            }
            part(LP; "LT PCN Lines")
            {
                ApplicationArea = All;
            }
        }
    }
}

codeunit 80089 "LT PCN CardPart No Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Seed(WithLine: Boolean)
    var
        Line: Record "LT PCN Line";
        Head: Record "LT PCN Head";
    begin
        Line.DeleteAll();
        Head.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Head."No." := 'H3';
        Head.Insert();
        if WithLine then begin
            Line."No." := 'L1';
            Line.Quantity := 8;
            Line.Head := 'H1';
            Line.Insert();
        end;
    end;

    local procedure L(Value: Boolean): Text
    begin
        exit(CopyStr(Format(Value), 1, 1));
    end;

    local procedure ReadLnk(var TP: TestPage "LT PCN Card Lnk"; Phase: Text)
    begin
        Observer.Observe(Phase, 'CP ' + L(TP.CP.Quantity.Editable()) + L(TP.CP.Quantity.Enabled()) + L(TP.CP."No.".Editable()) +
            L(TP.CP.Editable()) + ' LP ' + L(TP.LP.Quantity.Editable()) + L(TP.LP.Quantity.Enabled()) +
            L(TP.LP."No.".Editable()) + L(TP.LP.Editable()));
    end;

    local procedure ReadNoSrc(var TP: TestPage "LT PCN Card NoSrc"; Phase: Text)
    begin
        Observer.Observe(Phase, 'CP ' + L(TP.CP.Quantity.Editable()) + L(TP.CP.Quantity.Enabled()) + L(TP.CP."No.".Editable()) +
            L(TP.CP.Editable()) + ' LP ' + L(TP.LP.Quantity.Editable()) + L(TP.LP.Quantity.Enabled()) +
            L(TP.LP."No.".Editable()) + L(TP.LP.Editable()));
    end;

    [Test]
    procedure CardLnk_Moves()
    var
        TP: TestPage "LT PCN Card Lnk";
    begin
        Seed(true);
        TP.OpenEdit();
        TP.GoToKey('H1');
        ReadLnk(TP, 'rows');
        TP.GoToKey('H3');
        ReadLnk(TP, 'none');
        TP.GoToKey('H1');
        ReadLnk(TP, 'back');
        TP.Close();
        Observer.Expect('rows', 'CP YYNY LP YYNY');
        Observer.Expect('none', 'CP NYNY LP YYNY');
        Observer.Expect('back', 'CP YYNY LP YYNY');
        Observer.Verify();
    end;

    [Test]
    procedure CardLnk_HostOnNoRow()
    var
        Head: Record "LT PCN Head";
        TP: TestPage "LT PCN Card Lnk";
    begin
        Seed(true);
        Head.DeleteAll();
        TP.OpenEdit();
        ReadLnk(TP, 'host');
        TP.Close();
        Observer.Expect('host', 'CP NYNY LP YYNY');
        Observer.Verify();
    end;

    [Test]
    procedure NoSrc_Rows()
    var
        TP: TestPage "LT PCN Card NoSrc";
    begin
        Seed(true);
        TP.OpenEdit();
        ReadNoSrc(TP, 'rows');
        TP.Close();
        Observer.Expect('rows', 'CP YYNY LP YYNY');
        Observer.Verify();
    end;

    [Test]
    procedure NoSrc_Empty()
    var
        TP: TestPage "LT PCN Card NoSrc";
    begin
        Seed(false);
        TP.OpenEdit();
        ReadNoSrc(TP, 'empty');
        TP.Close();
        Observer.Expect('empty', 'CP NYNY LP YYNY');
        Observer.Verify();
    end;
}
