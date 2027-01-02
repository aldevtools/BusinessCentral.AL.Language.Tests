// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001)
// local object: the host page type, the parts beside the lines part and the lines part's SourceTableView and properties are under test.
// Probe (al-runner issue 12042): New() on a host page whose linked lines part shows no row, with several parts and with a part view.
//   Measured before, not repeated here: HostNewEmptyLinkedPart.al (corpus pull request 2952): one plain linked ListPart without
//   SourceTableView. A key typed after New() runs OnNewRecord and OnAfterGetCurrRecord of the empty part 6 times each on a host opened
//   for edit and 2 times each on a host opened for view.
// Cells: the test name is HostNewParts_Host_Route.
//   Host: OnePart = a Document with one linked ListPart. LinesViewConst / LinesViewSorting / LinesViewBoth = that part has a
//     SourceTableView with where(Kind = const(B)) / sorting(Descr) / both. FactBoxList = a linked ListPart in the FactBoxes beside it.
//     ProviderFactBox = a CardPart in the FactBoxes with Provider = the lines part. ContentCardPart = a linked CardPart in the content
//     area. NotesPart = the Notes system part. EditableVariable = the lines part has Editable and Enabled bound to a variable.
//     FullDocument / FullCard = a lines part with const view, MultipleNewLines, OnFindRecord, Editable and Enabled variable and
//     UpdatePropagation = Both; in the FactBoxes a list part (UpdatePropagation = Both), a CardPart linked to the typed field Cust, a
//     CardPart with Provider, a CardPart with Visible = false and Notes; RefreshOnActivate on the host. OneCardPart = a Card with one
//     linked ListPart. All other hosts are Documents.
//   Route: OpenNew = OpenNew, a field typed, New(), the field typed again. View = the View action of a list page (CardPageId) on a
//     stored row, then New(), typed, New(), typed. EditEmpty = OpenEdit with no stored host, New(), typed.
//     Key = the typed field is the primary key No. Field = the typed field is Cust, whose OnValidate calls CurrPage.Update().
// Observed: open, t1 / t2 (after a typed field), new / new2 (after New()) and close = the triggers since the step before and h = the
//   number of stored hosts.
// Log: N / C = OnNewRecord / OnAfterGetCurrRecord of the host page with Rec."No."; I = OnInsert of the host table; aO = OnOpenPage of the
//   lines part; aF = its OnFindRecord; aN = its OnNewRecord with the link value and Kind; aC = its OnAfterGetCurrRecord with the link
//   value and Line No. s / c / v + N or C = the same two triggers of the FactBox list part / CardPart / provider CardPart.
// Results (27.5, 28.5 and 29.0 alike):
//   The lines part: a SourceTableView, other parts, Notes and Card instead of Document change nothing against one plain part. New() runs
//   no part trigger. The view does not set the field: aN shows Kind A although the view says const(B).
//   One round = the triggers of the lines part (3 pairs for edit, 1 pair for view), then of the other parts: FactBox list part and
//   provider CardPart 1 pair, content CardPart 2 pairs (1 on a host opened for view), in FullDocument / FullCard every CardPart 1 pair.
//   The Visible = false part and Notes run nothing. The provider CardPart of a host opened for view shows a blank link value and runs
//   only at the open and after the insert.
//   Field: the field typed on a new host stores it (I) and runs two rounds (host opened for edit) or, after New() on a host opened for
//   view, one round before I and one after it. A CardPart linked to Cust is blank before the host's C and has the typed value after it.
//   EditableVariable without UpdatePropagation = Both is different: see its two OpenNew tests.
// Not measured: a temporary source table (OnFindRecord / OnAfterGetRecord of such a part), Visible bound to a variable, event
//   subscribers, a host SourceTableView, host OnInsertRecord that calls CurrPage.Update(false).
// BC versions: 27.5, 28.5, 29.0

codeunit 99956 "HNV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";
        Observer: Codeunit "Probe Observer";

    local procedure Init(Stored: Boolean)
    var
        Host: Record "HNV Host";
        Line: Record "HNV Line";
        Side: Record "HNV Side";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Side.DeleteAll();
        if Stored then begin
            Host."No." := 'H1';
            Host.Cust := 'V0';
            Host.Insert();
        end;
        Log.Reset();
        Clear(Observer);
    end;

    local procedure S(Step: Text)
    var
        Host: Record "HNV Host";
    begin
        Observer.Observe(Step, '[' + Log.Take() + ']h=' + Format(Host.Count()));
    end;

    // Count pairs of OnNewRecord and OnAfterGetCurrRecord of the lines part.
    local procedure Lines(Link: Text; Count: Integer) Result: Text
    var
        i: Integer;
    begin
        for i := 1 to Count do
            Result += 'aN:' + Link + '/A;aC:' + Link + '/0;';
    end;

    // Count pairs of OnNewRecord and OnAfterGetCurrRecord of another part.
    local procedure Pairs(Tag: Text; Link: Text; Count: Integer) Result: Text
    var
        i: Integer;
    begin
        for i := 1 to Count do
            Result += Tag + 'N:' + Link + ';' + Tag + 'C:' + Link + ';';
    end;

    // One pass over the parts. Shape: plain, side, card, prov, full, fullNoFind (full without OnFindRecord).
    local procedure Round(Shape: Text; Link: Text; CardLink: Text; ViewHost: Boolean; ShowProv: Boolean) Result: Text
    var
        ProvLink: Text;
        LinePairs: Integer;
        CardPairs: Integer;
    begin
        if ViewHost then begin
            LinePairs := 1;
            CardPairs := 1;
        end else begin
            LinePairs := 3;
            CardPairs := 2;
            ProvLink := Link;
        end;
        if Shape = 'full' then
            Result := 'aF:=><=false;';
        Result += Lines(Link, LinePairs);
        case Shape of
            'side':
                Result += Pairs('s', Link, 1);
            'card':
                Result += Pairs('c', Link, CardPairs);
            'prov':
                if ShowProv then
                    Result += Pairs('v', ProvLink, 1);
            'full', 'fullNoFind':
                begin
                    Result += Pairs('s', Link, 1) + Pairs('c', CardLink, 1);
                    if ShowProv then
                        Result += Pairs('v', ProvLink, 1);
                end;
        end;
    end;

    local procedure ExpectOpenNewKey(Shape: Text)
    begin
        Observer.Expect('open', '[aO;N:;C:;' + Round(Shape, '', '', false, true) + ']h=0');
        Observer.Expect('t1', '[' + Round(Shape, '', '', false, true) + ']h=0');
        Observer.Expect('new', '[I:N1;N:;C:;]h=1');
        Observer.Expect('t2', '[' + Round(Shape, '', '', false, true) + Round(Shape, '', '', false, true) + ']h=1');
        Observer.Expect('close', '[I:N2;]h=2');
        Observer.Verify();
    end;

    local procedure ExpectOpenNewField(Shape: Text)
    begin
        Observer.Expect('open', '[aO;N:;C:;' + Round(Shape, '', '', false, true) + ']h=0');
        Observer.Expect('t1', '[I:A1;' + Round(Shape, 'A1', '', false, true) + 'C:A1;' + Round(Shape, 'A1', 'V1', false, true) + ']h=1');
        Observer.Expect('new', '[N:;C:;]h=1');
        Observer.Expect('t2', '[' + Round(Shape, '', '', false, true) + 'I:A2;C:A2;' + Round(Shape, 'A2', 'V2', false, true) + ']h=2');
        Observer.Expect('close', '[]h=2');
        Observer.Verify();
    end;

    local procedure ExpectViewKey(Shape: Text)
    begin
        Observer.Expect('open', '[aO;C:H1;' + Round(Shape, 'H1', 'V0', true, true) + ']h=1');
        Observer.Expect('new', '[N:;C:;]h=1');
        Observer.Expect('t1', '[' + Round(Shape, '', '', true, false) + Round(Shape, '', '', true, false) + ']h=1');
        Observer.Expect('new2', '[I:N1;N:;C:;]h=2');
        Observer.Expect('t2', '[' + Round(Shape, '', '', true, false) + Round(Shape, '', '', true, false) + ']h=2');
        Observer.Expect('close', '[I:N2;]h=3');
        Observer.Verify();
    end;

    local procedure ExpectViewField(Shape: Text)
    begin
        Observer.Expect('open', '[aO;C:H1;' + Round(Shape, 'H1', 'V0', true, true) + ']h=1');
        Observer.Expect('new', '[N:;C:;]h=1');
        Observer.Expect('t1', '[' + Round(Shape, '', '', true, false) + 'I:A2;C:A2;' + Round(Shape, 'A2', 'V1', true, true) + ']h=2');
        Observer.Expect('new2', '[N:;C:;]h=2');
        Observer.Expect('t2', '[' + Round(Shape, '', '', true, false) + 'I:A3;C:A3;' + Round(Shape, 'A3', 'V2', true, true) + ']h=3');
        Observer.Expect('close', '[]h=3');
        Observer.Verify();
    end;

    local procedure ExpectEditEmptyKey(Shape: Text; OpenShape: Text)
    begin
        Observer.Expect('open', '[aO;N:;C:;' + Round(OpenShape, '', '', false, true) + ']h=0');
        Observer.Expect('new', '[N:;C:;]h=0');
        Observer.Expect('t1', '[' + Round(Shape, '', '', false, true) + Round(Shape, '', '', false, true) + ']h=0');
        Observer.Expect('close', '[I:N1;]h=1');
        Observer.Verify();
    end;

    local procedure ExpectEditEmptyField(Shape: Text; OpenShape: Text)
    begin
        Observer.Expect('open', '[aO;N:;C:;' + Round(OpenShape, '', '', false, true) + ']h=0');
        Observer.Expect('new', '[N:;C:;]h=0');
        Observer.Expect('t1', '[I:A1;' + Round(Shape, 'A1', '', false, true) + 'C:A1;' + Round(Shape, 'A1', 'V1', false, true) + ']h=1');
        Observer.Expect('close', '[]h=1');
        Observer.Verify();
    end;

    [Test]
    procedure HostNewParts_OnePart_OpenNew_Field()
    // [SCENARIO] Document, one linked part: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV D0";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('plain');
    end;

    [Test]
    procedure HostNewParts_OnePart_View_Field()
    // [SCENARIO] Document, one linked part, opened by View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L D0";
        P: TestPage "HNV D0";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('plain');
    end;

    [Test]
    procedure HostNewParts_OnePart_EditEmpty_Key()
    // [SCENARIO] Document, one linked part: OpenEdit on no row, New(), No. typed.
    var
        P: TestPage "HNV D0";
    begin
        Init(false);
        P.OpenEdit(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.Close(); S('close');
        ExpectEditEmptyKey('plain', 'plain');
    end;

    [Test]
    procedure HostNewParts_OnePart_EditEmpty_Field()
    // [SCENARIO] Document, one linked part: OpenEdit on no row, New(), Cust typed.
    var
        P: TestPage "HNV D0";
    begin
        Init(false);
        P.OpenEdit(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.Close(); S('close');
        ExpectEditEmptyField('plain', 'plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewConst_OpenNew_Key()
    // [SCENARIO] Lines part with a const SourceTableView: OpenNew, No. typed, New(), No. typed.
    var
        P: TestPage "HNV D1";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewKey('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewConst_OpenNew_Field()
    // [SCENARIO] Lines part with a const SourceTableView: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV D1";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewConst_View_Key()
    // [SCENARIO] Lines part with a const SourceTableView, View action: New(), No. typed, New(), No. typed.
    var
        L: TestPage "HNV L D1";
        P: TestPage "HNV D1";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new2'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectViewKey('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewConst_View_Field()
    // [SCENARIO] Lines part with a const SourceTableView, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L D1";
        P: TestPage "HNV D1";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewSorting_OpenNew_Key()
    // [SCENARIO] Lines part with a sorting SourceTableView: OpenNew, No. typed, New(), No. typed.
    var
        P: TestPage "HNV D2";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewKey('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewSorting_OpenNew_Field()
    // [SCENARIO] Lines part with a sorting SourceTableView: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV D2";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewSorting_View_Key()
    // [SCENARIO] Lines part with a sorting SourceTableView, View action: New(), No. typed, New(), No. typed.
    var
        L: TestPage "HNV L D2";
        P: TestPage "HNV D2";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new2'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectViewKey('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewSorting_View_Field()
    // [SCENARIO] Lines part with a sorting SourceTableView, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L D2";
        P: TestPage "HNV D2";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewBoth_OpenNew_Key()
    // [SCENARIO] Lines part with a sorting and const SourceTableView: OpenNew, No. typed, New(), No. typed.
    var
        P: TestPage "HNV D3";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewKey('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewBoth_OpenNew_Field()
    // [SCENARIO] Lines part with a sorting and const SourceTableView: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV D3";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewBoth_View_Key()
    // [SCENARIO] Lines part with a sorting and const SourceTableView, View action: New(), No. typed, New(), No. typed.
    var
        L: TestPage "HNV L D3";
        P: TestPage "HNV D3";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new2'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectViewKey('plain');
    end;

    [Test]
    procedure HostNewParts_LinesViewBoth_View_Field()
    // [SCENARIO] Lines part with a sorting and const SourceTableView, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L D3";
        P: TestPage "HNV D3";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('plain');
    end;

    [Test]
    procedure HostNewParts_FactBoxList_OpenNew_Key()
    // [SCENARIO] Lines part and a FactBox list part: OpenNew, No. typed, New(), No. typed.
    var
        P: TestPage "HNV D4";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewKey('side');
    end;

    [Test]
    procedure HostNewParts_FactBoxList_OpenNew_Field()
    // [SCENARIO] Lines part and a FactBox list part: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV D4";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('side');
    end;

    [Test]
    procedure HostNewParts_FactBoxList_View_Key()
    // [SCENARIO] Lines part and a FactBox list part, View action: New(), No. typed, New(), No. typed.
    var
        L: TestPage "HNV L D4";
        P: TestPage "HNV D4";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new2'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectViewKey('side');
    end;

    [Test]
    procedure HostNewParts_FactBoxList_View_Field()
    // [SCENARIO] Lines part and a FactBox list part, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L D4";
        P: TestPage "HNV D4";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('side');
    end;

    [Test]
    procedure HostNewParts_ProviderFactBox_OpenNew_Key()
    // [SCENARIO] Lines part and a provider CardPart: OpenNew, No. typed, New(), No. typed.
    var
        P: TestPage "HNV D5";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewKey('prov');
    end;

    [Test]
    procedure HostNewParts_ProviderFactBox_OpenNew_Field()
    // [SCENARIO] Lines part and a provider CardPart: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV D5";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('prov');
    end;

    [Test]
    procedure HostNewParts_ProviderFactBox_View_Key()
    // [SCENARIO] Lines part and a provider CardPart, View action: New(), No. typed, New(), No. typed.
    var
        L: TestPage "HNV L D5";
        P: TestPage "HNV D5";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new2'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectViewKey('prov');
    end;

    [Test]
    procedure HostNewParts_ProviderFactBox_View_Field()
    // [SCENARIO] Lines part and a provider CardPart, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L D5";
        P: TestPage "HNV D5";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('prov');
    end;

    [Test]
    procedure HostNewParts_ContentCardPart_OpenNew_Key()
    // [SCENARIO] Lines part and a CardPart in the content area: OpenNew, No. typed, New(), No. typed.
    var
        P: TestPage "HNV D6";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewKey('card');
    end;

    [Test]
    procedure HostNewParts_ContentCardPart_OpenNew_Field()
    // [SCENARIO] Lines part and a CardPart in the content area: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV D6";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('card');
    end;

    [Test]
    procedure HostNewParts_ContentCardPart_View_Key()
    // [SCENARIO] Lines part and a CardPart in the content area, View action: New(), No. typed, New(), No. typed.
    var
        L: TestPage "HNV L D6";
        P: TestPage "HNV D6";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new2'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectViewKey('card');
    end;

    [Test]
    procedure HostNewParts_ContentCardPart_View_Field()
    // [SCENARIO] Lines part and a CardPart in the content area, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L D6";
        P: TestPage "HNV D6";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('card');
    end;

    [Test]
    procedure HostNewParts_NotesPart_OpenNew_Key()
    // [SCENARIO] Lines part and the Notes system part: OpenNew, No. typed, New(), No. typed.
    var
        P: TestPage "HNV D7";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewKey('plain');
    end;

    [Test]
    procedure HostNewParts_NotesPart_OpenNew_Field()
    // [SCENARIO] Lines part and the Notes system part: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV D7";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('plain');
    end;

    [Test]
    procedure HostNewParts_NotesPart_View_Key()
    // [SCENARIO] Lines part and the Notes system part, View action: New(), No. typed, New(), No. typed.
    var
        L: TestPage "HNV L D7";
        P: TestPage "HNV D7";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new2'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectViewKey('plain');
    end;

    [Test]
    procedure HostNewParts_NotesPart_View_Field()
    // [SCENARIO] Lines part and the Notes system part, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L D7";
        P: TestPage "HNV D7";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('plain');
    end;

    [Test]
    procedure HostNewParts_EditableVariable_OpenNew_Key()
    // [SCENARIO] Editable/Enabled variable without UpdatePropagation: OpenNew, No. typed, New(), No. typed.
    var
        P: TestPage "HNV D8";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        Observer.Expect('open', '[aO;N:;C:;' + Lines('', 2) + ']h=0');
        Observer.Expect('t1', '[' + Lines('', 2) + ']h=0');
        Observer.Expect('new', '[I:N1;N:;C:;]h=1');
        Observer.Expect('t2', '[' + Lines('', 4) + ']h=1');
        Observer.Expect('close', '[I:N2;]h=2');
        Observer.Verify();
    end;

    [Test]
    procedure HostNewParts_EditableVariable_OpenNew_Field()
    // [SCENARIO] Editable/Enabled variable without UpdatePropagation: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV D8";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        Observer.Expect('open', '[aO;N:;C:;' + Lines('', 2) + ']h=0');
        Observer.Expect('t1', '[I:A1;' + Lines('A1', 3) + 'C:A1;' + Lines('A1', 3) + ']h=1');
        Observer.Expect('new', '[N:;C:;' + Lines('A1', 1) + ']h=1');
        Observer.Expect('t2', '[' + Lines('', 2) + 'I:A2;' + Lines('', 1) + 'C:A2;' + Lines('A2', 3) + ']h=2');
        Observer.Expect('close', '[]h=2');
        Observer.Verify();
    end;

    [Test]
    procedure HostNewParts_EditableVariable_View_Key()
    // [SCENARIO] Editable/Enabled variable without UpdatePropagation, View action: New(), No. typed, New(), No. typed.
    var
        L: TestPage "HNV L D8";
        P: TestPage "HNV D8";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new2'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectViewKey('plain');
    end;

    [Test]
    procedure HostNewParts_EditableVariable_View_Field()
    // [SCENARIO] Editable/Enabled variable without UpdatePropagation, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L D8";
        P: TestPage "HNV D8";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('plain');
    end;

    [Test]
    procedure HostNewParts_FullDocument_OpenNew_Key()
    // [SCENARIO] Document with the full set of parts: OpenNew, No. typed, New(), No. typed.
    var
        P: TestPage "HNV DF";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewKey('full');
    end;

    [Test]
    procedure HostNewParts_FullDocument_OpenNew_Field()
    // [SCENARIO] Document with the full set of parts: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV DF";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('full');
    end;

    [Test]
    procedure HostNewParts_FullDocument_View_Key()
    // [SCENARIO] Document with the full set of parts, View action: New(), No. typed, New(), No. typed.
    var
        L: TestPage "HNV L DF";
        P: TestPage "HNV DF";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new2'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectViewKey('full');
    end;

    [Test]
    procedure HostNewParts_FullDocument_View_Field()
    // [SCENARIO] Document with the full set of parts, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L DF";
        P: TestPage "HNV DF";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('full');
    end;

    [Test]
    procedure HostNewParts_FullDocument_EditEmpty_Key()
    // [SCENARIO] Document with the full set of parts: OpenEdit on no row, New(), No. typed.
    var
        P: TestPage "HNV DF";
    begin
        Init(false);
        P.OpenEdit(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.Close(); S('close');
        ExpectEditEmptyKey('full', 'fullNoFind');
    end;

    [Test]
    procedure HostNewParts_FullDocument_EditEmpty_Field()
    // [SCENARIO] Document with the full set of parts: OpenEdit on no row, New(), Cust typed.
    var
        P: TestPage "HNV DF";
    begin
        Init(false);
        P.OpenEdit(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.Close(); S('close');
        ExpectEditEmptyField('full', 'fullNoFind');
    end;

    [Test]
    procedure HostNewParts_OneCardPart_OpenNew_Field()
    // [SCENARIO] Card, one linked part: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV C0";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('plain');
    end;

    [Test]
    procedure HostNewParts_OneCardPart_View_Field()
    // [SCENARIO] Card, one linked part, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L C0";
        P: TestPage "HNV C0";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('plain');
    end;

    [Test]
    procedure HostNewParts_OneCardPart_EditEmpty_Key()
    // [SCENARIO] Card, one linked part: OpenEdit on no row, New(), No. typed.
    var
        P: TestPage "HNV C0";
    begin
        Init(false);
        P.OpenEdit(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.Close(); S('close');
        ExpectEditEmptyKey('plain', 'plain');
    end;

    [Test]
    procedure HostNewParts_OneCardPart_EditEmpty_Field()
    // [SCENARIO] Card, one linked part: OpenEdit on no row, New(), Cust typed.
    var
        P: TestPage "HNV C0";
    begin
        Init(false);
        P.OpenEdit(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.Close(); S('close');
        ExpectEditEmptyField('plain', 'plain');
    end;

    [Test]
    procedure HostNewParts_FullCard_OpenNew_Key()
    // [SCENARIO] Card with the full set of parts: OpenNew, No. typed, New(), No. typed.
    var
        P: TestPage "HNV CF";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewKey('full');
    end;

    [Test]
    procedure HostNewParts_FullCard_OpenNew_Field()
    // [SCENARIO] Card with the full set of parts: OpenNew, Cust typed, New(), Cust typed.
    var
        P: TestPage "HNV CF";
    begin
        Init(false);
        P.OpenNew(); S('open'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectOpenNewField('full');
    end;

    [Test]
    procedure HostNewParts_FullCard_View_Key()
    // [SCENARIO] Card with the full set of parts, View action: New(), No. typed, New(), No. typed.
    var
        L: TestPage "HNV L CF";
        P: TestPage "HNV CF";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.NoCtl.SetValue('N1'); S('t1'); P.New(); S('new2'); P.NoCtl.SetValue('N2'); S('t2'); P.Close(); S('close');
        ExpectViewKey('full');
    end;

    [Test]
    procedure HostNewParts_FullCard_View_Field()
    // [SCENARIO] Card with the full set of parts, View action: New(), Cust typed, New(), Cust typed.
    var
        L: TestPage "HNV L CF";
        P: TestPage "HNV CF";
    begin
        Init(true);
        L.OpenView(); P.Trap(); L.View().Invoke(); S('open'); P.New(); S('new'); P.CustCtl.SetValue('V1'); S('t1'); P.New(); S('new2'); P.CustCtl.SetValue('V2'); S('t2'); P.Close(); S('close');
        ExpectViewField('full');
    end;
}
