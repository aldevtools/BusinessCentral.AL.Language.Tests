// local object: the pages, the report, the holder codeunits and the events are the holders under test
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160); tables "LT BCP Other" (97752), "ALT Blob" (60008)
// Area: page and report records, a SingleInstance codeunit record, a global Variant,
//   a Variant in an array, records in a List and a Dictionary, event subscribers, a stream of another codeunit,
//   RecordRef.Duplicate, a Code primary key.
// Probe: written against real BC for al-runner issue 6924. Related pin: streams/TempBlobEmptyInsertShare.al.
// Facts: a temporary row is inserted while its Blob is empty, another holder of that Blob exists, then the same record
//   variable moves to another key, writes text into its Blob and (mostly) inserts again. What the holder and the rows
//   hold afterwards. '0' = a row (or a holder) without a Blob value, '-' = no row, else the text of the Blob.
// What BC did (28.5): each holder keeps the empty Blob and the rows stay empty.
// BC versions: 27.5+

codeunit 90306 "LT TBH More Holders"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT TBH Lib";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure PageRecordCopy()
    begin
        Observer.Observe('result', PageRecordCopyCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure PageRecordCopyCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        P: Page "LT TBH Temp Page";
    begin
        Lib.InsertEmpty(R, 3);
        P.KeepCopy(R);
        Lib.MoveAndWrite(R);
        exit('H=' + P.InHand() + ' R=' + Finish(R));
    end;

    [Test]
    procedure PageRecordShared()
    begin
        Observer.Observe('result', PageRecordSharedCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure PageRecordSharedCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        P: Page "LT TBH Temp Page";
    begin
        Lib.InsertEmpty(R, 3);
        P.ShareRow1(R);
        Lib.MoveAndWrite(R);
        exit('H=' + P.InHand() + ' R=' + Finish(R));
    end;

    [Test]
    procedure PageRecordWrites()
    begin
        Observer.Observe('result', PageRecordWritesCell());
        Observer.Expect('result', '000X');
        Observer.Verify();
    end;

    local procedure PageRecordWritesCell(): Text
    var
        P: Page "LT TBH Temp Page";
    begin
        exit(P.WriteOwn());
    end;

    [Test]
    procedure PageRecordWritesInPlace()
    begin
        Observer.Observe('result', PageRecordWritesInPlaceCell());
        Observer.Expect('result', '000X');
        Observer.Verify();
    end;

    local procedure PageRecordWritesInPlaceCell(): Text
    var
        P: Page "LT TBH Temp Page";
    begin
        exit(P.WriteOwnInPlace());
    end;

    [Test]
    [HandlerFunctions('CloseHandedPage')]
    procedure HandedPageRecordWrites()
    begin
        Observer.Observe('result', HandedPageRecordWritesCell());
        Observer.Expect('result', '000X');
        Observer.Verify();
    end;

    local procedure HandedPageRecordWritesCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Keep: Codeunit "LT TBH Keep";
    begin
        Keep.SetPageWrites(true);
        Page.RunModal(Page::"LT TBH Handed Page", R);
        exit(Lib.Rows(R, 4));
    end;

    [Test]
    [HandlerFunctions('CloseHandedPage')]
    procedure HandedPageOpenWhileSourceWrites()
    begin
        Observer.Observe('result', HandedPageOpenWhileSourceWritesCell());
        Observer.Expect('result', '000X');
        Observer.Verify();
    end;

    local procedure HandedPageOpenWhileSourceWritesCell(): Text
    var
        Keep: Codeunit "LT TBH Keep";
    begin
        Keep.SetPageWrites(false);
        exit(Keep.RunPageOnSource());
    end;

    [Test]
    procedure ReportItemCopy()
    begin
        Observer.Observe('result', ReportItemCopyCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure ReportItemCopyCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Rep: Report "LT TBH Item Report";
    begin
        Lib.InsertEmpty(R, 3);
        Rep.KeepCopy(R);
        Lib.MoveAndWrite(R);
        exit('H=' + Rep.InHand() + ' R=' + Finish(R));
    end;

    [Test]
    procedure ReportItemShared()
    begin
        Observer.Observe('result', ReportItemSharedCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure ReportItemSharedCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Rep: Report "LT TBH Item Report";
    begin
        Lib.InsertEmpty(R, 3);
        Rep.ShareRow1(R);
        Lib.MoveAndWrite(R);
        exit('H=' + Rep.InHand() + ' R=' + Finish(R));
    end;

    [Test]
    procedure ReportItemWrites()
    begin
        Observer.Observe('result', ReportItemWritesCell());
        Observer.Expect('result', '000X');
        Observer.Verify();
    end;

    local procedure ReportItemWritesCell(): Text
    var
        Rep: Report "LT TBH Item Report";
    begin
        Rep.SetFillInRun();
        Rep.RunModal();
        exit(Rep.SeenRows());
    end;

    [Test]
    procedure ReportItemWritesInPlace()
    begin
        Observer.Observe('result', ReportItemWritesInPlaceCell());
        Observer.Expect('result', '000X');
        Observer.Verify();
    end;

    local procedure ReportItemWritesInPlaceCell(): Text
    var
        Rep: Report "LT TBH Item Report";
    begin
        exit(Rep.WriteOwnInPlace());
    end;

    [Test]
    procedure ReportVariableAfterRun()
    begin
        Observer.Observe('result', ReportVariableAfterRunCell());
        Observer.Expect('result', '');
        Observer.Verify();
    end;

    local procedure ReportVariableAfterRunCell(): Text
    var
        Rep: Report "LT TBH Item Report";
    begin
        Rep.SetFillInRun();
        Rep.Run();
        exit(Rep.SeenRows());
    end;

    [Test]
    procedure SingleInstanceRecordCopy()
    begin
        Observer.Observe('result', SingleInstanceRecordCopyCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure SingleInstanceRecordCopyCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Keep: Codeunit "LT TBH Keep";
    begin
        Lib.InsertEmpty(R, 3);
        Keep.KeepRecord(R);
        Lib.MoveAndWrite(R);
        exit('H=' + Keep.RecordInHand() + ' R=' + Finish(R));
    end;

    [Test]
    procedure SingleInstanceRecordShared()
    begin
        Observer.Observe('result', SingleInstanceRecordSharedCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure SingleInstanceRecordSharedCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Keep: Codeunit "LT TBH Keep";
    begin
        Lib.InsertEmpty(R, 3);
        Keep.ShareRow1(R);
        Lib.MoveAndWrite(R);
        exit('H=' + Keep.RecordInHand() + ' R=' + Finish(R));
    end;

    [Test]
    procedure SingleInstanceRecordWrites()
    begin
        Observer.Observe('result', SingleInstanceRecordWritesCell());
        Observer.Expect('result', '000X');
        Observer.Verify();
    end;

    local procedure SingleInstanceRecordWritesCell(): Text
    var
        Keep: Codeunit "LT TBH Keep";
    begin
        exit(Keep.WriteOwn());
    end;

    [Test]
    procedure GlobalVariantOfAnotherCodeunit()
    begin
        Observer.Observe('result', GlobalVariantOfAnotherCodeunitCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure GlobalVariantOfAnotherCodeunitCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Keep: Codeunit "LT TBH Keep";
    begin
        Lib.InsertEmpty(R, 3);
        Keep.KeepVariant(R);
        Lib.MoveAndWrite(R);
        exit('H=' + Keep.VariantInHand() + ' R=' + Finish(R));
    end;

    [Test]
    procedure VariantInAnArray()
    begin
        Observer.Observe('result', VariantInAnArrayCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure VariantInAnArrayCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        R5: Record "LT BCP Other" temporary;
        V: array[2] of Variant;
    begin
        Lib.InsertEmpty(R, 3);
        V[2] := R;
        Lib.MoveAndWrite(R);
        R5 := V[2];
        exit(Lib.After(R5, R));
    end;

    [Test]
    procedure CodeunitInAList()
    begin
        Observer.Observe('result', CodeunitInAListCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure CodeunitInAListCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Box: Codeunit "LT TBH Box";
        Boxes: List of [Codeunit "LT TBH Box"];
    begin
        Lib.InsertEmpty(R, 3);
        Box.Keep(R);
        Boxes.Add(Box);
        Lib.MoveAndWrite(R);
        exit('H=' + Boxes.Get(1).InHand() + ' R=' + Finish(R));
    end;

    [Test]
    procedure CodeunitInADictionary()
    begin
        Observer.Observe('result', CodeunitInADictionaryCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure CodeunitInADictionaryCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Box: Codeunit "LT TBH Box";
        Boxes: Dictionary of [Integer, Codeunit "LT TBH Box"];
    begin
        Lib.InsertEmpty(R, 3);
        Box.Keep(R);
        Boxes.Add(1, Box);
        Lib.MoveAndWrite(R);
        exit('H=' + Boxes.Get(1).InHand() + ' R=' + Finish(R));
    end;

    [Test]
    procedure SubscriberWritesThroughVar()
    begin
        Observer.Observe('result', SubscriberWritesThroughVarCell());
        Observer.Expect('result', '000X');
        Observer.Verify();
    end;

    local procedure SubscriberWritesThroughVarCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Events: Codeunit "LT TBH Events";
        Result: Text;
    begin
        Lib.InsertEmpty(R, 3);
        Events.OnHandOver(R, Result);
        exit(Result);
    end;

    [Test]
    procedure SubscriberHoldsAByValueCopy()
    begin
        Observer.Observe('result', SubscriberHoldsAByValueCopyCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure SubscriberHoldsAByValueCopyCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Events: Codeunit "LT TBH Events";
        Result: Text;
    begin
        Lib.InsertEmpty(R, 3);
        Events.OnHandOverWithCopy(R, R, Result);
        exit(Result);
    end;

    [Test]
    procedure SubscriberKeptAByValueCopy()
    begin
        Observer.Observe('result', SubscriberKeptAByValueCopyCell());
        Observer.Expect('result', 'H=0 R=000X');
        Observer.Verify();
    end;

    local procedure SubscriberKeptAByValueCopyCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Events: Codeunit "LT TBH Events";
        Keep: Codeunit "LT TBH Keep";
    begin
        Lib.InsertEmpty(R, 3);
        Events.OnKeep(R);
        Lib.MoveAndWrite(R);
        exit('H=' + Keep.RecordInHand() + ' R=' + Finish(R));
    end;

    [Test]
    procedure InStreamOfAnotherCodeunit()
    begin
        Observer.Observe('result', InStreamOfAnotherCodeunitCell());
        Observer.Expect('result', 'I= R=000X');
        Observer.Verify();
    end;

    local procedure InStreamOfAnotherCodeunitCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        Keep: Codeunit "LT TBH Keep";
    begin
        Lib.InsertEmpty(R, 3);
        Keep.KeepStream(R);
        Lib.MoveAndWrite(R);
        exit('I=' + Keep.StreamText() + ' R=' + Finish(R));
    end;

    [Test]
    procedure RecordRefDuplicate()
    begin
        Observer.Observe('result', RecordRefDuplicateCell());
        Observer.Expect('result', 'R=000X F=000X G=000X');
        Observer.Verify();
    end;

    local procedure RecordRefDuplicateCell(): Text
    var
        R: Record "LT BCP Other" temporary;
        RecRef: RecordRef;
        RecRef2: RecordRef;
    begin
        Lib.InsertEmpty(R, 3);
        RecRef.GetTable(R);
        RecRef2 := RecRef.Duplicate();
        Lib.MoveAndWrite(R);
        exit('R=' + Finish(R) + ' F=' + Lib.RefRows(RecRef) + ' G=' + Lib.RefRows(RecRef2));
    end;

    [Test]
    procedure CodeKeyOpenInStream()
    begin
        Observer.Observe('result', CodeKeyOpenInStreamCell());
        Observer.Expect('result', 'I= R=0X');
        Observer.Verify();
    end;

    local procedure CodeKeyOpenInStreamCell(): Text
    var
        R: Record "ALT Blob" temporary;
        I: InStream;
        O: OutStream;
        T: Text;
    begin
        R."Code" := 'A';
        R.Insert();
        R.Data.CreateInStream(I, TextEncoding::UTF8);
        R."Code" := 'B';
        R.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText('X');
        I.ReadText(T);
        R.Insert();
        exit('I=' + T + ' R=' + CodeRow(R, 'A') + CodeRow(R, 'B'));
    end;

    local procedure CodeRow(var R: Record "ALT Blob" temporary; K: Code[20]) T: Text
    var
        I: InStream;
    begin
        R.Get(K);
        R.CalcFields(Data);
        if not R.Data.HasValue() then
            exit('0');
        R.Data.CreateInStream(I, TextEncoding::UTF8);
        I.ReadText(T);
    end;

    local procedure Finish(var R: Record "LT BCP Other" temporary): Text
    begin
        R.Insert();
        exit(Lib.Rows(R, 4));
    end;

    [ModalPageHandler]
    procedure CloseHandedPage(var HandedPage: TestPage "LT TBH Handed Page")
    begin
        HandedPage.OK().Invoke();
    end;
}

// Global holders of another codeunit.
codeunit 90307 "LT TBH Keep"
{
    SingleInstance = true;

    var
        KeptRec: Record "LT BCP Other" temporary;
        Source: Record "LT BCP Other" temporary;
        Lib: Codeunit "LT TBH Lib";
        KeptVariant: Variant;
        KeptStream: InStream;
        PageShouldWrite: Boolean;

    procedure KeepRecord(var R: Record "LT BCP Other" temporary)
    begin
        KeptRec := R;
    end;

    procedure ShareRow1(var R: Record "LT BCP Other" temporary)
    begin
        KeptRec.Copy(R, true);
        KeptRec.Get(1);
    end;

    procedure RecordInHand(): Text
    begin
        exit(Lib.InHand(KeptRec));
    end;

    procedure KeepVariant(V: Variant)
    begin
        KeptVariant := V;
    end;

    procedure VariantInHand(): Text
    var
        R: Record "LT BCP Other" temporary;
    begin
        R := KeptVariant;
        exit(Lib.InHand(R));
    end;

    procedure KeepStream(var R: Record "LT BCP Other" temporary)
    begin
        R.Data.CreateInStream(KeptStream, TextEncoding::UTF8);
    end;

    procedure StreamText() T: Text
    begin
        KeptStream.ReadText(T);
    end;

    procedure WriteOwn(): Text
    var
        O: OutStream;
    begin
        KeptRec.Reset();
        KeptRec.DeleteAll();
        Clear(KeptRec);
        Lib.InsertEmpty(KeptRec, 3);
        KeptRec.Key1 := 4;
        KeptRec.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText('X');
        KeptRec.Insert();
        exit(Lib.Rows(KeptRec, 4));
    end;

    procedure SetPageWrites(Value: Boolean)
    begin
        PageShouldWrite := Value;
    end;

    procedure PageWrites(): Boolean
    begin
        exit(PageShouldWrite);
    end;

    // Three empty rows in the source; the page opened on it lets this variable write row 4, not its own.
    procedure RunPageOnSource(): Text
    begin
        Source.Reset();
        Source.DeleteAll();
        Clear(Source);
        Lib.InsertEmpty(Source, 3);
        Page.RunModal(Page::"LT TBH Handed Page", Source);
        exit(Lib.Rows(Source, 4));
    end;

    procedure WriteSource()
    begin
        Lib.MoveAndWrite(Source);
        Source.Insert();
    end;
}

// No SingleInstance: its instance is the holder.
codeunit 90308 "LT TBH Box"
{
    var
        Kept: Record "LT BCP Other" temporary;
        Lib: Codeunit "LT TBH Lib";

    procedure Keep(var R: Record "LT BCP Other" temporary)
    begin
        Kept := R;
    end;

    procedure InHand(): Text
    begin
        exit(Lib.InHand(Kept));
    end;
}

codeunit 90309 "LT TBH Events"
{
    [IntegrationEvent(false, false)]
    procedure OnHandOver(var R: Record "LT BCP Other" temporary; var Result: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnHandOverWithCopy(var R: Record "LT BCP Other" temporary; Held: Record "LT BCP Other" temporary; var Result: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnKeep(R: Record "LT BCP Other" temporary)
    begin
    end;
}

codeunit 90310 "LT TBH Subscribers"
{
    var
        Lib: Codeunit "LT TBH Lib";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT TBH Events", 'OnHandOver', '', false, false)]
    local procedure WritesThroughVar(var R: Record "LT BCP Other" temporary; var Result: Text)
    begin
        Lib.MoveAndWrite(R);
        R.Insert();
        Result := Lib.Rows(R, 4);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT TBH Events", 'OnHandOverWithCopy', '', false, false)]
    local procedure WritesBesideTheCopy(var R: Record "LT BCP Other" temporary; Held: Record "LT BCP Other" temporary; var Result: Text)
    begin
        Lib.MoveAndWrite(R);
        Result := Lib.After(Held, R);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT TBH Events", 'OnKeep', '', false, false)]
    local procedure KeepsTheCopy(R: Record "LT BCP Other" temporary)
    var
        Keep: Codeunit "LT TBH Keep";
    begin
        Keep.KeepRecord(R);
    end;
}

// Its record is a copy, or shares the table of the record handed in.
page 90302 "LT TBH Temp Page"
{
    SourceTable = "LT BCP Other";
    SourceTableTemporary = true;
    PageType = List;
    layout { area(Content) { repeater(G) { field(Key1; Rec.Key1) { ApplicationArea = All; } } } }

    var
        Lib: Codeunit "LT TBH Lib";

    procedure KeepCopy(var R: Record "LT BCP Other" temporary)
    begin
        Rec := R;
    end;

    procedure ShareRow1(var R: Record "LT BCP Other" temporary)
    begin
        Rec.Copy(R, true);
        Rec.Get(1);
    end;

    procedure InHand(): Text
    begin
        exit(Lib.InHand(Rec));
    end;

    procedure WriteOwn(): Text
    begin
        Lib.WriteRow4(Rec);
        exit(Lib.Rows(Rec, 4));
    end;

    // The write in the page itself, not through a parameter.
    procedure WriteOwnInPlace(): Text
    var
        O: OutStream;
    begin
        Lib.InsertEmpty(Rec, 3);
        Rec.Key1 := 4;
        Rec.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText('X');
        Rec.Insert();
        exit(Lib.Rows(Rec, 4));
    end;
}

// Its record is the one handed to Page.RunModal.
page 90303 "LT TBH Handed Page"
{
    SourceTable = "LT BCP Other";
    PageType = List;
    layout { area(Content) { repeater(G) { field(Key1; Rec.Key1) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    var
        Lib: Codeunit "LT TBH Lib";
        Keep: Codeunit "LT TBH Keep";
    begin
        if Keep.PageWrites() then
            Lib.WriteRow4(Rec)
        else
            Keep.WriteSource();
    end;
}

report 90300 "LT TBH Item Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "LT BCP Other")
        {
            UseTemporary = true;

            trigger OnPreDataItem()
            begin
                if FillInRun then
                    Lib.WriteRow4(Item);
            end;

            trigger OnAfterGetRecord()
            begin
                Item.CalcFields(Data);
                Seen += Lib.InHand(Item);
            end;
        }
    }

    var
        Lib: Codeunit "LT TBH Lib";
        FillInRun: Boolean;
        Seen: Text;

    procedure SetFillInRun()
    begin
        FillInRun := true;
    end;

    procedure SeenRows(): Text
    begin
        exit(Seen);
    end;

    procedure KeepCopy(var R: Record "LT BCP Other" temporary)
    begin
        Item := R;
    end;

    procedure ShareRow1(var R: Record "LT BCP Other" temporary)
    begin
        Item.Copy(R, true);
        Item.Get(1);
    end;

    procedure InHand(): Text
    begin
        exit(Lib.InHand(Item));
    end;

    procedure WriteOwnInPlace(): Text
    var
        O: OutStream;
    begin
        Lib.InsertEmpty(Item, 3);
        Item.Key1 := 4;
        Item.Data.CreateOutStream(O, TextEncoding::UTF8);
        O.WriteText('X');
        Item.Insert();
        exit(Lib.Rows(Item, 4));
    end;
}
