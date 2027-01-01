// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Probe (observe only, then asserted): the writing members of a FieldRef (Value := x and Value(x)) and XmlElement.SetAttribute, for handles that hold no field.
// Fixtures used: Probe Observer (codeunit 69160).
// Probe: written against al-runner issue 7760 (pinned unassigned-value errors); every value asserted below is what the BC service tier produced.
// Facts: (1) FieldRef.Value := x and FieldRef.Value(x) on a FieldRef that was never assigned, one that was assigned and then cleared, and one whose RecordRef was closed,
//        for the value types Integer, Text, Code[20], Decimal, Boolean, Date, DateTime, Guid, Option, Enum and a Variant holding an Integer; the same calls on an open field as control.
//        (2) XmlElement.SetAttribute on an XmlElement that was never assigned: two and three arguments, Text and Code[20] values.
// BC versions: 27, 28, 29 (the same values on all three)

table 58410 "P10419 Src"
{
    TableType = Temporary;

    fields
    {
        field(1; F1; Integer)
        {
        }
        field(2; F2; Code[20])
        {
        }
        field(3; F3; Decimal)
        {
        }
        field(4; F4; Boolean)
        {
        }
        field(5; F5; Date)
        {
        }
        field(6; F6; DateTime)
        {
        }
        field(7; F7; Guid)
        {
        }
        field(8; F8; Option)
        {
            OptionMembers = A,B;
        }
        field(9; F9; Text[50])
        {
        }
        field(10; F10; Enum "P10419 Kind")
        {
        }
    }

    keys
    {
        key(PK; F1) { }
    }
}

enum 58411 "P10419 Kind"
{
    Extensible = true;

    value(0; A) { }
    value(1; B) { }
}

codeunit 58412 "P10419 Setters"
{
    [TryFunction]
    procedure TryAssignInteger(var FR: FieldRef; V: Integer)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallInteger(var FR: FieldRef; V: Integer)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignText(var FR: FieldRef; V: Text)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallText(var FR: FieldRef; V: Text)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignCode20(var FR: FieldRef; V: Code[20])
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallCode20(var FR: FieldRef; V: Code[20])
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignDecimal(var FR: FieldRef; V: Decimal)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallDecimal(var FR: FieldRef; V: Decimal)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignBoolean(var FR: FieldRef; V: Boolean)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallBoolean(var FR: FieldRef; V: Boolean)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignDate(var FR: FieldRef; V: Date)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallDate(var FR: FieldRef; V: Date)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignDateTime(var FR: FieldRef; V: DateTime)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallDateTime(var FR: FieldRef; V: DateTime)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignGuid(var FR: FieldRef; V: Guid)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallGuid(var FR: FieldRef; V: Guid)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignOption(var FR: FieldRef; V: Option A,B)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallOption(var FR: FieldRef; V: Option A,B)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignEnum(var FR: FieldRef; V: Enum "P10419 Kind")
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallEnum(var FR: FieldRef; V: Enum "P10419 Kind")
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignVariantInt(var FR: FieldRef; V: Variant)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallVariantInt(var FR: FieldRef; V: Variant)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignVariantText(var FR: FieldRef; V: Variant)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallVariantText(var FR: FieldRef; V: Variant)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignTextEmpty(var FR: FieldRef; V: Text)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallTextEmpty(var FR: FieldRef; V: Text)
    begin
        FR.Value(V);
    end;

    [TryFunction]
    procedure TryAssignLabel(var FR: FieldRef; V: Text)
    begin
        FR.Value := V;
    end;

    [TryFunction]
    procedure TryCallLabel(var FR: FieldRef; V: Text)
    begin
        FR.Value(V);
    end;

    procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('ok');
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;
}

codeunit 58413 "P10419 FieldRef Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Never_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Setters: Codeunit "P10419 Setters";
        RR: RecordRef;
        FR: FieldRef;
        GuidVal: Guid;
        LblVal: Label 'lbl';
    begin
        Evaluate(GuidVal, '{11111111-1111-1111-1111-111111111111}');
        Observer.Observe('Integer', Setters.Outcome(Setters.TryAssignInteger(FR, 7)));
        ClearLastError();
        Observer.Observe('Text', Setters.Outcome(Setters.TryAssignText(FR, 'abc')));
        ClearLastError();
        Observer.Observe('Code20', Setters.Outcome(Setters.TryAssignCode20(FR, 'ABC')));
        ClearLastError();
        Observer.Observe('Decimal', Setters.Outcome(Setters.TryAssignDecimal(FR, 1.5)));
        ClearLastError();
        Observer.Observe('Boolean', Setters.Outcome(Setters.TryAssignBoolean(FR, true)));
        ClearLastError();
        Observer.Observe('Date', Setters.Outcome(Setters.TryAssignDate(FR, 20260101D)));
        ClearLastError();
        Observer.Observe('DateTime', Setters.Outcome(Setters.TryAssignDateTime(FR, CreateDateTime(20260101D, 120000T))));
        ClearLastError();
        Observer.Observe('Guid', Setters.Outcome(Setters.TryAssignGuid(FR, GuidVal)));
        ClearLastError();
        Observer.Observe('Option', Setters.Outcome(Setters.TryAssignOption(FR, 1)));
        ClearLastError();
        Observer.Observe('Enum', Setters.Outcome(Setters.TryAssignEnum(FR, Enum::"P10419 Kind"::B)));
        ClearLastError();
        Observer.Observe('VariantInt', Setters.Outcome(Setters.TryAssignVariantInt(FR, 7)));
        ClearLastError();
        Observer.Observe('VariantText', Setters.Outcome(Setters.TryAssignVariantText(FR, 'abc')));
        ClearLastError();
        Observer.Observe('TextEmpty', Setters.Outcome(Setters.TryAssignTextEmpty(FR, '')));
        ClearLastError();
        Observer.Observe('Label', Setters.Outcome(Setters.TryAssignLabel(FR, LblVal)));
        ClearLastError();
        Observer.Expect('Integer', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Text', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Code20', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Decimal', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Boolean', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Date', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('DateTime', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Guid', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Option', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Enum', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('VariantInt', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('VariantText', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('TextEmpty', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Label', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Never_Call()
    var
        Observer: Codeunit "Probe Observer";
        Setters: Codeunit "P10419 Setters";
        RR: RecordRef;
        FR: FieldRef;
        GuidVal: Guid;
        LblVal: Label 'lbl';
    begin
        Evaluate(GuidVal, '{11111111-1111-1111-1111-111111111111}');
        Observer.Observe('Integer', Setters.Outcome(Setters.TryCallInteger(FR, 7)));
        ClearLastError();
        Observer.Observe('Text', Setters.Outcome(Setters.TryCallText(FR, 'abc')));
        ClearLastError();
        Observer.Observe('Code20', Setters.Outcome(Setters.TryCallCode20(FR, 'ABC')));
        ClearLastError();
        Observer.Observe('Decimal', Setters.Outcome(Setters.TryCallDecimal(FR, 1.5)));
        ClearLastError();
        Observer.Observe('Boolean', Setters.Outcome(Setters.TryCallBoolean(FR, true)));
        ClearLastError();
        Observer.Observe('Date', Setters.Outcome(Setters.TryCallDate(FR, 20260101D)));
        ClearLastError();
        Observer.Observe('DateTime', Setters.Outcome(Setters.TryCallDateTime(FR, CreateDateTime(20260101D, 120000T))));
        ClearLastError();
        Observer.Observe('Guid', Setters.Outcome(Setters.TryCallGuid(FR, GuidVal)));
        ClearLastError();
        Observer.Observe('Option', Setters.Outcome(Setters.TryCallOption(FR, 1)));
        ClearLastError();
        Observer.Observe('Enum', Setters.Outcome(Setters.TryCallEnum(FR, Enum::"P10419 Kind"::B)));
        ClearLastError();
        Observer.Observe('VariantInt', Setters.Outcome(Setters.TryCallVariantInt(FR, 7)));
        ClearLastError();
        Observer.Observe('VariantText', Setters.Outcome(Setters.TryCallVariantText(FR, 'abc')));
        ClearLastError();
        Observer.Observe('TextEmpty', Setters.Outcome(Setters.TryCallTextEmpty(FR, '')));
        ClearLastError();
        Observer.Observe('Label', Setters.Outcome(Setters.TryCallLabel(FR, LblVal)));
        ClearLastError();
        Observer.Expect('Integer', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Text', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Code20', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Decimal', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Boolean', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Date', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('DateTime', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Guid', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Option', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Enum', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('VariantInt', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('VariantText', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('TextEmpty', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Label', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Cleared_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Setters: Codeunit "P10419 Setters";
        RR: RecordRef;
        FR: FieldRef;
        GuidVal: Guid;
        LblVal: Label 'lbl';
    begin
        Evaluate(GuidVal, '{11111111-1111-1111-1111-111111111111}');
        RR.Open(58410, true);
        FR := RR.Field(1);
        Clear(FR);
        Observer.Observe('Integer', Setters.Outcome(Setters.TryAssignInteger(FR, 7)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        Clear(FR);
        Observer.Observe('Text', Setters.Outcome(Setters.TryAssignText(FR, 'abc')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(2);
        Clear(FR);
        Observer.Observe('Code20', Setters.Outcome(Setters.TryAssignCode20(FR, 'ABC')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(3);
        Clear(FR);
        Observer.Observe('Decimal', Setters.Outcome(Setters.TryAssignDecimal(FR, 1.5)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(4);
        Clear(FR);
        Observer.Observe('Boolean', Setters.Outcome(Setters.TryAssignBoolean(FR, true)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(5);
        Clear(FR);
        Observer.Observe('Date', Setters.Outcome(Setters.TryAssignDate(FR, 20260101D)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(6);
        Clear(FR);
        Observer.Observe('DateTime', Setters.Outcome(Setters.TryAssignDateTime(FR, CreateDateTime(20260101D, 120000T))));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(7);
        Clear(FR);
        Observer.Observe('Guid', Setters.Outcome(Setters.TryAssignGuid(FR, GuidVal)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(8);
        Clear(FR);
        Observer.Observe('Option', Setters.Outcome(Setters.TryAssignOption(FR, 1)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(10);
        Clear(FR);
        Observer.Observe('Enum', Setters.Outcome(Setters.TryAssignEnum(FR, Enum::"P10419 Kind"::B)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(1);
        Clear(FR);
        Observer.Observe('VariantInt', Setters.Outcome(Setters.TryAssignVariantInt(FR, 7)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        Clear(FR);
        Observer.Observe('VariantText', Setters.Outcome(Setters.TryAssignVariantText(FR, 'abc')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        Clear(FR);
        Observer.Observe('TextEmpty', Setters.Outcome(Setters.TryAssignTextEmpty(FR, '')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        Clear(FR);
        Observer.Observe('Label', Setters.Outcome(Setters.TryAssignLabel(FR, LblVal)));
        ClearLastError();
        RR.Close();
        Observer.Expect('Integer', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Text', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Code20', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Decimal', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Boolean', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Date', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('DateTime', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Guid', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Option', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Enum', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('VariantInt', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('VariantText', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('TextEmpty', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Label', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Cleared_Call()
    var
        Observer: Codeunit "Probe Observer";
        Setters: Codeunit "P10419 Setters";
        RR: RecordRef;
        FR: FieldRef;
        GuidVal: Guid;
        LblVal: Label 'lbl';
    begin
        Evaluate(GuidVal, '{11111111-1111-1111-1111-111111111111}');
        RR.Open(58410, true);
        FR := RR.Field(1);
        Clear(FR);
        Observer.Observe('Integer', Setters.Outcome(Setters.TryCallInteger(FR, 7)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        Clear(FR);
        Observer.Observe('Text', Setters.Outcome(Setters.TryCallText(FR, 'abc')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(2);
        Clear(FR);
        Observer.Observe('Code20', Setters.Outcome(Setters.TryCallCode20(FR, 'ABC')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(3);
        Clear(FR);
        Observer.Observe('Decimal', Setters.Outcome(Setters.TryCallDecimal(FR, 1.5)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(4);
        Clear(FR);
        Observer.Observe('Boolean', Setters.Outcome(Setters.TryCallBoolean(FR, true)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(5);
        Clear(FR);
        Observer.Observe('Date', Setters.Outcome(Setters.TryCallDate(FR, 20260101D)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(6);
        Clear(FR);
        Observer.Observe('DateTime', Setters.Outcome(Setters.TryCallDateTime(FR, CreateDateTime(20260101D, 120000T))));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(7);
        Clear(FR);
        Observer.Observe('Guid', Setters.Outcome(Setters.TryCallGuid(FR, GuidVal)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(8);
        Clear(FR);
        Observer.Observe('Option', Setters.Outcome(Setters.TryCallOption(FR, 1)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(10);
        Clear(FR);
        Observer.Observe('Enum', Setters.Outcome(Setters.TryCallEnum(FR, Enum::"P10419 Kind"::B)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(1);
        Clear(FR);
        Observer.Observe('VariantInt', Setters.Outcome(Setters.TryCallVariantInt(FR, 7)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        Clear(FR);
        Observer.Observe('VariantText', Setters.Outcome(Setters.TryCallVariantText(FR, 'abc')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        Clear(FR);
        Observer.Observe('TextEmpty', Setters.Outcome(Setters.TryCallTextEmpty(FR, '')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        Clear(FR);
        Observer.Observe('Label', Setters.Outcome(Setters.TryCallLabel(FR, LblVal)));
        ClearLastError();
        RR.Close();
        Observer.Expect('Integer', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Text', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Code20', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Decimal', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Boolean', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Date', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('DateTime', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Guid', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Option', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Enum', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('VariantInt', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('VariantText', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('TextEmpty', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Expect('Label', 'error:Microsoft.Dynamics.Nav.Runtime.NavFieldRef variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Closed_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Setters: Codeunit "P10419 Setters";
        RR: RecordRef;
        FR: FieldRef;
        GuidVal: Guid;
        LblVal: Label 'lbl';
    begin
        Evaluate(GuidVal, '{11111111-1111-1111-1111-111111111111}');
        RR.Open(58410, true);
        FR := RR.Field(1);
        RR.Close();
        Observer.Observe('Integer', Setters.Outcome(Setters.TryAssignInteger(FR, 7)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        RR.Close();
        Observer.Observe('Text', Setters.Outcome(Setters.TryAssignText(FR, 'abc')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(2);
        RR.Close();
        Observer.Observe('Code20', Setters.Outcome(Setters.TryAssignCode20(FR, 'ABC')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(3);
        RR.Close();
        Observer.Observe('Decimal', Setters.Outcome(Setters.TryAssignDecimal(FR, 1.5)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(4);
        RR.Close();
        Observer.Observe('Boolean', Setters.Outcome(Setters.TryAssignBoolean(FR, true)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(5);
        RR.Close();
        Observer.Observe('Date', Setters.Outcome(Setters.TryAssignDate(FR, 20260101D)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(6);
        RR.Close();
        Observer.Observe('DateTime', Setters.Outcome(Setters.TryAssignDateTime(FR, CreateDateTime(20260101D, 120000T))));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(7);
        RR.Close();
        Observer.Observe('Guid', Setters.Outcome(Setters.TryAssignGuid(FR, GuidVal)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(8);
        RR.Close();
        Observer.Observe('Option', Setters.Outcome(Setters.TryAssignOption(FR, 1)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(10);
        RR.Close();
        Observer.Observe('Enum', Setters.Outcome(Setters.TryAssignEnum(FR, Enum::"P10419 Kind"::B)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(1);
        RR.Close();
        Observer.Observe('VariantInt', Setters.Outcome(Setters.TryAssignVariantInt(FR, 7)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        RR.Close();
        Observer.Observe('VariantText', Setters.Outcome(Setters.TryAssignVariantText(FR, 'abc')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        RR.Close();
        Observer.Observe('TextEmpty', Setters.Outcome(Setters.TryAssignTextEmpty(FR, '')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        RR.Close();
        Observer.Observe('Label', Setters.Outcome(Setters.TryAssignLabel(FR, LblVal)));
        ClearLastError();
        RR.Close();
        Observer.Expect('Integer', 'ok');
        Observer.Expect('Text', 'ok');
        Observer.Expect('Code20', 'ok');
        Observer.Expect('Decimal', 'ok');
        Observer.Expect('Boolean', 'ok');
        Observer.Expect('Date', 'ok');
        Observer.Expect('DateTime', 'ok');
        Observer.Expect('Guid', 'ok');
        Observer.Expect('Option', 'ok');
        Observer.Expect('Enum', 'ok');
        Observer.Expect('VariantInt', 'ok');
        Observer.Expect('VariantText', 'ok');
        Observer.Expect('TextEmpty', 'ok');
        Observer.Expect('Label', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure Closed_Call()
    var
        Observer: Codeunit "Probe Observer";
        Setters: Codeunit "P10419 Setters";
        RR: RecordRef;
        FR: FieldRef;
        GuidVal: Guid;
        LblVal: Label 'lbl';
    begin
        Evaluate(GuidVal, '{11111111-1111-1111-1111-111111111111}');
        RR.Open(58410, true);
        FR := RR.Field(1);
        RR.Close();
        Observer.Observe('Integer', Setters.Outcome(Setters.TryCallInteger(FR, 7)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        RR.Close();
        Observer.Observe('Text', Setters.Outcome(Setters.TryCallText(FR, 'abc')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(2);
        RR.Close();
        Observer.Observe('Code20', Setters.Outcome(Setters.TryCallCode20(FR, 'ABC')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(3);
        RR.Close();
        Observer.Observe('Decimal', Setters.Outcome(Setters.TryCallDecimal(FR, 1.5)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(4);
        RR.Close();
        Observer.Observe('Boolean', Setters.Outcome(Setters.TryCallBoolean(FR, true)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(5);
        RR.Close();
        Observer.Observe('Date', Setters.Outcome(Setters.TryCallDate(FR, 20260101D)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(6);
        RR.Close();
        Observer.Observe('DateTime', Setters.Outcome(Setters.TryCallDateTime(FR, CreateDateTime(20260101D, 120000T))));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(7);
        RR.Close();
        Observer.Observe('Guid', Setters.Outcome(Setters.TryCallGuid(FR, GuidVal)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(8);
        RR.Close();
        Observer.Observe('Option', Setters.Outcome(Setters.TryCallOption(FR, 1)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(10);
        RR.Close();
        Observer.Observe('Enum', Setters.Outcome(Setters.TryCallEnum(FR, Enum::"P10419 Kind"::B)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(1);
        RR.Close();
        Observer.Observe('VariantInt', Setters.Outcome(Setters.TryCallVariantInt(FR, 7)));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        RR.Close();
        Observer.Observe('VariantText', Setters.Outcome(Setters.TryCallVariantText(FR, 'abc')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        RR.Close();
        Observer.Observe('TextEmpty', Setters.Outcome(Setters.TryCallTextEmpty(FR, '')));
        ClearLastError();
        RR.Close();
        RR.Open(58410, true);
        FR := RR.Field(9);
        RR.Close();
        Observer.Observe('Label', Setters.Outcome(Setters.TryCallLabel(FR, LblVal)));
        ClearLastError();
        RR.Close();
        Observer.Expect('Integer', 'ok');
        Observer.Expect('Text', 'ok');
        Observer.Expect('Code20', 'ok');
        Observer.Expect('Decimal', 'ok');
        Observer.Expect('Boolean', 'ok');
        Observer.Expect('Date', 'ok');
        Observer.Expect('DateTime', 'ok');
        Observer.Expect('Guid', 'ok');
        Observer.Expect('Option', 'ok');
        Observer.Expect('Enum', 'ok');
        Observer.Expect('VariantInt', 'ok');
        Observer.Expect('VariantText', 'ok');
        Observer.Expect('TextEmpty', 'ok');
        Observer.Expect('Label', 'ok');
        Observer.Verify();
    end;

    [Test]
    procedure Open_Assign()
    var
        Observer: Codeunit "Probe Observer";
        Setters: Codeunit "P10419 Setters";
        RR: RecordRef;
        FR: FieldRef;
        GuidVal: Guid;
        LblVal: Label 'lbl';
    begin
        Evaluate(GuidVal, '{11111111-1111-1111-1111-111111111111}');
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(1);
        Observer.Observe('Integer', Setters.Outcome(Setters.TryAssignInteger(FR, 7)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(9);
        Observer.Observe('Text', Setters.Outcome(Setters.TryAssignText(FR, 'abc')) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(2);
        Observer.Observe('Code20', Setters.Outcome(Setters.TryAssignCode20(FR, 'ABC')) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(3);
        Observer.Observe('Decimal', Setters.Outcome(Setters.TryAssignDecimal(FR, 1.5)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(4);
        Observer.Observe('Boolean', Setters.Outcome(Setters.TryAssignBoolean(FR, true)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(5);
        Observer.Observe('Date', Setters.Outcome(Setters.TryAssignDate(FR, 20260101D)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(6);
        Observer.Observe('DateTime', Setters.Outcome(Setters.TryAssignDateTime(FR, CreateDateTime(20260101D, 120000T))) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(7);
        Observer.Observe('Guid', Setters.Outcome(Setters.TryAssignGuid(FR, GuidVal)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(8);
        Observer.Observe('Option', Setters.Outcome(Setters.TryAssignOption(FR, 1)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(10);
        Observer.Observe('Enum', Setters.Outcome(Setters.TryAssignEnum(FR, Enum::"P10419 Kind"::B)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(1);
        Observer.Observe('VariantInt', Setters.Outcome(Setters.TryAssignVariantInt(FR, 7)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(9);
        Observer.Observe('VariantText', Setters.Outcome(Setters.TryAssignVariantText(FR, 'abc')) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(9);
        Observer.Observe('TextEmpty', Setters.Outcome(Setters.TryAssignTextEmpty(FR, '')) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(9);
        Observer.Observe('Label', Setters.Outcome(Setters.TryAssignLabel(FR, LblVal)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        Observer.Expect('Integer', 'ok|7');
        Observer.Expect('Text', 'ok|abc');
        Observer.Expect('Code20', 'ok|ABC');
        Observer.Expect('Decimal', 'ok|1.5');
        Observer.Expect('Boolean', 'ok|true');
        Observer.Expect('Date', 'ok|2026-01-01');
        Observer.Expect('DateTime', 'ok|2026-01-01T12:00:00Z');
        Observer.Expect('Guid', 'ok|{11111111-1111-1111-1111-111111111111}');
        Observer.Expect('Option', 'ok|1');
        Observer.Expect('Enum', 'ok|1');
        Observer.Expect('VariantInt', 'ok|7');
        Observer.Expect('VariantText', 'ok|abc');
        Observer.Expect('TextEmpty', 'ok|');
        Observer.Expect('Label', 'ok|lbl');
        Observer.Verify();
    end;

    [Test]
    procedure Open_Call()
    var
        Observer: Codeunit "Probe Observer";
        Setters: Codeunit "P10419 Setters";
        RR: RecordRef;
        FR: FieldRef;
        GuidVal: Guid;
        LblVal: Label 'lbl';
    begin
        Evaluate(GuidVal, '{11111111-1111-1111-1111-111111111111}');
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(1);
        Observer.Observe('Integer', Setters.Outcome(Setters.TryCallInteger(FR, 7)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(9);
        Observer.Observe('Text', Setters.Outcome(Setters.TryCallText(FR, 'abc')) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(2);
        Observer.Observe('Code20', Setters.Outcome(Setters.TryCallCode20(FR, 'ABC')) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(3);
        Observer.Observe('Decimal', Setters.Outcome(Setters.TryCallDecimal(FR, 1.5)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(4);
        Observer.Observe('Boolean', Setters.Outcome(Setters.TryCallBoolean(FR, true)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(5);
        Observer.Observe('Date', Setters.Outcome(Setters.TryCallDate(FR, 20260101D)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(6);
        Observer.Observe('DateTime', Setters.Outcome(Setters.TryCallDateTime(FR, CreateDateTime(20260101D, 120000T))) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(7);
        Observer.Observe('Guid', Setters.Outcome(Setters.TryCallGuid(FR, GuidVal)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(8);
        Observer.Observe('Option', Setters.Outcome(Setters.TryCallOption(FR, 1)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(10);
        Observer.Observe('Enum', Setters.Outcome(Setters.TryCallEnum(FR, Enum::"P10419 Kind"::B)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(1);
        Observer.Observe('VariantInt', Setters.Outcome(Setters.TryCallVariantInt(FR, 7)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(9);
        Observer.Observe('VariantText', Setters.Outcome(Setters.TryCallVariantText(FR, 'abc')) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(9);
        Observer.Observe('TextEmpty', Setters.Outcome(Setters.TryCallTextEmpty(FR, '')) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        RR.Open(58410, true);
        RR.Init();
        FR := RR.Field(9);
        Observer.Observe('Label', Setters.Outcome(Setters.TryCallLabel(FR, LblVal)) + '|' + Format(FR.Value, 0, 9));
        RR.Close();
        Observer.Expect('Integer', 'ok|7');
        Observer.Expect('Text', 'ok|abc');
        Observer.Expect('Code20', 'ok|ABC');
        Observer.Expect('Decimal', 'ok|1.5');
        Observer.Expect('Boolean', 'ok|true');
        Observer.Expect('Date', 'ok|2026-01-01');
        Observer.Expect('DateTime', 'ok|2026-01-01T12:00:00Z');
        Observer.Expect('Guid', 'ok|{11111111-1111-1111-1111-111111111111}');
        Observer.Expect('Option', 'ok|1');
        Observer.Expect('Enum', 'ok|1');
        Observer.Expect('VariantInt', 'ok|7');
        Observer.Expect('VariantText', 'ok|abc');
        Observer.Expect('TextEmpty', 'ok|');
        Observer.Expect('Label', 'ok|lbl');
        Observer.Verify();
    end;
}

codeunit 58414 "P10419 Xml Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TrySet2(var El: XmlElement; Name: Text; Value: Text)
    begin
        El.SetAttribute(Name, Value);
    end;

    [TryFunction]
    local procedure TrySet3(var El: XmlElement; Name: Text; Ns: Text; Value: Text)
    begin
        El.SetAttribute(Name, Ns, Value);
    end;

    [TryFunction]
    local procedure TrySet2Code(var El: XmlElement; Name: Code[20]; Value: Code[20])
    begin
        El.SetAttribute(Name, Value);
    end;

    [TryFunction]
    local procedure TrySet3Code(var El: XmlElement; Name: Code[20]; Ns: Code[20]; Value: Code[20])
    begin
        El.SetAttribute(Name, Ns, Value);
    end;

    local procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('ok');
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure Unassigned_SetAttribute()
    var
        Observer: Codeunit "Probe Observer";
        El: XmlElement;
    begin
        Observer.Observe('two args', Outcome(TrySet2(El, 'a', 'b')));
        ClearLastError();
        Observer.Observe('three args, namespace', Outcome(TrySet3(El, 'a', 'urn:x', 'b')));
        ClearLastError();
        Observer.Observe('three args, empty namespace', Outcome(TrySet3(El, 'a', '', 'b')));
        ClearLastError();
        Observer.Observe('two args, Code[20]', Outcome(TrySet2Code(El, 'A', 'B')));
        ClearLastError();
        Observer.Observe('three args, Code[20]', Outcome(TrySet3Code(El, 'A', 'NS', 'B')));
        ClearLastError();
        Observer.Expect('two args', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('three args, namespace', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('three args, empty namespace', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('two args, Code[20]', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('three args, Code[20]', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Unassigned_SetAttribute_EmptyInvalid()
    var
        Observer: Codeunit "Probe Observer";
        El: XmlElement;
    begin
        Observer.Observe('two: empty, empty', Outcome(TrySet2(El, '', '')));
        ClearLastError();
        Observer.Observe('two: empty, v', Outcome(TrySet2(El, '', 'v')));
        ClearLastError();
        Observer.Observe('two: a, empty', Outcome(TrySet2(El, 'a', '')));
        ClearLastError();
        Observer.Observe('two: a b, v', Outcome(TrySet2(El, 'a b', 'v')));
        ClearLastError();
        Observer.Observe('three: empty, urn, empty', Outcome(TrySet3(El, '', 'urn:x', '')));
        ClearLastError();
        Observer.Observe('three: empty, urn, v', Outcome(TrySet3(El, '', 'urn:x', 'v')));
        ClearLastError();
        Observer.Observe('three: a, urn, empty', Outcome(TrySet3(El, 'a', 'urn:x', '')));
        ClearLastError();
        Observer.Observe('three: a b, urn, v', Outcome(TrySet3(El, 'a b', 'urn:x', 'v')));
        ClearLastError();
        Observer.Expect('two: empty, empty', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('two: empty, v', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('two: a, empty', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('two: a b, v', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('three: empty, urn, empty', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('three: empty, urn, v', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('three: a, urn, empty', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('three: a b, urn, v', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Verify();
    end;

    [Test]
    procedure Unassigned_SetAttribute_Labels()
    var
        Observer: Codeunit "Probe Observer";
        El: XmlElement;
        LblName: Label 'a';
        LblValue: Label 'v';
        LblNs: Label 'urn:x';
    begin
        Observer.Observe('two labels', Outcome(TrySet2(El, LblName, LblValue)));
        ClearLastError();
        Observer.Observe('three labels', Outcome(TrySet3(El, LblName, LblNs, LblValue)));
        ClearLastError();
        Observer.Observe('two: label name, literal', Outcome(TrySet2(El, LblName, 'v')));
        ClearLastError();
        Observer.Observe('two: literal, label value', Outcome(TrySet2(El, 'a', LblValue)));
        ClearLastError();
        Observer.Expect('two labels', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('three labels', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('two: label name, literal', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Expect('two: literal, label value', 'error:Microsoft.Dynamics.Nav.Runtime.NavXmlAttributeCollection variable not initialized.|NotInitialized');
        Observer.Verify();
    end;
}
