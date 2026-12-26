// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects: table 52610, codeunit 52611 (log), pages 52612 and 52613, test codeunit 52614
// local object: the pages' own triggers, field OnValidate and action are under test; the log must be a SingleInstance codeunit of its own
// Probe: al-runner issue 11168; measured on BC 28.5 with a standalone app (1, 3 and 4 rows, action and field); the corpus CI matrix (27.5, 28.5, 29.0) confirms every literal.
// Existing cases compared (corpus standing rule 4): pages/newrecord-blank-row/tests/TestBlankRow*.al and pages/newrecord-blank-row-shapes/ assert the landing on the blank record
//   and First on it while the view stays empty or the test inserts a row; pages/actions/ActionFilterEmptyView.al asserts the row after an action leaves no row.
//   None asserts First after page code filled the view of a page that shows its blank record.
// Facts: a Worksheet with InsertAllowed = false (temporary source, and a database table) opens with TestPage.OpenEdit over an empty view and shows its
//   blank record. Then one of: (V) the test sets a page variable field whose OnValidate inserts the rows into Rec and calls Rec.FindFirst();
//   (F) the test invokes an action that calls Rec.Reset(), Rec.DeleteAll(), inserts the rows, Rec.FindFirst() and CurrPage.Update(false);
//   (T) the test itself inserts the rows through a record variable. Then First().
// Result: after V and F, First answers Yes and the page shows row 1. After T, First answers No and the page still shows no row.
//   Log of V: G<Id> = OnAfterGetRecord, C<Id> = OnAfterGetCurrRecord, N<Id> = OnNewRecord; the client reads Rec's row, then every row of the view.
table 52610 "BLP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 52611 "BLP Log"
{
    SingleInstance = true;

    var
        Trail: Text;
        Rows: Integer;
        Stand: Integer;

    procedure Start(NewRows: Integer)
    begin
        StartAt(NewRows, 0);
    end;

    // NewStand: where the page code leaves Rec after Fill; 0 = first row, -1 = last row, -2 = no row.
    procedure StartAt(NewRows: Integer; NewStand: Integer)
    begin
        Trail := '';
        Rows := NewRows;
        Stand := NewStand;
    end;

    procedure Position(var R: Record "BLP Row")
    begin
        case Stand of
            0:
                if R.FindFirst() then;
            -1:
                R.FindLast();
            -2:
                begin
                    R.Init();
                    R.Id := 0;
                end;
        end;
    end;

    procedure Add(Step: Text)
    begin
        if Trail <> '' then
            Trail += ' ';
        Trail += Step;
    end;

    procedure Get(): Text
    begin
        exit(Trail);
    end;

    procedure Fill(var R: Record "BLP Row")
    var
        I: Integer;
    begin
        for I := 1 to Rows do begin
            R.Init();
            R.Id := I;
            R.Name := 'r' + Format(I);
            R.Insert();
        end;
    end;
}

page 52612 "BLP Ws Temp"
{
    PageType = Worksheet;
    SourceTable = "BLP Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(Hdr; Hdr)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Fill(Rec);
                        Log.Position(Rec);
                    end;
                }
            }
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Find)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    Log.Fill(Rec);
                    Log.Position(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "BLP Log";
        Hdr: Text[10];
}

page 52613 "BLP Ws Db"
{
    PageType = Worksheet;
    SourceTable = "BLP Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(Hdr; Hdr)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Fill(Rec);
                        Log.Position(Rec);
                    end;
                }
            }
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Find)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.DeleteAll();
                    Log.Fill(Rec);
                    Log.Position(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('G' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "BLP Log";
        Hdr: Text[10];
}
