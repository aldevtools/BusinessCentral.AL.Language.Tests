// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope (Cloud). TestPage.New, the page caption.
// Fixtures used: Probe Observer (69160); own tables 81481 and 81482, pages 81483 to 81488, codeunit 81489
// local object: the pages under test (their page types and captions are what the cells measure) and the tables they show,
//   one of them with DataCaptionFields.
// Probe (al-runner issue 10776, out of its slice): the text of the error of a TestPage.New() that the page denies
//   (InsertAllowed = false) names the page. Corpus PR 2227 (pages/properties/RunPageModeCreateInsertDenied.al,
//   OpenEdit_InsOffCard_New) saw "Page = LT RCI InsOff Card - R1"
//   after OpenEdit of a Card on its first row, where the pinned cells (ZPageExtProps.al ZInsertAllowed_1, a List;
//   NoSourcePageEvents.al, pages without a source table) name only the page. This file varies what the caption of the page
//   holds, one fact at a time: the page type (Card, Document, List), the row (first, after Next(), an empty table), the
//   page's Caption property (Card and List), the table's DataCaptionFields, and OpenView instead of OpenEdit.
//   Table 81481 "LT NDC Row" holds R2, then R1. Each test opens the page, reads its Caption() and "No.", calls New(), reads
//   "No." again and closes the page; every call that may raise goes through a TryFunction.
// Fact: the error of a New() the page denies names the page by the caption Caption() reads at that moment: the page's
//   Caption property or its name, then " - " and the data caption of the row on a Card or a Document; a List shows no row.
// Result: (BC 27.5, 28.5 and 29.0 the same, every cell) "New method failed because Insert is not allowed. Page = <caption>,
//   Id = <id>." (DB:ClientInsertDenied), the page stays on its row:
//   - Card on R1: "LT NDC Card - R1"; after Next(): "LT NDC Card - R2"; on the empty table: "LT NDC Card"; OpenView instead
//     of OpenEdit: "LT NDC Card - R1".
//   - Document on R1: "LT NDC Doc - R1"; List: "LT NDC List".
//   - a Caption property: "LT NDC Other Card - R1" on the Card, "LT NDC Other List" on the List.
//   - DataCaptionFields = Name on the table: "LT NDC Dcf Card - First".
//   Not measured: other page types (Worksheet, ListPlus, parts), a DataCaptionExpression, a caption CurrPage.Caption sets,
//   a page extension that sets InsertAllowed or the caption, and New() denied by anything but InsertAllowed = false.
// BC versions: 27-29

table 81481 "LT NDC Row"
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

table 81482 "LT NDC Dcf Row"
{
    DataClassification = SystemMetadata;
    DataCaptionFields = Name;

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

page 81483 "LT NDC Card"
{
    PageType = Card;
    SourceTable = "LT NDC Row";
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

page 81484 "LT NDC Doc"
{
    PageType = Document;
    SourceTable = "LT NDC Row";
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

page 81485 "LT NDC List"
{
    PageType = List;
    SourceTable = "LT NDC Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81486 "LT NDC Caption Card"
{
    PageType = Card;
    SourceTable = "LT NDC Row";
    InsertAllowed = false;
    Caption = 'LT NDC Other Card';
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

page 81487 "LT NDC Caption List"
{
    PageType = List;
    SourceTable = "LT NDC Row";
    InsertAllowed = false;
    Caption = 'LT NDC Other List';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81488 "LT NDC Dcf Card"
{
    PageType = Card;
    SourceTable = "LT NDC Dcf Row";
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

codeunit 81489 "LT NDC Tests"
{
    Subtype = Test;

    // A Card on its first row (the cell of corpus PR 2227, repeated).
    [Test]
    procedure OpenEdit_Card_TwoRows_New()
    var
        P: TestPage "LT NDC Card";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryCard(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryCard(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryCard(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDC Card - R1');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDC Card - R1, Id = 81483.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Card moved to R2 by Next().
    [Test]
    procedure OpenEdit_Card_AfterNext_New()
    var
        P: TestPage "LT NDC Card";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryCard(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryCard(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryCard(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('Caption', 'LT NDC Card - R2');
        Observer.Expect('No', 'R2');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDC Card - R2, Id = 81483.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Card over an empty table.
    [Test]
    procedure OpenEdit_Card_Empty_New()
    var
        P: TestPage "LT NDC Card";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(0);
        Read := TryCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryCard(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryCard(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryCard(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDC Card');
        Observer.Expect('No', '');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDC Card, Id = 81483.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Card opened with OpenView.
    [Test]
    procedure OpenView_Card_TwoRows_New()
    var
        P: TestPage "LT NDC Card";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryCard(P, 'open:OpenView', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryCard(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryCard(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryCard(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDC Card - R1');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDC Card - R1, Id = 81483.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Document on its first row.
    [Test]
    procedure OpenEdit_Doc_TwoRows_New()
    var
        P: TestPage "LT NDC Doc";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryDoc(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryDoc(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryDoc(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryDoc(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryDoc(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryDoc(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDC Doc - R1');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDC Doc - R1, Id = 81484.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A List on its first row (control: ZInsertAllowed_1 names the page alone).
    [Test]
    procedure OpenEdit_List_TwoRows_New()
    var
        P: TestPage "LT NDC List";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryList(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryList(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryList(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryList(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryList(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryList(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDC List');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDC List, Id = 81485.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Card with a Caption property.
    [Test]
    procedure OpenEdit_CaptionCard_TwoRows_New()
    var
        P: TestPage "LT NDC Caption Card";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryCaptionCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryCaptionCard(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryCaptionCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryCaptionCard(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryCaptionCard(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryCaptionCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDC Other Card - R1');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDC Other Card - R1, Id = 81486.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A List with a Caption property.
    [Test]
    procedure OpenEdit_CaptionList_TwoRows_New()
    var
        P: TestPage "LT NDC Caption List";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryCaptionList(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryCaptionList(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryCaptionList(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryCaptionList(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryCaptionList(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryCaptionList(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDC Other List');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDC Other List, Id = 81487.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Card over a table with DataCaptionFields = Name.
    [Test]
    procedure OpenEdit_DcfCard_TwoRows_New()
    var
        P: TestPage "LT NDC Dcf Card";
        Observer: Codeunit "Probe Observer";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryDcfCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryDcfCard(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryDcfCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryDcfCard(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryDcfCard(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryDcfCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDC Dcf Card - First');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDC Dcf Card - First, Id = 81488.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure Initialize(RowCount: Integer)
    var
        Row: Record "LT NDC Row";
        Dcf: Record "LT NDC Dcf Row";
    begin
        Row.DeleteAll();
        Dcf.DeleteAll();
        // Inserted in reverse, so the first row by key (R1) is not the first one inserted.
        if RowCount >= 2 then begin
            Row."No." := 'R2';
            Row.Name := 'Second';
            Row.Insert();
            Dcf."No." := 'R2';
            Dcf.Name := 'Second';
            Dcf.Insert();
        end;
        if RowCount >= 1 then begin
            Row."No." := 'R1';
            Row.Name := 'First';
            Row.Insert();
            Dcf."No." := 'R1';
            Dcf.Name := 'First';
            Dcf.Insert();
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
    local procedure TryCard(var P: TestPage "LT NDC Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNew':
                Result := P."No.".Value();
            'Caption':
                Result := P.Caption();
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDoc(var P: TestPage "LT NDC Doc"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNew':
                Result := P."No.".Value();
            'Caption':
                Result := P.Caption();
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryList(var P: TestPage "LT NDC List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNew':
                Result := P."No.".Value();
            'Caption':
                Result := P.Caption();
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCaptionCard(var P: TestPage "LT NDC Caption Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNew':
                Result := P."No.".Value();
            'Caption':
                Result := P.Caption();
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCaptionList(var P: TestPage "LT NDC Caption List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNew':
                Result := P."No.".Value();
            'Caption':
                Result := P.Caption();
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDcfCard(var P: TestPage "LT NDC Dcf Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'open:OpenView':
                P.OpenView();
            'No', 'NoAfterNew':
                Result := P."No.".Value();
            'Caption':
                Result := P.Caption();
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;
}
