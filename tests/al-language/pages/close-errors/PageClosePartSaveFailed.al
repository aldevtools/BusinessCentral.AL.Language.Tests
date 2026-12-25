// A part whose row cannot be saved while its host page closes: the error of the save by what raises it, on hosts
// of five types with (T) and without (N) close triggers of their own. An A test types into the part and leaves the page open, or closes
// it first; the B test after it reads what ran and which rows are stored. Also: what runs after a
// second OK(), the error codes of FieldError and of a missing record, and a host whose own row changed too.
// BC documentation: learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: a part whose row cannot be saved while its host page closes.
// Fixtures used: own objects, and codeunit "Assert" of the corpus app.
// Probe: written against al-runner issues 11616 and 11128.
// Measured on BC 28.5. BC 27, 28 and 29 are checked by the CI of the pull request that added this file.
// local object: the close triggers and the subscribers of these pages are what the tests check.
table 67107 "PG CloseSave Row"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Must; Code[10]) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnModify()
    begin
        if Log.Is('ModTable') then begin
            Log.Add('t.mod');
            Error('raise t.mod');
        end;
        if Log.Is('TestField') then begin
            Log.Add('t.mod');
            TestField(Must);
        end;
    end;
}

table 67108 "PG CloseSave Host Row"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

codeunit 67124 "PG CloseSave Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Fails: Text;

    procedure Add(T: Text)
    begin
        Trace += T + ';';
    end;

    procedure Take() T: Text
    begin
        T := Trace;
        Trace := '';
    end;

    procedure Fail(What: Text)
    begin
        Fails := What;
    end;

    procedure Is(What: Text): Boolean
    begin
        exit(Fails = What);
    end;
}

page 67284 "PG CloseSave Card Part"
{
    PageType = CardPart;
    SourceTable = "PG CloseSave Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnModifyRecord(): Boolean
    var
        Missing: Record "PG CloseSave Row";
    begin
        Log.Add('p.mod');
        if Log.Is('FieldErr') then
            Rec.FieldError(Must, 'is bad');
        if Log.Is('NotFound') then
            Missing.Get('NOPE');
        if Log.Is('ModPage') then
            Error('raise p.mod');
        if Log.Is('Empty') then
            Error('');
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('p.ins');
        if Log.Is('InsPage') then
            Error('raise p.ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('p.q');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('p.c');
    end;
}

page 67285 "PG CloseSave List Part"
{
    PageType = ListPart;
    SourceTable = "PG CloseSave Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('p.mod');
        if Log.Is('ModPage') then
            Error('raise p.mod');
        if Log.Is('Empty') then
            Error('');
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('p.ins');
        if Log.Is('InsPage') then
            Error('raise p.ins');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('p.q');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('p.c');
    end;
}

page 67286 "PG CloseSave Plain Part"
{
    PageType = CardPart;
    SourceTable = "PG CloseSave Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('p.mod');
        if Log.Is('ModPage') then
            Error('raise p.mod');
        if Log.Is('Empty') then
            Error('');
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('p.ins');
        if Log.Is('InsPage') then
            Error('raise p.ins');
        exit(true);
    end;
}

page 67287 "PG CloseSave Card T"
{
    PageType = Card;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Sub; "PG CloseSave Card Part") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('h.q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('h.c');
    end;
}

page 67288 "PG CloseSave Card N"
{
    PageType = Card;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Sub; "PG CloseSave Card Part") { ApplicationArea = All; }
        }
    }
}

page 67289 "PG CloseSave Document T"
{
    PageType = Document;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Sub; "PG CloseSave Card Part") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('h.q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('h.c');
    end;
}

page 67290 "PG CloseSave Document N"
{
    PageType = Document;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Sub; "PG CloseSave Card Part") { ApplicationArea = All; }
        }
    }
}

page 67291 "PG CloseSave List T"
{
    PageType = List;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Sub; "PG CloseSave Card Part") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('h.q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('h.c');
    end;
}

page 67292 "PG CloseSave List N"
{
    PageType = List;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Sub; "PG CloseSave Card Part") { ApplicationArea = All; }
        }
    }
}

page 67293 "PG CloseSave Card T L"
{
    PageType = Card;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Sub; "PG CloseSave List Part") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('h.q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('h.c');
    end;
}

page 67294 "PG CloseSave Document N L"
{
    PageType = Document;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Sub; "PG CloseSave List Part") { ApplicationArea = All; }
        }
    }
}

page 67295 "PG CloseSave Card T Plain"
{
    PageType = Card;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Sub; "PG CloseSave Plain Part") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('h.q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('h.c');
    end;
}

page 67296 "PG CloseSave ListPlus T"
{
    PageType = ListPlus;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Sub; "PG CloseSave Card Part") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('h.q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('h.c');
    end;
}

page 67297 "PG CloseSave Worksheet T"
{
    PageType = Worksheet;
    SourceTable = "PG CloseSave Host Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Sub; "PG CloseSave Card Part") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseSave Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('h.q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('h.c');
    end;
}

codeunit 67129 "PG CloseSave Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PG CloseSave Log";

    [TryFunction]
    local procedure TryCloseCardT(var P: TestPage "PG CloseSave Card T")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOkCardT(var P: TestPage "PG CloseSave Card T")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseCardN(var P: TestPage "PG CloseSave Card N")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOkCardN(var P: TestPage "PG CloseSave Card N")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseDocumentT(var P: TestPage "PG CloseSave Document T")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOkDocumentT(var P: TestPage "PG CloseSave Document T")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseDocumentN(var P: TestPage "PG CloseSave Document N")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOkDocumentN(var P: TestPage "PG CloseSave Document N")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseListT(var P: TestPage "PG CloseSave List T")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOkListT(var P: TestPage "PG CloseSave List T")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseListN(var P: TestPage "PG CloseSave List N")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOkListN(var P: TestPage "PG CloseSave List N")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseCardTL(var P: TestPage "PG CloseSave Card T L")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOkCardTL(var P: TestPage "PG CloseSave Card T L")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseDocumentNL(var P: TestPage "PG CloseSave Document N L")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOkDocumentNL(var P: TestPage "PG CloseSave Document N L")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseCardTPlain(var P: TestPage "PG CloseSave Card T Plain")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOkCardTPlain(var P: TestPage "PG CloseSave Card T Plain")
    begin
        P.OK().Invoke();
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_End_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, End, B: BC gives T:typed;p.mod;|X1=one 
    [Test]
    procedure Card_T_ModPage_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one 
    [Test]
    procedure Card_T_ModPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModTable, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModTable_End_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModTable');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Card, T, ModTable, End, B: BC gives T:typed;p.mod;t.mod;|X1=one 
    [Test]
    procedure Card_T_ModTable_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModTable, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModTable_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModTable');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, ModTable, Close, B: BC gives T:typed;p.mod;t.mod;T:TestWrapped:raise t.mod;|X1=one 
    [Test]
    procedure Card_T_ModTable_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;T:TestWrapped:raise t.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_TestField_End_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, End, B: BC gives T:typed;p.mod;t.mod;|X1=one 
    [Test]
    procedure Card_T_TestField_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_TestField_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Close, B: BC gives T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;t.mod;|X1=one 
    [Test]
    procedure Card_T_TestField_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;t.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_Empty_End_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, End, B: BC gives T:typed;p.mod;|X1=one 
    [Test]
    procedure Card_T_Empty_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_Empty_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Close, B: BC gives T:typed;p.mod;T:ok;p.mod;|X1=one 
    [Test]
    procedure Card_T_Empty_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, L, InsPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_L_InsPage_End_A()
    var
        P: TestPage "PG CloseSave Card T L";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('InsPage');
        P.Sub.New();
        P.Sub.Code.SetValue('X9');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Card, T, L, InsPage, End, B: BC gives T:typed;p.ins;|X1=one 
    [Test]
    procedure Card_T_L_InsPage_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.ins;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, L, InsPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_L_InsPage_Close_A()
    var
        P: TestPage "PG CloseSave Card T L";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('InsPage');
        P.Sub.New();
        P.Sub.Code.SetValue('X9');
        Log.Add('T:typed');
        Trace(TryCloseCardTL(P));
    end;

    // CLAIM: PG CloseSave, Card, T, L, InsPage, Close, B: BC gives T:typed;p.ins;T:TestWrapped:raise p.ins;|X1=one 
    [Test]
    procedure Card_T_L_InsPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.ins;T:TestWrapped:raise p.ins;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, L, InsDuplicate, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_L_InsDuplicate_End_A()
    var
        P: TestPage "PG CloseSave Card T L";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('InsDuplicate');
        P.Sub.New();
        P.Sub.Code.SetValue('X1');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Card, T, L, InsDuplicate, End, B: BC gives T:typed;p.ins;|X1=one 
    [Test]
    procedure Card_T_L_InsDuplicate_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.ins;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, L, InsDuplicate, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_L_InsDuplicate_Close_A()
    var
        P: TestPage "PG CloseSave Card T L";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('InsDuplicate');
        P.Sub.New();
        P.Sub.Code.SetValue('X1');
        Log.Add('T:typed');
        Trace(TryCloseCardTL(P));
    end;

    // CLAIM: PG CloseSave, Card, T, L, InsDuplicate, Close, B: BC gives T:typed;p.ins;T:TestWrapped:The record in table PG CloseSave Row already exists. Identification fields and values: Code='X1';|X1=one 
    [Test]
    procedure Card_T_L_InsDuplicate_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.ins;T:TestWrapped:The record in table PG CloseSave Row already exists. Identification fields and values: Code=''X1'';|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, L, ModPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_L_ModPage_End_A()
    var
        P: TestPage "PG CloseSave Card T L";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Card, T, L, ModPage, End, B: BC gives T:typed;p.mod;|X1=one 
    [Test]
    procedure Card_T_L_ModPage_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_Ok_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, B: BC gives T:typed;p.mod;T:ok;|X1=one 
    [Test]
    procedure Card_T_ModPage_Ok_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Close, Correct, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_Close_Correct_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Log.Fail('');
        P.Sub.Name.SetValue('three');
        Log.Add('T:end');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Close, Correct, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;T:end;|X1=one 
    [Test]
    procedure Card_T_ModPage_Close_Correct_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;T:end;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Close, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_Close_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Close, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;T:ok;|X1=one 
    [Test]
    procedure Card_T_ModPage_Close_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;T:ok;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Close, Fixed, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_Close_Fixed_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Log.Fail('');
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Close, Fixed, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;T:ok;|X1=one 
    [Test]
    procedure Card_T_ModPage_Close_Fixed_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;T:ok;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, ModPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_ModPage_End_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Document, N, ModPage, End, B: BC gives T:typed;p.mod;|X1=one 
    [Test]
    procedure Document_N_ModPage_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, ModPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_ModPage_Close_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseDocumentN(P));
    end;

    // CLAIM: PG CloseSave, Document, N, ModPage, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one 
    [Test]
    procedure Document_N_ModPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, ModTable, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_ModTable_Close_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModTable');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseDocumentN(P));
    end;

    // CLAIM: PG CloseSave, Document, N, ModTable, Close, B: BC gives T:typed;p.mod;t.mod;T:TestWrapped:raise t.mod;|X1=one 
    [Test]
    procedure Document_N_ModTable_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;T:TestWrapped:raise t.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, TestField, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_TestField_Close_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseDocumentN(P));
    end;

    // CLAIM: PG CloseSave, Document, N, TestField, Close, B: BC gives T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;t.mod;|X1=one 
    [Test]
    procedure Document_N_TestField_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;t.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, L, InsPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_L_InsPage_Close_A()
    var
        P: TestPage "PG CloseSave Document N L";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('InsPage');
        P.Sub.New();
        P.Sub.Code.SetValue('X9');
        Log.Add('T:typed');
        Trace(TryCloseDocumentNL(P));
    end;

    // CLAIM: PG CloseSave, Document, N, L, InsPage, Close, B: BC gives T:typed;p.ins;T:TestWrapped:raise p.ins;|X1=one 
    [Test]
    procedure Document_N_L_InsPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.ins;T:TestWrapped:raise p.ins;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, L, InsDuplicate, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_L_InsDuplicate_Close_A()
    var
        P: TestPage "PG CloseSave Document N L";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('InsDuplicate');
        P.Sub.New();
        P.Sub.Code.SetValue('X1');
        Log.Add('T:typed');
        Trace(TryCloseDocumentNL(P));
    end;

    // CLAIM: PG CloseSave, Document, N, L, InsDuplicate, Close, B: BC gives T:typed;p.ins;T:TestWrapped:The record in table PG CloseSave Row already exists. Identification fields and values: Code='X1';|X1=one 
    [Test]
    procedure Document_N_L_InsDuplicate_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.ins;T:TestWrapped:The record in table PG CloseSave Row already exists. Identification fields and values: Code=''X1'';|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, ModPage, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_ModPage_Ok_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkDocumentN(P));
    end;

    // CLAIM: PG CloseSave, Document, N, ModPage, Ok, B: BC gives T:typed;p.mod;T:ok;|X1=one 
    [Test]
    procedure Document_N_ModPage_Ok_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, ModPage, Close, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_ModPage_Close_Close_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseDocumentN(P));
        Trace(TryCloseDocumentN(P));
    end;

    // CLAIM: PG CloseSave, Document, N, ModPage, Close, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;T:ok;|X1=one 
    [Test]
    procedure Document_N_ModPage_Close_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;T:ok;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, N, ModPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_N_ModPage_End_A()
    var
        P: TestPage "PG CloseSave Card N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Card, N, ModPage, End, B: BC gives T:typed;p.mod;|X1=one 
    [Test]
    procedure Card_N_ModPage_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, N, ModPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_N_ModPage_Close_A()
    var
        P: TestPage "PG CloseSave Card N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardN(P));
    end;

    // CLAIM: PG CloseSave, Card, N, ModPage, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one 
    [Test]
    procedure Card_N_ModPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, T, ModPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_T_ModPage_End_A()
    var
        P: TestPage "PG CloseSave Document T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Document, T, ModPage, End, B: BC gives T:typed;p.mod;|X1=one 
    [Test]
    procedure Document_T_ModPage_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, T, ModPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_T_ModPage_Close_A()
    var
        P: TestPage "PG CloseSave Document T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseDocumentT(P));
    end;

    // CLAIM: PG CloseSave, Document, T, ModPage, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one 
    [Test]
    procedure Document_T_ModPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, List, T, ModPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_T_ModPage_End_A()
    var
        P: TestPage "PG CloseSave List T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, List, T, ModPage, End, B: BC gives T:typed;p.mod;|X1=one 
    [Test]
    procedure List_T_ModPage_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, List, T, ModPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_T_ModPage_Close_A()
    var
        P: TestPage "PG CloseSave List T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseListT(P));
    end;

    // CLAIM: PG CloseSave, List, T, ModPage, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one 
    [Test]
    procedure List_T_ModPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, List, N, ModPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_N_ModPage_End_A()
    var
        P: TestPage "PG CloseSave List N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, List, N, ModPage, End, B: BC gives T:typed;p.mod;|X1=one 
    [Test]
    procedure List_N_ModPage_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, List, N, ModPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_N_ModPage_Close_A()
    var
        P: TestPage "PG CloseSave List N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseListN(P));
    end;

    // CLAIM: PG CloseSave, List, N, ModPage, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one 
    [Test]
    procedure List_N_ModPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, Plain, ModPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_Plain_ModPage_End_A()
    var
        P: TestPage "PG CloseSave Card T Plain";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Card, T, Plain, ModPage, End, B: BC gives T:typed;p.mod;|X1=one 
    [Test]
    procedure Card_T_Plain_ModPage_End_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, Plain, ModPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_Plain_ModPage_Close_A()
    var
        P: TestPage "PG CloseSave Card T Plain";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardTPlain(P));
    end;

    // CLAIM: PG CloseSave, Card, T, Plain, ModPage, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one 
    [Test]
    procedure Card_T_Plain_ModPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Close, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_TestField_Close_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Close, Close, B: BC gives T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;t.mod;T:ok;p.mod;t.mod;|X1=one 
    [Test]
    procedure Card_T_TestField_Close_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;t.mod;T:ok;p.mod;t.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Close, Fixed, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_TestField_Close_Fixed_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Log.Fail('');
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Close, Fixed, B: BC gives T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;p.q;h.q OK;p.c;h.c;|X1=two 
    [Test]
    procedure Card_T_TestField_Close_Fixed_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;p.q;h.q OK;p.c;h.c;|X1=two ');
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Close, Fixed, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_TestField_Close_Fixed_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Log.Fail('');
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Close, Fixed, Close, B: BC gives T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;p.q;h.q OK;p.c;h.c;T:ok;|X1=two 
    [Test]
    procedure Card_T_TestField_Close_Fixed_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;p.q;h.q OK;p.c;h.c;T:ok;|X1=two ');
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_TestField_Ok_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Ok, B: BC gives T:typed;p.mod;t.mod;p.mod;t.mod;T:ok;p.mod;t.mod;|X1=one 
    [Test]
    procedure Card_T_TestField_Ok_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;p.mod;t.mod;T:ok;p.mod;t.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Ok, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_TestField_Ok_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, TestField, Ok, Close, B: BC gives T:typed;p.mod;t.mod;p.mod;t.mod;T:ok;p.mod;t.mod;T:ok;p.mod;t.mod;|X1=one 
    [Test]
    procedure Card_T_TestField_Ok_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;p.mod;t.mod;T:ok;p.mod;t.mod;T:ok;p.mod;t.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Close, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_Empty_Close_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Close, Close, B: BC gives T:typed;p.mod;T:ok;T:TestPageNotOpened:The TestPage is not open.;p.mod;|X1=one 
    [Test]
    procedure Card_T_Empty_Close_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;T:TestPageNotOpened:The TestPage is not open.;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Close, Fixed, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_Empty_Close_Fixed_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Log.Fail('');
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Close, Fixed, B: BC gives T:typed;p.mod;T:ok;p.mod;|X1=two 
    [Test]
    procedure Card_T_Empty_Close_Fixed_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;p.mod;|X1=two ');
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Close, Fixed, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_Empty_Close_Fixed_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Log.Fail('');
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Close, Fixed, Close, B: BC gives T:typed;p.mod;T:ok;T:TestPageNotOpened:The TestPage is not open.;p.mod;|X1=two 
    [Test]
    procedure Card_T_Empty_Close_Fixed_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;T:TestPageNotOpened:The TestPage is not open.;p.mod;|X1=two ');
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_Empty_Ok_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Ok, B: BC gives T:typed;p.mod;p.mod;T:ok;p.mod;|X1=one 
    [Test]
    procedure Card_T_Empty_Ok_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;p.mod;T:ok;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Ok, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_Empty_Ok_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, Empty, Ok, Close, B: BC gives T:typed;p.mod;p.mod;T:ok;p.mod;T:ok;p.mod;|X1=one 
    [Test]
    procedure Card_T_Empty_Ok_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;p.mod;T:ok;p.mod;T:ok;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_Ok_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, Close, B: BC gives T:typed;p.mod;T:ok;T:ok;|X1=one 
    [Test]
    procedure Card_T_ModPage_Ok_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;T:ok;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_Ok_Ok_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
        Trace(TryOkCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, Ok, B: BC gives T:typed;p.mod;T:ok;T:ok;|X1=one 
    [Test]
    procedure Card_T_ModPage_Ok_Ok_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;T:ok;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, Fixed, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_Ok_Fixed_Ok_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
        Log.Fail('');
        Trace(TryOkCardT(P));
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, Fixed, Ok, B: BC gives T:typed;p.mod;T:ok;T:ok;|X1=one 
    [Test]
    procedure Card_T_ModPage_Ok_Fixed_Ok_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;T:ok;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, Fixed, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_Ok_Fixed_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
        Log.Fail('');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, Fixed, B: BC gives T:typed;p.mod;T:ok;|X1=one 
    [Test]
    procedure Card_T_ModPage_Ok_Fixed_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, Errors, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_T_ModPage_Ok_Errors_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        ClearLastError();
        Trace(TryOkCardT(P));
        Log.Add(GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add(Format(P.ValidationErrorCount()) + '/' + Format(P.Sub.ValidationErrorCount()));
    end;

    // CLAIM: PG CloseSave, Card, T, ModPage, Ok, Errors, B: BC gives T:typed;p.mod;T:ok;Dialog:raise p.mod;1/1;|X1=one 
    [Test]
    procedure Card_T_ModPage_Ok_Errors_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;Dialog:raise p.mod;1/1;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, TestField, Close, Fixed, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_TestField_Close_Fixed_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseDocumentN(P));
        Log.Fail('');
    end;

    // CLAIM: PG CloseSave, Document, N, TestField, Close, Fixed, B: BC gives T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;p.q;p.c;|X1=two 
    [Test]
    procedure Document_N_TestField_Close_Fixed_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;p.mod;p.q;p.c;|X1=two ');
    end;

    // CLAIM: PG CloseSave, Document, N, TestField, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_TestField_Ok_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkDocumentN(P));
    end;

    // CLAIM: PG CloseSave, Document, N, TestField, Ok, B: BC gives T:typed;p.mod;t.mod;p.mod;t.mod;T:ok;p.mod;t.mod;|X1=one 
    [Test]
    procedure Document_N_TestField_Ok_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;t.mod;p.mod;t.mod;T:ok;p.mod;t.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, Empty, Close, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_Empty_Close_Close_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseDocumentN(P));
        Trace(TryCloseDocumentN(P));
    end;

    // CLAIM: PG CloseSave, Document, N, Empty, Close, Close, B: BC gives T:typed;p.mod;T:ok;T:TestPageNotOpened:The TestPage is not open.;p.mod;|X1=one 
    [Test]
    procedure Document_N_Empty_Close_Close_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;T:TestPageNotOpened:The TestPage is not open.;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, Empty, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_Empty_Ok_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkDocumentN(P));
    end;

    // CLAIM: PG CloseSave, Document, N, Empty, Ok, B: BC gives T:typed;p.mod;p.mod;T:ok;p.mod;|X1=one 
    [Test]
    procedure Document_N_Empty_Ok_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;p.mod;T:ok;p.mod;|X1=one ');
    end;

    // CLAIM: PG CloseSave, Document, N, ModPage, Ok, Errors, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_N_ModPage_Ok_Errors_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        ClearLastError();
        Trace(TryOkDocumentN(P));
        Log.Add(GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add(Format(P.ValidationErrorCount()) + '/' + Format(P.Sub.ValidationErrorCount()));
    end;

    // CLAIM: PG CloseSave, Document, N, ModPage, Ok, Errors, B: BC gives T:typed;p.mod;T:ok;Dialog:raise p.mod;1/1;|X1=one 
    [Test]
    procedure Document_N_ModPage_Ok_Errors_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:typed;p.mod;T:ok;Dialog:raise p.mod;1/1;|X1=one ');
    end;

    [TryFunction]
    local procedure CloseLP(var P: TestPage "PG CloseSave ListPlus T")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure OkLP(var P: TestPage "PG CloseSave ListPlus T")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure CloseWS(var P: TestPage "PG CloseSave Worksheet T")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure OkWS(var P: TestPage "PG CloseSave Worksheet T")
    begin
        P.OK().Invoke();
    end;

    // CLAIM: PG CloseSave, CardT, Drop, OkOk, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure CardT_Drop_OkOk_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
        Trace(TryOkCardT(P));
        Log.Add('T:--');
        Trace(TryCloseCardT(P));
    end;

    // CLAIM: PG CloseSave, CardT, Drop, OkOk, B: BC gives T:typed;p.mod;T:ok;T:ok;T:--;T:ok;|X1=one H1= 
    [Test]
    procedure CardT_Drop_OkOk_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:ok;T:ok;T:--;T:ok;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, CardT, FieldErr, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure CardT_FieldErr_End_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('FieldErr');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, CardT, FieldErr, End, B: BC gives T:typed;p.mod;|X1=one H1= 
    [Test]
    procedure CardT_FieldErr_End_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, CardT, FieldErr, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure CardT_FieldErr_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('FieldErr');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Log.Add('T:--');
        Trace(TryCloseCardT(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, CardT, FieldErr, Close, B: BC gives T:typed;p.mod;T:TestWrapped:Must is bad in PG CloseSave Row Code='X1'.;T:--;T:ok;T:--;|X1=one H1= 
    [Test]
    procedure CardT_FieldErr_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:TestWrapped:Must is bad in PG CloseSave Row Code=''X1''.;T:--;T:ok;T:--;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, CardT, FieldErr, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure CardT_FieldErr_Ok_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('FieldErr');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
        Log.Add(ErrorText(P.ValidationErrorCount()));
    end;

    // CLAIM: PG CloseSave, CardT, FieldErr, Ok, B: BC gives T:typed;p.mod;T:ok;NCLCSRTS:TableErrorStr:Must is bad in PG CloseSave Row Code='X1'.;1;|X1=one H1= 
    [Test]
    procedure CardT_FieldErr_Ok_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:ok;NCLCSRTS:TableErrorStr:Must is bad in PG CloseSave Row Code=''X1''.;1;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, CardT, NotFound, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure CardT_NotFound_End_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('NotFound');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, CardT, NotFound, End, B: BC gives T:typed;p.mod;|X1=one H1= 
    [Test]
    procedure CardT_NotFound_End_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, CardT, NotFound, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure CardT_NotFound_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('NotFound');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Log.Add('T:--');
        Trace(TryCloseCardT(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, CardT, NotFound, Close, B: BC gives T:typed;p.mod;T:TestWrapped:The PG CloseSave Row does not exist. Identification fields and values: Code='NOPE';T:--;T:ok;T:--;|X1=one H1= 
    [Test]
    procedure CardT_NotFound_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:TestWrapped:The PG CloseSave Row does not exist. Identification fields and values: Code=''NOPE'';T:--;T:ok;T:--;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, CardT, NotFound, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure CardT_NotFound_Ok_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('NotFound');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkCardT(P));
        Log.Add(ErrorText(P.ValidationErrorCount()));
    end;

    // CLAIM: PG CloseSave, CardT, NotFound, Ok, B: BC gives T:typed;p.mod;T:ok;DB:RecordNotFound:The PG CloseSave Row does not exist. Identification fields and values: Code='NOPE';1;|X1=one H1= 
    [Test]
    procedure CardT_NotFound_Ok_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:ok;DB:RecordNotFound:The PG CloseSave Row does not exist. Identification fields and values: Code=''NOPE'';1;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, CardT, HostToo, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure CardT_HostToo_End_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Name.SetValue('host');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, CardT, HostToo, End, B: BC gives T:typed;p.mod;|X1=one H1=host 
    [Test]
    procedure CardT_HostToo_End_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;|X1=one H1=host ');
    end;

    // CLAIM: PG CloseSave, CardT, HostToo, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure CardT_HostToo_Close_A()
    var
        P: TestPage "PG CloseSave Card T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Name.SetValue('host');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseCardT(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, CardT, HostToo, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;T:--;|X1=one H1=host 
    [Test]
    procedure CardT_HostToo_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;T:--;|X1=one H1=host ');
    end;

    // CLAIM: PG CloseSave, DocN, Drop, OkOk, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure DocN_Drop_OkOk_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkDocumentN(P));
        Trace(TryOkDocumentN(P));
        Log.Add('T:--');
        Trace(TryCloseDocumentN(P));
    end;

    // CLAIM: PG CloseSave, DocN, Drop, OkOk, B: BC gives T:typed;p.mod;T:ok;T:ok;T:--;T:ok;|X1=one H1= 
    [Test]
    procedure DocN_Drop_OkOk_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:ok;T:ok;T:--;T:ok;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, DocN, FieldErr, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure DocN_FieldErr_End_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('FieldErr');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, DocN, FieldErr, End, B: BC gives T:typed;p.mod;|X1=one H1= 
    [Test]
    procedure DocN_FieldErr_End_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, DocN, FieldErr, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure DocN_FieldErr_Close_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('FieldErr');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseDocumentN(P));
        Log.Add('T:--');
        Trace(TryCloseDocumentN(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, DocN, FieldErr, Close, B: BC gives T:typed;p.mod;T:TestWrapped:Must is bad in PG CloseSave Row Code='X1'.;T:--;T:ok;T:--;|X1=one H1= 
    [Test]
    procedure DocN_FieldErr_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:TestWrapped:Must is bad in PG CloseSave Row Code=''X1''.;T:--;T:ok;T:--;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, DocN, FieldErr, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure DocN_FieldErr_Ok_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('FieldErr');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkDocumentN(P));
        Log.Add(ErrorText(P.ValidationErrorCount()));
    end;

    // CLAIM: PG CloseSave, DocN, FieldErr, Ok, B: BC gives T:typed;p.mod;T:ok;NCLCSRTS:TableErrorStr:Must is bad in PG CloseSave Row Code='X1'.;1;|X1=one H1= 
    [Test]
    procedure DocN_FieldErr_Ok_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:ok;NCLCSRTS:TableErrorStr:Must is bad in PG CloseSave Row Code=''X1''.;1;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, DocN, NotFound, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure DocN_NotFound_End_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('NotFound');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, DocN, NotFound, End, B: BC gives T:typed;p.mod;|X1=one H1= 
    [Test]
    procedure DocN_NotFound_End_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, DocN, NotFound, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure DocN_NotFound_Close_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('NotFound');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseDocumentN(P));
        Log.Add('T:--');
        Trace(TryCloseDocumentN(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, DocN, NotFound, Close, B: BC gives T:typed;p.mod;T:TestWrapped:The PG CloseSave Row does not exist. Identification fields and values: Code='NOPE';T:--;T:ok;T:--;|X1=one H1= 
    [Test]
    procedure DocN_NotFound_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:TestWrapped:The PG CloseSave Row does not exist. Identification fields and values: Code=''NOPE'';T:--;T:ok;T:--;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, DocN, NotFound, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure DocN_NotFound_Ok_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('NotFound');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryOkDocumentN(P));
        Log.Add(ErrorText(P.ValidationErrorCount()));
    end;

    // CLAIM: PG CloseSave, DocN, NotFound, Ok, B: BC gives T:typed;p.mod;T:ok;DB:RecordNotFound:The PG CloseSave Row does not exist. Identification fields and values: Code='NOPE';1;|X1=one H1= 
    [Test]
    procedure DocN_NotFound_Ok_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:ok;DB:RecordNotFound:The PG CloseSave Row does not exist. Identification fields and values: Code=''NOPE'';1;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, DocN, HostToo, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure DocN_HostToo_End_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Name.SetValue('host');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, DocN, HostToo, End, B: BC gives T:typed;p.mod;|X1=one H1=host 
    [Test]
    procedure DocN_HostToo_End_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;|X1=one H1=host ');
    end;

    // CLAIM: PG CloseSave, DocN, HostToo, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure DocN_HostToo_Close_A()
    var
        P: TestPage "PG CloseSave Document N";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Name.SetValue('host');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(TryCloseDocumentN(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, DocN, HostToo, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;T:--;|X1=one H1=host 
    [Test]
    procedure DocN_HostToo_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;T:--;|X1=one H1=host ');
    end;

    // CLAIM: PG CloseSave, ListPlus, ModPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure ListPlus_ModPage_End_A()
    var
        P: TestPage "PG CloseSave ListPlus T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, ListPlus, ModPage, End, B: BC gives T:typed;p.mod;|X1=one H1= 
    [Test]
    procedure ListPlus_ModPage_End_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, ListPlus, ModPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure ListPlus_ModPage_Close_A()
    var
        P: TestPage "PG CloseSave ListPlus T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(CloseLP(P));
        Log.Add('T:--');
        Trace(CloseLP(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, ListPlus, ModPage, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;T:--;T:ok;T:--;|X1=one H1= 
    [Test]
    procedure ListPlus_ModPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;T:--;T:ok;T:--;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, ListPlus, TestField, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure ListPlus_TestField_Close_A()
    var
        P: TestPage "PG CloseSave ListPlus T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(CloseLP(P));
        Log.Add('T:--');
        Trace(CloseLP(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, ListPlus, TestField, Close, B: BC gives T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;T:--;p.mod;t.mod;T:ok;T:--;p.mod;t.mod;|X1=one H1= 
    [Test]
    procedure ListPlus_TestField_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;T:--;p.mod;t.mod;T:ok;T:--;p.mod;t.mod;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, ListPlus, Empty, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure ListPlus_Empty_Close_A()
    var
        P: TestPage "PG CloseSave ListPlus T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(CloseLP(P));
        Log.Add('T:--');
        Trace(CloseLP(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, ListPlus, Empty, Close, B: BC gives T:typed;p.mod;T:ok;T:--;T:TestPageNotOpened:The TestPage is not open.;T:--;p.mod;|X1=one H1= 
    [Test]
    procedure ListPlus_Empty_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:ok;T:--;T:TestPageNotOpened:The TestPage is not open.;T:--;p.mod;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, ListPlus, ModPage, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure ListPlus_ModPage_Ok_A()
    var
        P: TestPage "PG CloseSave ListPlus T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(OkLP(P));
        Log.Add(ErrorText(P.ValidationErrorCount()));
    end;

    // CLAIM: PG CloseSave, ListPlus, ModPage, Ok, B: BC gives T:typed;p.mod;T:ok;Dialog:raise p.mod;1;|X1=one H1= 
    [Test]
    procedure ListPlus_ModPage_Ok_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:ok;Dialog:raise p.mod;1;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, Worksheet, ModPage, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Worksheet_ModPage_End_A()
    var
        P: TestPage "PG CloseSave Worksheet T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
    end;

    // CLAIM: PG CloseSave, Worksheet, ModPage, End, B: BC gives T:typed;p.mod;|X1=one H1= 
    [Test]
    procedure Worksheet_ModPage_End_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, Worksheet, ModPage, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Worksheet_ModPage_Close_A()
    var
        P: TestPage "PG CloseSave Worksheet T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(CloseWS(P));
        Log.Add('T:--');
        Trace(CloseWS(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, Worksheet, ModPage, Close, B: BC gives T:typed;p.mod;T:TestWrapped:raise p.mod;T:--;T:ok;T:--;|X1=one H1= 
    [Test]
    procedure Worksheet_ModPage_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:TestWrapped:raise p.mod;T:--;T:ok;T:--;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, Worksheet, TestField, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Worksheet_TestField_Close_A()
    var
        P: TestPage "PG CloseSave Worksheet T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('TestField');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(CloseWS(P));
        Log.Add('T:--');
        Trace(CloseWS(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, Worksheet, TestField, Close, B: BC gives T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;T:--;p.mod;t.mod;T:ok;T:--;p.mod;t.mod;|X1=one H1= 
    [Test]
    procedure Worksheet_TestField_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;t.mod;T:TestWrapped:Must must have a value in PG CloseSave Row: Code=X1. It cannot be zero or empty.;T:--;p.mod;t.mod;T:ok;T:--;p.mod;t.mod;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, Worksheet, Empty, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Worksheet_Empty_Close_A()
    var
        P: TestPage "PG CloseSave Worksheet T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('Empty');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(CloseWS(P));
        Log.Add('T:--');
        Trace(CloseWS(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseSave, Worksheet, Empty, Close, B: BC gives T:typed;p.mod;T:ok;T:--;T:TestPageNotOpened:The TestPage is not open.;T:--;p.mod;|X1=one H1= 
    [Test]
    procedure Worksheet_Empty_Close_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:ok;T:--;T:TestPageNotOpened:The TestPage is not open.;T:--;p.mod;|X1=one H1= ');
    end;

    // CLAIM: PG CloseSave, Worksheet, ModPage, Ok, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Worksheet_ModPage_Ok_A()
    var
        P: TestPage "PG CloseSave Worksheet T";
    begin
        Init();
        ClearLastError();
        P.OpenEdit();
        Log.Fail('ModPage');
        P.Sub.Name.SetValue('two');
        Log.Add('T:typed');
        Trace(OkWS(P));
        Log.Add(ErrorText(P.ValidationErrorCount()));
    end;

    // CLAIM: PG CloseSave, Worksheet, ModPage, Ok, B: BC gives T:typed;p.mod;T:ok;Dialog:raise p.mod;1;|X1=one H1= 
    [Test]
    procedure Worksheet_ModPage_Ok_B()
    begin
        Check(Log.Take() + '|' + Names() + HostNames(), 'T:typed;p.mod;T:ok;Dialog:raise p.mod;1;|X1=one H1= ');
    end;

    local procedure ErrorText(Count: Integer): Text
    begin
        exit(GetLastErrorCode() + ':' + GetLastErrorText() + ';' + Format(Count));
    end;

    local procedure HostNames() T: Text
    var
        HostRow: Record "PG CloseSave Host Row";
    begin
        if HostRow.FindSet() then
            repeat
                T += HostRow.Code + '=' + HostRow.Name + ' ';
            until HostRow.Next() = 0;
    end;

    local procedure Trace(Closed: Boolean)
    begin
        if Closed then
            Log.Add('T:ok')
        else
            Log.Add('T:' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    local procedure Init()
    var
        Row: Record "PG CloseSave Row";
        HostRow: Record "PG CloseSave Host Row";
    begin
        Log.Fail('');
        Row.DeleteAll();
        Row.Code := 'X1';
        Row.Name := 'one';
        Row.Insert();
        HostRow.DeleteAll();
        HostRow.Code := 'H1';
        HostRow.Insert();
        Log.Take();
    end;

    local procedure Names() T: Text
    var
        Row: Record "PG CloseSave Row";
    begin
        if Row.FindSet() then
            repeat
                T += Row.Code + '=' + Row.Name + ' ';
            until Row.Next() = 0;
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'What ran');
    end;
}
