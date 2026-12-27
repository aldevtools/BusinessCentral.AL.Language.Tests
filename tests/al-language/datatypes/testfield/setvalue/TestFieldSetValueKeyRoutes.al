// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: none (table "TVM Row" of TestFieldSetValueViewMode.al; pages of
//   TestFieldSetValueKeyState.al; own pages and codeunit 83967 - 83971)
//   (writer TVR)
// local object: the pages' own page types, triggers and parts are under test
// Probe: al-runner issue 11491: SetValue on the key by route to the row (inserted by the page), by page or host type, and
//   with an unsaved host or sibling part.
// Result (27.5, 28.5 and 29.0 alike): on every cell the key keeps its value and nothing is raised, also on a row the page
//   inserted, on a ListPart or CardPart opened on its own, on a Document host's part and after a trigger moved the key of
//   Rec to another row. Reading the part has already stored a new host row and a sibling part's pending edit.

page 83967 "TVR List"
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
            }
        }
    }
}

page 83968 "TVR Document Part Host"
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
            part(Lines; "TVS Stored Part") { ApplicationArea = All; }
        }
    }
}

page 83969 "TVR Two Part Host"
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
            part(Lines; "TVS Stored Part") { ApplicationArea = All; }
            part(Temps; "TVS Temp Card Part") { ApplicationArea = All; }
        }
    }
}

page 83970 "TVR Rekeyed Card"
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
    }

    trigger OnAfterGetRecord()
    begin
        if Rec."No." = 'R1' then
            Rec."No." := 'R2';
    end;
}

codeunit 83971 "TVR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TestField_SetValue_InsertedRow_List_Key_Other()
    // CLAIM: SetValue on the key of a row the page inserted, List opened with OpenNew.
    var
        Row: Record "TVM Row";
        P: TestPage "TVR List";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        P.IdCtl.SetValue('N');
        P.NameCtl.SetValue('typed');
        Seen := 'at=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=N;rows=N/,;value=N;written=N/,;closed=N/typed,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_InsertedRow_Document_Key_Other()
    // CLAIM: SetValue on the key of a row the page inserted, Document opened with OpenNew.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Document";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        P.IdCtl.SetValue('N');
        P.NameCtl.SetValue('typed');
        Seen := 'at=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=N;rows=N/,;value=N;written=N/,;closed=N/typed,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_InsertedRow_ListPartPage_Key_Other()
    // CLAIM: SetValue on the key of a row the page inserted, ListPartPage opened with OpenNew.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Stored Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        P.IdCtl.SetValue('N');
        P.NameCtl.SetValue('typed');
        Seen := 'at=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=N;rows=N/,;value=N;written=N/,;closed=N/typed,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_InsertedRow_PartOfCard_Key_Other()
    // CLAIM: SetValue on the key of a row a part inserted on a Card host.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Stored Part Host";
        Seen: Text;
    begin
        Initialize();
        Fill(Row);
        P.OpenEdit();
        P.Lines.New();
        P.Lines.IdCtl.SetValue('N');
        P.Lines.NameCtl.SetValue('typed');
        Seen := 'at=' + P.Lines.IdCtl.Value() + ';rows=' + Rows();
        P.Lines.IdCtl.SetValue('K');
        Seen += ';value=' + P.Lines.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=N;rows=H/name,N/,;value=N;written=H/name,N/,;closed=H/name,N/typed,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_InsertedRow_ListNewCall_Key_Other()
    // CLAIM: SetValue on the key of a row a List inserted after New().
    var
        Row: Record "TVM Row";
        P: TestPage "TVR List";
        Seen: Text;
    begin
        Initialize();
        Fill(Row);
        P.OpenEdit();
        P.New();
        P.IdCtl.SetValue('N');
        P.NameCtl.SetValue('typed');
        Seen := 'at=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=N;rows=H/name,N/,;value=N;written=H/name,N/,;closed=H/name,N/typed,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_InsertedRow_WorksheetNewCall_Key_Other()
    // CLAIM: SetValue on the key of a row a Worksheet inserted after New().
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Worksheet";
        Seen: Text;
    begin
        Initialize();
        Fill(Row);
        P.OpenEdit();
        P.New();
        P.IdCtl.SetValue('N');
        P.NameCtl.SetValue('typed');
        Seen := 'at=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=N;rows=H/name,N/,;value=N;written=H/name,N/,;closed=H/name,N/typed,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_ListPartPage_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key, ListPartPage opened as a TestPage of its own.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Stored Part";
        Seen: Text;
    begin
        Initialize();
        Fill(Row);
        P.OpenEdit();
        Seen := 'at=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;rows=H/name,;value=H;written=H/name,;closed=H/name,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_ListPartPage_OpenView_Key_TooLong()
    // CLAIM: Overlong SetValue on the key, ListPartPage opened as a TestPage of its own.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Stored Part";
        Seen: Text;
    begin
        Initialize();
        Fill(Row);
        P.OpenView();
        Seen := 'at=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.IdCtl.SetValue('ABCDEFGHIJK');
        Seen += ';value=' + P.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;rows=H/name,;value=H;written=H/name,;closed=H/name,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardPartPage_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key, CardPartPage opened as a TestPage of its own.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Temp Card Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'at=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;rows=;value=H;written=;closed=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_CardPartPage_OpenView_Key_TooLong()
    // CLAIM: Overlong SetValue on the key, CardPartPage opened as a TestPage of its own.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Temp Card Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'at=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.IdCtl.SetValue('ABCDEFGHIJK');
        Seen += ';value=' + P.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;rows=;value=H;written=;closed=' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_DocumentPart_OpenEdit_PartKey_Other()
    // CLAIM: SetValue on the key of a part row on a Document host.
    var
        Row: Record "TVM Row";
        P: TestPage "TVR Document Part Host";
        Seen: Text;
    begin
        Initialize();
        Fill(Row);
        P.OpenEdit();
        Seen := 'at=' + P.Lines.IdCtl.Value() + ';rows=' + Rows();
        P.Lines.IdCtl.SetValue('K');
        Seen += ';value=' + P.Lines.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;rows=H/name,;value=H;written=H/name,;closed=H/name,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_DocumentPart_OpenView_PartKey_TooLong()
    // CLAIM: Overlong SetValue on the key of a part row on a Document host.
    var
        Row: Record "TVM Row";
        P: TestPage "TVR Document Part Host";
        Seen: Text;
    begin
        Initialize();
        Fill(Row);
        P.OpenView();
        Seen := 'at=' + P.Lines.IdCtl.Value() + ';rows=' + Rows();
        P.Lines.IdCtl.SetValue('ABCDEFGHIJK');
        Seen += ';value=' + P.Lines.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;rows=H/name,;value=H;written=H/name,;closed=H/name,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TwoParts_SiblingPending_PartKey_Other()
    // CLAIM: SetValue on a part key while another part has a pending edit.
    var
        Row: Record "TVM Row";
        P: TestPage "TVR Two Part Host";
        Seen: Text;
    begin
        Initialize();
        Fill(Row);
        P.OpenEdit();
        P.Lines.NameCtl.SetValue('typed');
        Seen := 'at=' + P.Temps.IdCtl.Value() + ';rows=' + Rows();
        P.Temps.IdCtl.SetValue('K');
        Seen += ';value=' + P.Temps.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;rows=H/typed,;value=H;written=H/typed,;closed=H/typed,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_UnsavedHost_PartKey_Other()
    // CLAIM: SetValue on a part key while the new host row is typed and not stored.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Card Part Host";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        P.NameCtl.SetValue('typed');
        Seen := 'at=' + P.Lines.IdCtl.Value() + ';rows=' + Rows();
        P.Lines.IdCtl.SetValue('K');
        Seen += ';value=' + P.Lines.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;rows=/typed,;value=H;written=/typed,;closed=/typed,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_UnsavedKeyedHost_PartKey_Other()
    // CLAIM: SetValue on a part key while the new host row has its key and is not stored.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Card Part Host";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        P.IdCtl.SetValue('N');
        Seen := 'at=' + P.Lines.IdCtl.Value() + ';rows=' + Rows();
        P.Lines.IdCtl.SetValue('K');
        Seen += ';value=' + P.Lines.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;rows=N/,;value=H;written=N/,;closed=N/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_UnsavedDocumentHost_PartKey_Other()
    // CLAIM: SetValue on a part key while the new Document host row has its key and is not stored.
    var
        Row: Record "TVM Row";
        P: TestPage "TVR Document Part Host";
        Seen: Text;
    begin
        Initialize();
        Fill(Row);
        P.OpenNew();
        P.IdCtl.SetValue('N');
        Seen := 'at=' + P.Lines.IdCtl.Value() + ';rows=' + Rows();
        P.Lines.IdCtl.SetValue('K');
        Seen += ';value=' + P.Lines.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=H;rows=H/name,N/,;value=H;written=H/name,N/,;closed=H/name,N/,' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_RekeyedRec_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key after OnAfterGetRecord moved the key of Rec to another stored row.
    var
        Row: Record "TVM Row";
        P: TestPage "TVR Rekeyed Card";
        Seen: Text;
    begin
        Initialize();
        FillThree(Row);
        P.OpenEdit();
        Seen := 'at=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.IdCtl.SetValue('K');
        Seen += ';value=' + P.IdCtl.Value();
        Seen += ';written=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows();
        if Seen <> 'at=R2;rows=R1/,R2/,R3/,;value=R2;written=R1/,R2/,R3/,;closed=R1/,R2/,R3/,' then
            Error('%1', Seen);
    end;

    local procedure Initialize()
    var
        Row: Record "TVM Row";
    begin
        Row.DeleteAll();
    end;

    local procedure Fill(var Row: Record "TVM Row")
    begin
        Row.Init();
        Row."No." := 'H';
        Row.Name := 'name';
        Row.Insert();
    end;

    local procedure FillThree(var Row: Record "TVM Row")
    var
        No: Integer;
    begin
        for No := 1 to 3 do begin
            Row.Init();
            Row."No." := 'R' + Format(No);
            Row.Insert();
        end;
        Row.FindFirst();
    end;

    local procedure Rows(): Text
    var
        Row: Record "TVM Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + '/' + Row.Name + ',';
            until Row.Next() = 0;
        exit(Result);
    end;
}
