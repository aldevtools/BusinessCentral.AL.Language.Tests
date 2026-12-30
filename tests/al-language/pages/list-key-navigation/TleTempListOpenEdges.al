// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope (Cloud). TestPage, no UI handlers.
// Fixtures used: Probe Observer (codeunit 69160); own table 68982, codeunits 68983 and 68984, pages 68985 and 68986,
//   test codeunit 68987
// Probe (al-runner issue 12438): a list over a temporary table whose OnOpenPage leaves Rec on a row, with and without
//   OnFindRecord: what First(), Next(), Previous(), Last() and GoToRecord read after the open when rows are left
//   unread above or below the row (5 to 80 rows, 19 to 41 rows on either side).
// Log: F<row Rec stood on>(<which>)<1 or 0>@<row after> for OnFindRecord; R<from>..<to> for a run of OnAfterGetRecord.
// Not measured: a part, a modal page, a filtered or descending view, OnNextRecord.
// local object: the page's own trigger calls are what the test checks
// BC versions: 27, 28, 29

table 68982 "LT TE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 68983 "LT TE Setup"
{
    SingleInstance = true;

    var
        Total: Integer;
        StandNo: Integer;

    procedure Setup(NewTotal: Integer; NewStandNo: Integer)
    begin
        Total := NewTotal;
        StandNo := NewStandNo;
    end;

    procedure Rows(): Integer
    begin
        exit(Total);
    end;

    procedure StandsOn(): Integer
    begin
        exit(StandNo);
    end;
}

codeunit 68984 "LT TE Trace"
{
    SingleInstance = true;

    var
        Log: Text;
        First: Integer;
        Last: Integer;
        Dir: Integer;
        Running: Boolean;

    procedure Read(No: Integer)
    begin
        if Running then
            if (Abs(No - Last) = 1) and ((Dir = 0) or (No - Last = Dir)) then begin
                Dir := No - Last;
                Last := No;
                exit;
            end;
        Close();
        Running := true;
        First := No;
        Last := No;
        Dir := 0;
    end;

    procedure Find(Entry: Text)
    begin
        Close();
        Log += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Close();
        Result := Log;
        Log := '';
    end;

    local procedure Close()
    begin
        if not Running then
            exit;
        Running := false;
        if First = Last then
            Log += 'R' + Format(First) + ';'
        else
            Log += 'R' + Format(First) + '..' + Format(Last) + ';';
    end;
}

page 68985 "LT TE Find List"
{
    PageType = List;
    SourceTable = "LT TE Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."No." := No;
            Rec.Insert();
        end;
        Rec.Get(Setup.StandsOn());
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Before: Integer;
        Found: Boolean;
    begin
        Before := Rec."No.";
        Found := Rec.Find(Which);
        Trace.Find('F' + Format(Before) + '(' + Which + ')' + CopyStr(Format(Found, 0, 2), 1, 1) + '@' + Format(Rec."No."));
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Read(Rec."No.");
    end;

    var
        Setup: Codeunit "LT TE Setup";
        Trace: Codeunit "LT TE Trace";
}

page 68986 "LT TE Plain List"
{
    PageType = List;
    SourceTable = "LT TE Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."No." := No;
            Rec.Insert();
        end;
        Rec.Get(Setup.StandsOn());
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Read(Rec."No.");
    end;

    var
        Setup: Codeunit "LT TE Setup";
        Trace: Codeunit "LT TE Trace";
}

codeunit 68987 "LT TE Temp List Edge Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Setup: Codeunit "LT TE Setup";
        Trace: Codeunit "LT TE Trace";

    [Test]
    procedure Find_5Rows_RecOnRow1_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 5 rows and Rec left on row 1, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 5 rows and Rec left on row 1, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow1_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 5 rows and Rec left on row 1, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow5_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 5 rows and Rec left on row 5, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow5_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 5 rows and Rec left on row 5, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow5_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 5 rows and Rec left on row 5, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow6_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 24 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 24 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 24 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow6_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 25 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 25 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 25 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow6_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 26 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 26 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 26 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow20_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 24 rows and Rec left on row 20, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow20_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 24 rows and Rec left on row 20, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_24Rows_RecOnRow20_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 24 rows and Rec left on row 20, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow21_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 25 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 25 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_25Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 25 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow22_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 26 rows and Rec left on row 22, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow22_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 26 rows and Rec left on row 22, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_26Rows_RecOnRow22_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 26 rows and Rec left on row 22, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow40_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 40, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow40_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 40, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow40_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 40, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow41_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 41, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow41_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 41, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow41_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 41, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow42_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 42, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow42_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 42, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow42_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 42, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow22_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 22, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow22_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 22, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow22_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 22, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow21_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow20_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 20, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow20_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 20, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow20_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 20, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow61_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 80 rows and Rec left on row 61, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow61_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 80 rows and Rec left on row 61, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow61_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 80 rows and Rec left on row 61, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow21_FirstThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 80 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'First', 1, '1first');
        MoveFind(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 80 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Last', 1, '1last');
        MoveFind(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_80Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 80 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_PreviousPastTheTopRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, Previous() 19 times, then twice more
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 19, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_NextPastTheBottomRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, Next() 19 times, then twice more
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 19, '1down');
        MoveFind(P, 'Next', 1, '2next');
        MoveFind(P, 'Next', 1, '3next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_PreviousPastTheTopRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, Previous() 20 times, then twice more
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Previous', 20, '1up');
        MoveFind(P, 'Previous', 1, '2prev');
        MoveFind(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_NextPastTheBottomRow()
    // CLAIM: observe: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, Next() 5 times, then twice more
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 5, '1down');
        MoveFind(P, 'Next', 1, '2next');
        MoveFind(P, 'Next', 1, '3next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoTo1_ThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 1, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 1, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoTo1_ThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 1, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 1, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoTo3_ThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 3, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 3, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoTo3_ThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 3, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 3, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo1_ThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 1, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 1, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo1_ThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 1, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 1, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo60_ThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 60, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 60, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo60_ThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 60, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 60, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo50_ThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 50, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 50, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_60Rows_RecOnRow30_GoTo50_ThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 50, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToFind(P, 50, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_5Rows_RecOnRow3_NextToTheEnd()
    // CLAIM: observe: on a temporary list with OnFindRecord, 5 rows and Rec left on row 3, Next() three times
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(5, 3);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MoveFind(P, 'Next', 1, '1next');
        MoveFind(P, 'Next', 1, '2next');
        MoveFind(P, 'Next', 1, '3next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoToKey1_ThenNext()
    // CLAIM: observe: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToKey to row 1, then Next() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyFind(P, 1, '1goto');
        MoveFind(P, 'Next', 1, '2move');
        MoveFind(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Find_30Rows_RecOnRow25_GoToKey1_ThenPrevious()
    // CLAIM: observe: on a temporary list with OnFindRecord, 30 rows and Rec left on row 25, GoToKey to row 1, then Previous() twice
    var
        P: TestPage "LT TE Find List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyFind(P, 1, '1goto');
        MoveFind(P, 'Previous', 1, '2move');
        MoveFind(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow1_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 5 rows and Rec left on row 1, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 5 rows and Rec left on row 1, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow1_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 5 rows and Rec left on row 1, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow5_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 5 rows and Rec left on row 5, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow5_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 5 rows and Rec left on row 5, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow5_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 5 rows and Rec left on row 5, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 5);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow6_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 24 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 24 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 24 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow6_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 25 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 25 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 25 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow6_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 26 rows and Rec left on row 6, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow6_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 26 rows and Rec left on row 6, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow6_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 26 rows and Rec left on row 6, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 6);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow20_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 24 rows and Rec left on row 20, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow20_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 24 rows and Rec left on row 20, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_24Rows_RecOnRow20_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 24 rows and Rec left on row 20, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(24, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow21_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 25 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 25 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_25Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 25 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(25, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow22_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 26 rows and Rec left on row 22, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow22_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 26 rows and Rec left on row 22, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_26Rows_RecOnRow22_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 26 rows and Rec left on row 22, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(26, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow40_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 40, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow40_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 40, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow40_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 40, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 40);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow41_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 41, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow41_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 41, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow41_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 41, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 41);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow42_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 42, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow42_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 42, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow42_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 42, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 42);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow22_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 22, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow22_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 22, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow22_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 22, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 22);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow21_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow20_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 20, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow20_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 20, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow20_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 20, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 20);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow61_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 80 rows and Rec left on row 61, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow61_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 80 rows and Rec left on row 61, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow61_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 80 rows and Rec left on row 61, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 61);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow21_FirstThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 80 rows and Rec left on row 21, First() then Next()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'First', 1, '1first');
        MovePlain(P, 'Next', 1, '2next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow21_LastThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 80 rows and Rec left on row 21, Last() then Previous()
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Last', 1, '1last');
        MovePlain(P, 'Previous', 1, '2prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_80Rows_RecOnRow21_NextThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 80 rows and Rec left on row 21, Next() then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(80, 21);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_PreviousPastTheTopRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, Previous() 19 times, then twice more
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 19, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_NextPastTheBottomRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, Next() 19 times, then twice more
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 19, '1down');
        MovePlain(P, 'Next', 1, '2next');
        MovePlain(P, 'Next', 1, '3next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_PreviousPastTheTopRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, Previous() 20 times, then twice more
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Previous', 20, '1up');
        MovePlain(P, 'Previous', 1, '2prev');
        MovePlain(P, 'Previous', 1, '3prev');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_NextPastTheBottomRow()
    // CLAIM: observe: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, Next() 5 times, then twice more
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 5, '1down');
        MovePlain(P, 'Next', 1, '2next');
        MovePlain(P, 'Next', 1, '3next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoTo1_ThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 1, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 1, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoTo1_ThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 1, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 1, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoTo3_ThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 3, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 3, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoTo3_ThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToRecord to row 3, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 3, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo1_ThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 1, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 1, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo1_ThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 1, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 1, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo60_ThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 60, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 60, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo60_ThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 60, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 60, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo50_ThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 50, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 50, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_60Rows_RecOnRow30_GoTo50_ThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 60 rows and Rec left on row 30, GoToRecord to row 50, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(60, 30);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToPlain(P, 50, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_5Rows_RecOnRow3_NextToTheEnd()
    // CLAIM: observe: on a temporary list without OnFindRecord, 5 rows and Rec left on row 3, Next() three times
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(5, 3);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        MovePlain(P, 'Next', 1, '1next');
        MovePlain(P, 'Next', 1, '2next');
        MovePlain(P, 'Next', 1, '3next');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoToKey1_ThenNext()
    // CLAIM: observe: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToKey to row 1, then Next() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 1, '1goto');
        MovePlain(P, 'Next', 1, '2move');
        MovePlain(P, 'Next', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [Test]
    procedure Plain_30Rows_RecOnRow25_GoToKey1_ThenPrevious()
    // CLAIM: observe: on a temporary list without OnFindRecord, 30 rows and Rec left on row 25, GoToKey to row 1, then Previous() twice
    var
        P: TestPage "LT TE Plain List";
    begin
        Initialize(30, 25);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        GoToKeyPlain(P, 1, '1goto');
        MovePlain(P, 'Previous', 1, '2move');
        MovePlain(P, 'Previous', 1, '3move');
        P.Close();
        Observer.Finish();
    end;

    [TryFunction]
    local procedure TryGoToKeyFind(var P: TestPage "LT TE Find List"; No: Integer; var Found: Boolean)
    begin
        Found := P.GoToKey(No);
    end;

    local procedure GoToKeyFind(var P: TestPage "LT TE Find List"; No: Integer; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToKeyFind(P, No, Found) then
            Observer.Observe(Cell, Format(Found, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take())
        else
            Observer.ObserveError(Cell);
    end;

    [TryFunction]
    local procedure TryMoveFind(var P: TestPage "LT TE Find List"; How: Text; var Moved: Boolean)
    begin
        case How of
            'First':
                Moved := P.First();
            'Last':
                Moved := P.Last();
            'Next':
                Moved := P.Next();
            'Previous':
                Moved := P.Previous();
        end;
    end;

    local procedure MoveFind(var P: TestPage "LT TE Find List"; How: Text; Times: Integer; Cell: Text)
    var
        Moved: Boolean;
        i: Integer;
    begin
        for i := 1 to Times do
            if not TryMoveFind(P, How, Moved) then begin
                Observer.ObserveError(Cell);
                exit;
            end;
        Observer.Observe(Cell, Format(Moved, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
    end;

    [TryFunction]
    local procedure TryGoToFind(var P: TestPage "LT TE Find List"; No: Integer; var Found: Boolean)
    var
        Row: Record "LT TE Row" temporary;
    begin
        Row."No." := No;
        Found := P.GoToRecord(Row);
    end;

    local procedure GoToFind(var P: TestPage "LT TE Find List"; No: Integer; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToFind(P, No, Found) then
            Observer.Observe(Cell, Format(Found, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take())
        else
            Observer.ObserveError(Cell);
    end;

    [TryFunction]
    local procedure TryGoToKeyPlain(var P: TestPage "LT TE Plain List"; No: Integer; var Found: Boolean)
    begin
        Found := P.GoToKey(No);
    end;

    local procedure GoToKeyPlain(var P: TestPage "LT TE Plain List"; No: Integer; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToKeyPlain(P, No, Found) then
            Observer.Observe(Cell, Format(Found, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take())
        else
            Observer.ObserveError(Cell);
    end;

    [TryFunction]
    local procedure TryMovePlain(var P: TestPage "LT TE Plain List"; How: Text; var Moved: Boolean)
    begin
        case How of
            'First':
                Moved := P.First();
            'Last':
                Moved := P.Last();
            'Next':
                Moved := P.Next();
            'Previous':
                Moved := P.Previous();
        end;
    end;

    local procedure MovePlain(var P: TestPage "LT TE Plain List"; How: Text; Times: Integer; Cell: Text)
    var
        Moved: Boolean;
        i: Integer;
    begin
        for i := 1 to Times do
            if not TryMovePlain(P, How, Moved) then begin
                Observer.ObserveError(Cell);
                exit;
            end;
        Observer.Observe(Cell, Format(Moved, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
    end;

    [TryFunction]
    local procedure TryGoToPlain(var P: TestPage "LT TE Plain List"; No: Integer; var Found: Boolean)
    var
        Row: Record "LT TE Row" temporary;
    begin
        Row."No." := No;
        Found := P.GoToRecord(Row);
    end;

    local procedure GoToPlain(var P: TestPage "LT TE Plain List"; No: Integer; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToPlain(P, No, Found) then
            Observer.Observe(Cell, Format(Found, 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take())
        else
            Observer.ObserveError(Cell);
    end;

    local procedure Initialize(Total: Integer; StandNo: Integer)
    begin
        Observer.Discard();
        Trace.Take();
        Setup.Setup(Total, StandNo);
    end;
}
