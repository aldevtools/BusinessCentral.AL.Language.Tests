// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setautocalcfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67159 "LT TB Row"
// Probe: temporary records with a Blob field. (1) SetAutoCalcFields(Blob) on a temporary record, then Find, FindFirst, Get and FindSet: is the Blob loaded or empty,
// its Length and HasValue; (2) the Blob Length after a temporary Insert, after a Modify, and after Get without and with CalcFields; (3) the same on a real table
// row for comparison. Object ids 67159 - 67160.

codeunit 56616 "LT TB Temporary Blob Insert"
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
    procedure Y12_BlobCopy_AfterInsertOnly()
    var
        Row: Record "LT TB Row" temporary;
        Target: Record "LT TB Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        InsertY12(Row);
        Target.Data := Row.Data;
        Observer.Observe('copy', Copied(Target));
        Observer.Expect('copy', 'has=Yes|len=14|text=mdi test image');
        Observer.Verify();
    end;

    [Test]
    procedure Y12_BlobCopy_CopyThenInsertTarget()
    var
        Row: Record "LT TB Row" temporary;
        Target: Record "LT TB Row" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        InsertY12(Row);
        Row.FindFirst();
        Target.Id := 2;
        Target.Data := Row.Data;
        Target.Insert();
        Target.Get(2);
        Target.CalcFields(Data);
        Observer.Observe('target_read_back', Copied(Target));
        Observer.Expect('target_read_back', 'has=No|len=0|text=');
        Observer.Verify();
    end;
}
