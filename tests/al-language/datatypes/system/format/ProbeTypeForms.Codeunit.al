// Probe: Evaluate/Format of enums and DateFormula, InitValue of a DateFormula, Clear, CopyFilter, TableFilter,
// Format(Record) with FlowFilter / unloaded Blob, arrays of Option, ClientType and ExecutionMode members.
enum 69453 "Probe Ty Kind"
{
    Extensible = true;

    value(0; None) { Caption = 'No Kind'; }
    value(1; Alpha) { }
    value(5; "Beta Gamma") { }
}

table 69454 "Probe Ty Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; CodeF; Code[10]) { }
        field(3; TextF; Text[20]) { }
        field(4; Period; DateFormula) { InitValue = '1Y'; }
        field(5; Filt; TableFilter) { }
        field(6; Flt; Integer) { FieldClass = FlowFilter; }
        field(7; Pic; Blob) { }
        field(8; KindF; Enum "Probe Ty Kind") { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Sec; TextF) { }
    }
}

codeunit 69455 "Probe Type Forms"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Enum_FormatNineAndZeroAndTwo()
    var
        K: Enum "Probe Ty Kind";
        Observer: Codeunit "Probe Observer";
    begin
        K := K::"Beta Gamma";
        Observer.Observe('format0', Format(K));
        Observer.Observe('format2', Format(K, 0, 2));
        Observer.Observe('format9', Format(K, 0, 9));
        K := K::None;
        Observer.Observe('zeroFormat0', Format(K));
        Observer.Observe('zeroFormat9', Format(K, 0, 9));
        Observer.Expect('format0', 'Beta Gamma');
        Observer.Expect('format2', '5');
        Observer.Expect('format9', '5');
        Observer.Expect('zeroFormat0', 'No Kind');
        Observer.Expect('zeroFormat9', '0');
        Observer.Verify();
    end;

    [Test]
    procedure TableFilter_Format_Unset_AndAfterInsertGet()
    var
        Row: Record "Probe Ty Row";
        Other: Record "Probe Ty Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.Init();
        Observer.Observe('unsetFormat', Format(Row.Filt));
        Observer.Observe('unsetLength', Format(StrLen(Format(Row.Filt))));
        Row.DeleteAll();
        Row.Insert();
        Other.Get(Row.Id);
        Observer.Observe('afterRoundTripFormat', Format(Other.Filt));
        Observer.Expect('unsetFormat', '');
        Observer.Expect('unsetLength', '0');
        Observer.Expect('afterRoundTripFormat', '');
        Observer.Verify();
    end;

    local procedure SafeFormat(var Row: Record "Probe Ty Row"): Text
    var
        Result: Text;
    begin
        if TryFormat(Row, Result) then
            exit(ReplaceTabs(Result));
        exit('ERROR: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryFormat(var Row: Record "Probe Ty Row"; var Result: Text)
    begin
        Result := Format(Row);
    end;

    [Test]
    procedure FormatRecord_WithFlowFilter_BeforeAndAfterSetRange()
    var
        Row: Record "Probe Ty Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.CodeF := 'C1';
        Row.TextF := 'T1';
        Row.Insert();
        Row.Get(1);
        Observer.Observe('beforeFlowFilter', SafeFormat(Row));
        Row.SetRange(Flt, 3);
        Observer.Observe('afterFlowFilter', SafeFormat(Row));
        Row.SetRange(Flt, 3, 8);
        Observer.Observe('afterRangeFlowFilter', SafeFormat(Row));
        Observer.Expect('beforeFlowFilter', '1<TAB>C1<TAB>T1<TAB>1Y<TAB><TAB> <TAB>No Kind<TAB>0');
        Observer.Expect('afterFlowFilter', '1<TAB>C1<TAB>T1<TAB>1Y<TAB><TAB> <TAB>No Kind<TAB>0');
        Observer.Expect('afterRangeFlowFilter', '1<TAB>C1<TAB>T1<TAB>1Y<TAB><TAB> <TAB>No Kind<TAB>0');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_BlobReadFromTableNotLoaded()
    var
        Row: Record "Probe Ty Row";
        Out: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Pic.CreateOutStream(Out);
        Out.WriteText('payload');
        Row.Insert();
        Observer.Observe('afterInsertSameVariable', SafeFormat(Row));
        Clear(Row);
        Row.Get(1);
        Observer.Observe('afterGetNoCalcFields', SafeFormat(Row));
        Observer.Observe('hasValueAfterGet', Format(Row.Pic.HasValue()));
        Row.CalcFields(Pic);
        Observer.Observe('afterCalcFields', SafeFormat(Row));
        Observer.Expect('afterInsertSameVariable', '1<TAB><TAB><TAB>1Y<TAB><TAB>*<TAB>No Kind<TAB>0');
        Observer.Expect('afterGetNoCalcFields', '1<TAB><TAB><TAB>1Y<TAB><TAB>*<TAB>No Kind<TAB>0');
        Observer.Expect('hasValueAfterGet', 'Yes');
        Observer.Expect('afterCalcFields', '1<TAB><TAB><TAB>1Y<TAB><TAB>*<TAB>No Kind<TAB>0');
        Observer.Verify();
    end;

    [Test]
    procedure FormatRecord_AssignmentCopiesBlobBytes()
    var
        Row: Record "Probe Ty Row";
        Copy1: Record "Probe Ty Row";
        Out: OutStream;
        InS: InStream;
        Txt: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.Pic.CreateOutStream(Out);
        Out.WriteText('abc');
        Copy1 := Row;
        Observer.Observe('copyFormat', ReplaceTabs(Format(Copy1)));
        Copy1.CalcFields(Pic);
        Copy1.Pic.CreateInStream(InS);
        InS.ReadText(Txt);
        Observer.Observe('copyBlobText', Txt);
        Observer.Expect('copyFormat', '1<TAB><TAB><TAB>1Y<TAB><TAB>*<TAB>No Kind<TAB>0');
        Observer.Expect('copyBlobText', '');
        Observer.Verify();
    end;

    local procedure ReplaceTabs(Value: Text): Text
    var
        Tab: Text[1];
    begin
        Tab[1] := 9;
        exit(Value.Replace(Tab, '<TAB>'));
    end;
}
