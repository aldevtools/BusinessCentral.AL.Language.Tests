// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-opennew-method
// Scope: in-scope (Cloud). TestPage.
// Fixtures used: Probe Observer (69160); own table 80800, pages 80801 to 80806, test codeunit 80807
// local object: the pages under test (their page types and properties are what the cells measure) and the table they show.
// Probe (observe round): TestPage.OpenNew() of a page over a database table that says Editable = false. Probe
//   pages/parts/ReadOnlyHostPartCells.al (OpenNew_RoSrcHost) saw such a Card show a stored row's linked lines, where the same
//   Card without Editable = false shows none. This file measures the page itself, one fact at a time: Editable = false,
//   InsertAllowed = false, ModifyAllowed = false, no property (the control); a Card, a Document, a List; two stored rows
//   (R2 inserted before R1) and an empty table; OpenEdit of the read-only Card as a second control. Each test opens the page,
//   reads "No." and Name, Editable() of "No.", Next() and "No." after it, closes the page and counts the table's rows; every
//   call that may raise goes through a TryFunction, so an error is recorded and the test goes on.
// BC versions: 27-29

table 80800 "LT ONR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 80801 "LT ONR RO Card"
{
    PageType = Card;
    SourceTable = "LT ONR Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 80802 "LT ONR Card"
{
    PageType = Card;
    SourceTable = "LT ONR Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 80803 "LT ONR Ins Off Card"
{
    PageType = Card;
    SourceTable = "LT ONR Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 80804 "LT ONR Mod Off Card"
{
    PageType = Card;
    SourceTable = "LT ONR Row";
    ModifyAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 80805 "LT ONR RO Doc"
{
    PageType = Document;
    SourceTable = "LT ONR Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 80806 "LT ONR RO List"
{
    PageType = List;
    SourceTable = "LT ONR Row";
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

codeunit 80807 "LT ONR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure OpenNew_RoCard_TwoRows()
    var
        P: TestPage "LT ONR RO Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONR Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoCard_Empty()
    var
        P: TestPage "LT ONR RO Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONR Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(0);
        Read := TryRoCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_Card_TwoRows()
    var
        P: TestPage "LT ONR Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONR Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_InsOffCard_TwoRows()
    var
        P: TestPage "LT ONR Ins Off Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONR Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryInsOffCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_ModOffCard_TwoRows()
    var
        P: TestPage "LT ONR Mod Off Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONR Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryModOffCard(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryModOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryModOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryModOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryModOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryModOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryModOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoDoc_TwoRows()
    var
        P: TestPage "LT ONR RO Doc";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONR Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoDoc(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoDoc(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoDoc(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoDoc(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoDoc(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoDoc(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoDoc(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenNew_RoList_TwoRows()
    var
        P: TestPage "LT ONR RO List";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONR Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoList(P, 'open:OpenNew', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoList(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoList(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoList(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoList(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoList(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoList(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_RoCard_TwoRows()
    var
        P: TestPage "LT ONR RO Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT ONR Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryRoCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Finish();
    end;

    local procedure Initialize(RowCount: Integer)
    var
        Row: Record "LT ONR Row";
    begin
        Row.DeleteAll();
        // Inserted in reverse, so the first row by key (R1) is not the first one inserted.
        if RowCount >= 2 then begin
            Row."No." := 'R2';
            Row.Name := 'Second';
            Row.Insert();
        end;
        if RowCount >= 1 then begin
            Row."No." := 'R1';
            Row.Name := 'First';
            Row.Insert();
        end;
    end;

    local procedure ObserveRead(var Observer: Codeunit "Probe Observer"; ObservedName: Text; Read: Boolean; Result: Text)
    begin
        if Read then
            Observer.Observe(ObservedName, Result)
        else
            Observer.ObserveError(ObservedName);
    end;

    [TryFunction]
    local procedure TryRoCard(var P: TestPage "LT ONR RO Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable':
                Result := Format(P."No.".Editable());
            'next':
                Result := Format(P.Next());
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCard(var P: TestPage "LT ONR Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable':
                Result := Format(P."No.".Editable());
            'next':
                Result := Format(P.Next());
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffCard(var P: TestPage "LT ONR Ins Off Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable':
                Result := Format(P."No.".Editable());
            'next':
                Result := Format(P.Next());
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryModOffCard(var P: TestPage "LT ONR Mod Off Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable':
                Result := Format(P."No.".Editable());
            'next':
                Result := Format(P.Next());
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoDoc(var P: TestPage "LT ONR RO Doc"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable':
                Result := Format(P."No.".Editable());
            'next':
                Result := Format(P.Next());
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoList(var P: TestPage "LT ONR RO List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenNew':
                P.OpenNew();
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'NoEditable':
                Result := Format(P."No.".Editable());
            'next':
                Result := Format(P.Next());
            'close':
                P.Close();
        end;
    end;
}
