// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setautocalcfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67159 "LT TB Row"
// Probe: temporary records with a Blob field. (1) SetAutoCalcFields(Blob) on a temporary record, then Find, FindFirst, Get and FindSet: is the Blob loaded or empty,
// its Length and HasValue; (2) the Blob Length after a temporary Insert, after a Modify, and after Get without and with CalcFields; (3) the same on a real table
// row for comparison. Object ids 67159 - 67160.

codeunit 56615 "LT TB Temporary Blob General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Put(var Row: Record "LT TB Row"; Value: Text)
    var
        OutS: OutStream;
    begin
        Row.Data.CreateOutStream(OutS);
        OutS.WriteText(Value);
    end;

    // al-runner issue 6434 (writer Y12): Target.Data := Source.Data where Source is a temporary row that was inserted and read back.
    // What the copy holds: HasValue, Length and the text read from it.
    local procedure Copied(var Target: Record "LT TB Row" temporary): Text
    var
        InS: InStream;
        T: Text;
        Head: Text;
    begin
        // HasValue and Length first: creating the stream must not decide what they report.
        Head := 'has=' + Format(Target.Data.HasValue()) + '|len=' + Format(Target.Data.Length());
        Target.Data.CreateInStream(InS);
        InS.ReadText(T);
        exit(Head + '|text=' + T);
    end;

    local procedure InsertY12(var Row: Record "LT TB Row" temporary)
    begin
        Row.Init();
        Row.Id := 1;
        Put(Row, 'mdi test image');
        Row.Insert(false);
    end;

    [Test]
    procedure Y12_BlobCopy_InMemoryOnly()
    var
        Row: Record "LT TB Row" temporary;
        Target: Record "LT TB Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Put(Row, 'mdi test image');
        Target.Data := Row.Data;
        Observer.Observe('copy', Copied(Target));
        Observer.Expect('copy', 'has=Yes|len=14|text=mdi test image');
        Observer.Verify();
    end;

    [Test]
    procedure Y12_BlobCopy_ViaRecordRefTempBlob()
    var
        Row: Record "LT TB Row" temporary;
        TempBlob: Codeunit "Temp Blob";
        RecRef: RecordRef;
        InS: InStream;
        T: Text;
        Observer: Codeunit "Probe Observer";
    begin
        InsertY12(Row);
        Row.FindSet();
        RecRef.GetTable(Row);
        TempBlob.FromRecordRef(RecRef, Row.FieldNo(Data));
        Observer.Observe('tempblob_has', Format(TempBlob.HasValue()));
        Observer.Observe('tempblob_len', Format(TempBlob.Length()));
        TempBlob.CreateInStream(InS);
        InS.ReadText(T);
        Observer.Observe('tempblob_text', T);
        Observer.Expect('tempblob_has', 'Yes');
        Observer.Expect('tempblob_len', '14');
        Observer.Expect('tempblob_text', 'mdi test image');
        Observer.Verify();
    end;
}
