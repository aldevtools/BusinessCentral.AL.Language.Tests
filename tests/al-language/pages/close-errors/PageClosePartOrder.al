// The order in which a page and its parts run OnQueryClosePage and OnClosePage, by what closes the page, by the host page type and
// source table, and by the parts: two or three, over a table or none, one hidden, two that show the same page.
// BC documentation: learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: the closing order of a page and its parts.
// Fixtures used: own objects, and codeunit "Assert" of the corpus app.
// Probe: written against al-runner issues 11616 and 11128.
// Measured on BC 28.5. BC 27, 28 and 29 are checked by the CI of the pull request that added this file.
// local object: the close triggers and the subscribers of these pages are what the tests check.
table 67101 "PG CloseOrder Row"
{
    fields
    {
        field(1; Code; Code[10]) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

codeunit 67111 "PG CloseOrder Log"
{
    SingleInstance = true;

    var
        Trace: Text;

    procedure Add(T: Text)
    begin
        Trace += T + ';';
    end;

    procedure Take() T: Text
    begin
        T := Trace;
        Trace := '';
    end;
}

page 67141 "PG CloseOrder A"
{
    PageType = ListPart;
    SourceTable = "PG CloseOrder Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Code; Rec.Code) { }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('A.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('A.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
}

page 67197 "PG CloseOrder B"
{
    PageType = ListPart;
    SourceTable = "PG CloseOrder Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Code; Rec.Code) { }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('B.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('B.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
}

page 67198 "PG CloseOrder C"
{
    PageType = ListPart;
    SourceTable = "PG CloseOrder Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Code; Rec.Code) { }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('C.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
}

page 67199 "PG CloseOrder K"
{
    PageType = ListPart;
    SourceTable = "PG CloseOrder Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Code; Rec.Code) { }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('K' + Rec.Code + '.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('K' + Rec.Code + '.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
}

page 67200 "PG CloseOrder NA"
{
    PageType = CardPart;

    layout
    {
        area(Content)
        {
            field(Txt; Txt) { }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('NA.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('NA.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
        Txt: Text;
}

page 67201 "PG CloseOrder NB"
{
    PageType = CardPart;

    layout
    {
        area(Content)
        {
            field(Txt; Txt) { }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('NB.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('NB.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
        Txt: Text;
}

page 67202 "PG CloseOrder NC"
{
    PageType = CardPart;

    layout
    {
        area(Content)
        {
            field(Txt; Txt) { }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('NC.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('NC.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
        Txt: Text;
}

page 67204 "PG CloseOrder Two"
{
    PageType = Card;
    SourceTable = "PG CloseOrder Row";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { }
            part(P1; "PG CloseOrder A") {  }
            part(P2; "PG CloseOrder B") {  }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('H.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('H.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
}

page 67205 "PG CloseOrder Three"
{
    PageType = Card;
    SourceTable = "PG CloseOrder Row";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { }
            part(P1; "PG CloseOrder A") {  }
            part(P2; "PG CloseOrder B") {  }
            part(P3; "PG CloseOrder C") {  }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('H.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('H.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
}

page 67208 "PG CloseOrder ListTwo"
{
    PageType = List;
    SourceTable = "PG CloseOrder Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Code; Rec.Code) { }
            }
        }
        area(FactBoxes)
        {
            part(P1; "PG CloseOrder A") {  }
            part(P2; "PG CloseOrder B") {  }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('H.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('H.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
}

page 67209 "PG CloseOrder NoSrcThree"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Txt; Txt) { }
            part(P1; "PG CloseOrder NA") {  }
            part(P2; "PG CloseOrder NB") {  }
            part(P3; "PG CloseOrder NC") {  }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('H.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('H.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
        Txt: Text;
}

page 67210 "PG CloseOrder NoSrcList"
{
    PageType = Worksheet;

    layout
    {
        area(Content)
        {
            field(Txt; Txt) { }
            part(P1; "PG CloseOrder NA") {  }
            part(P2; "PG CloseOrder NB") {  }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('H.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('H.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
        Txt: Text;
}

page 67215 "PG CloseOrder Hidden"
{
    PageType = Card;
    SourceTable = "PG CloseOrder Row";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { }
            part(P1; "PG CloseOrder A") {  }
            part(P2; "PG CloseOrder B") { Visible = Shown; }
            part(P3; "PG CloseOrder C") {  }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('H.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('H.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
        Shown: Boolean;
}

page 67216 "PG CloseOrder Same"
{
    PageType = Card;
    SourceTable = "PG CloseOrder Row";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { }
            part(P1; "PG CloseOrder K") { SubPageLink = Code = const('X1'); }
            part(P2; "PG CloseOrder K") { SubPageLink = Code = const('X2'); }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('H.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('H.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
}

page 67217 "PG CloseOrder Mixed"
{
    PageType = Card;
    SourceTable = "PG CloseOrder Row";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { }
            part(P1; "PG CloseOrder A") {  }
            part(P2; "PG CloseOrder NB") {  }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('H.q(' + Format(CloseAction) + ')');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('H.c');
    end;

    var
        Log: Codeunit "PG CloseOrder Log";
}

codeunit 67112 "PG CloseOrder Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PG CloseOrder Log";

    // CLAIM: PG CloseOrder, Two, TestPageClose: BC gives B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;
    [Test]
    procedure Two_TestPageClose()
    var
        P: TestPage "PG CloseOrder Two";
    begin
        Init();
        P.OpenView();
        P.Close();
        Check('B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Two, TestPageOk: BC gives B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;
    [Test]
    procedure Two_TestPageOk()
    var
        P: TestPage "PG CloseOrder Two";
    begin
        Init();
        P.OpenEdit();
        P.OK().Invoke();
        Check('B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Two, PageRun, HandlerReturn: BC gives B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;
    [Test]
    [HandlerFunctions('TwoRunReturn')]
    procedure Two_PageRun_HandlerReturn()
    begin
        Init();
        Page.Run(Page::"PG CloseOrder Two");
        Check('B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Two, PageRun, HandlerClose: BC gives B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;
    [Test]
    [HandlerFunctions('TwoRunClose')]
    procedure Two_PageRun_HandlerClose()
    begin
        Init();
        Page.Run(Page::"PG CloseOrder Two");
        Check('B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Two, RunModal, HandlerOk: BC gives B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;
    [Test]
    [HandlerFunctions('TwoModal')]
    procedure Two_RunModal_HandlerOk()
    var
        P: Page "PG CloseOrder Two";
    begin
        Init();
        P.RunModal();
        Check('B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Three, TestPageClose: BC gives C.q(None);B.q(None);A.q(None);H.q(OK);C.c;B.c;A.c;H.c;
    [Test]
    procedure Three_TestPageClose()
    var
        P: TestPage "PG CloseOrder Three";
    begin
        Init();
        P.OpenView();
        P.Close();
        Check('C.q(None);B.q(None);A.q(None);H.q(OK);C.c;B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, ListTwo, TestPageClose: BC gives B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;
    [Test]
    procedure ListTwo_TestPageClose()
    var
        P: TestPage "PG CloseOrder ListTwo";
    begin
        Init();
        P.OpenView();
        P.Close();
        Check('B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, ListTwo, TestPageOk: BC gives B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;
    [Test]
    procedure ListTwo_TestPageOk()
    var
        P: TestPage "PG CloseOrder ListTwo";
    begin
        Init();
        P.OpenEdit();
        P.OK().Invoke();
        Check('B.q(None);A.q(None);H.q(OK);B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, NoSrcThree, TestPageClose: BC gives NC.q(None);NB.q(None);NA.q(None);H.q(OK);NC.c;NB.c;NA.c;H.c;
    [Test]
    procedure NoSrcThree_TestPageClose()
    var
        P: TestPage "PG CloseOrder NoSrcThree";
    begin
        Init();
        P.OpenView();
        P.Close();
        Check('NC.q(None);NB.q(None);NA.q(None);H.q(OK);NC.c;NB.c;NA.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, NoSrcThree, TestPageOk: BC gives NC.q(None);NB.q(None);NA.q(None);H.q(OK);NC.c;NB.c;NA.c;H.c;
    [Test]
    procedure NoSrcThree_TestPageOk()
    var
        P: TestPage "PG CloseOrder NoSrcThree";
    begin
        Init();
        P.OpenEdit();
        P.OK().Invoke();
        Check('NC.q(None);NB.q(None);NA.q(None);H.q(OK);NC.c;NB.c;NA.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, NoSrcThree, PageRun, HandlerReturn: BC gives NC.q(None);NB.q(None);NA.q(None);H.q(OK);NC.c;NB.c;NA.c;H.c;
    [Test]
    [HandlerFunctions('NoSrcThreeRunReturn')]
    procedure NoSrcThree_PageRun_HandlerReturn()
    begin
        Init();
        Page.Run(Page::"PG CloseOrder NoSrcThree");
        Check('NC.q(None);NB.q(None);NA.q(None);H.q(OK);NC.c;NB.c;NA.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, NoSrcThree, PageRun, HandlerClose: BC gives NC.q(None);NB.q(None);NA.q(None);H.q(OK);NC.c;NB.c;NA.c;H.c;
    [Test]
    [HandlerFunctions('NoSrcThreeRunClose')]
    procedure NoSrcThree_PageRun_HandlerClose()
    begin
        Init();
        Page.Run(Page::"PG CloseOrder NoSrcThree");
        Check('NC.q(None);NB.q(None);NA.q(None);H.q(OK);NC.c;NB.c;NA.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, NoSrcThree, RunModal, HandlerOk: BC gives NC.q(None);NB.q(None);NA.q(None);H.q(OK);NC.c;NB.c;NA.c;H.c;
    [Test]
    [HandlerFunctions('NoSrcThreeModal')]
    procedure NoSrcThree_RunModal_HandlerOk()
    var
        P: Page "PG CloseOrder NoSrcThree";
    begin
        Init();
        P.RunModal();
        Check('NC.q(None);NB.q(None);NA.q(None);H.q(OK);NC.c;NB.c;NA.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, NoSrcList, TestPageClose: BC gives NB.q(None);NA.q(None);H.q(OK);NB.c;NA.c;H.c;
    [Test]
    procedure NoSrcList_TestPageClose()
    var
        P: TestPage "PG CloseOrder NoSrcList";
    begin
        Init();
        P.OpenView();
        P.Close();
        Check('NB.q(None);NA.q(None);H.q(OK);NB.c;NA.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Hidden, TestPageClose: BC gives C.q(None);B.q(None);A.q(None);H.q(OK);C.c;B.c;A.c;H.c;
    [Test]
    procedure Hidden_TestPageClose()
    var
        P: TestPage "PG CloseOrder Hidden";
    begin
        Init();
        P.OpenView();
        P.Close();
        Check('C.q(None);B.q(None);A.q(None);H.q(OK);C.c;B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Hidden, PageRun, HandlerReturn: BC gives C.q(None);B.q(None);A.q(None);H.q(OK);C.c;B.c;A.c;H.c;
    [Test]
    [HandlerFunctions('HiddenRunReturn')]
    procedure Hidden_PageRun_HandlerReturn()
    begin
        Init();
        Page.Run(Page::"PG CloseOrder Hidden");
        Check('C.q(None);B.q(None);A.q(None);H.q(OK);C.c;B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Hidden, PageRun, HandlerClose: BC gives C.q(None);B.q(None);A.q(None);H.q(OK);C.c;B.c;A.c;H.c;
    [Test]
    [HandlerFunctions('HiddenRunClose')]
    procedure Hidden_PageRun_HandlerClose()
    begin
        Init();
        Page.Run(Page::"PG CloseOrder Hidden");
        Check('C.q(None);B.q(None);A.q(None);H.q(OK);C.c;B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Hidden, RunModal, HandlerOk: BC gives C.q(None);B.q(None);A.q(None);H.q(OK);C.c;B.c;A.c;H.c;
    [Test]
    [HandlerFunctions('HiddenModal')]
    procedure Hidden_RunModal_HandlerOk()
    var
        P: Page "PG CloseOrder Hidden";
    begin
        Init();
        P.RunModal();
        Check('C.q(None);B.q(None);A.q(None);H.q(OK);C.c;B.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Same, TestPageClose: BC gives KX2.q(None);KX1.q(None);H.q(OK);KX2.c;KX1.c;H.c;
    [Test]
    procedure Same_TestPageClose()
    var
        P: TestPage "PG CloseOrder Same";
    begin
        Init();
        P.OpenView();
        P.Close();
        Check('KX2.q(None);KX1.q(None);H.q(OK);KX2.c;KX1.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Same, PageRun, HandlerReturn: BC gives KX2.q(None);KX1.q(None);H.q(OK);KX2.c;KX1.c;H.c;
    [Test]
    [HandlerFunctions('SameRunReturn')]
    procedure Same_PageRun_HandlerReturn()
    begin
        Init();
        Page.Run(Page::"PG CloseOrder Same");
        Check('KX2.q(None);KX1.q(None);H.q(OK);KX2.c;KX1.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Same, PageRun, HandlerClose: BC gives KX2.q(None);KX1.q(None);H.q(OK);KX2.c;KX1.c;H.c;
    [Test]
    [HandlerFunctions('SameRunClose')]
    procedure Same_PageRun_HandlerClose()
    begin
        Init();
        Page.Run(Page::"PG CloseOrder Same");
        Check('KX2.q(None);KX1.q(None);H.q(OK);KX2.c;KX1.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Same, RunModal, HandlerOk: BC gives KX2.q(None);KX1.q(None);H.q(OK);KX2.c;KX1.c;H.c;
    [Test]
    [HandlerFunctions('SameModal')]
    procedure Same_RunModal_HandlerOk()
    var
        P: Page "PG CloseOrder Same";
    begin
        Init();
        P.RunModal();
        Check('KX2.q(None);KX1.q(None);H.q(OK);KX2.c;KX1.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Mixed, TestPageClose: BC gives NB.q(None);A.q(None);H.q(OK);NB.c;A.c;H.c;
    [Test]
    procedure Mixed_TestPageClose()
    var
        P: TestPage "PG CloseOrder Mixed";
    begin
        Init();
        P.OpenView();
        P.Close();
        Check('NB.q(None);A.q(None);H.q(OK);NB.c;A.c;H.c;');
    end;

    // CLAIM: PG CloseOrder, Mixed, TestPageOk: BC gives NB.q(None);A.q(None);H.q(OK);NB.c;A.c;H.c;
    [Test]
    procedure Mixed_TestPageOk()
    var
        P: TestPage "PG CloseOrder Mixed";
    begin
        Init();
        P.OpenEdit();
        P.OK().Invoke();
        Check('NB.q(None);A.q(None);H.q(OK);NB.c;A.c;H.c;');
    end;

    [PageHandler]
    procedure TwoRunReturn(var P: TestPage "PG CloseOrder Two")
    begin
    end;

    [PageHandler]
    procedure TwoRunClose(var P: TestPage "PG CloseOrder Two")
    begin
        P.Close();
    end;

    [ModalPageHandler]
    procedure TwoModal(var P: TestPage "PG CloseOrder Two")
    begin
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure NoSrcThreeRunReturn(var P: TestPage "PG CloseOrder NoSrcThree")
    begin
    end;

    [PageHandler]
    procedure NoSrcThreeRunClose(var P: TestPage "PG CloseOrder NoSrcThree")
    begin
        P.Close();
    end;

    [ModalPageHandler]
    procedure NoSrcThreeModal(var P: TestPage "PG CloseOrder NoSrcThree")
    begin
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure HiddenRunReturn(var P: TestPage "PG CloseOrder Hidden")
    begin
    end;

    [PageHandler]
    procedure HiddenRunClose(var P: TestPage "PG CloseOrder Hidden")
    begin
        P.Close();
    end;

    [ModalPageHandler]
    procedure HiddenModal(var P: TestPage "PG CloseOrder Hidden")
    begin
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure SameRunReturn(var P: TestPage "PG CloseOrder Same")
    begin
    end;

    [PageHandler]
    procedure SameRunClose(var P: TestPage "PG CloseOrder Same")
    begin
        P.Close();
    end;

    [ModalPageHandler]
    procedure SameModal(var P: TestPage "PG CloseOrder Same")
    begin
        P.OK().Invoke();
    end;

    local procedure Init()
    var
        Row: Record "PG CloseOrder Row";
    begin
        Row.DeleteAll();
        Row.Code := 'X1';
        Row.Insert();
        Row.Code := 'X2';
        Row.Insert();
        Log.Take();
    end;

    local procedure Check(Expected: Text)
    var
        Actual: Text;
    begin
        Actual := Log.Take();
        Assert.AreEqual(Expected, Actual, 'What ran');
    end;
}
