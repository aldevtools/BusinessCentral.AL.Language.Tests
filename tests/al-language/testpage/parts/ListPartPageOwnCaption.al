// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-caption-method
// Scope: in-scope (Cloud). TestPage.Caption of a ListPart page opened by itself (not shown as a part).
// Fixtures used: Probe Observer (69160); own table 82073, pages 82074 to 82076, codeunit 82077
// local object: the ListPart and List pages under test (their page types and DataCaptionFields are what the cells measure)
//   and the table with a two-field key they show.
// Probe (found while measuring al-runner issue 10825, corpus PR 2243 OpenView_DcfListPartPage_FilterR1_Caption): the caption
//   TestPage.Caption() reads on a ListPart page opened by itself. A List adds the value its record is filtered to on each field
//   its own DataCaptionFields names; this file asks what a ListPart opened by itself adds, one fact at a time from a ListPart
//   with DataCaptionFields = "Doc No." opened with OpenView and filtered to Doc No. R1: no filter, the next row, no
//   DataCaptionFields, OpenEdit, an empty table, and as a control a List page with the same DataCaptionFields.
//   Every call that may raise goes through a TryFunction.
// Fact: (observe round)
// Result: (observe round)
// BC versions: 27-29

table 82073 "LT LPC Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

page 82074 "LT LPC Dcf Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPC Line";
    DataCaptionFields = "Doc No.";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Doc No."; Rec."Doc No.") { }
                field("Line No."; Rec."Line No.") { }
            }
        }
    }
}

page 82075 "LT LPC Plain Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPC Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Doc No."; Rec."Doc No.") { }
                field("Line No."; Rec."Line No.") { }
            }
        }
    }
}

page 82076 "LT LPC Dcf List"
{
    PageType = List;
    SourceTable = "LT LPC Line";
    DataCaptionFields = "Doc No.";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Doc No."; Rec."Doc No.") { }
                field("Line No."; Rec."Line No.") { }
            }
        }
    }
}

codeunit 82077 "LT LPC Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // The base cell: the ListPart with DataCaptionFields, OpenView, filtered to Doc No. R1.
    [Test]
    procedure OpenView_DcfListPart_FilterR1_Caption()
    var
        P: TestPage "LT LPC Dcf Lines";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryDcf(P, 'openview', Result), Result);
        Note('filter', TryDcf(P, 'filter', Result), Result);
        Note('Row', TryDcf(P, 'Row', Result), Result);
        Note('Caption', TryDcf(P, 'Caption', Result), Result);
        Note('close', TryDcf(P, 'close', Result), Result);
        Observer.Finish();
    end;

    // No filter: the first row is R1/10000.
    [Test]
    procedure OpenView_DcfListPart_NoFilter_Caption()
    var
        P: TestPage "LT LPC Dcf Lines";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryDcf(P, 'openview', Result), Result);
        Note('Row', TryDcf(P, 'Row', Result), Result);
        Note('Caption', TryDcf(P, 'Caption', Result), Result);
        Note('close', TryDcf(P, 'close', Result), Result);
        Observer.Finish();
    end;

    // Filtered to Doc No. R1, then Next() to R1/20000.
    [Test]
    procedure OpenView_DcfListPart_FilterR1_Next_Caption()
    var
        P: TestPage "LT LPC Dcf Lines";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryDcf(P, 'openview', Result), Result);
        Note('filter', TryDcf(P, 'filter', Result), Result);
        Note('next', TryDcf(P, 'next', Result), Result);
        Note('Row', TryDcf(P, 'Row', Result), Result);
        Note('Caption', TryDcf(P, 'Caption', Result), Result);
        Note('close', TryDcf(P, 'close', Result), Result);
        Observer.Finish();
    end;

    // OpenEdit, filtered to Doc No. R1.
    [Test]
    procedure OpenEdit_DcfListPart_FilterR1_Caption()
    var
        P: TestPage "LT LPC Dcf Lines";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryDcf(P, 'openedit', Result), Result);
        Note('filter', TryDcf(P, 'filter', Result), Result);
        Note('Row', TryDcf(P, 'Row', Result), Result);
        Note('Caption', TryDcf(P, 'Caption', Result), Result);
        Note('close', TryDcf(P, 'close', Result), Result);
        Observer.Finish();
    end;

    // The table empty (control: no row).
    [Test]
    procedure OpenView_DcfListPart_Empty_Caption()
    var
        P: TestPage "LT LPC Dcf Lines";
        Result: Text;
    begin
        Initialize(false);
        Note('open', TryDcf(P, 'openview', Result), Result);
        Note('Row', TryDcf(P, 'Row', Result), Result);
        Note('Caption', TryDcf(P, 'Caption', Result), Result);
        Note('close', TryDcf(P, 'close', Result), Result);
        Observer.Finish();
    end;

    // A ListPart without DataCaptionFields, OpenView, filtered to Doc No. R1.
    [Test]
    procedure OpenView_PlainListPart_FilterR1_Caption()
    var
        P: TestPage "LT LPC Plain Lines";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryPlain(P, 'openview', Result), Result);
        Note('filter', TryPlain(P, 'filter', Result), Result);
        Note('Row', TryPlain(P, 'Row', Result), Result);
        Note('Caption', TryPlain(P, 'Caption', Result), Result);
        Note('close', TryPlain(P, 'close', Result), Result);
        Observer.Finish();
    end;

    // A List page with the same DataCaptionFields, OpenView, filtered to Doc No. R1 (control).
    [Test]
    procedure OpenView_DcfList_FilterR1_Caption()
    var
        P: TestPage "LT LPC Dcf List";
        Result: Text;
    begin
        Initialize(true);
        Note('open', TryList(P, 'openview', Result), Result);
        Note('filter', TryList(P, 'filter', Result), Result);
        Note('Row', TryList(P, 'Row', Result), Result);
        Note('Caption', TryList(P, 'Caption', Result), Result);
        Note('close', TryList(P, 'close', Result), Result);
        Observer.Finish();
    end;

    // Lines R1/10000, R1/20000 and R2/10000 (WithRows = false leaves the table empty).
    local procedure Initialize(WithRows: Boolean)
    var
        Line: Record "LT LPC Line";
    begin
        Line.DeleteAll();
        if not WithRows then
            exit;
        Line."Doc No." := 'R2';
        Line."Line No." := 10000;
        Line.Insert();
        Line."Doc No." := 'R1';
        Line."Line No." := 20000;
        Line.Insert();
        Line."Line No." := 10000;
        Line.Insert();
    end;

    local procedure Note(ObservedName: Text; Read: Boolean; var Result: Text)
    begin
        if Read then
            Observer.Observe(ObservedName, Result)
        else
            Observer.ObserveError(ObservedName);
    end;

    [TryFunction]
    local procedure TryDcf(var P: TestPage "LT LPC Dcf Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'openedit':
                P.OpenEdit();
            'filter':
                P.Filter.SetFilter("Doc No.", 'R1');
            'next':
                Result := Format(P.Next());
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryPlain(var P: TestPage "LT LPC Plain Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'filter':
                P.Filter.SetFilter("Doc No.", 'R1');
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryList(var P: TestPage "LT LPC Dcf List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'filter':
                P.Filter.SetFilter("Doc No.", 'R1');
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;
}
