// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setview-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160)
// Area: which field SetView takes for a word that is the name of one field and the caption of another, in both orders of declaration, in WHERE
//   and in SORTING; a view with two ORDER or two VERSION parts; SORTING of a FlowField. Each view runs on a Record, a temporary Record,
//   a RecordRef and a RecordRef of a temporary Record. Each has a filter before the call, so a raise shows that it keeps it.
//   The other rules of a view text are in SetViewMalformedFieldKinds.al.
// Facts: the name of a field goes before the caption of another, whichever is declared first. A second ORDER or VERSION raises. A stored
//   record takes SORTING of a FlowField, a temporary one raises. A call that raises keeps the filter and the order from before.
// BC versions: 27.5+

// local object: the tests assert its field names, captions and their order.
table 78894 "REC SetView Word Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Alpha; Code[10]) { Caption = 'Bravo'; }
        field(3; Bravo; Code[10]) { Caption = 'Charlie'; }
        field(4; Delta; Code[10]) { Caption = 'Echo'; }
        field(5; Foxtrot; Code[10]) { Caption = 'Delta'; }
        field(6; Qty; Integer) { FieldClass = FlowField; CalcFormula = count("REC SetView Word Row"); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(AlphaKey; Alpha) { }
        key(BravoKey; Bravo) { }
        key(DeltaKey; Delta) { }
        key(FoxtrotKey; Foxtrot) { }
    }
}

codeunit 78895 "REC SetView Word Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Row: Record "REC SetView Word Row";
    begin
        Row.DeleteAll();
        Clear(Observer);
    end;

    // The view and the error of `View` on the four receivers, each with the filter Id = 9 and the order of Id before the call.
    local procedure Observe(View: Text)
    var
        Row: Record "REC SetView Word Row";
        TempRow: Record "REC SetView Word Row" temporary;
        Ref: RecordRef;
    begin
        Row.SetRange(Id, 9);
        Observer.Observe('Record', Result(TrySetView(Row, View)) + Row.GetView());
        TempRow.SetRange(Id, 9);
        Observer.Observe('temporary Record', Result(TrySetView(TempRow, View)) + TempRow.GetView());
        Row.Reset();
        Row.SetRange(Id, 9);
        Ref.GetTable(Row);
        Observer.Observe('RecordRef', Result(TrySetRefView(Ref, View)) + Ref.GetView());
        TempRow.Reset();
        TempRow.SetRange(Id, 9);
        Clear(Ref);
        Ref.GetTable(TempRow);
        Observer.Observe('temporary RecordRef', Result(TrySetRefView(Ref, View)) + Ref.GetView());
    end;

    local procedure ExpectAll(Expected: Text)
    begin
        ExpectStoredAndTemporary(Expected, Expected);
    end;

    local procedure ExpectStoredAndTemporary(Stored: Text; Temporary: Text)
    begin
        Observer.Expect('Record', Stored);
        Observer.Expect('temporary Record', Temporary);
        Observer.Expect('RecordRef', Stored);
        Observer.Expect('temporary RecordRef', Temporary);
        Observer.Verify();
    end;

    local procedure Result(Ok: Boolean): Text
    begin
        if Ok then
            exit('');
        exit('error ' + GetLastErrorCode() + ' ' + GetLastErrorText() + ' | ');
    end;

    [TryFunction]
    local procedure TrySetView(var Row: Record "REC SetView Word Row"; View: Text)
    begin
        Row.SetView(View);
    end;

    [TryFunction]
    local procedure TrySetRefView(var Ref: RecordRef; View: Text)
    begin
        Ref.SetView(View);
    end;

    [Test]
    procedure SetView_Where_NameOfALaterField_BeforeCaptionOfAnEarlier()
    // CLAIM: a word in WHERE that is the caption of field 2 and the name of field 3 is field 3: the name goes before the caption.
    begin
        Initialize();
        Observe('WHERE(Bravo=CONST(X))');
        ExpectAll('VERSION(1) SORTING(Id) WHERE(Charlie=FILTER(X))');
    end;

    [Test]
    procedure SetView_Where_NameOfAnEarlierField_BeforeCaptionOfALater()
    // CLAIM: a word in WHERE that is the name of field 4 and the caption of field 5 is field 4: the name goes before the caption.
    begin
        Initialize();
        Observe('WHERE(Delta=CONST(X))');
        ExpectAll('VERSION(1) SORTING(Id) WHERE(Echo=FILTER(X))');
    end;

    [Test]
    procedure SetView_Where_CaptionOnly_IsThatField()
    // CLAIM: a word in WHERE that is only a caption is the field with that caption. The control for the two words above.
    begin
        Initialize();
        Observe('WHERE(Charlie=CONST(X))');
        ExpectAll('VERSION(1) SORTING(Id) WHERE(Charlie=FILTER(X))');
    end;

    [Test]
    procedure SetView_Sorting_NameOfALaterField_BeforeCaptionOfAnEarlier()
    // CLAIM: a word in SORTING that is the caption of field 2 and the name of field 3 is field 3.
    begin
        Initialize();
        Observe('SORTING(Bravo)');
        ExpectAll('VERSION(1) SORTING(Charlie)');
    end;

    [Test]
    procedure SetView_Sorting_NameOfAnEarlierField_BeforeCaptionOfALater()
    // CLAIM: a word in SORTING that is the name of field 4 and the caption of field 5 is field 4.
    begin
        Initialize();
        Observe('SORTING(Delta)');
        ExpectAll('VERSION(1) SORTING(Echo)');
    end;

    [Test]
    procedure SetView_TwoOrderParts_DescendingLast_Raises()
    // CLAIM: ORDER(Ascending) and then ORDER(Descending) raises and keeps the view from before.
    begin
        Initialize();
        Observe('SORTING(Alpha) ORDER(Ascending) ORDER(Descending)');
        ExpectAll('error DB:Ok Invalid expression of type: table view.\SORTING(Alpha) ORDER(Ascending) ORDER(Descending) | VERSION(1) SORTING(Id) WHERE(Id=FILTER(9))');
    end;

    [Test]
    procedure SetView_TwoOrderParts_AscendingLast_Raises()
    // CLAIM: ORDER(Descending) and then ORDER(Ascending) raises and keeps the view from before.
    begin
        Initialize();
        Observe('SORTING(Alpha) ORDER(Descending) ORDER(Ascending)');
        ExpectAll('error DB:Ok Invalid expression of type: table view.\SORTING(Alpha) ORDER(Descending) ORDER(Ascending) | VERSION(1) SORTING(Id) WHERE(Id=FILTER(9))');
    end;

    [Test]
    procedure SetView_TwoVersionParts_Raises()
    // CLAIM: two VERSION parts raise and keep the view from before.
    begin
        Initialize();
        Observe('VERSION(1) VERSION(1) SORTING(Alpha)');
        ExpectAll('error DB:Ok Invalid expression of type: table view.\VERSION(1) VERSION(1) SORTING(Alpha) | VERSION(1) SORTING(Id) WHERE(Id=FILTER(9))');
    end;

    [Test]
    procedure SetView_Sorting_FlowField_RaisesOnlyWhenTemporary()
    // CLAIM: SORTING of a FlowField, which no key holds, is taken by a stored record and raises for a temporary one.
    begin
        Initialize();
        Observe('SORTING(Qty)');
        ExpectStoredAndTemporary('VERSION(1) SORTING(Qty)', 'error DB:Ok Sorting cannot be done based on the Qty field(s) in the REC SetView Word Row table. | VERSION(1) SORTING(Id) WHERE(Id=FILTER(9))');
    end;

    [Test]
    procedure SetView_Sorting_FlowFieldWithWhere_RaisesOnlyWhenTemporary()
    // CLAIM: the same beside a WHERE: the temporary record keeps the whole view from before.
    begin
        Initialize();
        Observe('SORTING(Qty) WHERE(Alpha=CONST(X))');
        ExpectStoredAndTemporary('VERSION(1) SORTING(Qty) WHERE(Bravo=FILTER(X))', 'error DB:Ok Sorting cannot be done based on the Qty field(s) in the REC SetView Word Row table. | VERSION(1) SORTING(Id) WHERE(Id=FILTER(9))');
    end;
}
