// Facts: CurrPage.Update() and Update(true) on a Page variable that never ran save Rec when it holds something;
// Update(false) does nothing. A row read from the database is modified (OnModifyRecord, OnModify). Any other record is
// inserted (OnInsertRecord(false), OnInsert), also when a row with its key is stored. AutoSplitKey numbers line 0.
// Measured on BC 27.5, 28.5 and 29.0.
// Not measured here: Update after SetRecord of another table's record, a second Update in a row, an OnInsertRecord or
// OnModifyRecord that returns false, a row after the new line with AutoSplitKey.
table 99766 "LT NVU Line"
{
    fields
    {
        field(1; Grp; Code[10]) { }
        field(2; Line; Integer) { }
        field(3; Name; Text[30]) { }
    }
    keys { key(PK; Grp, Line) { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "LT NVU Log";
    begin
        Log.Add('T.Ins:' + Format(Line));
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT NVU Log";
    begin
        Log.Add('T.Mod:' + Format(Line));
    end;
}

codeunit 99844 "LT NVU Log"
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

page 99951 "LT NVU Split"
{
    PageType = List;
    SourceTable = "LT NVU Line";
    AutoSplitKey = true;
    layout { area(Content) { repeater(R) { field(Name; Rec.Name) { ApplicationArea = All; } } } }

    var
        Log: Codeunit "LT NVU Log";

    trigger OnInit() begin Log.Add('P.Init'); end;
    trigger OnOpenPage() begin Log.Add('P.Open'); end;
    trigger OnNewRecord(Below: Boolean) begin Log.Add('P.New:' + Format(Below, 0, 9)); end;
    trigger OnInsertRecord(Below: Boolean): Boolean begin Log.Add('P.Ins:' + Format(Below, 0, 9) + '/' + Format(Rec.Line)); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('P.Mod:' + Format(Rec.Line)); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add('P.Get'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('P.Curr'); end;

    procedure Upd(K: Integer) begin case K of 0: CurrPage.Update(); 1: CurrPage.Update(false); 2: CurrPage.Update(true); end; end;
    procedure SetName() begin Rec.Name := 'page'; end;
    procedure Show(): Text begin exit(StrSubstNo('%1/%2/%3{%4}', Rec.Grp, Rec.Line, Rec.Name, Rec.GetFilters())); end;
}

page 99952 "LT NVU Plain"
{
    PageType = List;
    SourceTable = "LT NVU Line";
    layout { area(Content) { repeater(R) { field(Name; Rec.Name) { ApplicationArea = All; } } } }

    var
        Log: Codeunit "LT NVU Log";

    trigger OnInit() begin Log.Add('P.Init'); end;
    trigger OnOpenPage() begin Log.Add('P.Open'); end;
    trigger OnNewRecord(Below: Boolean) begin Log.Add('P.New:' + Format(Below, 0, 9)); end;
    trigger OnInsertRecord(Below: Boolean): Boolean begin Log.Add('P.Ins:' + Format(Below, 0, 9) + '/' + Format(Rec.Line)); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('P.Mod:' + Format(Rec.Line)); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add('P.Get'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('P.Curr'); end;

    procedure Upd(K: Integer) begin case K of 0: CurrPage.Update(); 1: CurrPage.Update(false); 2: CurrPage.Update(true); end; end;
    procedure SetName() begin Rec.Name := 'page'; end;
    procedure Show(): Text begin exit(StrSubstNo('%1/%2/%3{%4}', Rec.Grp, Rec.Line, Rec.Name, Rec.GetFilters())); end;
}

page 99953 "LT NVU Card"
{
    PageType = Card;
    SourceTable = "LT NVU Line";
    layout { area(Content) { field(Name; Rec.Name) { ApplicationArea = All; } } }

    var
        Log: Codeunit "LT NVU Log";

    trigger OnInit() begin Log.Add('P.Init'); end;
    trigger OnNewRecord(Below: Boolean) begin Log.Add('P.New:' + Format(Below, 0, 9)); end;
    trigger OnInsertRecord(Below: Boolean): Boolean begin Log.Add('P.Ins:' + Format(Below, 0, 9) + '/' + Format(Rec.Line)); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('P.Mod:' + Format(Rec.Line)); exit(true); end;

    procedure Upd(K: Integer) begin case K of 0: CurrPage.Update(); 1: CurrPage.Update(false); 2: CurrPage.Update(true); end; end;
    procedure SetName() begin Rec.Name := 'page'; end;
    procedure Show(): Text begin exit(StrSubstNo('%1/%2/%3{%4}', Rec.Grp, Rec.Line, Rec.Name, Rec.GetFilters())); end;
}

page 99954 "LT NVU Temp"
{
    PageType = List;
    SourceTable = "LT NVU Line";
    SourceTableTemporary = true;
    AutoSplitKey = true;
    layout { area(Content) { repeater(R) { field(Name; Rec.Name) { ApplicationArea = All; } } } }

    var
        Log: Codeunit "LT NVU Log";

    trigger OnInit() begin Log.Add('P.Init'); end;
    trigger OnInsertRecord(Below: Boolean): Boolean begin Log.Add('P.Ins:' + Format(Below, 0, 9) + '/' + Format(Rec.Line)); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('P.Mod:' + Format(Rec.Line)); exit(true); end;

    procedure Upd(K: Integer) begin case K of 0: CurrPage.Update(); 1: CurrPage.Update(false); 2: CurrPage.Update(true); end; end;
    procedure SetName() begin Rec.Name := 'page'; end;
    procedure Show(): Text begin exit(StrSubstNo('%1/%2/%3{%4}#%5', Rec.Grp, Rec.Line, Rec.Name, Rec.GetFilters(), Rec.Count())); end;
}

// The stored row is G/2 'stored'. Steps: V SetTableView(Grp = G), then SetRecord of: s the stored row read with Get, c a
// record with its key never read, u a record with line 5, z with line 0, t a temporary record with line 5. n the page
// writes Name, 0 Update(), 1 Update(false), 2 Update(true). The result is Rec, GetRecord, the stored rows and the log.
codeunit 99845 "LT NVU Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        ExistsErr: Label 'The record in table LT NVU Line already exists. Identification fields and values: Grp=''G'',Line=''2''', Locked = true;

    local procedure Go(Kind: Char; Steps: Text): Text
    var
        PS: Page "LT NVU Split";
        PP: Page "LT NVU Plain";
        PC: Page "LT NVU Card";
        PT: Page "LT NVU Temp";
        R: Record "LT NVU Line";
        W: Record "LT NVU Line";
        G: Record "LT NVU Line";
        Tmp: Record "LT NVU Line" temporary;
        Log: Codeunit "LT NVU Log";
        Res: Text;
        I: Integer;
        U: Integer;
    begin
        R.DeleteAll();
        R.Grp := 'G';
        R.Line := 2;
        R.Name := 'stored';
        R.Insert();
        Log.Take();
        W.SetRange(Grp, 'G');
        for I := 1 to StrLen(Steps) do begin
            Clear(R);
            R.Grp := 'G';
            R.Name := 'given';
            case Steps[I] of
                'V':
                    case Kind of 'S': PS.SetTableView(W); 'P': PP.SetTableView(W); 'C': PC.SetTableView(W); 'T': PT.SetTableView(W); end;
                's', 'c', 'u', 'z':
                    begin
                        case Steps[I] of
                            's': R.Get('G', 2);
                            'c': R.Line := 2;
                            'u': R.Line := 5;
                        end;
                        case Kind of 'S': PS.SetRecord(R); 'P': PP.SetRecord(R); 'C': PC.SetRecord(R); 'T': PT.SetRecord(R); end;
                    end;
                't':
                    begin
                        Tmp := R;
                        Tmp.Line := 5;
                        Tmp.Insert();
                        case Kind of 'S': PS.SetRecord(Tmp); 'P': PP.SetRecord(Tmp); 'C': PC.SetRecord(Tmp); 'T': PT.SetRecord(Tmp); end;
                    end;
                'n':
                    case Kind of 'S': PS.SetName(); 'P': PP.SetName(); 'C': PC.SetName(); 'T': PT.SetName(); end;
                '0', '1', '2':
                    begin
                        Evaluate(U, Format(Steps[I]));
                        case Kind of 'S': PS.Upd(U); 'P': PP.Upd(U); 'C': PC.Upd(U); 'T': PT.Upd(U); end;
                    end;
            end;
        end;
        case Kind of 'S': Res := PS.Show(); 'P': Res := PP.Show(); 'C': Res := PC.Show(); 'T': Res := PT.Show(); end;
        case Kind of 'S': PS.GetRecord(G); 'P': PP.GetRecord(G); 'C': PC.GetRecord(G); 'T': PT.GetRecord(G); end;
        Res += StrSubstNo(' G:%1/%2/%3 rows:', G.Grp, G.Line, G.Name);
        R.Reset();
        if R.FindSet() then
            repeat
                Res += StrSubstNo('%1/%2 ', R.Line, R.Name);
            until R.Next() = 0;
        exit(Res + ' log:' + Log.Take());
    end;

    local procedure Check(Kind: Char; Steps: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Go(Kind, Steps), 'steps ' + Steps);
    end;

    local procedure CheckExists(Kind: Char; Steps: Text)
    var
        Result: Text;
    begin
        asserterror Result := Go(Kind, Steps);
        Assert.ExpectedError(ExistsErr);
    end;

    [Test] procedure StoredRow_Update0() begin Check('S', 's0', 'G/2/stored{} G:G/2/stored rows:2/stored  log:P.Init P.Mod:2 T.Mod:2 '); end;
    [Test] procedure StoredRow_UpdateFalse() begin Check('S', 's1', 'G/2/stored{} G:G/2/stored rows:2/stored  log:P.Init '); end;
    [Test] procedure StoredRow_UpdateTrue() begin Check('S', 's2', 'G/2/stored{} G:G/2/stored rows:2/stored  log:P.Init P.Mod:2 T.Mod:2 '); end;
    [Test] procedure StoredRow_PageWrite_Stored() begin Check('S', 'sn2', 'G/2/page{} G:G/2/page rows:2/page  log:P.Init P.Mod:2 T.Mod:2 '); end;
    [Test] procedure SameKeyNeverRead_Update() begin CheckExists('S', 'c0'); end;
    [Test] procedure SameKeyNeverRead_UpdateFalse() begin Check('S', 'c1', 'G/2/given{} G:G/2/given rows:2/stored  log:P.Init '); end;
    [Test] procedure UnsavedRow_Update0() begin Check('S', 'u0', 'G/5/given{} G:G/5/given rows:2/stored 5/given  log:P.Init P.Ins:false/5 T.Ins:5 '); end;
    [Test] procedure UnsavedRow_UpdateFalse() begin Check('S', 'u1', 'G/5/given{} G:G/5/given rows:2/stored  log:P.Init '); end;
    [Test] procedure UnsavedRow_UpdateTrue() begin Check('S', 'u2', 'G/5/given{} G:G/5/given rows:2/stored 5/given  log:P.Init P.Ins:false/5 T.Ins:5 '); end;
    [Test] procedure AutoSplitKey_LineZero() begin Check('S', 'z2', 'G/10000/given{} G:G/10000/given rows:2/stored 10000/given  log:P.Init P.Ins:false/10000 T.Ins:10000 '); end;
    [Test] procedure NoAutoSplitKey_LineZero() begin Check('P', 'z2', 'G/0/given{} G:G/0/given rows:0/given 2/stored  log:P.Init P.Ins:false/0 T.Ins:0 '); end;
    [Test] procedure TemporaryRecord_Update() begin Check('S', 't2', 'G/5/given{} G:G/5/given rows:2/stored 5/given  log:P.Init P.Ins:false/5 T.Ins:5 '); end;
    [Test] procedure View_UnsavedRow_SplitList() begin Check('S', 'Vu2', 'G/5/given{Grp: G} G:G/5/given rows:2/stored 5/given  log:P.Init P.Ins:false/5 T.Ins:5 '); end;
    [Test] procedure View_UnsavedRow_PlainList() begin Check('P', 'Vu0', 'G/5/given{Grp: G} G:G/5/given rows:2/stored 5/given  log:P.Init P.Ins:false/5 T.Ins:5 '); end;
    [Test] procedure View_UnsavedRow_Card() begin Check('C', 'Vu2', 'G/5/given{Grp: G} G:G/5/given rows:2/stored 5/given  log:P.Init P.Ins:false/5 T.Ins:5 '); end;
    [Test] procedure View_StoredRow_Card() begin Check('C', 'Vs2', 'G/2/stored{Grp: G} G:G/2/stored rows:2/stored  log:P.Init P.Mod:2 T.Mod:2 '); end;
    [Test] procedure View_SameKeyNeverRead_PlainList() begin CheckExists('P', 'Vc2'); end;
    [Test] procedure View_BlankRec_NothingSaved() begin Check('S', 'V2', '/0/{Grp: G} G:/0/ rows:2/stored  log:P.Init '); end;
    [Test] procedure View_BlankRec_PageWrite() begin Check('S', 'Vn2', '/10000/page{Grp: G} G:/10000/page rows:10000/page 2/stored  log:P.Init P.Ins:false/10000 T.Ins:10000 '); end;
    [Test] procedure TempPage_StoredRow() begin Check('T', 's2', 'G/2/stored{}#1 G:G/2/stored rows:2/stored  log:P.Init P.Ins:false/2 T.Ins:2 '); end;
    [Test] procedure TempPage_View_UnsavedRow() begin Check('T', 'Vu2', 'G/5/given{Grp: G}#1 G:G/5/given rows:2/stored  log:P.Init P.Ins:false/5 T.Ins:5 '); end;
    [Test] procedure TempPage_View_UpdateFalse() begin Check('T', 'Vu1', 'G/5/given{Grp: G}#0 G:G/5/given rows:2/stored  log:P.Init '); end;
}
