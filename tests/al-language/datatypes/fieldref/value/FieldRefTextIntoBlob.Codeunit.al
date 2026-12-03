// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope. Assigning a Text (plain, empty, non-ASCII, through a Variant) and an Integer to a Blob field through FieldRef.Value, on a record that is not inserted and on an inserted one, and what the Blob then holds.
// Fixtures used: Probe Observer (codeunit 69160); own table 77811 (FC Dots Row, from record/filters/FilterDotsOnlyTypes.al); own codeunit 77813 (FieldRef Text Into Blob)
// Probe: from al-runner issue 8213, part 2 (Text into a Blob through a FieldRef). Observed on
//   Windows BC containers 27.5, 28.5 and 29.0; every literal asserted below is what BC produced. The corpus CI matrix checks it on BC on Linux.
// Facts: assigning Text through FieldRef.Value to a Blob field raises an error on every major; the text of the error differs: BC 27 'Invalid Conversion. Source: NavVariant, Destination: NavBLOB.', BC 28 and later 'The value ... can't be evaluated into type BLOB.' (guarded with #if BC28PLUS).
// BC versions: 27, 28, 29

codeunit 77813 "FieldRef Text Into Blob"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryAssign(var RecRef: RecordRef; Value: Variant)
    var
        Fld: FieldRef;
    begin
        Fld := RecRef.Field(11);
        Fld.Value := Value;
    end;

    local procedure ReadBody(var Row: Record "FC Dots Row"): Text
    var
        InS: InStream;
        Content: Text;
        Bytes: Integer;
        B: Byte;
    begin
        if not Row.Body.HasValue() then
            exit('no value');
        Row.Body.CreateInStream(InS, TextEncoding::UTF8);
        InS.ReadText(Content);
        Row.Body.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.Read(B);
            Bytes += 1;
        end;
        exit('text=' + Content + ' bytes=' + Format(Bytes));
    end;

    local procedure Unsaved(Value: Variant): Text
    var
        Row: Record "FC Dots Row";
        RecRef: RecordRef;
    begin
        RecRef.Open(Database::"FC Dots Row");
        RecRef.Init();
        if not TryAssign(RecRef, Value) then
            exit('error: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        RecRef.SetTable(Row);
        exit(ReadBody(Row));
    end;

    [Test]
    procedure FieldRefValue_TextIntoBlob_NotInserted()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Txt: Text;
    begin
        Observer.Observe('plain', Unsaved('some text'));
        Observer.Observe('empty', Unsaved(''));
        Observer.Observe('nonAscii', Unsaved('Ærø å'));
        Txt := 'via variant';
        V := Txt;
        Observer.Observe('variantText', Unsaved(V));
        Observer.Observe('integer', Unsaved(42));
#if BC28PLUS
        Observer.Expect('plain', 'error: The value "some text" can''t be evaluated into type BLOB. | Evaluate:Argument');
#else
        Observer.Expect('plain', 'error: Invalid Conversion. Source: NavVariant, Destination: NavBLOB. | Argument');
#endif
#if BC28PLUS
        Observer.Expect('empty', 'error: The value "" can''t be evaluated into type BLOB. | Evaluate:Argument');
#else
        Observer.Expect('empty', 'error: Invalid Conversion. Source: NavVariant, Destination: NavBLOB. | Argument');
#endif
#if BC28PLUS
        Observer.Expect('nonAscii', 'error: The value "Ærø å" can''t be evaluated into type BLOB. | Evaluate:Argument');
#else
        Observer.Expect('nonAscii', 'error: Invalid Conversion. Source: NavVariant, Destination: NavBLOB. | Argument');
#endif
#if BC28PLUS
        Observer.Expect('variantText', 'error: The value "via variant" can''t be evaluated into type BLOB. | Evaluate:Argument');
#else
        Observer.Expect('variantText', 'error: Invalid Conversion. Source: NavVariant, Destination: NavBLOB. | Argument');
#endif
#if BC28PLUS
        Observer.Expect('integer', 'error: The value "42" can''t be evaluated into type BLOB. | Evaluate:Argument');
#else
        Observer.Expect('integer', 'error: Invalid Conversion. Source: NavVariant, Destination: NavBLOB. | Argument');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure FieldRefValue_TextIntoBlob_InsertedThenModified()
    var
        Row: Record "FC Dots Row";
        RecRef: RecordRef;
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        RecRef.Open(Database::"FC Dots Row");
        RecRef.Init();
        RecRef.Field(1).Value := 'K1';
        RecRef.Insert();
        if TryAssign(RecRef, 'stored text') then begin
            RecRef.Modify();
            Row.Get('K1');
            Observer.Observe('afterGet', ReadBody(Row));
            Row.CalcFields(Body);
            Observer.Observe('afterCalcFields', ReadBody(Row));
        end else
            Observer.Observe('assign', 'error: ' + GetLastErrorText());
#if BC28PLUS
        Observer.Expect('assign', 'error: The value "stored text" can''t be evaluated into type BLOB.');
#else
        Observer.Expect('assign', 'error: Invalid Conversion. Source: NavVariant, Destination: NavBLOB.');
#endif
        Observer.Verify();
    end;

    local procedure Seed()
    var
        Parent: Record "LT DI FW Parent";
        Child: Record "LT DI FW Child";
        LogRow: Record "LT DI FW Log";
        CopyRow: Record "LT DI FW Copy";
    begin
        Parent.DeleteAll(false);
        Child.DeleteAll(false);
        LogRow.DeleteAll(false);
        CopyRow.DeleteAll(false);
        AddParent(1, 'P1');
        AddParent(2, 'P2');
        AddParent(3, 'P3');
        AddChild(1, 1, 'A', 10, 20260110D);
        AddChild(2, 1, 'B', 20, 20260210D);
        AddChild(3, 1, 'C', 30, 20260310D);
        AddChild(4, 3, 'D', 5, 20260115D);
        LogRow.DeleteAll(false);
    end;

    local procedure AddParent(No: Integer; NewName: Text[30])
    var
        Parent: Record "LT DI FW Parent";
    begin
        Parent.Init();
        Parent."No." := No;
        Parent.Name := NewName;
        Parent.Insert(false);
    end;

    local procedure AddChild(EntryNo: Integer; ParentNo: Integer; NewCode: Text[30]; NewAmount: Decimal; PostingDate: Date)
    var
        Child: Record "LT DI FW Child";
    begin
        Child.Init();
        Child."Entry No." := EntryNo;
        Child."Parent No." := ParentNo;
        Child.Code := NewCode;
        Child.Amount := NewAmount;
        Child."Posting Date" := PostingDate;
        Child.Insert(false);
    end;

    // The CalcFormula source table: row count, then every row as entry|parent|code|amount|date.
    local procedure Src(): Text
    var
        Child: Record "LT DI FW Child";
        Result: Text;
    begin
        Result := 'n=' + Format(Child.Count());
        if Child.FindSet() then
            repeat
                Result += ';' + Format(Child."Entry No.") + '|' + Format(Child."Parent No.") + '|' + Child.Code + '|' + Format(Child.Amount, 0, 9) + '|' + Format(Child."Posting Date", 0, 9);
            until Child.Next() = 0;
        exit(Result);
    end;

    // ---- item 8: an assigned FlowField value after Init, Clear, Reset, Find, Next, Get and SetAutoCalcFields ----
    [Test]
    procedure DI_AssignedValueLifetime()
    var
        Observer: Codeunit "Probe Observer";
        Parent: Record "LT DI FW Parent";
    begin
        Seed();
        Parent.Get(1);
        Parent."Child Count" := 7;
        Parent.Init();
        Observer.Observe('Init', Format(Parent."No.") + '/' + Format(Parent."Child Count"));
        Parent.Get(1);
        Parent."Child Count" := 7;
        Clear(Parent);
        Observer.Observe('Clear', Format(Parent."No.") + '/' + Format(Parent."Child Count"));
        Parent.Get(1);
        Parent."Child Count" := 7;
        Parent.Reset();
        Observer.Observe('Reset', Format(Parent."No.") + '/' + Format(Parent."Child Count"));
        Parent.Get(1);
        Parent."Child Count" := 7;
        Parent.SetRange("No.", 1);
        Parent.Find('-');
        Observer.Observe('Find', Format(Parent."No.") + '/' + Format(Parent."Child Count"));
        Parent.Reset();
        Parent.Get(1);
        Parent."Child Count" := 7;
        Parent.Next();
        Observer.Observe('Next', Format(Parent."No.") + '/' + Format(Parent."Child Count"));
        Parent."Child Count" := 7;
        Parent.Get(1);
        Observer.Observe('Get', Format(Parent."No.") + '/' + Format(Parent."Child Count"));
        Parent."Child Count" := 7;
        Parent.Get(3);
        Observer.Observe('Get other', Format(Parent."No.") + '/' + Format(Parent."Child Count"));
        Clear(Parent);
        Parent.SetAutoCalcFields("Child Count");
        Parent.Get(1);
        Parent."Child Count" := 7;
        Observer.Observe('auto assigned', Format(Parent."Child Count"));
        Parent.Get(1);
        Observer.Observe('auto Get', Format(Parent."Child Count"));
        Parent."Child Count" := 7;
        Parent.SetRange("No.", 1, 3);
        Parent.FindFirst();
        Observer.Observe('auto FindFirst', Format(Parent."No.") + '/' + Format(Parent."Child Count"));
        Parent."Child Count" := 7;
        Parent.Next();
        Observer.Observe('auto Next', Format(Parent."No.") + '/' + Format(Parent."Child Count"));
        Parent."Child Count" := 7;
        Parent.Modify();
        Observer.Observe('auto after Modify', Format(Parent."Child Count"));
        Observer.Observe('src after', Src());
        Observer.Expect('Init', '1/0');
        Observer.Expect('Clear', '0/0');
        Observer.Expect('Reset', '1/7');
        Observer.Expect('Find', '1/0');
        Observer.Expect('Next', '2/0');
        Observer.Expect('Get', '1/0');
        Observer.Expect('Get other', '3/0');
        Observer.Expect('auto assigned', '7');
        Observer.Expect('auto Get', '3');
        Observer.Expect('auto FindFirst', '1/3');
        Observer.Expect('auto Next', '2/0');
        Observer.Expect('auto after Modify', '7');
        Observer.Expect('src after', 'n=4;1|1|A|10|2026-01-10;2|1|B|20|2026-02-10;3|1|C|30|2026-03-10;4|3|D|5|2026-01-15');
        Observer.Verify();
    end;
}
