// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 79976 "TLNU XA Base Row" and page 79979 "TLNU XA Caption Card" of
//   AL Language XApp A, which ships no en-US or de-DE file and no unit for them.
// local object: the units each translation file holds or lacks for these objects are what is under test.
// Probe: texts without a unit in the language's translation file. This app ships a de-DE file that holds no unit for any
//   object of this file or of the two XApp A objects. Under GlobalLanguage 1031 the table caption of the foreign-extended
//   base table, a page caption and a control CaptionClass text give their source text. A page extension's own Caption
//   replaces the caption of the page it extends.
// The app's en-US file holds a unit for each text of table 60251 and page 60250 and for value One of enum 60250; the
//   de-DE file holds none.
//   Under 1031 these read the en-US unit.
// Values: measured on a local BC 28 series, minor 5, under GlobalLanguage 1031, with a base app without a translation
//   file and an extending app whose de-DE file holds no unit; not pinned by a CI run on this pull request.

tableextension 60267 "TLNU Base Row Ext" extends "TLNU XA Base Row"
{
    fields
    {
        field(60267; "TLNU Note"; Text[30]) { Caption = 'TLNU note caption'; }
    }
}

pageextension 60319 "TLNU Caption Card Ext" extends "TLNU XA Caption Card"
{
    Caption = 'TLNU caption of the page extension';
}

page 60354 "TLNU Own Card"
{
    PageType = Card;
    SourceTable = "TLNU XA Base Row";
    Caption = 'TLNU own card caption';

    layout
    {
        area(Content)
        {
            field(ClassText; Rec."Entry No.")
            {
                ApplicationArea = All;
                CaptionClass = '3,TLNU class caption';
            }
        }
    }
}

enum 60250 "TLNU Enu Choice"
{
    value(0; One) { Caption = 'TLNU enu value'; }
    value(1; Two) { Caption = 'TLNU enu other'; }
}

table 60251 "TLNU Enu Row"
{
    Caption = 'TLNU enu table';

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Fld; Integer) { Caption = 'TLNU enu field'; }
    }
    keys { key(PK; "No.") { } }
}

page 60250 "TLNU Enu Card"
{
    PageType = Card;
    SourceTable = "TLNU Enu Row";
    Caption = 'TLNU enu page';

    layout
    {
        area(Content)
        {
            field(OwnCaption; Rec."No.")
            {
                ApplicationArea = All;
                Caption = 'TLNU enu control';
            }
            field(SeenCur; SeenCur) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        SeenCur := CurrPage.Caption();
    end;

    var
        SeenCur: Text;
}

codeunit 60360 "TlCaption Without Unit"
{
    Subtype = Test;

    [Test]
    procedure TableCaption_ForeignExtensionOfTableWithoutFile()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TLNU XA Base Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'TLNU XA base row caption');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefCaption_ForeignExtensionOfTableWithoutFile()
    var
        Observer: Codeunit "Probe Observer";
        RR: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        RR.Open(Database::"TLNU XA Base Row");
        Observer.Observe('recref_caption', RR.Caption());
        RR.Close();
        GlobalLanguage(Saved);
        Observer.Expect('recref_caption', 'TLNU XA base row caption');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLNU Own Card";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Card.OpenView();
        Observer.Observe('page_caption', Card.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('page_caption', 'TLNU own card caption');
        Observer.Verify();
    end;

    [Test]
    procedure ControlCaptionClass_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLNU Own Card";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Card.OpenView();
        Observer.Observe('control_caption', Card.ClassText.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('control_caption', 'TLNU class caption');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_OwnCaptionOfForeignPageExtension()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLNU XA Caption Card";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Card.OpenView();
        Observer.Observe('page_caption', Card.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('page_caption', 'TLNU caption of the page extension');
        Observer.Verify();
    end;

    [Test]
    procedure TableCaption_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TLNU Enu Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('table_caption', R.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('table_caption', 'TLNU enu table US');
        Observer.Verify();
    end;

    [Test]
    procedure FieldCaption_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TLNU Enu Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('field_caption', R.FieldCaption(Fld));
        GlobalLanguage(Saved);
        Observer.Expect('field_caption', 'TLNU enu field US');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLNU Enu Card";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Card.OpenView();
        Observer.Observe('page_caption', Card.Caption());
        GlobalLanguage(Saved);
        Observer.Expect('page_caption', 'TLNU enu page US');
        Observer.Verify();
    end;

    [Test]
    procedure ControlCaption_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLNU Enu Card";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Card.OpenView();
        Observer.Observe('control_caption', Card.OwnCaption.Caption());
        GlobalLanguage(Saved);
        Observer.Expect('control_caption', 'TLNU enu control US');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLNU Enu Choice";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Choice := Choice::One;
        Observer.Observe('enum_format', Format(Choice));
        GlobalLanguage(Saved);
        Observer.Expect('enum_format', 'TLNU enu value US');
        Observer.Verify();
    end;

    [Test]
    procedure RecordIdFormat_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "TLNU Enu Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        R."No." := 1;
        Observer.Observe('record_id', Format(R.RecordId(), 0, 1));
        GlobalLanguage(Saved);
        Observer.Expect('record_id', 'TLNU enu table US: 1');
        Observer.Verify();
    end;
}
