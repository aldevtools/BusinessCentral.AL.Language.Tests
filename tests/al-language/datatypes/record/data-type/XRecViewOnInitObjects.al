// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: own objects 73421..73424
// Fixtures of XRecViewOnInitTests.al: a table with a procedure, an insert trigger and a field trigger that write the view,
//   a card and a report whose request page has a source table, and a log.
// local object: the OnInit triggers of the card and of the request page and the table code they start are what the tests
//   measure.

codeunit 73424 "XPV Init Log"
{
    SingleInstance = true;

    var
        Lines: TextBuilder;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        Lines.Clear();
        Mode := NewMode;
    end;

    procedure Is(M: Text): Boolean
    begin
        exit(Mode = M);
    end;

    procedure What(): Text
    begin
        exit(Mode.Split(':').Get(2));
    end;

    procedure Via(): Text
    begin
        exit(Mode.Split(':').Get(1));
    end;

    procedure View(var R: Record "XPV Init Row"): Text
    begin
        exit('[' + R.GetFilters() + '#' + R.CurrentKey() + '#' + Format(R.MarkedOnly()) + ']');
    end;

    procedure Add(Tag: Text; var R: Record "XPV Init Row"; var X: Record "XPV Init Row")
    begin
        Lines.Append(Tag + ' r=' + View(R) + ' x=' + View(X) + ' ');
    end;

    procedure AddOne(Tag: Text; var R: Record "XPV Init Row")
    begin
        Lines.Append(Tag + '=' + View(R) + ' ');
    end;

    procedure Dump(): Text
    begin
        exit(Lines.ToText().TrimEnd());
    end;
}

table 73421 "XPV Init Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; K; Text[50])
        {
            trigger OnValidate()
            var
                Log: Codeunit "XPV Init Log";
            begin
                if Log.Is('validate:setrange') then
                    xRec.SetRange(K, 'K');
            end;
        }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
        key(K2; K) { }
    }

    trigger OnInsert()
    var
        Log: Codeunit "XPV Init Log";
    begin
        if Log.Is('insert:setrange') then
            xRec.SetRange(K, 'K');
    end;

    procedure ViaX(What: Text)
    begin
        case What of
            'setrange':
                xRec.SetRange(K, 'K');
            'setkey':
                xRec.SetCurrentKey(K);
            'marked':
                xRec.MarkedOnly(true);
        end;
    end;

    procedure ViaR(What: Text)
    begin
        case What of
            'setrange':
                Rec.SetRange(K, 'K');
            'setkey':
                Rec.SetCurrentKey(K);
            'marked':
                Rec.MarkedOnly(true);
        end;
    end;
}

page 73422 "XPV Init Card"
{
    PageType = Card;
    SourceTable = "XPV Init Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(CodeF; Rec.Code) { ApplicationArea = All; }
            field(KF; Rec.K) { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    var
        Log: Codeunit "XPV Init Log";
        T: Record "XPV Init Row";
    begin
        case Log.Via() of
            'x':
                Rec.ViaX(Log.What());
            'r':
                Rec.ViaR(Log.What());
            'insert':
                begin
                    Rec.Code := 'NEW';
                    Rec.Insert(true);
                end;
            'validate':
                Rec.Validate(K, 'V');
            'varx':
                begin
                    T.ViaX(Log.What());
                    Log.AddOne('var', T);
                end;
        end;
        Log.Add('init', Rec, xRec);
    end;

    trigger OnOpenPage()
    var
        Log: Codeunit "XPV Init Log";
    begin
        Log.Add('open', Rec, xRec);
    end;
}

report 73423 "XPV Init Rep"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    UsageCategory = None;

    requestpage
    {
        SourceTable = "XPV Init Row";

        layout
        {
            area(Content)
            {
                field(KF; Rec.K) { ApplicationArea = All; }
            }
        }

        trigger OnInit()
        var
            Log: Codeunit "XPV Init Log";
        begin
            case Log.Via() of
                'rpr':
                    Rec.SetRange(K, 'K');
                'rpx':
                    xRec.SetRange(K, 'K');
                'rpprocx':
                    Rec.ViaX('setrange');
            end;
            Log.Add('init', Rec, xRec);
        end;

        trigger OnOpenPage()
        var
            Log: Codeunit "XPV Init Log";
        begin
            Log.Add('open', Rec, xRec);
        end;
    }

    var
        Touched: Boolean;

    procedure Touch()
    begin
        Touched := true;
    end;
}
