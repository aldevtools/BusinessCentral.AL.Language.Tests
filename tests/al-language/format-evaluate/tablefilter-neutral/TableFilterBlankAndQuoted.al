// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own enums 76521 and 76522, tables 76523 and 76524, test codeunit 76525.
// Probe: al-runner issue 9625 (assumptions tablefilter-quoted-blank-kept, tablefilter-decimal-at-least-kept,
//   tablefilter-quoted-comma-text-kept, tablefilter-caption-class-declared), readings first taken by SShadowS on BC 28.4.
//   Evaluate(Holder.Flt, '<table>: <condition>') into a TableFilter field, with its return value, and Format of the field.
//   Cells: a quoted blank on an Enum with a blank member " ", on an Enum without one, on an Option whose first member is " ",
//   on Code and Text; Decimal conditions (>=, <>, a fraction, a range, a quoted number); Text values in double quotes with and
//   without a comma; fields with a literal CaptionClass (by field name, by Caption, by the resolved caption, CaptionClass areas
//   3, XYZ and 99), and the virtual Field table's "Field Caption" of such a field.
// Facts: see the Expect lines; written against BC 27.5, 28.5 and 29.0 as a standalone app first, then this case.
// BC versions: 27 - 29

enum 76521 "TFQ Choice"
{
    Extensible = false;
    value(0; " ") { }
    value(1; Alpha) { }
}

enum 76522 "TFQ Kind"
{
    Extensible = false;
    value(0; Alpha) { }
    value(1; Beta) { }
}

table 76523 "TFQ Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Choice; Enum "TFQ Choice") { }
        field(3; Kind; Enum "TFQ Kind") { }
        field(4; Status; Option) { OptionMembers = " ",Open,Closed; }
        field(5; "Text Field"; Text[30]) { }
        field(6; "Dec Field"; Decimal) { }
        field(7; "Price Raw"; Integer) { Caption = 'Nominal Price'; CaptionClass = '3,Displayed Price'; }
        field(8; "Area Raw"; Integer) { Caption = 'Area Cap'; CaptionClass = 'XYZ,Shown'; }
        field(9; "Num Raw"; Integer) { Caption = 'Num Cap'; CaptionClass = '99,Shown'; }
    }
    keys { key(PK; "Code") { Clustered = true; } }
}

table 76524 "TFQ Holder"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Flt; TableFilter) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 76525 "TFQ Blank Quoted Tests"
{
    Subtype = Test;

    local procedure Ev(Condition: Text): Text
    var
        Holder: Record "TFQ Holder";
        Ok: Boolean;
    begin
        Clear(Holder);
        Ok := Evaluate(Holder.Flt, 'TFQ Row: ' + Condition);
        exit(Format(Ok) + '|' + Format(Holder.Flt));
    end;

    [Test]
    procedure TableFilter_QuotedBlank_EnumOptionCodeText()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('enum_blank_member', Ev('Choice='''''));
        Observer.Observe('enum_no_blank_member', Ev('Kind='''''));
        Observer.Observe('option_blank_first', Ev('Status='''''));
        Observer.Observe('code_blank', Ev('Code='''''));
        Observer.Observe('code_not_blank', Ev('Code=<>'''''));
        Observer.Observe('text_blank', Ev('Text Field='''''));
        Observer.Expect('enum_blank_member', 'Yes|TFQ Row: Choice='' ''');
        Observer.Expect('enum_no_blank_member', 'No|');
        Observer.Expect('option_blank_first', 'Yes|TFQ Row: Status='' ''');
        Observer.Expect('code_blank', 'Yes|TFQ Row: Code=''''');
        Observer.Expect('code_not_blank', 'Yes|TFQ Row: Code=<>''''');
        Observer.Expect('text_blank', 'Yes|TFQ Row: Text Field=''''');
        Observer.Verify();
    end;

    [Test]
    procedure TableFilter_Decimal_Forms()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('at_least', Ev('Dec Field=>=40'));
        Observer.Observe('not_zero', Ev('Dec Field=<>0'));
        Observer.Observe('at_least_fraction', Ev('Dec Field=>=40.5'));
        Observer.Observe('range', Ev('Dec Field=40..50'));
        Observer.Observe('quoted_number', Ev('Dec Field=''40'''));
        Observer.Expect('at_least', 'Yes|TFQ Row: Dec Field=>=40');
        Observer.Expect('not_zero', 'Yes|TFQ Row: Dec Field=<>0');
        Observer.Expect('at_least_fraction', 'Yes|TFQ Row: Dec Field=>=40.5');
        Observer.Expect('range', 'Yes|TFQ Row: Dec Field=40..50');
        Observer.Expect('quoted_number', 'Yes|TFQ Row: Dec Field=40');
        Observer.Verify();
    end;

    [Test]
    procedure TableFilter_Text_DoubleQuotes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('quoted_comma', Ev('Text Field="A,B"'));
        Observer.Observe('quoted_plain', Ev('Text Field="A"'));
        Observer.Expect('quoted_comma', 'Yes|TFQ Row: Text Field="A,B"');
        Observer.Expect('quoted_plain', 'Yes|TFQ Row: Text Field=A');
        Observer.Verify();
    end;

    [Test]
    procedure TableFilter_CaptionClass_Fields()
    var
        Observer: Codeunit "Probe Observer";
        FieldRow: Record Field;
    begin
        Observer.Observe('by_field_name', Ev('Price Raw=>=40'));
        Observer.Observe('by_caption', Ev('Nominal Price=>=40'));
        Observer.Observe('by_resolved_caption', Ev('Displayed Price=>=40'));
        Observer.Observe('area_xyz_by_name', Ev('Area Raw=>=1'));
        Observer.Observe('area_99_by_name', Ev('Num Raw=>=1'));
        FieldRow.Get(Database::"TFQ Row", 7);
        Observer.Observe('field_table_caption', FieldRow."Field Caption");
        Observer.Expect('by_field_name', 'Yes|TFQ Row: Nominal Price=>=40');
        Observer.Expect('by_caption', 'Yes|TFQ Row: Nominal Price=>=40');
        Observer.Expect('by_resolved_caption', 'No|');
        Observer.Expect('area_xyz_by_name', 'Yes|TFQ Row: Area Cap=>=1');
        Observer.Expect('area_99_by_name', 'Yes|TFQ Row: Num Cap=>=1');
        Observer.Expect('field_table_caption', 'Nominal Price');
        Observer.Verify();
    end;
}
