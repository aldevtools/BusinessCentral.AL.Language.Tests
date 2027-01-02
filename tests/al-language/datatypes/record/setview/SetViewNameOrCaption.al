// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setview-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160)
// Area: which field SetView takes for a word that is the name of one field and the caption of another, in both orders of declaration, in WHERE
//   and in SORTING; a view with two ORDER or two VERSION parts; SORTING of a FlowField. Each view runs on a Record, a temporary Record,
//   a RecordRef and a RecordRef of a temporary Record. Each has a filter before the call, so a raise shows that it keeps it.
//   The other rules of a view text are in SetViewMalformedFieldKinds.al.
// BC versions: 27.5+

// local object: the tests assert its field names, captions and their order.
table 99963 "REC SetView Word Row"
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

codeunit 99964 "REC SetView Word Tests"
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
        Observer.Expect('Record', Expected);
        Observer.Expect('temporary Record', Expected);
        Observer.Expect('RecordRef', Expected);
        Observer.Expect('temporary RecordRef', Expected);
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
    procedure SetView_Where_NameOfALaterField_CaptionOfAnEarlier()
    // CLAIM: a word in WHERE that is the caption of field 2 and the name of field 3: which field gets the filter.
    begin
        Initialize();
        Observe('WHERE(Bravo=CONST(X))');
        ExpectAll('?');
    end;

    [Test]
    procedure SetView_Where_NameOfAnEarlierField_CaptionOfALater()
    // CLAIM: a word in WHERE that is the name of field 4 and the caption of field 5: which field gets the filter.
    begin
        Initialize();
        Observe('WHERE(Delta=CONST(X))');
        ExpectAll('?');
    end;

    [Test]
    procedure SetView_Where_CaptionOnly()
    // CLAIM: a word in WHERE that is only a caption, of field 3: the control for the two words above.
    begin
        Initialize();
        Observe('WHERE(Charlie=CONST(X))');
        ExpectAll('?');
    end;

    [Test]
    procedure SetView_Sorting_NameOfALaterField_CaptionOfAnEarlier()
    // CLAIM: a word in SORTING that is the caption of field 2 and the name of field 3: which key is set.
    begin
        Initialize();
        Observe('SORTING(Bravo)');
        ExpectAll('?');
    end;

    [Test]
    procedure SetView_Sorting_NameOfAnEarlierField_CaptionOfALater()
    // CLAIM: a word in SORTING that is the name of field 4 and the caption of field 5: which key is set.
    begin
        Initialize();
        Observe('SORTING(Delta)');
        ExpectAll('?');
    end;

    [Test]
    procedure SetView_TwoOrderParts_DescendingLast()
    // CLAIM: a view with ORDER(Ascending) and then ORDER(Descending).
    begin
        Initialize();
        Observe('SORTING(Alpha) ORDER(Ascending) ORDER(Descending)');
        ExpectAll('?');
    end;

    [Test]
    procedure SetView_TwoOrderParts_AscendingLast()
    // CLAIM: a view with ORDER(Descending) and then ORDER(Ascending).
    begin
        Initialize();
        Observe('SORTING(Alpha) ORDER(Descending) ORDER(Ascending)');
        ExpectAll('?');
    end;

    [Test]
    procedure SetView_TwoVersionParts()
    // CLAIM: a view with two VERSION parts.
    begin
        Initialize();
        Observe('VERSION(1) VERSION(1) SORTING(Alpha)');
        ExpectAll('?');
    end;

    [Test]
    procedure SetView_Sorting_FlowField()
    // CLAIM: SORTING of a FlowField, which no key holds.
    begin
        Initialize();
        Observe('SORTING(Qty)');
        ExpectAll('?');
    end;

    [Test]
    procedure SetView_Sorting_FlowFieldWithWhere()
    // CLAIM: SORTING of a FlowField beside a WHERE.
    begin
        Initialize();
        Observe('SORTING(Qty) WHERE(Alpha=CONST(X))');
        ExpectAll('?');
    end;
}
