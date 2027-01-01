// local object: the tables, pages and SingleInstance log of the blank-record error code tests
// singleinstance-shared-on-purpose: the page triggers and the one test codeunit share one log; every cell resets it
table 87780 "BKN Line"
{
    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; Flag; Boolean) { }
        field(3; Other; Code[10]) { }
    }
    keys
    {
        key(PK; "Doc No.") { Clustered = true; }
    }
}

table 87781 "BKN Mark"
{
    fields
    {
        field(1; N; Integer) { }
    }
    keys
    {
        key(PK; N) { Clustered = true; }
    }
}

table 87782 "BKN Head"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Code[10]) { }
        field(3; Alias; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87783 "BKN Detail"
{
    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; "Code"; Code[20]) { }
        field(3; Sub; Code[10]) { }
    }
    keys
    {
        key(PK; Grp, "Code", Sub) { Clustered = true; }
    }
}

// The whole primary key of the related table, no where().
table 87784 "BKN Plain"
{
    fields
    {
        field(1; K; Code[20])
        {
            TableRelation = "BKN Head";
        }
        field(2; Flag; Boolean) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// A where() on a field outside the related primary key.
table 87785 "BKN Where"
{
    fields
    {
        field(1; K; Code[20])
        {
            TableRelation = "BKN Head"."No." where(Kind = const('A'));
        }
        field(2; Flag; Boolean) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// A related field outside every key.
table 87786 "BKN Alias"
{
    fields
    {
        field(1; K; Code[20])
        {
            TableRelation = "BKN Head".Alias;
            ValidateTableRelation = true;
        }
        field(2; Flag; Boolean) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// An if() arm with one key condition that leaves a key field unnamed.
table 87787 "BKN Arm"
{
    fields
    {
        field(1; K; Code[20])
        {
            TableRelation = if (Flag = const(false)) "BKN Detail"."Code" where(Grp = const('A'))
            else
            "BKN Head";
        }
        field(2; Flag; Boolean) { }
    }
    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

codeunit 87780 "BKN Log"
{
    SingleInstance = true;

    var
        T: Text;
        Kind: Integer;

    procedure Reset()
    begin
        T := '';
    end;

    procedure SetKind(NewKind: Integer)
    begin
        Kind := NewKind;
    end;

    procedure Add(S: Text)
    begin
        T += S;
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;

    // The error kinds, in the order of what BC does to the open: 1..13 held, 14..17 the page ends, 18..31 the open raises the
    // error with a wrapped code, 32 and 33 the open raises it as it is, 34 and 35 a missing object.
    procedure Raise(var L: Record "BKN Line")
    begin
        Add('N');
        case Kind of
            1 .. 13:
                RaiseHeld();
            14 .. 17:
                RaisePageEnd(L);
            18 .. 31:
                RaiseWrapped();
            32 .. 35:
                RaiseOther();
        end;
    end;

    local procedure RaiseHeld()
    var
        Mark: Record "BKN Mark";
        TempMark: Record "BKN Mark" temporary;
        Plain: Record "BKN Plain";
        WhereRec: Record "BKN Where";
        Info: ErrorInfo;
        I: Integer;
    begin
        Mark.N := 77;
        case Kind of
            1:
                Mark.FindFirst();
            2:
                Mark.Modify();
            3:
                Mark.Delete();
            4:
                Mark.Rename(78);
            5:
                TempMark.Get(5);
            6:
                TempMark.FindLast();
            7:
                begin
                    Info.Message := 'INFO';
                    Error(Info);
                end;
            8:
                Error('');
            9:
                Codeunit.Run(Codeunit::"BKN Fails");
            10:
                Plain.Validate(K, 'NOPE');
            11:
                WhereRec.Validate(K, 'NOPE');
            12:
                begin
                    Mark.SetFilter(N, '1|3');
                    I := Mark.GetRangeMin(N);
                end;
            13:
                I := Mark.GetRangeMin(N);
        end;
    end;

    local procedure RaisePageEnd(var L: Record "BKN Line")
    var
        I: Integer;
    begin
        case Kind of
            14:
                L.TestField(Other);
            15:
                L.TestField(Other, 'Z');
            16:
                I := 1 div I;
            17:
                begin
                    I := 2147483647;
                    I += 1;
                end;
        end;
    end;

    local procedure RaiseWrapped()
    var
        Mark: Record "BKN Mark";
        Dict: Dictionary of [Integer, Text];
        Items: List of [Text];
        Json: JsonObject;
        Ref: RecordRef;
        Arr: array[3] of Integer;
        Short: Code[5];
        Long: Text;
        I: Integer;
        D: Date;
    begin
        case Kind of
            18:
                Evaluate(I, 'x');
            19:
                begin
                    I := 4;
                    Arr[I] := 1;
                end;
            20:
                begin
                    Long := 'ABCDEFGHIJ';
                    Short := Long;
                end;
            21:
                Long := Dict.Get(5);
            22:
                Long := Items.Get(3);
            23:
                Json.ReadFrom('x');
            24:
                Long := CopyStr('abc', 0);
            25:
                D := DMY2Date(31, 2, 2020);
            26:
                Mark.SetFilter(N, 'abc');
            27:
                if Confirm('Sure?') then;
            28:
                Page.RunModal(Page::"BKN Plain List");
            29:
                Message('Hello');
            30:
                I := Ref.FieldCount();
            31:
                begin
                    Ref.Open(Database::"BKN Mark");
                    I := Ref.Field(99).Number();
                end;
        end;
    end;

    local procedure RaiseOther()
    var
        Mark: Record "BKN Mark";
        TempMark: Record "BKN Mark" temporary;
        Ref: RecordRef;
    begin
        case Kind of
            32:
                begin
                    TempMark.N := 1;
                    TempMark.Insert();
                    TempMark.Insert();
                end;
            33:
                Mark.Find('x');
            34:
                Codeunit.Run(1999999);
            35:
                Ref.Open(1999999);
        end;
    end;
}

codeunit 87781 "BKN Fails"
{
    trigger OnRun()
    begin
        Error('INNER');
    end;
}

page 87780 "BKN Codes"
{
    PageType = List;
    SourceTable = "BKN Line";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Flag; Rec.Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Raise(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Add(' q=' + Rec."Doc No.");
        exit(true);
    end;
}

page 87781 "BKN Cap"
{
    PageType = List;
    Caption = 'Shown Caption';
    SourceTable = "BKN Line";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Flag; Rec.Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Raise(Rec);
    end;
}

page 87782 "BKN Cap ENU"
{
    PageType = List;
    CaptionML = ENU = 'English Caption';
    SourceTable = "BKN Line";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Flag; Rec.Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Raise(Rec);
    end;
}

page 87783 "BKN Cap Two"
{
    PageType = List;
    CaptionML = DEU = 'Deutscher Titel', ENU = 'English Title';
    SourceTable = "BKN Line";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Flag; Rec.Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Raise(Rec);
    end;
}

page 87784 "BKN Cap DEU"
{
    PageType = List;
    CaptionML = DEU = 'Nur Deutsch';
    SourceTable = "BKN Line";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Flag; Rec.Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Raise(Rec);
    end;
}

page 87785 "BKN Plain List"
{
    PageType = List;
    SourceTable = "BKN Plain";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Flag; Rec.Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Add('N');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Add(' q=' + Rec.K);
        exit(true);
    end;
}

page 87786 "BKN Where List"
{
    PageType = List;
    SourceTable = "BKN Where";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Flag; Rec.Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Add('N');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Add(' q=' + Rec.K);
        exit(true);
    end;
}

page 87787 "BKN Alias List"
{
    PageType = List;
    SourceTable = "BKN Alias";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Flag; Rec.Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Add('N');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Add(' q=' + Rec.K);
        exit(true);
    end;
}

page 87788 "BKN Arm List"
{
    PageType = List;
    SourceTable = "BKN Arm";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Flag; Rec.Flag) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Add('N');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Add(' q=' + Rec.K);
        exit(true);
    end;
}

// No trigger but OnQueryClosePage.
page 87789 "BKN Plain Close"
{
    PageType = List;
    SourceTable = "BKN Plain";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(K; Rec.K) { ApplicationArea = All; }
            }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKN Log";
    begin
        Log.Add(' q=' + Rec.K);
        exit(true);
    end;
}
