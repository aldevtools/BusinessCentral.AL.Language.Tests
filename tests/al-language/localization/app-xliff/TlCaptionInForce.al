// Scope: in-scope
// Which text each reader of a caption gives under GlobalLanguage 1031, by the units the app's own translation files hold:
//   both a de-DE and an en-US unit, de-DE only, en-US only, or none. Readers: page caption (TestPage, CurrPage, closed
//   page variable), Format(RecordId, 0, 1), enum Format and Evaluate, the FieldRef enum captions, and values an enum
//   extension adds (in the enum's own app, and to an enum of AL Language XApp C).
// Uses the en-US only fixtures "TLNU Enu Choice" and "TLNU Enu Card" of TlCaptionWithoutUnit.al, and enum 54140 of
//   AL Language XApp C.
// local object: the units each translation file holds or lacks for these objects are what is under test.
// Values: measured on a local BC 28 series, minor 5; not pinned by a CI run on this pull request.

enum 60251 "TLCF B Choice"
{
    value(0; Ma) { Caption = 'TLCF B one'; }
    value(1; Mb) { Caption = 'TLCF B two'; }
}

enum 60252 "TLCF D Choice"
{
    value(0; Ma) { Caption = 'TLCF D one'; }
    value(1; Mb) { Caption = 'TLCF D two'; }
}

enum 60253 "TLCF N Choice"
{
    value(0; Ma) { Caption = 'TLCF N one'; }
    value(1; Mb) { Caption = 'TLCF N two'; }
}

enum 60254 "TLCF Own Choice"
{
    Extensible = true;
    value(0; Ma) { Caption = 'TLCF own base'; }
}

enumextension 60250 "TLCF Own Ext" extends "TLCF Own Choice"
{
    value(60; Mx) { Caption = 'TLCF own plain'; }
    value(61; My) { Caption = 'TLCF own both'; }
    value(62; Mz) { Caption = 'TLCF own enus'; }
}

enumextension 60251 "TLCF XC Ext" extends "TLCF XC Choice"
{
    value(70; Mx) { Caption = 'TLCF xc plain'; }
    value(71; My) { Caption = 'TLCF xc both'; }
    value(72; Mz) { Caption = 'TLCF xc enus'; }
}

table 60252 "TLCF Both Row"
{
    Caption = 'TLCF both table';

    fields
    {
        field(1; "No."; Integer) { }
        field(2; ChoiceB; Enum "TLCF B Choice") { }
        field(3; ChoiceD; Enum "TLCF D Choice") { }
        field(4; ChoiceE; Enum "TLNU Enu Choice") { }
        field(5; ChoiceN; Enum "TLCF N Choice") { }
    }
    keys { key(PK; "No.") { } }
}

table 60253 "TLCF DeDe Row"
{
    Caption = 'TLCF dede table';

    fields
    {
        field(1; "No."; Integer) { }
    }
    keys { key(PK; "No.") { } }
}

page 60252 "TLCF Both Card"
{
    PageType = Card;
    SourceTable = "TLCF Both Row";
    Caption = 'TLCF both page';

    layout
    {
        area(Content)
        {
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

codeunit 60362 "TlCaption In Force"
{
    Subtype = Test;

    [Test]
    procedure PageCaption_BothUnits_TestPage()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TLCF Both Row";
        Card: TestPage "TLCF Both Card";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Row.DeleteAll();
        Row."No." := 1;
        Row.Insert();
        Card.OpenView();
        Observer.Observe('page_caption', Card.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('page_caption', 'TLCF both page DE - 1');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_BothUnits_TestPageOfEmptyTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TLCF Both Row";
        Card: TestPage "TLCF Both Card";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Row.DeleteAll();
        Card.OpenView();
        Observer.Observe('page_caption', Card.Caption());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('page_caption', 'TLCF both page DE');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_BothUnits_CurrPage()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TLCF Both Row";
        Card: TestPage "TLCF Both Card";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Row.DeleteAll();
        Row."No." := 1;
        Row.Insert();
        Card.OpenView();
        Observer.Observe('currpage_caption', Card.SeenCur.Value());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('currpage_caption', 'TLCF both page DE');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_BothUnits_ClosedPageVariable()
    var
        Observer: Codeunit "Probe Observer";
        Card: Page "TLCF Both Card";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('page_caption', Card.Caption());
        GlobalLanguage(Saved);
        Observer.Expect('page_caption', 'TLCF both page DE');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_EnUsUnitOnly_CurrPage()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "TLNU Enu Card";
        Row: Record "TLNU Enu Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Row.DeleteAll();
        Row."No." := 1;
        Row.Insert();
        Card.OpenView();
        Observer.Observe('currpage_caption', Card.SeenCur.Value());
        Card.Close();
        GlobalLanguage(Saved);
        Observer.Expect('currpage_caption', 'TLNU enu page US');
        Observer.Verify();
    end;

    [Test]
    procedure PageCaption_EnUsUnitOnly_ClosedPageVariable()
    var
        Observer: Codeunit "Probe Observer";
        Card: Page "TLNU Enu Card";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('page_caption', Card.Caption());
        GlobalLanguage(Saved);
        Observer.Expect('page_caption', 'TLNU enu page US');
        Observer.Verify();
    end;

    [Test]
    procedure RecordIdFormat_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TLCF Both Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Row."No." := 1;
        Observer.Observe('record_id', Format(Row.RecordId(), 0, 1));
        GlobalLanguage(Saved);
        Observer.Expect('record_id', 'TLCF both table US: 1');
        Observer.Verify();
    end;

    [Test]
    procedure RecordIdFormat_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "TLCF DeDe Row";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Row."No." := 1;
        Observer.Observe('record_id', Format(Row.RecordId(), 0, 1));
        Observer.Observe('table_caption', Row.TableCaption());
        GlobalLanguage(Saved);
        Observer.Expect('record_id', 'TLCF dede table: 1');
        Observer.Expect('table_caption', 'TLCF dede table DE');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF B Choice";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('enum_format', Format(Choice::Ma) + ',' + Format(Choice::Mb));
        GlobalLanguage(Saved);
        Observer.Expect('enum_format', 'TLCF B one DE,TLCF B two');
        Observer.Verify();
    end;

    [Test]
    procedure EnumEvaluate_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF B Choice";
        Ok: Boolean;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'TLCF B one');
        Observer.Observe('source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'TLCF B one US');
        Observer.Observe('en_us', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'TLCF B one DE');
        Observer.Observe('de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Observer.Observe('value_name', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF B two');
        Observer.Observe('other_source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF B two DE');
        Observer.Observe('other_de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        GlobalLanguage(Saved);
        Observer.Expect('source', 'false1');
        Observer.Expect('en_us', 'false1');
        Observer.Expect('de_de', 'true0');
        Observer.Expect('value_name', 'true0');
        Observer.Expect('other_source', 'true1');
        Observer.Expect('other_de_de', 'false0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefGetEnumValueCaption_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(2).GetEnumValueCaption(1));
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLCF B one DE');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefGetEnumValueCaptionFromOrdinalValue_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(2).GetEnumValueCaptionFromOrdinalValue(0));
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLCF B one DE');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefOptionCaption_BothUnits()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(2).OptionCaption());
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLCF B one DE,TLCF B two');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF D Choice";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('enum_format', Format(Choice::Ma) + ',' + Format(Choice::Mb));
        GlobalLanguage(Saved);
        Observer.Expect('enum_format', 'TLCF D one DE,TLCF D two');
        Observer.Verify();
    end;

    [Test]
    procedure EnumEvaluate_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF D Choice";
        Ok: Boolean;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'TLCF D one');
        Observer.Observe('source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'TLCF D one US');
        Observer.Observe('en_us', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'TLCF D one DE');
        Observer.Observe('de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Observer.Observe('value_name', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF D two');
        Observer.Observe('other_source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF D two DE');
        Observer.Observe('other_de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        GlobalLanguage(Saved);
        Observer.Expect('source', 'false1');
        Observer.Expect('en_us', 'false1');
        Observer.Expect('de_de', 'true0');
        Observer.Expect('value_name', 'true0');
        Observer.Expect('other_source', 'true1');
        Observer.Expect('other_de_de', 'false0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefGetEnumValueCaption_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(3).GetEnumValueCaption(1));
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLCF D one DE');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefGetEnumValueCaptionFromOrdinalValue_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(3).GetEnumValueCaptionFromOrdinalValue(0));
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLCF D one DE');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefOptionCaption_DeDeUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(3).OptionCaption());
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLCF D one DE,TLCF D two');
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
        Observer.Observe('enum_format', Format(Choice::One) + ',' + Format(Choice::Two));
        GlobalLanguage(Saved);
        Observer.Expect('enum_format', 'TLNU enu value US,TLNU enu other');
        Observer.Verify();
    end;

    [Test]
    procedure EnumEvaluate_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLNU Enu Choice";
        Ok: Boolean;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Choice := Choice::Two;
        Ok := Evaluate(Choice, 'TLNU enu value');
        Observer.Observe('source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Two;
        Ok := Evaluate(Choice, 'TLNU enu value US');
        Observer.Observe('en_us', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Two;
        Ok := Evaluate(Choice, 'TLNU enu value DE');
        Observer.Observe('de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Two;
        Ok := Evaluate(Choice, 'One');
        Observer.Observe('value_name', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::One;
        Ok := Evaluate(Choice, 'TLNU enu other');
        Observer.Observe('other_source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::One;
        Ok := Evaluate(Choice, 'TLNU enu other DE');
        Observer.Observe('other_de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        GlobalLanguage(Saved);
        Observer.Expect('source', 'false1');
        Observer.Expect('en_us', 'true0');
        Observer.Expect('de_de', 'false1');
        Observer.Expect('value_name', 'true0');
        Observer.Expect('other_source', 'true1');
        Observer.Expect('other_de_de', 'false0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefGetEnumValueCaption_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(4).GetEnumValueCaption(1));
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLNU enu value US');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefGetEnumValueCaptionFromOrdinalValue_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(4).GetEnumValueCaptionFromOrdinalValue(0));
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLNU enu value US');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefOptionCaption_EnUsUnitOnly()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(4).OptionCaption());
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLNU enu value US,TLNU enu other');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF N Choice";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('enum_format', Format(Choice::Ma) + ',' + Format(Choice::Mb));
        GlobalLanguage(Saved);
        Observer.Expect('enum_format', 'TLCF N one,TLCF N two');
        Observer.Verify();
    end;

    [Test]
    procedure EnumEvaluate_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF N Choice";
        Ok: Boolean;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'TLCF N one');
        Observer.Observe('source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'TLCF N one US');
        Observer.Observe('en_us', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'TLCF N one DE');
        Observer.Observe('de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Mb;
        Ok := Evaluate(Choice, 'Ma');
        Observer.Observe('value_name', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF N two');
        Observer.Observe('other_source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF N two DE');
        Observer.Observe('other_de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        GlobalLanguage(Saved);
        Observer.Expect('source', 'true0');
        Observer.Expect('en_us', 'false1');
        Observer.Expect('de_de', 'false1');
        Observer.Expect('value_name', 'true0');
        Observer.Expect('other_source', 'true1');
        Observer.Expect('other_de_de', 'false0');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefGetEnumValueCaption_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(5).GetEnumValueCaption(1));
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLCF N one');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefGetEnumValueCaptionFromOrdinalValue_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(5).GetEnumValueCaptionFromOrdinalValue(0));
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLCF N one');
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefOptionCaption_NoUnit()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Ref.Open(Database::"TLCF Both Row");
        Observer.Observe('caption', Ref.Field(5).OptionCaption());
        Ref.Close();
        GlobalLanguage(Saved);
        Observer.Expect('caption', 'TLCF N one,TLCF N two');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_ExtendedEnumByItsOwnApp()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF Own Choice";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('plain', Format(Choice::Mx));
        Observer.Observe('both', Format(Choice::My));
        Observer.Observe('enus', Format(Choice::Mz));
        GlobalLanguage(Saved);
        Observer.Expect('plain', 'TLCF own plain');
        Observer.Expect('both', 'TLCF own both DE');
        Observer.Expect('enus', 'TLCF own enus US');
        Observer.Verify();
    end;

    [Test]
    procedure EnumEvaluate_ExtendedEnumByItsOwnApp()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF Own Choice";
        Ok: Boolean;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF own plain');
        Observer.Observe('plain_source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF own plain US');
        Observer.Observe('plain_en_us', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF own plain DE');
        Observer.Observe('plain_de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Mx');
        Observer.Observe('plain_value_name', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF own both');
        Observer.Observe('both_source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF own both US');
        Observer.Observe('both_en_us', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF own both DE');
        Observer.Observe('both_de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'My');
        Observer.Observe('both_value_name', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF own enus');
        Observer.Observe('enus_source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF own enus US');
        Observer.Observe('enus_en_us', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF own enus DE');
        Observer.Observe('enus_de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Mz');
        Observer.Observe('enus_value_name', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        GlobalLanguage(Saved);
        Observer.Expect('plain_source', 'true60');
        Observer.Expect('plain_en_us', 'false0');
        Observer.Expect('plain_de_de', 'false0');
        Observer.Expect('plain_value_name', 'true60');
        Observer.Expect('both_source', 'false0');
        Observer.Expect('both_en_us', 'false0');
        Observer.Expect('both_de_de', 'true61');
        Observer.Expect('both_value_name', 'true61');
        Observer.Expect('enus_source', 'false0');
        Observer.Expect('enus_en_us', 'true62');
        Observer.Expect('enus_de_de', 'false0');
        Observer.Expect('enus_value_name', 'true62');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFormat_ExtendedEnumByAnotherApp()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF XC Choice";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Observer.Observe('plain', Format(Choice::Mx));
        Observer.Observe('both', Format(Choice::My));
        Observer.Observe('enus', Format(Choice::Mz));
        GlobalLanguage(Saved);
        Observer.Expect('plain', 'TLCF xc plain');
        Observer.Expect('both', 'TLCF xc both DE');
        Observer.Expect('enus', 'TLCF xc enus US');
        Observer.Verify();
    end;

    [Test]
    procedure EnumEvaluate_ExtendedEnumByAnotherApp()
    var
        Observer: Codeunit "Probe Observer";
        Choice: Enum "TLCF XC Choice";
        Ok: Boolean;
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1031);
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF xc plain');
        Observer.Observe('plain_source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF xc plain US');
        Observer.Observe('plain_en_us', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF xc plain DE');
        Observer.Observe('plain_de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Mx');
        Observer.Observe('plain_value_name', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF xc both');
        Observer.Observe('both_source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF xc both US');
        Observer.Observe('both_en_us', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF xc both DE');
        Observer.Observe('both_de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'My');
        Observer.Observe('both_value_name', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF xc enus');
        Observer.Observe('enus_source', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF xc enus US');
        Observer.Observe('enus_en_us', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'TLCF xc enus DE');
        Observer.Observe('enus_de_de', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        Choice := Choice::Ma;
        Ok := Evaluate(Choice, 'Mz');
        Observer.Observe('enus_value_name', Format(Ok, 0, 9) + Format(Choice.AsInteger()));
        GlobalLanguage(Saved);
        Observer.Expect('plain_source', 'true70');
        Observer.Expect('plain_en_us', 'false0');
        Observer.Expect('plain_de_de', 'false0');
        Observer.Expect('plain_value_name', 'true70');
        Observer.Expect('both_source', 'false0');
        Observer.Expect('both_en_us', 'false0');
        Observer.Expect('both_de_de', 'true71');
        Observer.Expect('both_value_name', 'true71');
        Observer.Expect('enus_source', 'false0');
        Observer.Expect('enus_en_us', 'true72');
        Observer.Expect('enus_de_de', 'false0');
        Observer.Expect('enus_value_name', 'true72');
        Observer.Verify();
    end;
}
