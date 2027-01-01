// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// BC versions: 27, 28, 29
// local object: each object is under test (the record is passed by value by and to these objects and events)
// Fixtures used: none; objects 79701 (report, page), 79707..79708 (tables), 79728..79734 (codeunits)
// What this measures: which fields are loaded and on which key a record passed by value stands. The copy keeps the fields
// the caller's row loaded and not its SetLoadFields request, and it stands on the primary key also where the caller stands
// on another one. Each test runs one cell with a stored and one with a temporary source (the event and caller cells too).

codeunit 79734 "BVRL Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "BVRL Log";

    [Test]
    procedure Load_Ask()
    begin
        Load_Ask_Stored();
        Load_Ask_Temporary();
    end;

    [Test]
    procedure Load_AskThenGet()
    begin
        Load_AskThenGet_Stored();
        Load_AskThenGet_Temporary();
    end;

    [Test]
    procedure Load_GetThenAsk()
    begin
        Load_GetThenAsk_Stored();
        Load_GetThenAsk_Temporary();
    end;

    [Test]
    procedure Load_AskThenFindNext()
    begin
        Load_AskThenFindNext_Stored();
        Load_AskThenFindNext_Temporary();
    end;

    [Test]
    procedure Load_AskFiltered()
    begin
        Load_AskFiltered_Stored();
        Load_AskFiltered_Temporary();
    end;

    [Test]
    procedure Load_AskFilteredThenGet()
    begin
        Load_AskFilteredThenGet_Stored();
        Load_AskFilteredThenGet_Temporary();
    end;

    [Test]
    procedure Load_GetThenAskFiltered()
    begin
        Load_GetThenAskFiltered_Stored();
        Load_GetThenAskFiltered_Temporary();
    end;

    [Test]
    procedure Load_AskGroup2Filter()
    begin
        Load_AskGroup2Filter_Stored();
        Load_AskGroup2Filter_Temporary();
    end;

    [Test]
    procedure Load_AskKey()
    begin
        Load_AskKey_Stored();
        Load_AskKey_Temporary();
    end;

    [Test]
    procedure Load_AskKeyThenFind()
    begin
        Load_AskKeyThenFind_Stored();
        Load_AskKeyThenFind_Temporary();
    end;

    [Test]
    procedure Load_AskDescending()
    begin
        Load_AskDescending_Stored();
        Load_AskDescending_Temporary();
    end;

    [Test]
    procedure Load_AskAutoCalc()
    begin
        Load_AskAutoCalc_Stored();
        Load_AskAutoCalc_Temporary();
    end;

    [Test]
    procedure Load_AskAutoCalcThenGet()
    begin
        Load_AskAutoCalcThenGet_Stored();
        Load_AskAutoCalcThenGet_Temporary();
    end;

    [Test]
    procedure Load_AskMarked()
    begin
        Load_AskMarked_Stored();
        Load_AskMarked_Temporary();
    end;

    [Test]
    procedure KeyOnly()
    begin
        Key_Stored();
        Key_Temporary();
    end;

    [Test]
    procedure KeyFiltered()
    begin
        KeyFiltered_Stored();
        KeyFiltered_Temporary();
    end;

    [Test]
    procedure KeyIdFilter()
    begin
        KeyIdFilter_Stored();
        KeyIdFilter_Temporary();
    end;

    [Test]
    procedure KeyOtherFilter()
    begin
        KeyOtherFilter_Stored();
        KeyOtherFilter_Temporary();
    end;

    [Test]
    procedure KeyTwoFilters()
    begin
        KeyTwoFilters_Stored();
        KeyTwoFilters_Temporary();
    end;

    [Test]
    procedure KeyGroup2Filter()
    begin
        KeyGroup2Filter_Stored();
        KeyGroup2Filter_Temporary();
    end;

    [Test]
    procedure KeyGroup4Filter()
    begin
        KeyGroup4Filter_Stored();
        KeyGroup4Filter_Temporary();
    end;

    [Test]
    procedure KeyDescending()
    begin
        KeyDescending_Stored();
        KeyDescending_Temporary();
    end;

    [Test]
    procedure KeyFieldDescending()
    begin
        KeyFieldDescending_Stored();
        KeyFieldDescending_Temporary();
    end;

    [Test]
    procedure KeyOnKeyField()
    begin
        KeyOnKeyField_Stored();
        KeyOnKeyField_Temporary();
    end;

    [Test]
    procedure KeyOnKeyFieldFiltered()
    begin
        KeyOnKeyFieldFiltered_Stored();
        KeyOnKeyFieldFiltered_Temporary();
    end;

    [Test]
    procedure KeyTwoFields()
    begin
        KeyTwoFields_Stored();
        KeyTwoFields_Temporary();
    end;

    [Test]
    procedure KeyTwoFieldsFiltered()
    begin
        KeyTwoFieldsFiltered_Stored();
        KeyTwoFieldsFiltered_Temporary();
    end;

    [Test]
    procedure KeyMarkedOnly()
    begin
        KeyMarkedOnly_Stored();
        KeyMarkedOnly_Temporary();
    end;

    [Test]
    procedure KeyThenFind()
    begin
        KeyThenFind_Stored();
        KeyThenFind_Temporary();
    end;

    [Test]
    procedure KeyFilteredThenFind()
    begin
        KeyFilteredThenFind_Stored();
        KeyFilteredThenFind_Temporary();
    end;

    [Test]
    procedure KeyAsk()
    begin
        KeyAsk_Stored();
        KeyAsk_Temporary();
    end;

    [Test]
    procedure KeyAskThenFind()
    begin
        KeyAskThenFind_Stored();
        KeyAskThenFind_Temporary();
    end;

    [Test]
    procedure KeyAutoCalc()
    begin
        KeyAutoCalc_Stored();
        KeyAutoCalc_Temporary();
    end;

    [Test]
    procedure KeyUpdLock()
    begin
        KeyUpdLock_Stored();
        KeyUpdLock_Temporary();
    end;

    [Test]
    procedure FromCodeunit_Load()
    begin
        FromCodeunit_Load_Stored();
        FromCodeunit_Load_Temporary();
    end;

    [Test]
    procedure FromCodeunit_Key()
    begin
        FromCodeunit_Key_Stored();
        FromCodeunit_Key_Temporary();
    end;

    [Test]
    procedure FromOwnTable_Load()
    begin
        FromOwnTable_Load_Stored();
        FromOwnTable_Load_Temporary();
    end;

    [Test]
    procedure FromOwnTable_Key()
    begin
        FromOwnTable_Key_Stored();
        FromOwnTable_Key_Temporary();
    end;

    [Test]
    procedure FromOtherTable_Load()
    begin
        FromOtherTable_Load_Stored();
        FromOtherTable_Load_Temporary();
    end;

    [Test]
    procedure FromOtherTable_Key()
    begin
        FromOtherTable_Key_Stored();
        FromOtherTable_Key_Temporary();
    end;

    [Test]
    procedure FromPage_Load()
    begin
        FromPage_Load_Stored();
        FromPage_Load_Temporary();
    end;

    [Test]
    procedure FromPage_Key()
    begin
        FromPage_Key_Stored();
        FromPage_Key_Temporary();
    end;

    [Test]
    procedure FromReport_Load()
    begin
        FromReport_Load_Stored();
        FromReport_Load_Temporary();
    end;

    [Test]
    procedure FromReport_Key()
    begin
        FromReport_Key_Stored();
        FromReport_Key_Temporary();
    end;

    [Test]
    procedure Event_NoChange()
    begin
        Event_NoChange_Stored();
        Event_NoChange_Temporary();
    end;

    [Test]
    procedure Event_NoChangeOfPartialRow()
    begin
        Event_NoChangeOfPartialRow_Stored();
        Event_NoChangeOfPartialRow_Temporary();
    end;

    [Test]
    procedure Event_AskThenGet()
    begin
        Event_AskThenGet_Stored();
        Event_AskThenGet_Temporary();
    end;

    [Test]
    procedure Event_FullGet()
    begin
        Event_FullGet_Stored();
        Event_FullGet_Temporary();
    end;

    [Test]
    procedure Event_LoadFields()
    begin
        Event_LoadFields_Stored();
        Event_LoadFields_Temporary();
    end;

    [Test]
    procedure Event_Ask()
    begin
        Event_Ask_Stored();
        Event_Ask_Temporary();
    end;

    local procedure Load_Ask_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_Ask_Stored');
    end;

    local procedure Load_Ask_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_Ask_Temporary');
    end;

    local procedure Load_AskThenGet_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.Get(1);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskThenGet_Stored');
    end;

    local procedure Load_AskThenGet_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.Get(1);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskThenGet_Temporary');
    end;

    local procedure Load_GetThenAsk_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.Get(1);
        Row.SetLoadFields(Qty);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_GetThenAsk_Stored');
    end;

    local procedure Load_GetThenAsk_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.Get(1);
        Row.SetLoadFields(Qty);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_GetThenAsk_Temporary');
    end;

    local procedure Load_AskThenFindNext_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.FindSet();
        Row.Next();
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskThenFindNext_Stored');
    end;

    local procedure Load_AskThenFindNext_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.FindSet();
        Row.Next();
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskThenFindNext_Temporary');
    end;

    local procedure Load_AskFiltered_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskFiltered_Stored');
    end;

    local procedure Load_AskFiltered_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskFiltered_Temporary');
    end;

    local procedure Load_AskFilteredThenGet_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        Row.Get(1);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskFilteredThenGet_Stored');
    end;

    local procedure Load_AskFilteredThenGet_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        Row.Get(1);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskFilteredThenGet_Temporary');
    end;

    local procedure Load_GetThenAskFiltered_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.Get(1);
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_GetThenAskFiltered_Stored');
    end;

    local procedure Load_GetThenAskFiltered_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.Get(1);
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_GetThenAskFiltered_Temporary');
    end;

    local procedure Load_AskGroup2Filter_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.FilterGroup(2);
        Row.SetRange(Id, 1, 3);
        Row.FilterGroup(0);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskGroup2Filter_Stored');
    end;

    local procedure Load_AskGroup2Filter_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.FilterGroup(2);
        Row.SetRange(Id, 1, 3);
        Row.FilterGroup(0);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskGroup2Filter_Temporary');
    end;

    local procedure Load_AskKey_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetCurrentKey(Qty, Cat);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskKey_Stored');
    end;

    local procedure Load_AskKey_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetCurrentKey(Qty, Cat);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskKey_Temporary');
    end;

    local procedure Load_AskKeyThenFind_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetCurrentKey(Qty, Cat);
        Row.FindFirst();
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskKeyThenFind_Stored');
    end;

    local procedure Load_AskKeyThenFind_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetCurrentKey(Qty, Cat);
        Row.FindFirst();
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskKeyThenFind_Temporary');
    end;

    local procedure Load_AskDescending_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.Ascending(false);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskDescending_Stored');
    end;

    local procedure Load_AskDescending_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.Ascending(false);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskDescending_Temporary');
    end;

    local procedure Load_AskAutoCalc_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetAutoCalcFields(Total);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskAutoCalc_Stored');
    end;

    local procedure Load_AskAutoCalc_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetAutoCalcFields(Total);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskAutoCalc_Temporary');
    end;

    local procedure Load_AskAutoCalcThenGet_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetAutoCalcFields(Total);
        Row.Get(1);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskAutoCalcThenGet_Stored');
    end;

    local procedure Load_AskAutoCalcThenGet_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetLoadFields(Qty);
        Row.SetAutoCalcFields(Total);
        Row.Get(1);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskAutoCalcThenGet_Temporary');
    end;

    local procedure Load_AskMarked_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.Get(1);
        Row.Mark(true);
        Row.SetLoadFields(Qty);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:No', Log.All(), 'Load_AskMarked_Stored');
    end;

    local procedure Load_AskMarked_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.Get(1);
        Row.Mark(true);
        Row.SetLoadFields(Qty);
        Log.Start(0, true);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        Log.Part();
        Log.SetMode(1);
        Log.At('cu');
        Taker.TakeLoad(Row);
        Log.At('ifc');
        Take.TakeLoad(Row);
        Log.At('tab');
        Other.TakeLoad(Row);
        Log.At('rep');
        Rep.TakeLoad(Row);
        Log.At('pag');
        Pag.TakeLoad(Row);
        // The caller keeps its request.
        Log.Part();
        Log.At('own');
        Row.Get(3);
        Log.Add(Format(Row.AreFieldsLoaded(Row.Txt)));
        Assert.AreEqual('cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ f+ n+ g+ a] ifc= tab= rep= pag= | own:Yes', Log.All(), 'Load_AskMarked_Temporary');
    end;

    local procedure Key_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'Key_Stored');
    end;

    local procedure Key_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'Key_Temporary');
    end;

    local procedure KeyFiltered_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetFilter(Txt, 'a|c');
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyFiltered_Stored');
    end;

    local procedure KeyFiltered_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetFilter(Txt, 'a|c');
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyFiltered_Temporary');
    end;

    local procedure KeyIdFilter_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyIdFilter_Stored');
    end;

    local procedure KeyIdFilter_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyIdFilter_Temporary');
    end;

    local procedure KeyOtherFilter_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Qty, 10, 20);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyOtherFilter_Stored');
    end;

    local procedure KeyOtherFilter_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Qty, 10, 20);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyOtherFilter_Temporary');
    end;

    local procedure KeyTwoFilters_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Qty, 10, 20);
        Row.SetRange(Id, 1, 2);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyTwoFilters_Stored');
    end;

    local procedure KeyTwoFilters_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Qty, 10, 20);
        Row.SetRange(Id, 1, 2);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyTwoFilters_Temporary');
    end;

    local procedure KeyGroup2Filter_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.FilterGroup(2);
        Row.SetRange(Id, 1, 2);
        Row.FilterGroup(0);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyGroup2Filter_Stored');
    end;

    local procedure KeyGroup2Filter_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.FilterGroup(2);
        Row.SetRange(Id, 1, 2);
        Row.FilterGroup(0);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyGroup2Filter_Temporary');
    end;

    local procedure KeyGroup4Filter_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.FilterGroup(4);
        Row.SetRange(Id, 1, 2);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyGroup4Filter_Stored');
    end;

    local procedure KeyGroup4Filter_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.FilterGroup(4);
        Row.SetRange(Id, 1, 2);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyGroup4Filter_Temporary');
    end;

    local procedure KeyDescending_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.Ascending(false);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyDescending_Stored');
    end;

    local procedure KeyDescending_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.Ascending(false);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyDescending_Temporary');
    end;

    local procedure KeyFieldDescending_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetAscending(Txt, false);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyFieldDescending_Stored');
    end;

    local procedure KeyFieldDescending_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetAscending(Txt, false);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyFieldDescending_Temporary');
    end;

    local procedure KeyOnKeyField_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Cat);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyOnKeyField_Stored');
    end;

    local procedure KeyOnKeyField_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Cat);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyOnKeyField_Temporary');
    end;

    local procedure KeyOnKeyFieldFiltered_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Cat);
        Row.SetRange(Id, 1, 2);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyOnKeyFieldFiltered_Stored');
    end;

    local procedure KeyOnKeyFieldFiltered_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Cat);
        Row.SetRange(Id, 1, 2);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyOnKeyFieldFiltered_Temporary');
    end;

    local procedure KeyTwoFields_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt, Qty);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyTwoFields_Stored');
    end;

    local procedure KeyTwoFields_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt, Qty);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyTwoFields_Temporary');
    end;

    local procedure KeyTwoFieldsFiltered_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt, Qty);
        Row.SetRange(Id, 1, 2);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyTwoFieldsFiltered_Stored');
    end;

    local procedure KeyTwoFieldsFiltered_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt, Qty);
        Row.SetRange(Id, 1, 2);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyTwoFieldsFiltered_Temporary');
    end;

    local procedure KeyMarkedOnly_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.Get(1);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=1 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyMarkedOnly_Stored');
    end;

    local procedure KeyMarkedOnly_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.Get(1);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=1 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyMarkedOnly_Temporary');
    end;

    local procedure KeyThenFind_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.FindFirst();
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=2 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyThenFind_Stored');
    end;

    local procedure KeyThenFind_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.FindFirst();
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=2 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyThenFind_Temporary');
    end;

    local procedure KeyFilteredThenFind_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        Row.FindFirst();
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=2 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyFilteredThenFind_Stored');
    end;

    local procedure KeyFilteredThenFind_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        Row.FindFirst();
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=2 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyFilteredThenFind_Temporary');
    end;

    local procedure KeyAsk_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetLoadFields(Qty);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyAsk_Stored');
    end;

    local procedure KeyAsk_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetLoadFields(Qty);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyAsk_Temporary');
    end;

    local procedure KeyAskThenFind_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetLoadFields(Qty);
        Row.FindFirst();
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=2 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyAskThenFind_Stored');
    end;

    local procedure KeyAskThenFind_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetLoadFields(Qty);
        Row.FindFirst();
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=2 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyAskThenFind_Temporary');
    end;

    local procedure KeyAutoCalc_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetAutoCalcFields(Total);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyAutoCalc_Stored');
    end;

    local procedure KeyAutoCalc_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.SetAutoCalcFields(Total);
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyAutoCalc_Temporary');
    end;

    local procedure KeyUpdLock_Stored()
    var
        Row: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.ReadIsolation := IsolationLevel::UpdLock;
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyUpdLock_Stored');
    end;

    local procedure KeyUpdLock_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Taker: Codeunit "BVRL Taker";
        Other: Record "BVRL Row";
        Rep: Report "BVRL Report";
        Pag: Page "BVRL Page";
        Take: Interface "BVRL Take";
    begin
        Fill(Stored);
        Fill(Row);
        Take := Taker;
        Row.SetCurrentKey(Txt);
        Row.ReadIsolation := IsolationLevel::UpdLock;
        Log.Start(0, false);
        Log.At('cu');
        Taker.TakeLook(Row);
        Log.At('ifc');
        Take.TakeLook(Row);
        Log.At('tab');
        Other.TakeLook(Row);
        Log.At('rep');
        Rep.TakeLook(Row);
        Log.At('pag');
        Pag.TakeLook(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'KeyUpdLock_Temporary');
    end;

    local procedure FromCodeunit_Load_Stored()
    var
        Row: Record "BVRL Row";
        From: Codeunit "BVRL Hander";
    begin
        Fill(Row);
        Log.Start(0, true);
        Row.SetLoadFields(Qty);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        From.Hand(Row);
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- g+ f+ n+ a] ifc= tab= rep= pag=', Log.All(), 'FromCodeunit_Load_Stored');
    end;

    local procedure FromCodeunit_Load_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        From: Codeunit "BVRL Hander";
    begin
        Fill(Stored);
        Fill(Row);
        Log.Start(0, true);
        Row.SetLoadFields(Qty);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetLoadFields(Qty);
        Row.Get(1);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        From.Hand(Row);
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag=', Log.All(), 'FromCodeunit_Load_Temporary');
    end;

    local procedure FromCodeunit_Key_Stored()
    var
        Row: Record "BVRL Row";
        From: Codeunit "BVRL Hander";
    begin
        Fill(Row);
        Log.Start(0, false);
        Row.SetCurrentKey(Txt);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        From.Hand(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag= | cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'FromCodeunit_Key_Stored');
    end;

    local procedure FromCodeunit_Key_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        From: Codeunit "BVRL Hander";
    begin
        Fill(Stored);
        Fill(Row);
        Log.Start(0, false);
        Row.SetCurrentKey(Txt);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        From.Hand(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag= | cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'FromCodeunit_Key_Temporary');
    end;

    local procedure FromOwnTable_Load_Stored()
    var
        Row: Record "BVRL Row";
        From: Record "BVRL Row";
    begin
        Fill(Row);
        Log.Start(0, true);
        Row.SetLoadFields(Qty);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        From.Hand(Row);
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- g+ f+ n+ a] ifc= tab= rep= pag=', Log.All(), 'FromOwnTable_Load_Stored');
    end;

    local procedure FromOwnTable_Load_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        From: Record "BVRL Row";
    begin
        Fill(Stored);
        Fill(Row);
        Log.Start(0, true);
        Row.SetLoadFields(Qty);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetLoadFields(Qty);
        Row.Get(1);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        From.Hand(Row);
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag=', Log.All(), 'FromOwnTable_Load_Temporary');
    end;

    local procedure FromOwnTable_Key_Stored()
    var
        Row: Record "BVRL Row";
        From: Record "BVRL Row";
    begin
        Fill(Row);
        Log.Start(0, false);
        Row.SetCurrentKey(Txt);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        From.Hand(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag= | cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'FromOwnTable_Key_Stored');
    end;

    local procedure FromOwnTable_Key_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        From: Record "BVRL Row";
    begin
        Fill(Stored);
        Fill(Row);
        Log.Start(0, false);
        Row.SetCurrentKey(Txt);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        From.Hand(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag= | cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'FromOwnTable_Key_Temporary');
    end;

    local procedure FromOtherTable_Load_Stored()
    var
        Row: Record "BVRL Row";
        From: Record "BVRL Other";
    begin
        Fill(Row);
        Log.Start(0, true);
        Row.SetLoadFields(Qty);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        From.Hand(Row);
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- g+ f+ n+ a] ifc= tab= rep= pag=', Log.All(), 'FromOtherTable_Load_Stored');
    end;

    local procedure FromOtherTable_Load_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        From: Record "BVRL Other";
    begin
        Fill(Stored);
        Fill(Row);
        Log.Start(0, true);
        Row.SetLoadFields(Qty);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetLoadFields(Qty);
        Row.Get(1);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        From.Hand(Row);
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag=', Log.All(), 'FromOtherTable_Load_Temporary');
    end;

    local procedure FromOtherTable_Key_Stored()
    var
        Row: Record "BVRL Row";
        From: Record "BVRL Other";
    begin
        Fill(Row);
        Log.Start(0, false);
        Row.SetCurrentKey(Txt);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        From.Hand(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag= | cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'FromOtherTable_Key_Stored');
    end;

    local procedure FromOtherTable_Key_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        From: Record "BVRL Other";
    begin
        Fill(Stored);
        Fill(Row);
        Log.Start(0, false);
        Row.SetCurrentKey(Txt);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        From.Hand(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag= | cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'FromOtherTable_Key_Temporary');
    end;

    local procedure FromPage_Load_Stored()
    var
        Row: Record "BVRL Row";
        From: Page "BVRL Page";
    begin
        Fill(Row);
        Log.Start(0, true);
        Row.SetLoadFields(Qty);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        From.Hand(Row);
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h- g+ f+ n+ a] ifc= tab= rep= pag=', Log.All(), 'FromPage_Load_Stored');
    end;

    local procedure FromPage_Load_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        From: Page "BVRL Page";
    begin
        Fill(Stored);
        Fill(Row);
        Log.Start(0, true);
        Row.SetLoadFields(Qty);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetLoadFields(Qty);
        Row.Get(1);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        From.Hand(Row);
        Assert.AreEqual('cu:[h- g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag= | cu:[h+ g+ f+ n+ a] ifc= tab= rep= pag=', Log.All(), 'FromPage_Load_Temporary');
    end;

    local procedure FromPage_Key_Stored()
    var
        Row: Record "BVRL Row";
        From: Page "BVRL Page";
    begin
        Fill(Row);
        Log.Start(0, false);
        Row.SetCurrentKey(Txt);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        From.Hand(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag= | cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag=', Log.All(), 'FromPage_Key_Stored');
    end;

    local procedure FromPage_Key_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        From: Page "BVRL Page";
    begin
        Fill(Stored);
        Fill(Row);
        Log.Start(0, false);
        Row.SetCurrentKey(Txt);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        From.Hand(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] ifc= tab= rep= pag= | cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] ifc= tab= rep= pag=', Log.All(), 'FromPage_Key_Temporary');
    end;

    local procedure FromReport_Load_Stored()
    var
        Row: Record "BVRL Row";
        From: Report "BVRL Report";
    begin
        Fill(Row);
        Log.Start(0, true);
        Row.SetLoadFields(Qty);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        From.Hand(Row);
        Assert.AreEqual('cu:[h- g+ f+ n+ a] tab= rep= pag= | cu:[h- g+ f+ n+ a] tab= rep= pag= | cu:[h- g+ f+ n+ a] tab= rep= pag=', Log.All(), 'FromReport_Load_Stored');
    end;

    local procedure FromReport_Load_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        From: Report "BVRL Report";
    begin
        Fill(Stored);
        Fill(Row);
        Log.Start(0, true);
        Row.SetLoadFields(Qty);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetLoadFields(Qty);
        Row.Get(1);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetLoadFields(Qty);
        Row.SetRange(Id, 1, 3);
        From.Hand(Row);
        Assert.AreEqual('cu:[h- g+ f+ n+ a] tab= rep= pag= | cu:[h+ g+ f+ n+ a] tab= rep= pag= | cu:[h+ g+ f+ n+ a] tab= rep= pag=', Log.All(), 'FromReport_Load_Temporary');
    end;

    local procedure FromReport_Key_Stored()
    var
        Row: Record "BVRL Row";
        From: Report "BVRL Report";
    begin
        Fill(Row);
        Log.Start(0, false);
        Row.SetCurrentKey(Txt);
        From.Hand(Row);
        Log.Part();
        Clear(Row);
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        From.Hand(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] tab= rep= pag= | cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] tab= rep= pag=', Log.All(), 'FromReport_Key_Stored');
    end;

    local procedure FromReport_Key_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        From: Report "BVRL Report";
    begin
        Fill(Stored);
        Fill(Row);
        Log.Start(0, false);
        Row.SetCurrentKey(Txt);
        From.Hand(Row);
        Log.Part();
        Row.Reset();
        Row.SetLoadFields();
        Row.Init();
        Row.Id := 0;
        Row.SetCurrentKey(Txt);
        Row.SetRange(Id, 1, 2);
        From.Hand(Row);
        Assert.AreEqual('cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld- rows=123+] tab= rep= pag= | cu:[id=0 tmp=No grp=0 key=Id asc=Yes mo=No mk=No iso=Default f0={} f2={} f4={} ld+ rows=123+] tab= rep= pag=', Log.All(), 'FromReport_Key_Temporary');
    end;

    local procedure Event_NoChange_Stored()
    var
        Row: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Row);
        Row.Get(1);
        Log.Start(5, true);
        Events.Raise(Row);
        Assert.AreEqual('A:+ B:[h+ f+ n+ a]', Log.All(), 'Event_NoChange_Stored');
    end;

    local procedure Event_NoChange_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Stored);
        Fill(Row);
        Row.Get(1);
        Log.Start(5, true);
        Events.Raise(Row);
        Assert.AreEqual('A:+ B:[h+ f+ n+ a]', Log.All(), 'Event_NoChange_Temporary');
    end;

    local procedure Event_NoChangeOfPartialRow_Stored()
    var
        Row: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        Log.Start(5, true);
        Events.Raise(Row);
        Assert.AreEqual('A:- B:[h- f+ n+ a]', Log.All(), 'Event_NoChangeOfPartialRow_Stored');
    end;

    local procedure Event_NoChangeOfPartialRow_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Stored);
        Fill(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        Log.Start(5, true);
        Events.Raise(Row);
        Assert.AreEqual('A:+ B:[h+ f+ n+ a]', Log.All(), 'Event_NoChangeOfPartialRow_Temporary');
    end;

    local procedure Event_AskThenGet_Stored()
    var
        Row: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Row);
        Row.Get(1);
        Log.Start(1, true);
        Events.Raise(Row);
        Assert.AreEqual('A:+ B:[h+ f+ n+ g+ a]', Log.All(), 'Event_AskThenGet_Stored');
    end;

    local procedure Event_AskThenGet_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Stored);
        Fill(Row);
        Row.Get(1);
        Log.Start(1, true);
        Events.Raise(Row);
        Assert.AreEqual('A:+ B:[h+ f+ n+ g+ a]', Log.All(), 'Event_AskThenGet_Temporary');
    end;

    local procedure Event_FullGet_Stored()
    var
        Row: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        Log.Start(2, true);
        Events.Raise(Row);
        Assert.AreEqual('A:- B:[h+ f+ n+ a]', Log.All(), 'Event_FullGet_Stored');
    end;

    local procedure Event_FullGet_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Stored);
        Fill(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        Log.Start(2, true);
        Events.Raise(Row);
        Assert.AreEqual('A:+ B:[h+ f+ n+ a]', Log.All(), 'Event_FullGet_Temporary');
    end;

    local procedure Event_LoadFields_Stored()
    var
        Row: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        Log.Start(3, true);
        Events.Raise(Row);
        Assert.AreEqual('A:- B:[h+ f+ n+ a]', Log.All(), 'Event_LoadFields_Stored');
    end;

    local procedure Event_LoadFields_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Stored);
        Fill(Row);
        Row.SetLoadFields(Qty);
        Row.Get(1);
        Log.Start(3, true);
        Events.Raise(Row);
        Assert.AreEqual('A:+ B:[h+ f+ n+ a]', Log.All(), 'Event_LoadFields_Temporary');
    end;

    local procedure Event_Ask_Stored()
    var
        Row: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Row);
        Row.Get(1);
        Log.Start(4, true);
        Events.Raise(Row);
        Assert.AreEqual('A:+ B:[h+ f+ n+ a]', Log.All(), 'Event_Ask_Stored');
    end;

    local procedure Event_Ask_Temporary()
    var
        Row: Record "BVRL Row" temporary;
        Stored: Record "BVRL Row";
        Events: Codeunit "BVRL Events";
    begin
        Fill(Stored);
        Fill(Row);
        Row.Get(1);
        Log.Start(4, true);
        Events.Raise(Row);
        Assert.AreEqual('A:+ B:[h+ f+ n+ a]', Log.All(), 'Event_Ask_Temporary');
    end;

    /// The rows by Id 1 2 3; by Txt 2 3 1; by Qty 3 1 2; by Cat 2 1 3.
    local procedure Fill(var Row: Record "BVRL Row")
    begin
        Row.DeleteAll();
        FillOne(Row, 1, 'c', 20, 2);
        FillOne(Row, 2, 'a', 30, 1);
        FillOne(Row, 3, 'b', 10, 3);
        Clear(Row);
    end;

    local procedure FillOne(var Row: Record "BVRL Row"; Id: Integer; Txt: Text[30]; Qty: Integer; Cat: Integer)
    begin
        Row.Init();
        Row.Id := Id;
        Row.Txt := Txt;
        Row.Qty := Qty;
        Row.Cat := Cat;
        Row.Insert();
    end;
}
