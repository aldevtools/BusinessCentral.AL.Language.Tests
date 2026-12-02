// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-getenumvalueordinal-method
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Field Enum Type Fix (60470; field 2 = Enum "ALT Field Enum Kind",
//                ordinals 0, 5, 10; field 3 = Option Alpha,Beta,Gamma), ALT Field Enum Kind (60469),
//                TPEDO Row (67485; field 2 = Enum "TPEDO Kind", declared order 4, 0, 1, 2),
//                TPEDO Kind (67485), TPEDO Kind Ext (67485).
//
// CLAIM: FieldRef.GetEnumValueOrdinal(Index), GetEnumValueCaption(Index) and
// GetEnumValueName(Index) take a 1-based POSITION in the enum's declared value list and answer
// the ordinal, caption and name of the value at that position. When the ordinals are not
// 0, 1, 2, ... in declared order -- a gapped enum (0, 5, 10) or an extended one whose base value
// is declared first (4, then 0, 1, 2) -- the ordinal is the declared one, never Index - 1, and
// the caption is that value's own caption. An Index outside 1..EnumValueCount() answers -1 for
// the ordinal and an empty caption. Codeunit 60131 covers only a contiguous 0..4 enum, where
// position and ordinal coincide and cannot be told apart.
//
// Written by agent stma-auto2-2, an automated implementation agent acting on the account
// holder's behalf, for AL Runner issue StefanMaron/BusinessCentral.AL.Runner#4798. The expected
// values were written before any BC service tier ran them; this pull request's CI is the first
// real-BC measurement.

codeunit 56664 "FieldRef Enum Ordinal By Field"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    // ── Writer SO (2026-10-28), aldevtools/BusinessCentral.AL.Runner#5987: an Option value or an integer as the ordinal argument ──
    // GetEnumValueCaptionFromOrdinalValue / GetEnumValueNameFromOrdinalValue on an Option FieldRef, called with FieldRef.Value()
    // (the reporter's shape) and with the integers -1, 0, 1, 2 (one past the last member) and 5; an integer assigned to an Option
    // field and passed for an Option parameter, with Format of the result. Table 89520 (media/lt-so-media-filter/SoMediaFilter.al):
    // Opt = Option1,Option2 with OptionCaption 'First caption,Second caption'; OptNoCap = Option1,Option2 without OptionCaption.

    [TryFunction]
    local procedure SoTryCaption(var FldRef: FieldRef; Ordinal: Integer; var Result: Text)
    begin
        Result := FldRef.GetEnumValueCaptionFromOrdinalValue(Ordinal);
    end;

    [TryFunction]
    local procedure SoTryName(var FldRef: FieldRef; Ordinal: Integer; var Result: Text)
    begin
        Result := FldRef.GetEnumValueNameFromOrdinalValue(Ordinal);
    end;

    local procedure SoFromOrdinal(var FldRef: FieldRef; Ordinal: Integer) Result: Text
    var
        Part: Text;
    begin
        ClearLastError();
        if SoTryCaption(FldRef, Ordinal, Part) then
            Result := 'caption=[' + Part + ']'
        else
            Result := 'caption error=[' + GetLastErrorText() + '] code=' + GetLastErrorCode();
        ClearLastError();
        if SoTryName(FldRef, Ordinal, Part) then
            Result += ' name=[' + Part + ']'
        else
            Result += ' name error=[' + GetLastErrorText() + '] code=' + GetLastErrorCode();
    end;

    local procedure SoTakesInteger(Value: Integer): Text
    begin
        exit(Format(Value));
    end;

    [Test]
    procedure SO_OptionField_ValueAsOrdinalArgument_ReproShape()
    var
        Row: Record "LT SO Media Row";
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Row.Init();
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(Row.FieldNo(OptNoCap));
        Observer.Observe('no caption, value 0', FldRef.GetEnumValueCaptionFromOrdinalValue(FldRef.Value()));
        Observer.Observe('no caption, name of value 0', FldRef.GetEnumValueNameFromOrdinalValue(FldRef.Value()));
        FldRef := RecRef.Field(Row.FieldNo(Opt));
        Observer.Observe('caption, value 0', FldRef.GetEnumValueCaptionFromOrdinalValue(FldRef.Value()));
        Observer.Observe('caption, name of value 0', FldRef.GetEnumValueNameFromOrdinalValue(FldRef.Value()));
        FldRef.Value := 1;
        Observer.Observe('caption, value 1', FldRef.GetEnumValueCaptionFromOrdinalValue(FldRef.Value()));
        Observer.Observe('format value 1', Format(FldRef.Value()));
        Observer.Observe('value 1 as integer argument', SoTakesInteger(FldRef.Value()));
        Observer.Expect('no caption, value 0', 'Option1');
        Observer.Expect('no caption, name of value 0', 'Option1');
        Observer.Expect('caption, value 0', 'First caption');
        Observer.Expect('caption, name of value 0', 'Option1');
        Observer.Expect('caption, value 1', 'Second caption');
        Observer.Expect('format value 1', 'Second caption');
        Observer.Expect('value 1 as integer argument', '1');
        Observer.Verify();
    end;

    [Test]
    procedure SO_OptionField_IntegerOrdinalArguments()
    var
        Row: Record "LT SO Media Row";
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        RecRef.Open(Database::"LT SO Media Row");
        FldRef := RecRef.Field(Row.FieldNo(Opt));
        Observer.Observe('-1', SoFromOrdinal(FldRef, -1));
        Observer.Observe('0', SoFromOrdinal(FldRef, 0));
        Observer.Observe('1', SoFromOrdinal(FldRef, 1));
        Observer.Observe('2', SoFromOrdinal(FldRef, 2));
        Observer.Observe('5', SoFromOrdinal(FldRef, 5));
        FldRef := RecRef.Field(Row.FieldNo(OptNoCap));
        Observer.Observe('no caption 0', SoFromOrdinal(FldRef, 0));
        Observer.Observe('no caption 2', SoFromOrdinal(FldRef, 2));
        Observer.Expect('-1', 'caption=[-1] name=[]');
        Observer.Expect('0', 'caption=[First caption] name=[Option1]');
        Observer.Expect('1', 'caption=[Second caption] name=[Option2]');
        Observer.Expect('2', 'caption=[2] name=[]');
        Observer.Expect('5', 'caption=[5] name=[]');
        Observer.Expect('no caption 0', 'caption=[Option1] name=[Option1]');
        Observer.Expect('no caption 2', 'caption=[2] name=[]');
        Observer.Verify();
    end;

    [Test]
    procedure SO_OptionField_IntegerAssigned()
    var
        Row: Record "LT SO Media Row";
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Row.Init();
        Row.Opt := 1;
        Observer.Observe('field := 1', Format(Row.Opt) + '|' + Format(Row.Opt, 0, 2) + '|' + Format(Row.Opt, 0, 9));
        Row.Opt := 5;
        Observer.Observe('field := 5', Format(Row.Opt) + '|' + Format(Row.Opt, 0, 2) + '|' + Format(Row.Opt, 0, 9));
        Row.Opt := -1;
        Observer.Observe('field := -1', Format(Row.Opt) + '|' + Format(Row.Opt, 0, 2));
        RecRef.Open(Database::"LT SO Media Row");
        FldRef := RecRef.Field(Row.FieldNo(Opt));
        FldRef.Value := 5;
        Observer.Observe('fieldref value := 5', Format(FldRef.Value()) + '|' + Format(FldRef.Value(), 0, 2));
        Observer.Observe('fieldref value 5 caption', SoFromOrdinal(FldRef, FldRef.Value()));
        Observer.Expect('field := 1', 'Second caption|1|1');
        Observer.Expect('field := 5', '5|5|5');
        Observer.Expect('field := -1', '-1|-1');
        Observer.Expect('fieldref value := 5', '5|5');
        Observer.Expect('fieldref value 5 caption', 'caption=[5] name=[]');
        Observer.Verify();
    end;
}
