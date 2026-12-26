// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: LT NNS Line; the lines page and the DivZero host and page "LT NTC *" of the typed part call shapes file
// local object: the host tables' OnModify (tables 62504, 62505) and their Document pages with a part (pages 62539, 62541)
//   are under test. Codeunit 62503 is their own log, because a SingleInstance fixture has one owning test codeunit.
// Probe: a Document page whose part has no SubPageLink is opened, a host field is typed and the part's Visible() is called.
//   What do the next calls on the host answer, and which OnModify runs at the part call?
// Result: asserted; the values of one observe run on 28.5.
//   After a save that failed at the part call: Next() then First() answer No and Yes, a SetValue of another host field and
//   a second SetValue followed by Next() raise nothing, also when a row was inserted in between or the error was a division
//   by zero. The part call runs OnModify when the test read a host field first, typed the key first, opened the page with
//   OpenEdit on a stored row, or a stored row existed before OpenNew. An OnModify that changes a field of its record runs
//   once at the part call.
// Skipped: Close() after a TestField error at the part call: the BC session closes after the codeunit (see
//   Held_Fail_Document_TestField in NewHostTypedPartCallShapes.al).
// BC versions: 27-29

table 62504 "PPU Changing Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "PPU Log";
    begin
        Log.Add('H.OnModify:' + "No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
        Code2 := 'M';
    end;
}

page 62539 "PPU Changing Document"
{
    PageType = Document;
    SourceTable = "PPU Changing Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

codeunit 62503 "PPU Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit('[' + Result + ']');
    end;
}

table 62505 "PPU Fail Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
        field(3; Code2; Code[20]) { DataClassification = SystemMetadata; }
        field(4; Qty; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "PPU Log";
    begin
        Log.Add('H.OnModify:' + "No." + '/' + Name + '/' + Code2 + '/' + Format(Qty));
        Error('PPU OnModify failed');
    end;
}

page 62541 "PPU Fail Document"
{
    PageType = Document;
    SourceTable = "PPU Fail Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Code2; Rec.Code2) { ApplicationArea = All; }
                field(Qty; Rec.Qty) { ApplicationArea = All; }
            }
            part(Lines; "LT NTC Lines") { ApplicationArea = All; }
        }
    }
}

codeunit 62502 "PPU Unlinked Document Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PPU Log";

    [Test]
    procedure ChangingOnModify_RunsOnceAtThePartCall()
    var
        P: TestPage "PPU Changing Document";
    begin
        Setup();
        P.OpenNew();
        P.Name.SetValue('N1');
        Log.Take();
        if P.Lines.Visible() then;
        Assert.AreEqual('[H.OnModify:/N1//0;]', Log.Take(), 'log of the part call');
    end;

    [Test]
    procedure FailedSave_NextThenFirst()
    var
        P: TestPage "PPU Fail Document";
        Answers: Text;
    begin
        Setup();
        P.OpenNew();
        P.Name.SetValue('N1');
        if P.Lines.Visible() then;
        Answers := Format(P.Next());
        Answers += ' ' + Format(P.First());
        Assert.AreEqual('No Yes N1', Answers + ' ' + P.Name.Value(), 'Next, First, shown name');
    end;

    [Test]
    procedure FailedSave_SetValueOfAnotherField()
    var
        P: TestPage "PPU Fail Document";
    begin
        Setup();
        P.OpenNew();
        P.Name.SetValue('N1');
        if P.Lines.Visible() then;
        P.Code2.SetValue('C1');
    end;

    [Test]
    procedure FailedSave_AfterAHostFieldRead()
    var
        P: TestPage "PPU Fail Document";
    begin
        Setup();
        P.OpenNew();
        P.Name.SetValue('N1');
        if P."No.".Value() = 'X' then;
        Log.Take();
        if P.Lines.Visible() then;
        Assert.AreEqual('[H.OnModify:/N1//0;]', Log.Take(), 'log of the part call');
    end;

    [Test]
    procedure FailedSave_KeyThenName()
    var
        P: TestPage "PPU Fail Document";
    begin
        Setup();
        P.OpenNew();
        P."No.".SetValue('K1');
        P.Name.SetValue('N1');
        Log.Take();
        if P.Lines.Visible() then;
        Assert.AreEqual('[H.OnModify:K1/N1//0;]', Log.Take(), 'log of the part call');
    end;

    [Test]
    procedure FailedSave_OpenEditStoredRow()
    var
        Host: Record "PPU Fail Host";
        P: TestPage "PPU Fail Document";
    begin
        Setup();
        Host."No." := 'H1';
        Host.Insert();
        P.OpenEdit();
        P.Name.SetValue('N1');
        Log.Take();
        if P.Lines.Visible() then;
        Assert.AreEqual('[H.OnModify:H1/N1//0;]', Log.Take(), 'log of the part call');
    end;

    [Test]
    procedure FailedSave_OpenNewBesideAStoredRow()
    var
        Host: Record "PPU Fail Host";
        P: TestPage "PPU Fail Document";
    begin
        Setup();
        Host."No." := 'H1';
        Host.Insert();
        P.OpenNew();
        P.Name.SetValue('N1');
        Log.Take();
        if P.Lines.Visible() then;
        Assert.AreEqual('[H.OnModify:/N1//0;]', Log.Take(), 'log of the part call');
    end;

    [Test]
    procedure FailedSave_TypedAgainThenNext()
    var
        P: TestPage "PPU Fail Document";
    begin
        Setup();
        P.OpenNew();
        P.Name.SetValue('N1');
        if P.Lines.Visible() then;
        P.Name.SetValue('N2');
        P.Next();
    end;

    [Test]
    procedure FailedSave_RowInsertedThenNext()
    var
        Host: Record "PPU Fail Host";
        P: TestPage "PPU Fail Document";
    begin
        Setup();
        P.OpenNew();
        P.Name.SetValue('N1');
        if P.Lines.Visible() then;
        Host."No." := 'Z1';
        Host.Insert();
        P.Next();
    end;

    [Test]
    procedure FailedSave_DivisionByZeroThenNext()
    var
        P: TestPage "LT NTC DivZero Document";
    begin
        Setup();
        P.OpenNew();
        P.Name.SetValue('N1');
        if P.Lines.Visible() then;
        P.Next();
    end;

    local procedure Setup()
    var
        ChangingHost: Record "PPU Changing Host";
        FailHost: Record "PPU Fail Host";
        DivZeroHost: Record "LT NTC DivZero Host";
        Line: Record "LT NNS Line";
    begin
        ChangingHost.DeleteAll();
        FailHost.DeleteAll();
        DivZeroHost.DeleteAll();
        Line.DeleteAll();
        Log.Take();
    end;
}
