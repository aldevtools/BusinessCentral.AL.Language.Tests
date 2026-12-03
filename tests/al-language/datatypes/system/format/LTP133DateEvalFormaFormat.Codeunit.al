// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-dmy2date-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); declares enum 74044, table 74045
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: DMY2Date with one or two arguments (day, then day and month; the rest comes from today or from WorkDate, compared as relations, never as dates of today); Evaluate of decimal-looking text into Integer and BigInteger; Format of a Record with a field of every scalar type (defaults, filled, temporary, with a length, with standard formats)
// BC versions: 29 (27 and 28 by CI)

codeunit 56985 "LT P133 Date Eval Forma Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryFormat(var Rec: Record "LT P133 All Types"; Length: Integer; Standard: Integer; var Res: Text)
    begin
        Res := Format(Rec, Length, Standard);
    end;

    local procedure FillAll(var Rec: Record "LT P133 All Types")
    var
        G: Guid;
    begin
        Rec.Id := 7;
        Rec.Txt := 'text value';
        Rec.Cd := 'CODE1';
        Rec.Dec := 2.5;
        Rec.Bool := true;
        Rec.Opt := Rec.Opt::Two;
        Rec.Kind := Rec.Kind::First;
        Rec.Dt := DMY2Date(5, 3, 2024);
        Rec.Tm := 143015T;
        Rec.DtTm := CreateDateTime(DMY2Date(5, 3, 2024), 143015T);
        Rec.Big := 123456789;
        Evaluate(G, '{12345678-1234-1234-1234-123456789012}');
        Rec.G := G;
        Rec.Dur := 90000;
        Rec.Int2 := -4;
    end;

    [Test]
    procedure P133_FormatRecord_Defaults_EachFieldType()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P133 All Types";
    begin
        Rec.DeleteAll();
        Observer.Observe('init record', Format(Rec));
        Rec.Init();
        Observer.Observe('after Init', Format(Rec));
        Rec.Id := 1;
        Observer.Observe('only id', Format(Rec));
        Rec.Insert();
        Rec.Get(1);
        Observer.Observe('after Insert and Get', Format(Rec));
        Observer.Observe('length 5', Format(Rec, 5));
        Observer.Observe('length 0', Format(Rec, 0));
        Observer.Observe('length 20', Format(Rec, 20));
        Observer.Expect('init record', '0\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Expect('after Init', '0\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Expect('only id', '1\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Expect('after Insert and Get', '1\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Expect('length 5', '1\t\t\t0');
        Observer.Expect('length 0', '1\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Expect('length 20', '1\t\t\t0\tNo\tZero\tNone\t\t');
        Observer.Verify();
    end;

    [Test]
    procedure P133_FormatRecord_FilledFields()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P133 All Types";
    begin
        Rec.DeleteAll();
        FillAll(Rec);
        Observer.Observe('filled, not inserted', Format(Rec));
        Rec.Insert();
        Rec.Get(7);
        Observer.Observe('filled, after Get', Format(Rec));
        Rec.Rid := Rec.RecordId;
        Observer.Observe('with record id', Format(Rec));
        Observer.Expect('filled, not inserted', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('filled, after Get', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('with record id', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \tLT P133 All Types: 7\t-4');
        Observer.Verify();
    end;

    [Test]
    procedure P133_FormatRecord_Temporary_AndCopies()
    var
        Observer: Codeunit "Probe Observer";
        Temp: Record "LT P133 All Types" temporary;
        Other: Record "LT P133 All Types";
    begin
        FillAll(Temp);
        Temp.Insert();
        Observer.Observe('temporary', Format(Temp));
        Other := Temp;
        Observer.Observe('copy of temporary', Format(Other));
        Temp.SetRange(Id, 99);
        Observer.Observe('temporary with filter', Format(Temp));
        Clear(Temp);
        Observer.Observe('empty after Clear', Format(Temp));
        Observer.Expect('temporary', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('copy of temporary', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('temporary with filter', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('empty after Clear', '0\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Verify();
    end;

    [Test]
    procedure P133_FormatRecord_StandardFormats()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P133 All Types";
        Res: Text;
    begin
        Rec.DeleteAll();
        FillAll(Rec);
        Observer.Observe('format 0 ok', Format(TryFormat(Rec, 0, 0, Res)));
        Observer.Observe('format 0', Res);
        Observer.Observe('format 1 ok', Format(TryFormat(Rec, 0, 1, Res)));
        Observer.Observe('format 1', Res);
        Observer.Observe('format 2 ok', Format(TryFormat(Rec, 0, 2, Res)));
        Observer.Observe('format 2', Res);
        Observer.Observe('format 9 ok', Format(TryFormat(Rec, 0, 9, Res)));
        Observer.Observe('format 9', Res);
        Observer.Observe('format 3 ok', Format(TryFormat(Rec, 0, 3, Res)));
        Observer.Observe('format 3', Res);
        Observer.Observe('format 0 length 12 ok', Format(TryFormat(Rec, 12, 0, Res)));
        Observer.Observe('format 0 length 12', Res);
        Observer.Expect('format 0 ok', 'Yes');
        Observer.Expect('format 0', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('format 1 ok', 'Yes');
        Observer.Expect('format 1', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('format 2 ok', 'Yes');
        Observer.Expect('format 2', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('format 9 ok', 'Yes');
        Observer.Expect('format 9', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('format 3 ok', 'No');
        Observer.Expect('format 3', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('format 0 length 12 ok', 'Yes');
        Observer.Expect('format 0 length 12', '7\ttext value');
        Observer.Verify();
    end;

    [Test]
    procedure NP3_FormatRecord_StandardFormats_0And9()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P133 All Types";
    begin
        Rec.DeleteAll();
        Observer.Observe('blank_0', Format(Rec, 0, 0));
        Observer.Observe('blank_9', Format(Rec, 0, 9));
        FillAll(Rec);
        Observer.Observe('filled_0', Format(Rec, 0, 0));
        Observer.Observe('filled_9', Format(Rec, 0, 9));
        Rec.Insert();
        Rec.Get(7);
        Rec.Rid := Rec.RecordId;
        Observer.Observe('with_recordid_9', Format(Rec, 0, 9));
        Observer.Expect('blank_0', '0\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Expect('blank_9', '0\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Expect('filled_0', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('filled_9', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('with_recordid_9', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \tLT P133 All Types: 7\t-4');
        Observer.Verify();
    end;

    [Test]
    procedure NP3_FormatRecord_Temporary_AndFlowField_0And9()
    var
        Observer: Codeunit "Probe Observer";
        Temp: Record "LT P133 All Types" temporary;
        Flow: Record "LT NP3 Fmt Flow";
        Stored: Record "LT P133 All Types";
    begin
        FillAll(Temp);
        Temp.Insert();
        Observer.Observe('temporary_9', Format(Temp, 0, 9));
        Flow.DeleteAll();
        Flow.Id := 3;
        Flow.Cd := 'ABC';
        Flow.Dt := DMY2Date(5, 3, 2024);
        Flow.Amount := 12.5;
        Flow.Insert();
        Stored.DeleteAll();
        Stored.Id := 1;
        Stored.Insert();
        Stored.Id := 2;
        Stored.Insert();
        Observer.Observe('flow_0', Format(Flow, 0, 0));
        Observer.Observe('flow_9', Format(Flow, 0, 9));
        Flow.CalcFields(Total);
        Observer.Observe('flow_calculated_0', Format(Flow, 0, 0));
        Observer.Observe('flow_calculated_9', Format(Flow, 0, 9));
        Observer.Expect('temporary_9', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('flow_0', '3\tABC\t03/05/24\t12.5\t0');
        Observer.Expect('flow_9', '3\tABC\t03/05/24\t12.5\t0');
        Observer.Expect('flow_calculated_0', '3\tABC\t03/05/24\t12.5\t2');
        Observer.Expect('flow_calculated_9', '3\tABC\t03/05/24\t12.5\t2');
        Observer.Verify();
    end;

    [Test]
    procedure NP3_FormatRecordRef_StandardFormats_0And9()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT P133 All Types";
        Temp: Record "LT P133 All Types" temporary;
        Flow: Record "LT NP3 Fmt Flow";
        Stored: Record "LT P133 All Types";
        RecRef: RecordRef;
    begin
        Rec.DeleteAll();
        RecRef.GetTable(Rec);
        Observer.Observe('blank_default', Format(RecRef));
        Observer.Observe('blank_0', Format(RecRef, 0, 0));
        Observer.Observe('blank_9', Format(RecRef, 0, 9));
        FillAll(Rec);
        RecRef.GetTable(Rec);
        Observer.Observe('filled_default', Format(RecRef));
        Observer.Observe('filled_0', Format(RecRef, 0, 0));
        Observer.Observe('filled_9', Format(RecRef, 0, 9));
        FillAll(Temp);
        Temp.Insert();
        RecRef.GetTable(Temp);
        Observer.Observe('temporary_9', Format(RecRef, 0, 9));
        Flow.DeleteAll();
        Flow.Id := 3;
        Flow.Cd := 'ABC';
        Flow.Dt := DMY2Date(5, 3, 2024);
        Flow.Amount := 12.5;
        Flow.Insert();
        Stored.Id := 1;
        Stored.Insert();
        Stored.Id := 2;
        Stored.Insert();
        RecRef.GetTable(Flow);
        Observer.Observe('flow_0', Format(RecRef, 0, 0));
        Observer.Observe('flow_9', Format(RecRef, 0, 9));
        RecRef.Field(4).CalcField();
        Observer.Observe('flow_calculated_9', Format(RecRef, 0, 9));
        Observer.Expect('blank_default', '0\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Expect('blank_0', '0\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Expect('blank_9', '0\t\t\t0\tNo\tZero\tNone\t\t\t\t0\t{00000000-0000-0000-0000-000000000000}\t\t \t\t0');
        Observer.Expect('filled_default', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('filled_0', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('filled_9', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('temporary_9', '7\ttext value\tCODE1\t2.5\tYes\tTwo\tFirst Caption\t03/05/24\t 2:30:15 PM\t03/05/24 02:30 PM\t123456789\t{12345678-1234-1234-1234-123456789012}\t1 minute 30 seconds\t \t\t-4');
        Observer.Expect('flow_0', '3\tABC\t03/05/24\t12.5\t0');
        Observer.Expect('flow_9', '3\tABC\t03/05/24\t12.5\t0');
        Observer.Expect('flow_calculated_9', '3\tABC\t03/05/24\t12.5\t2');
        Observer.Verify();
    end;

    [Test]
    procedure NP3_FormatRecordRef_NotOpen()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Txt: Text;
    begin
        Txt := Format(RecRef, 0, 9);
        Observer.Observe('not_open_9', Txt);
        Txt := Format(RecRef);
        Observer.Observe('not_open_default', Txt);
        Observer.Expect('not_open_9', '');
        Observer.Expect('not_open_default', '');
        Observer.Verify();
    end;
}
