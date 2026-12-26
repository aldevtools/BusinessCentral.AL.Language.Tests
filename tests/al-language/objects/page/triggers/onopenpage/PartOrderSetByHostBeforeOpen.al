// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onopenpage-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 76830 and 76831, codeunits 76830 (log) and 76831 (tests), pages 76830 to
//   76833
// local object: what a part's Rec keeps of a key, order or filter its host's OnOpenPage set on it, through a procedure of
//   the part, before the part opens.
// Probe (al-runner issue 10534, found by PartOpenOnMovedRecOrderMoves.al OpenEdit_CodeListPart_SecondKeyDesc_GetRow5: the
//   host's OnOpenPage set the part's Rec to Seq descending before the part's OnOpenPage, and BC read the part in the primary
//   key ascending). This file measures a part whose own OnOpenPage fills rows 1 to 3 and finds the first row of its view,
//   with no key, order or filter of its own, after the host's OnOpenPage set on its Rec:
//   - nothing (the baseline);
//   - the second key Seq descending;
//   - the primary key descending;
//   - a range on No. of 2 to 3;
//   on a ListPart and a CardPart. The host is a ListPlus page over row A.
//   Log: H when the host's code sets the part's Rec, V<key>/<ascending>/<filters> as the part's OnOpenPage begins, O<n> where
//   its FindFirst left Rec, P<n> for each OnAfterGetRecord of the part. Each test opens the host once and closes it (a warm
//   open), then observes the part's row and the log of the second open, the part's Next, and the log of Close.
// Result: asserted. BC 27.5, 28.5 and 29.0 gave the same values (observe round, run 48837866113): the part's Rec keeps none
//   of the key, order or filter the host's code set; it opens in the primary key ascending on all rows, as with nothing set.
// BC versions: 27-29

// Rows numbered by No. with a second key on Seq (Seq = No.).
table 76830 "LT HPO Seq Row"
{
    TableType = Temporary;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Seq; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(BySeq; Seq) { }
    }
}

// The host's rows.
table 76831 "LT HPO Host Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

// The log (Add, Take) and what the host's code sets on the part's Rec: Kind 0 nothing, 1 Seq descending, 2 the primary key
// descending, 3 No. from 2 to 3.
codeunit 76830 "LT HPO Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        HostKind: Integer;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure Setup(NewKind: Integer)
    begin
        HostKind := NewKind;
    end;

    // Sets the host's key, order or filter on Row.
    procedure ApplyHostKind(var Row: Record "LT HPO Seq Row")
    begin
        Add('H');
        case HostKind of
            1:
                begin
                    Row.SetCurrentKey(Seq);
                    Row.Ascending(false);
                end;
            2:
                Row.Ascending(false);
            3:
                Row.SetRange("No.", 2, 3);
        end;
    end;

    // Logs Row's key, order and filters as the part's OnOpenPage begins, fills rows 1 to 3 and finds the first row of the view.
    procedure Fill(var Row: Record "LT HPO Seq Row")
    var
        No: Integer;
    begin
        Add('V' + Row.CurrentKey() + '/' + Format(Row.Ascending()) + '/' + Row.GetFilters());
        for No := 1 to 3 do begin
            Row.Init();
            Row."No." := No;
            Row.Seq := No;
            Row.Insert();
        end;
        if Row.FindFirst() then
            Add('O' + Format(Row."No."))
        else
            Add('O-');
    end;
}

// A ListPart whose OnOpenPage fills rows 1 to 3 and finds the first row; SetHostKind is the host's way in.
page 76830 "LT HPO List Part"
{
    PageType = ListPart;
    SourceTable = "LT HPO Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('P' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "LT HPO Log";

    procedure SetHostKind()
    begin
        Log.ApplyHostKind(Rec);
    end;
}

// Part 76830 as a CardPart.
page 76831 "LT HPO Card Part"
{
    PageType = CardPart;
    SourceTable = "LT HPO Seq Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Fill(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('P' + Format(Rec."No."));
    end;

    var
        Log: Codeunit "LT HPO Log";

    procedure SetHostKind()
    begin
        Log.ApplyHostKind(Rec);
    end;
}

// A ListPlus host of part 76830 whose OnOpenPage sets the part's Rec through the part.
page 76832 "LT HPO List Host"
{
    PageType = ListPlus;
    SourceTable = "LT HPO Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT HPO List Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetHostKind();
    end;
}

// A ListPlus host of part 76831 whose OnOpenPage sets the part's Rec through the part.
page 76833 "LT HPO Card Host"
{
    PageType = ListPlus;
    SourceTable = "LT HPO Host Row";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "LT HPO Card Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.SetHostKind();
    end;
}

codeunit 76831 "LT HPO Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // Host row A; what the host's code sets; an empty log.
    local procedure Initialize(Kind: Integer)
    var
        HostRow: Record "LT HPO Host Row";
        Log: Codeunit "LT HPO Log";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Log.Setup(Kind);
        Log.Take();
    end;

    // No host row stays for other files.
    local procedure Cleanup()
    var
        HostRow: Record "LT HPO Host Row";
    begin
        HostRow.DeleteAll();
    end;

    // The ListPart host, opened warm: the part's row and log at the open, its Next, the log of Close.
    local procedure ObserveListPart(Kind: Integer)
    var
        Log: Codeunit "LT HPO Log";
        Host: TestPage "LT HPO List Host";
    begin
        Initialize(Kind);
        Host.OpenEdit();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Log.Take());
        Observer.Observe('next', Format(Host.Lines.Next()) + '|' + Host.Lines."No.".Value() + '|' + Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Cleanup();
    end;

    // The CardPart host, opened warm: the part's row and log at the open, its Next, the log of Close.
    local procedure ObserveCardPart(Kind: Integer)
    var
        Log: Codeunit "LT HPO Log";
        Host: TestPage "LT HPO Card Host";
    begin
        Initialize(Kind);
        Host.OpenEdit();
        Host.Close();
        Log.Take();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."No.".Value() + '|' + Log.Take());
        Observer.Observe('next', Format(Host.Lines.Next()) + '|' + Host.Lines."No.".Value() + '|' + Log.Take());
        Host.Close();
        Observer.Observe('close', Log.Take());
        Cleanup();
    end;

    // A ListPart whose Rec the host's code leaves as it is.
    [Test]
    procedure OpenEdit_ListPart_HostSetsNothing()
    begin
        ObserveListPart(0);
        Observer.Expect('open', '1|H;VNo./Yes/;O1;P1;P2;P3;P1;');
        Observer.Expect('next', 'Yes|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A ListPart whose Rec the host's code sets to Seq descending.
    [Test]
    procedure OpenEdit_ListPart_HostSecondKeyDesc()
    begin
        ObserveListPart(1);
        Observer.Expect('open', '1|H;VNo./Yes/;O1;P1;P2;P3;P1;');
        Observer.Expect('next', 'Yes|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A ListPart whose Rec the host's code sets to the primary key descending.
    [Test]
    procedure OpenEdit_ListPart_HostPrimaryKeyDesc()
    begin
        ObserveListPart(2);
        Observer.Expect('open', '1|H;VNo./Yes/;O1;P1;P2;P3;P1;');
        Observer.Expect('next', 'Yes|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A ListPart whose Rec the host's code filters to No. 2 to 3.
    [Test]
    procedure OpenEdit_ListPart_HostRange2To3()
    begin
        ObserveListPart(3);
        Observer.Expect('open', '1|H;VNo./Yes/;O1;P1;P2;P3;P1;');
        Observer.Expect('next', 'Yes|2|');
        Observer.Expect('close', 'P2;');
        Observer.Verify();
    end;

    // A CardPart whose Rec the host's code leaves as it is.
    [Test]
    procedure OpenEdit_CardPart_HostSetsNothing()
    begin
        ObserveCardPart(0);
        Observer.Expect('open', '1|H;VNo./Yes/;O1;P1;');
        Observer.Expect('next', 'Yes|2|P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart whose Rec the host's code sets to Seq descending.
    [Test]
    procedure OpenEdit_CardPart_HostSecondKeyDesc()
    begin
        ObserveCardPart(1);
        Observer.Expect('open', '1|H;VNo./Yes/;O1;P1;');
        Observer.Expect('next', 'Yes|2|P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart whose Rec the host's code sets to the primary key descending.
    [Test]
    procedure OpenEdit_CardPart_HostPrimaryKeyDesc()
    begin
        ObserveCardPart(2);
        Observer.Expect('open', '1|H;VNo./Yes/;O1;P1;');
        Observer.Expect('next', 'Yes|2|P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart whose Rec the host's code filters to No. 2 to 3.
    [Test]
    procedure OpenEdit_CardPart_HostRange2To3()
    begin
        ObserveCardPart(3);
        Observer.Expect('open', '1|H;VNo./Yes/;O1;P1;');
        Observer.Expect('next', 'Yes|2|P2;');
        Observer.Expect('close', '');
        Observer.Verify();
    end;
}
