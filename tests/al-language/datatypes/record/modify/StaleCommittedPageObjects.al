// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: none; own table 59451, pages 59451 to 59458, codeunits 59451 and 59452
// local object: the tests commit, each page kind needs its own page, and each test codeunit needs its own log codeunit.
// Probe: al-runner issue 12735. Objects for StaleCommittedPageTransferTests.al and StaleCommittedPageRouteTests.al.
// BC versions: 27+

table 59451 "SWP Row"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

codeunit 59451 "SWP Transfer State"
{
    SingleInstance = true;

    var
        Transfer: Integer;
        AlWrite: Boolean;
        Log: Text;

    procedure Mode(NewTransfer: Integer; NewAlWrite: Boolean)
    begin
        Transfer := NewTransfer;
        AlWrite := NewAlWrite;
        Log := '';
    end;

    procedure Add(T: Text)
    begin
        Log += T + ';';
    end;

    // Compares the last error (code and text) and the log with what BC produced.
    procedure Verify(Expected: Text)
    var
        Actual: Text;
    begin
        if GetLastErrorText() = 'NONE' then
            Actual := 'NONE'
        else
            Actual := GetLastErrorCode() + ' ' + GetLastErrorText();
        Actual += '|' + Log;
        if Actual <> Expected then
            Error('expected [%1] but got [%2]', Expected, Actual);
    end;

    procedure Changed(): Text
    begin
        exit('The changes to the SWP Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''A''');
    end;

    procedure Seed()
    var
        Row: Record "SWP Row";
    begin
        Row.DeleteAll();
        Row.PK := 'A';
        Row.N := 1;
        Row.Insert();
        Row.PK := 'B';
        Row.Insert();
        Commit();
    end;

    procedure AWrite(Name: Code[10])
    var
        A: Record "SWP Row";
    begin
        A.Get(Name);
        A.N += 1;
        A.Modify();
    end;

    // The page action: read row A into B, move it into the page's Rec, let another variable write the row.
    procedure Go(var R: Record "SWP Row")
    var
        B: Record "SWP Row";
        Ref: RecordRef;
    begin
        B.Get('A');
        case Transfer of
            1:
                R := B;
            2:
                R.Copy(B);
            3:
                R.TransferFields(B);
            4:
                begin
                    Ref.GetTable(B);
                    Ref.SetTable(R);
                end;
        end;
        AWrite('A');
        Add('transferred');
        if AlWrite then begin
            R.N += 10;
            R.Modify();
            Add('alwrite-ok');
        end;
    end;
}

codeunit 59452 "SWP Route State"
{
    SingleInstance = true;

    var
        Log: Text;

    procedure Reset()
    begin
        Log := '';
    end;

    procedure Add(T: Text)
    begin
        Log += T + ';';
    end;

    procedure Verify(Expected: Text)
    var
        Actual: Text;
    begin
        if GetLastErrorText() = 'NONE' then
            Actual := 'NONE'
        else
            Actual := GetLastErrorCode() + ' ' + GetLastErrorText();
        Actual += '|' + Log;
        if Actual <> Expected then
            Error('expected [%1] but got [%2]', Expected, Actual);
    end;

    procedure Changed(KeyValue: Code[10]): Text
    begin
        exit('The changes to the SWP Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.\\Identification fields and values:\\PK=''' + KeyValue + '''');
    end;

    procedure Seed()
    var
        Row: Record "SWP Row";
    begin
        Row.DeleteAll();
        Row.PK := 'A';
        Row.N := 1;
        Row.Insert();
        Row.PK := 'B';
        Row.Insert();
        Commit();
    end;

    procedure AWrite(Name: Code[10])
    var
        A: Record "SWP Row";
    begin
        A.Get(Name);
        A.N += 1;
        A.Modify();
    end;
}

page 59451 "SWP List"
{
    PageType = List;
    SourceTable = "SWP Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(PK; Rec.PK) { }
                field(N; Rec.N) { }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                var
                    State: Codeunit "SWP Transfer State";
                begin
                    State.Go(Rec);
                end;
            }
        }
    }
}

page 59452 "SWP Card Action"
{
    PageType = Card;
    SourceTable = "SWP Row";

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { }
            field(N; Rec.N) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                var
                    State: Codeunit "SWP Transfer State";
                begin
                    State.Go(Rec);
                end;
            }
        }
    }
}

page 59453 "SWP Card Code"
{
    PageType = Card;
    SourceTable = "SWP Row";

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { }
            field(N; Rec.N) { }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go)
            {
                trigger OnAction()
                var
                    State: Codeunit "SWP Transfer State";
                begin
                    State.Go(Rec);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
    end;
}

page 59454 "SWP Plain"
{
    PageType = Card;
    SourceTable = "SWP Row";

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { }
            field(N; Rec.N) { }
        }
    }
}

page 59455 "SWP Plain View"
{
    PageType = Card;
    SourceTable = "SWP Row";
    SourceTableView = sorting(PK) where(N = filter(> 0));

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { }
            field(N; Rec.N) { }
        }
    }
}

page 59456 "SWP Plain Delayed"
{
    PageType = Card;
    SourceTable = "SWP Row";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { }
            field(N; Rec.N) { }
        }
    }
}

page 59457 "SWP Plain Editable"
{
    PageType = Card;
    SourceTable = "SWP Row";
    Editable = true;

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { }
            field(N; Rec.N) { }
        }
    }
}

page 59458 "SWP Plain Control"
{
    PageType = Card;
    SourceTable = "SWP Row";

    layout
    {
        area(Content)
        {
            field(PK; Rec.PK) { Editable = false; }
            field(N; Rec.N) { Editable = true; }
        }
    }
}
