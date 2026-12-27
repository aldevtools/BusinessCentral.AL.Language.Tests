// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: none (table "TVM Row" of TestFieldSetValueViewMode.al; pages of TestFieldSetValueKeyState.al; own pages and
//   codeunit 83972 - 83980)
//   (writer TVE)
// local object: the pages' own page types, parts and triggers are under test
// Probe: al-runner issue 11491: SetValue on the key of a row stored with a blank key; and on a stored row, what the
//   ignored key write does to the focus and a waiting header reread, and parts in FactBoxes or with part control properties.
// Result (27.5, 28.5 and 29.0 alike): a row already stored with a blank key keeps it (OpenNew, and New() on a Card and a
//   Document); on a List and a Worksheet after New() the row is not stored yet and takes the key. A list part in the
//   FactBoxes shows the typed key and stores nothing; a card part there shows the typed key. A part control that is not
//   editable or not enabled keeps the key. The ignored write moves the focus to the key control and runs the header reread
//   a part's DrillDown left.
// A Worksheet cannot be opened with OpenNew (Worksheet_OpenNew, datatypes/testpage/data-type/ImplicitCreation.al).

page 83972 "TVE List"
{
    PageType = List;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(Code2Ctl; Rec.Code2) { ApplicationArea = All; }
            }
        }
    }
}

page 83973 "TVE Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            field(Code2Ctl; Rec.Code2) { ApplicationArea = All; }
        }
    }
}

page 83974 "TVE FactBox Host"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "TVS Stored Part") { ApplicationArea = All; }
        }
    }
}

page 83975 "TVE FactBox Card Host"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Lines; "TVS Temp Card Part") { ApplicationArea = All; }
        }
    }
}

page 83976 "TVE Locked Part Host"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "TVS Stored Part") { ApplicationArea = All; Editable = false; }
        }
    }
}

page 83977 "TVE Disabled Part Host"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "TVS Stored Part") { ApplicationArea = All; Enabled = false; }
        }
    }
}

page 83978 "TVE Drill Part"
{
    PageType = CardPart;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NameCtl; Rec.Name)
            {
                ApplicationArea = All;

                trigger OnDrillDown()
                var
                    Row: Record "TVM Row";
                begin
                    Row.Get('H');
                    Row.Name := 'drilled';
                    Row.Modify();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}

page 83979 "TVE Drill Host"
{
    PageType = Document;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "TVE Drill Part") { ApplicationArea = All; }
        }
    }
}

codeunit 83980 "TVE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TestField_SetValue_BlankKey_List_OpenNew_NameFirst_KeepsBlank()
    // CLAIM: SetValue on the key after a field outside the key was typed first, List opened with OpenNew: the key stays blank and Close stores the blank-key row.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE List";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        P.NameCtl.SetValue('typed');
        Seen := 'typed=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'typed=//,;value=;written=//,;closed=/typed/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_BlankKey_Card_OpenNew_NameFirst_KeepsBlank()
    // CLAIM: SetValue on the key after a field outside the key was typed first, Card opened with OpenNew: the key stays blank and Close stores the blank-key row.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        P.NameCtl.SetValue('typed');
        Seen := 'typed=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'typed=//,;value=;written=//,;closed=/typed/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_BlankKey_Document_OpenNew_NameFirst_KeepsBlank()
    // CLAIM: SetValue on the key after a field outside the key was typed first, Document opened with OpenNew: the key stays blank and Close stores the blank-key row.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Document";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        P.NameCtl.SetValue('typed');
        Seen := 'typed=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'typed=//,;value=;written=//,;closed=/typed/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_BlankKey_List_NewCall_NameFirst_TakesKey()
    // CLAIM: SetValue on the key after a field outside the key was typed first, List after New(): the row is not stored yet and takes the key.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE List";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.New();
        P.NameCtl.SetValue('typed');
        Seen := 'typed=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'typed=H/name/,;value=K;written=H/name/,;closed=H/name/,K/typed/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_BlankKey_Card_NewCall_NameFirst_KeepsBlank()
    // CLAIM: SetValue on the key after a field outside the key was typed first, Card after New(): the blank-key row is already stored and keeps its key.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.New();
        P.NameCtl.SetValue('typed');
        Seen := 'typed=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'typed=//,H/name/,;value=;written=//,H/name/,;closed=/typed/,H/name/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_BlankKey_Document_NewCall_NameFirst_KeepsBlank()
    // CLAIM: SetValue on the key after a field outside the key was typed first, Document after New(): the blank-key row is already stored and keeps its key.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Document";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.New();
        P.NameCtl.SetValue('typed');
        Seen := 'typed=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'typed=//,H/name/,;value=;written=//,H/name/,;closed=/typed/,H/name/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_BlankKey_Worksheet_NewCall_NameFirst_TakesKey()
    // CLAIM: SetValue on the key after a field outside the key was typed first, Worksheet after New(): the row is not stored yet and takes the key.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Worksheet";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.New();
        P.NameCtl.SetValue('typed');
        Seen := 'typed=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'typed=H/name/,;value=K;written=H/name/,;closed=H/name/,K/typed/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Focus_List_KeyWrite_ThenNew_InsertsAtSecondField()
    // CLAIM: Where the focus stands after a key write on a stored row, List: the new row is inserted at the second field write.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE List";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.NameCtl.SetValue('a');
        Seen := 'first=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';key=' + Rows();
        P.New();
        P.NameCtl.SetValue('b');
        Seen += ';name=' + Rows();
        P.Code2Ctl.SetValue('c');
        Seen += ';code2=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'first=H/name/,;key=H/name/,;name=H/a/,;code2=/b/,H/a/,;closed=/b/C,H/a/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Focus_List_NoKeyWrite_ThenNew_InsertsAtClose()
    // CLAIM: The control without a key write, List: the new row is inserted at Close.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE List";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.NameCtl.SetValue('a');
        Seen := 'first=' + Rows();
        P.New();
        P.NameCtl.SetValue('b');
        Seen += ';name=' + Rows();
        P.Code2Ctl.SetValue('c');
        Seen += ';code2=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'first=H/name/,;name=H/a/,;code2=H/a/,;closed=/b/C,H/a/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Focus_Card_KeyWrite_ThenNew_InsertsAtFirstField()
    // CLAIM: Where the focus stands after a key write on a stored row, Card: the blank-key row is stored at the first field write.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.NameCtl.SetValue('a');
        Seen := 'first=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';key=' + Rows();
        P.New();
        P.NameCtl.SetValue('b');
        Seen += ';name=' + Rows();
        P.Code2Ctl.SetValue('c');
        Seen += ';code2=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'first=H/name/,;key=H/name/,;name=//,H/a/,;code2=//,H/a/,;closed=/b/C,H/a/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Focus_Card_NoKeyWrite_ThenNew_InsertsAtSecondField()
    // CLAIM: The control without a key write, Card: the new row is inserted at the second field write.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.NameCtl.SetValue('a');
        Seen := 'first=' + Rows();
        P.New();
        P.NameCtl.SetValue('b');
        Seen += ';name=' + Rows();
        P.Code2Ctl.SetValue('c');
        Seen += ';code2=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'first=H/name/,;name=H/a/,;code2=/b/,H/a/,;closed=/b/C,H/a/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Drill_KeyWrite_HeaderRead_RereadsHeader()
    // CLAIM: A header read after a part's DrillDown changed the header: a key write before the read makes the header show the value the DrillDown stored.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE Drill Host";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.Lines.NameCtl.DrillDown();
        Seen := 'before=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';name=' + P.NameCtl.Value() + ';after=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'before=H/drilled/,;name=drilled;after=H/drilled/,;closed=H/drilled/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Drill_NoKeyWrite_HeaderRead_KeepsOldHeader()
    // CLAIM: A header read after a part's DrillDown changed the header: without a key write the header still shows the old value.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE Drill Host";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.Lines.NameCtl.DrillDown();
        Seen := 'before=' + Rows();
        Seen += ';name=' + P.NameCtl.Value() + ';after=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'before=H/drilled/,;name=name;after=H/drilled/,;closed=H/drilled/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_FactBoxListPart_PartKey_Other_ShowsKeyStoresNothing()
    // CLAIM: SetValue on the key of a part row, FactBoxListPart: the part shows the typed key and no row is stored.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE FactBox Host";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        Seen := 'at=' + P.Lines.IdCtl.Value();
        ClearLastError();
        Seen += ';ok=' + Format(TrySetFactBoxListPart(P));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;ok=Yes;err=;value=K;written=H/name/,;closed=H/name/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_FactBoxCardPart_PartKey_Other_ShowsKey()
    // CLAIM: SetValue on the key of a part row, FactBoxCardPart: the part shows the typed key (its temporary row is not read here).
    var
        Row: Record "TVM Row";
        P: TestPage "TVE FactBox Card Host";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        Seen := 'at=' + P.Lines.IdCtl.Value();
        ClearLastError();
        Seen += ';ok=' + Format(TrySetFactBoxCardPart(P));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;ok=Yes;err=;value=K;written=H/name/,;closed=H/name/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_NotEditablePart_PartKey_Other_KeepsKey()
    // CLAIM: SetValue on the key of a part row, NotEditablePart: the part keeps its key.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE Locked Part Host";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        Seen := 'at=' + P.Lines.IdCtl.Value();
        ClearLastError();
        Seen += ';ok=' + Format(TrySetNotEditablePart(P));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;ok=Yes;err=;value=H;written=H/name/,;closed=H/name/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_DisabledPart_PartKey_Other_KeepsKey()
    // CLAIM: SetValue on the key of a part row, DisabledPart: the part keeps its key.
    var
        Row: Record "TVM Row";
        P: TestPage "TVE Disabled Part Host";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        Seen := 'at=' + P.Lines.IdCtl.Value();
        ClearLastError();
        Seen += ';ok=' + Format(TrySetDisabledPart(P));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;ok=Yes;err=;value=H;written=H/name/,;closed=H/name/,' then
            Error('%1', Seen);
    end;

    [TryFunction]
    local procedure TrySetFactBoxListPart(var P: TestPage "TVE FactBox Host")
    begin
        P.Lines.IdCtl.SetValue('K');
    end;

    [TryFunction]
    local procedure TrySetFactBoxCardPart(var P: TestPage "TVE FactBox Card Host")
    begin
        P.Lines.IdCtl.SetValue('K');
    end;

    [TryFunction]
    local procedure TrySetNotEditablePart(var P: TestPage "TVE Locked Part Host")
    begin
        P.Lines.IdCtl.SetValue('K');
    end;

    [TryFunction]
    local procedure TrySetDisabledPart(var P: TestPage "TVE Disabled Part Host")
    begin
        P.Lines.IdCtl.SetValue('K');
    end;

    local procedure Initialize()
    var
        Row: Record "TVM Row";
    begin
        Row.DeleteAll();
    end;

    local procedure Fill()
    var
        Row: Record "TVM Row";
    begin
        Row.Init();
        Row."No." := 'H';
        Row.Name := 'name';
        Row.Insert();
    end;

    local procedure Rows(): Text
    var
        Row: Record "TVM Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + '/' + Row.Name + '/' + Row.Code2 + ',';
            until Row.Next() = 0;
        exit(Result);
    end;
}
