// Facts on a Page variable that never ran. SetRecord replaces the row in Rec and keeps the filters, also across tables.
// SetTableView with a record of another table raises at the call; the filter of that record is on Rec afterwards. OnInit
// runs at the first SetTableView or GetRecord; when it raises, the next call runs it again. GetRecord into a record of
// another table copies by position.
// Measured on BC 27.5, 28.5 and 29.0.
// Not measured here: the SetTableView error on a table with a Caption, page types other than Card.
table 99767 "LT NVV Blob"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { InitValue = 'iv'; }
        field(3; C; Integer) { InitValue = 4; }
        field(4; Pic; Blob) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99768 "LT NVV Plain"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { InitValue = 'iv'; }
        field(3; C; Integer) { InitValue = 4; }
    }
    keys { key(PK; A) { Clustered = true; } }
}

table 99769 "LT NVV Two"
{
    fields
    {
        field(1; A; Code[20]) { }
        field(2; B; Text[30]) { }
    }
    keys { key(PK; A) { Clustered = true; } }
}

codeunit 99846 "LT NVV Log"
{
    SingleInstance = true;

    var
        T: Text;

    procedure Add(S: Text)
    begin
        T += S + ' ';
    end;

    procedure Take() R: Text
    begin
        R := T;
        T := '';
    end;
}

page 99955 "LT NVV Blob Card"
{
    PageType = Card;
    SourceTable = "LT NVV Blob";
    layout { area(Content) { field(A; Rec.A) { ApplicationArea = All; } } }
}

page 99956 "LT NVV Plain Card"
{
    PageType = Card;
    SourceTable = "LT NVV Plain";
    layout { area(Content) { field(A; Rec.A) { ApplicationArea = All; } } }

    procedure Scan(): Text
    begin
        exit(Rec.A + '|' + Rec.B + '|' + Format(Rec.C) + '|{' + Rec.GetFilters() + '}');
    end;
}

page 99957 "LT NVV Init Writes"
{
    PageType = Card;
    SourceTable = "LT NVV Plain";
    layout { area(Content) { field(A; Rec.A) { ApplicationArea = All; } } }

    trigger OnInit()
    var
        Log: Codeunit "LT NVV Log";
    begin
        Log.Add('P.Init');
        Rec.A := 'I';
        Rec.C := 9;
    end;
}

page 99958 "LT NVV Init Raises"
{
    PageType = Card;
    SourceTable = "LT NVV Plain";
    layout { area(Content) { field(A; Rec.A) { ApplicationArea = All; } } }

    trigger OnInit()
    var
        Log: Codeunit "LT NVV Log";
    begin
        Log.Add('P.Init');
        Rec.A := 'I';
        Error('init raised');
    end;
}

codeunit 99847 "LT NVV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        P0: Page "LT NVV Plain Card";
        P1: Page "LT NVV Init Writes";
        P2: Page "LT NVV Init Raises";
        Own: Record "LT NVV Plain";
        Other: Record "LT NVV Two";
        CopyFiltersErr: Label 'Copying all filters at once can only be done between records that belong to the same table.', Locked = true;

    // Steps on the Blob page: S SetRecord of an own row, T of a second own row, O of another table's record, V a view.
    local procedure Blob(Steps: Text): Text
    var
        P: Page "LT NVV Blob Card";
        R: Record "LT NVV Blob";
        T: Record "LT NVV Blob";
        W: Record "LT NVV Blob";
        G: Record "LT NVV Blob";
        O: Record "LT NVV Two";
        Out: OutStream;
        I: Integer;
    begin
        R.A := 'S';
        R.B := 'own';
        R.C := 1;
        R.Pic.CreateOutStream(Out);
        Out.WriteText('p');
        T.A := 'T';
        T.B := 'two';
        T.C := 2;
        W.SetRange(C, 1);
        O.A := 'O';
        O.B := 'other';
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'S': P.SetRecord(R);
                'T': P.SetRecord(T);
                'O': P.SetRecord(O);
                'V': P.SetTableView(W);
            end;
        P.GetRecord(G);
        exit(G.A + '|' + G.B + '|' + Format(G.C) + '|' + Format(G.Pic.HasValue(), 0, 9));
    end;

    // Steps: S SetRecord of an own row, w SetTableView with another table's record, which must raise.
    local procedure OtherView(Steps: Text; var Got: Text): Text
    var
        P: Page "LT NVV Plain Card";
        R: Record "LT NVV Plain";
        G: Record "LT NVV Plain";
        OtherFiltered: Record "LT NVV Two";
        I: Integer;
    begin
        R.A := 'S';
        R.B := 'own';
        R.C := 1;
        OtherFiltered.SetRange(A, 'O');
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'S': P.SetRecord(R);
                'w':
                    begin
                        asserterror P.SetTableView(OtherFiltered);
                        Assert.ExpectedError(CopyFiltersErr);
                        Assert.ExpectedError('Table: LT NVV Plain <-- LT NVV Two');
                    end;
            end;
        P.GetRecord(G);
        Got := G.A + '|' + G.B + '|' + Format(G.C);
        exit(P.Scan());
    end;

    local procedure Get(N: Integer)
    begin
        case N of 0: P0.GetRecord(Own); 1: P1.GetRecord(Own); 2: P2.GetRecord(Own); end;
    end;

    local procedure View(N: Integer)
    var
        W: Record "LT NVV Plain";
    begin
        case N of 0: P0.SetTableView(W); 1: P1.SetTableView(W); 2: P2.SetTableView(W); end;
    end;

    // Steps: G GetRecord, V view, g and v the same and they must raise, O GetRecord into another table, o must raise.
    local procedure Init(N: Integer; Steps: Text) Res: Text
    var
        Log: Codeunit "LT NVV Log";
        I: Integer;
    begin
        Clear(P0);
        Clear(P1);
        Clear(P2);
        Log.Take();
        for I := 1 to StrLen(Steps) do begin
            Own.A := 'before';
            Own.B := 'before';
            Own.C := 99;
            Other.A := 'before';
            Other.B := 'before';
            case Steps[I] of
                'V': View(N);
                'G': Get(N);
                'v':
                    begin
                        asserterror View(N);
                        Assert.ExpectedError('init raised');
                    end;
                'g':
                    begin
                        asserterror Get(N);
                        Assert.ExpectedError('init raised');
                    end;
                'O': case N of 1: P1.GetRecord(Other); end;
                'o':
                    begin
                        asserterror P2.GetRecord(Other);
                        Assert.ExpectedError('init raised');
                    end;
            end;
            Res += StrSubstNo(' %1:%2/%3/%4 %5/%6 log:%7', Steps[I], Own.A, Own.B, Own.C, Other.A, Other.B, Log.Take());
        end;
    end;

    [Test]
    procedure OwnThenOtherTable_GetRecord()
    begin
        Assert.AreEqual('O|other|4|false', Blob('SO'), 'GetRecord');
    end;

    [Test]
    procedure OtherThenOwnTable_GetRecord()
    begin
        Assert.AreEqual('T|two|2|false', Blob('OT'), 'GetRecord');
    end;

    [Test]
    procedure OtherTableThenView_GetRecord()
    begin
        Assert.AreEqual('O|other|4|false', Blob('OV'), 'GetRecord');
    end;

    [Test]
    procedure OtherTableView_TheCall()
    var
        Got: Text;
    begin
        Assert.AreEqual('|iv|4|{A: O}', OtherView('w', Got), 'Rec');
        Assert.AreEqual('|iv|4', Got, 'GetRecord');
    end;

    [Test]
    procedure OtherTableView_AfterSetRecord()
    var
        Got: Text;
    begin
        Assert.AreEqual('S|own|1|{A: O}', OtherView('Sw', Got), 'Rec');
        Assert.AreEqual('S|own|1', Got, 'GetRecord');
    end;

    [Test]
    procedure OtherTableView_ThenSetRecord()
    var
        Got: Text;
    begin
        Assert.AreEqual('S|own|1|{A: O}', OtherView('wS', Got), 'Rec');
        Assert.AreEqual('S|own|1', Got, 'GetRecord');
    end;

    [Test]
    procedure NoOnInit_GetRecord()
    begin
        Assert.AreEqual(' G:/iv/4 BEFORE/before log: G:/iv/4 BEFORE/before log:', Init(0, 'GG'), 'state');
    end;

    [Test]
    procedure OnInit_GetRecordTwice()
    begin
        Assert.AreEqual(' G:I/iv/9 BEFORE/before log:P.Init  G:I/iv/9 BEFORE/before log:', Init(1, 'GG'), 'state');
    end;

    [Test]
    procedure OnInit_AtSetTableView()
    begin
        Assert.AreEqual(' V:BEFORE/before/99 BEFORE/before log:P.Init  G:I/iv/9 BEFORE/before log:', Init(1, 'VG'), 'state');
    end;

    [Test]
    procedure OnInit_GetRecordOtherTable()
    begin
        Assert.AreEqual(' O:BEFORE/before/99 I/ log:P.Init ', Init(1, 'O'), 'state');
    end;

    [Test]
    procedure OnInitRaises_GetRecord()
    var
        Result: Text;
    begin
        asserterror Result := Init(2, 'G');
        Assert.ExpectedError('init raised');
    end;

    [Test]
    procedure OnInitRaises_GetRecordTwice()
    begin
        Assert.AreEqual(' g:BEFORE/before/99 BEFORE/before log:P.Init  g:BEFORE/before/99 BEFORE/before log:P.Init ', Init(2, 'gg'), 'state');
    end;

    [Test]
    procedure OnInitRaises_SetTableViewThenGetRecord()
    begin
        Assert.AreEqual(' v:BEFORE/before/99 BEFORE/before log:P.Init  g:BEFORE/before/99 BEFORE/before log:P.Init ', Init(2, 'vg'), 'state');
    end;

    [Test]
    procedure OnInitRaises_OtherTableRecordTwice()
    begin
        Assert.AreEqual(' o:BEFORE/before/99 BEFORE/before log:P.Init  o:BEFORE/before/99 BEFORE/before log:P.Init ', Init(2, 'oo'), 'state');
    end;
}
