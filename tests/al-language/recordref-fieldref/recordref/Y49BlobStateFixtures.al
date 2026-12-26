// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Scope: in-scope
// BC versions: 27, 28, 29 (values read on 28.5; 27.5 and 29.0 by corpus CI)
// local object: the cells need their own Blob fields, pages and procedures; no shared fixture has them.
// Fixtures of Y49BlobStateHandOvers.al, Y49BlobStateVariants.al and Y49BlobStateMoves.al: a table with a compressed, an
// uncompressed and a table-extension Blob field, the cards and parts a record passes through, and the library that runs
// a sequence on two variables and reads both.

table 97600 "LT Y49 Blob State Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Bin; Blob) { }
        field(4; BinU; Blob) { Compressed = false; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 97600 "LT Y49 Blob State Row Ext" extends "LT Y49 Blob State Row"
{
    fields
    {
        field(97600; BinE; Blob) { }
    }
}

codeunit 97620 "LT Y49 Blob State Lib"
{
    procedure Act(var Me: Record "LT Y49 Blob State Row"; F: Integer; A: Text)
    begin
        if not RecSolo(Me, F, A) then
            Error('no action %1', A);
    end;

    procedure ActRef(var Me: RecordRef; F: Integer; A: Text; var Base: Record "LT Y49 Blob State Row")
    var
        Tmp: Record "LT Y49 Blob State Row";
    begin
        if RefSolo(Me, F, A, Base) then
            exit;
        if A <> 'w' then
            Error('no action %1', A);
        WriteF(Tmp, F, 'Q');
        SetFR(Me, Tmp, F);
    end;

    local procedure Letter(Equal: Boolean): Text
    begin
        if Equal then
            exit('T');
        exit('F');
    end;

    procedure WriteF(var Me: Record "LT Y49 Blob State Row"; F: Integer; Content: Text)
    var
        O: OutStream;
    begin
        case F of
            2:
                Me.Bin.CreateOutStream(O);
            4:
                Me.BinU.CreateOutStream(O);
            else
                Me.BinE.CreateOutStream(O);
        end;
        O.WriteText(Content);
    end;

    procedure CalcF(var Me: Record "LT Y49 Blob State Row"; F: Integer)
    begin
        case F of
            2:
                Me.CalcFields(Bin);
            4:
                Me.CalcFields(BinU);
            else
                Me.CalcFields(BinE);
        end;
    end;

    local procedure ClearF(var Me: Record "LT Y49 Blob State Row"; F: Integer)
    begin
        case F of
            2:
                Clear(Me.Bin);
            4:
                Clear(Me.BinU);
            else
                Clear(Me.BinE);
        end;
    end;

    procedure Content(var Me: Record "LT Y49 Blob State Row"; F: Integer): Text
    var
        I: InStream;
        Res: Text;
    begin
        case F of
            2:
                begin
                    if not Me.Bin.HasValue() then
                        exit('-');
                    Me.Bin.CreateInStream(I);
                end;
            4:
                begin
                    if not Me.BinU.HasValue() then
                        exit('-');
                    Me.BinU.CreateInStream(I);
                end;
            else begin
                if not Me.BinE.HasValue() then
                    exit('-');
                Me.BinE.CreateInStream(I);
            end;
        end;
        I.ReadText(Res);
        exit(Res);
    end;

    local procedure SetRR(var Me: Record "LT Y49 Blob State Row"; var Other: Record "LT Y49 Blob State Row"; F: Integer)
    begin
        case F of
            2:
                Me.Bin := Other.Bin;
            4:
                Me.BinU := Other.BinU;
            else
                Me.BinE := Other.BinE;
        end;
    end;

    local procedure ValRR(var Me: Record "LT Y49 Blob State Row"; var Other: Record "LT Y49 Blob State Row"; F: Integer)
    begin
        case F of
            2:
                Me.Validate(Bin, Other.Bin);
            4:
                Me.Validate(BinU, Other.BinU);
            else
                Me.Validate(BinE, Other.BinE);
        end;
    end;

    procedure SetRF(var Me: Record "LT Y49 Blob State Row"; var Other: RecordRef; F: Integer)
    begin
        case F of
            2:
                Me.Bin := Other.Field(F).Value;
            4:
                Me.BinU := Other.Field(F).Value;
            else
                Me.BinE := Other.Field(F).Value;
        end;
    end;

    local procedure ValRF(var Me: Record "LT Y49 Blob State Row"; var Other: RecordRef; F: Integer)
    begin
        case F of
            2:
                Me.Validate(Bin, Other.Field(F).Value);
            4:
                Me.Validate(BinU, Other.Field(F).Value);
            else
                Me.Validate(BinE, Other.Field(F).Value);
        end;
    end;

    procedure SetFR(var Me: RecordRef; var Other: Record "LT Y49 Blob State Row"; F: Integer)
    begin
        case F of
            2:
                Me.Field(F).Value := Other.Bin;
            4:
                Me.Field(F).Value := Other.BinU;
            else
                Me.Field(F).Value := Other.BinE;
        end;
    end;

    local procedure ValFR(var Me: RecordRef; var Other: Record "LT Y49 Blob State Row"; F: Integer)
    begin
        case F of
            2:
                Me.Field(F).Validate(Other.Bin);
            4:
                Me.Field(F).Validate(Other.BinU);
            else
                Me.Field(F).Validate(Other.BinE);
        end;
    end;

    local procedure WriteAll(var Row: Record "LT Y49 Blob State Row"; Content: Text)
    begin
        WriteF(Row, 2, Content);
        WriteF(Row, 4, Content);
        WriteF(Row, 97600, Content);
    end;

    local procedure NewRow(var Row: Record "LT Y49 Blob State Row"; Id: Integer; Content: Text)
    begin
        Row.Init();
        Row.Id := Id;
        if Content <> '' then
            WriteAll(Row, Content);
        Row.Insert();
    end;

    procedure Seed(Content1: Text)
    var
        Row: Record "LT Y49 Blob State Row";
    begin
        Row.DeleteAll();
        NewRow(Row, 1, Content1);
        NewRow(Row, 2, 'wxyz');
        NewRow(Row, 3, 'abc');
        NewRow(Row, 4, '');
        Commit();
    end;

    // Row 1 in the temporary table of T; T itself is left empty.
    procedure FillTemp(var T: Record "LT Y49 Blob State Row"; Content1: Text)
    begin
        T.DeleteAll();
        NewRow(T, 1, Content1);
        T.Init();
        T.Id := 0;
    end;

    // A third variable stores 'xyz' in row 1 of the table the holder reads: the database table, or the temporary table of Base.
    local procedure Change(Temp: Boolean; var Base: Record "LT Y49 Blob State Row")
    var
        X: Record "LT Y49 Blob State Row";
        XT: Record "LT Y49 Blob State Row" temporary;
    begin
        if Temp then begin
            XT.Copy(Base, true);
            XT.Get(1);
            WriteAll(XT, 'xyz');
            XT.Modify();
        end else begin
            X.Get(1);
            WriteAll(X, 'xyz');
            X.Modify();
        end;
    end;

    procedure GotRef(var R: RecordRef; F: Integer): Text
    var
        U: Record "LT Y49 Blob State Row";
        S: Record "LT Y49 Blob State Row";
        L: Record "LT Y49 Blob State Row";
        E: Record "LT Y49 Blob State Row";
        RU: RecordRef;
        RS: RecordRef;
        RL: RecordRef;
        RE: RecordRef;
    begin
        U.Get(2);
        S.Get(3);
        L.Get(3);
        CalcF(L, F);
        E.Get(4);
        RU.GetTable(U);
        RS.GetTable(S);
        RL.GetTable(L);
        RE.GetTable(E);
        exit(Letter(R.Field(F).Value = RU.Field(F).Value) + Letter(R.Field(F).Value = RS.Field(F).Value) +
            Letter(R.Field(F).Value = RL.Field(F).Value) + Letter(R.Field(F).Value = RE.Field(F).Value));
    end;

    procedure Got(var Row: Record "LT Y49 Blob State Row"; F: Integer): Text
    var
        R: RecordRef;
    begin
        R.GetTable(Row);
        exit(GotRef(R, F));
    end;

    procedure ContentRef(var R: RecordRef; F: Integer): Text
    var
        Tmp: Record "LT Y49 Blob State Row";
    begin
        SetRF(Tmp, R, F);
        exit(Content(Tmp, F));
    end;

    procedure PairRR(F: Integer; var S: Record "LT Y49 Blob State Row"; var T: Record "LT Y49 Blob State Row"): Text
    var
        Letters: Text;
    begin
        Letters := Got(S, F) + '/' + Got(T, F);
        exit(Letters + ':' + Content(S, F) + '|' + Content(T, F));
    end;

    procedure PairRF(F: Integer; var S: Record "LT Y49 Blob State Row"; var T: RecordRef): Text
    var
        Letters: Text;
    begin
        Letters := Got(S, F) + '/' + GotRef(T, F);
        exit(Letters + ':' + Content(S, F) + '|' + ContentRef(T, F));
    end;

    procedure PairFR(F: Integer; var S: RecordRef; var T: Record "LT Y49 Blob State Row"): Text
    var
        Letters: Text;
    begin
        Letters := GotRef(S, F) + '/' + Got(T, F);
        exit(Letters + ':' + ContentRef(S, F) + '|' + Content(T, F));
    end;

    procedure PairFF(F: Integer; var S: RecordRef; var T: RecordRef): Text
    var
        Letters: Text;
    begin
        Letters := GotRef(S, F) + '/' + GotRef(T, F);
        exit(Letters + ':' + ContentRef(S, F) + '|' + ContentRef(T, F));
    end;

    local procedure RecSolo(var Me: Record "LT Y49 Blob State Row"; F: Integer; A: Text): Boolean
    begin
        case A of
            'c':
                CalcF(Me, F);
            'x':
                begin
                    Change(Me.IsTemporary(), Me);
                    CalcF(Me, F);
                end;
            'w':
                WriteF(Me, F, 'Q');
            'm':
                Me.Modify();
            'z':
                ClearF(Me, F);
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure RefSolo(var Me: RecordRef; F: Integer; A: Text; var Base: Record "LT Y49 Blob State Row"): Boolean
    begin
        case A of
            'c':
                Me.Field(F).CalcField();
            'x':
                begin
                    Change(Me.IsTemporary(), Base);
                    Me.Field(F).CalcField();
                end;
            'm':
                Me.Modify();
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure ActRR(var Me: Record "LT Y49 Blob State Row"; var Other: Record "LT Y49 Blob State Row"; F: Integer; A: Text)
    begin
        if RecSolo(Me, F, A) then
            exit;
        case A of
            'a':
                SetRR(Me, Other, F);
            'v':
                ValRR(Me, Other, F);
            else
                Error('no action %1', A);
        end;
    end;

    local procedure ActRF(var Me: Record "LT Y49 Blob State Row"; var Other: RecordRef; F: Integer; A: Text)
    begin
        if RecSolo(Me, F, A) then
            exit;
        case A of
            'a':
                SetRF(Me, Other, F);
            'v':
                ValRF(Me, Other, F);
            else
                Error('no action %1', A);
        end;
    end;

    local procedure ActFR(var Me: RecordRef; var Other: Record "LT Y49 Blob State Row"; F: Integer; A: Text; var Base: Record "LT Y49 Blob State Row")
    begin
        if RefSolo(Me, F, A, Base) then
            exit;
        case A of
            'a':
                SetFR(Me, Other, F);
            'v':
                ValFR(Me, Other, F);
            else
                Error('no action %1', A);
        end;
    end;

    local procedure ActFF(var Me: RecordRef; var Other: RecordRef; F: Integer; A: Text; var Base: Record "LT Y49 Blob State Row")
    begin
        if RefSolo(Me, F, A, Base) then
            exit;
        case A of
            'a':
                Me.Field(F).Value := Other.Field(F).Value;
            'v':
                Me.Field(F).Validate(Other.Field(F).Value);
            else
                Error('no action %1', A);
        end;
    end;

    procedure RunRR(Seq: Text; F: Integer; var S: Record "LT Y49 Blob State Row"; var T: Record "LT Y49 Blob State Row")
    var
        I: Integer;
    begin
        I := 1;
        while I < StrLen(Seq) do begin
            if Seq[I] = 's' then
                ActRR(S, T, F, CopyStr(Seq, I + 1, 1))
            else
                ActRR(T, S, F, CopyStr(Seq, I + 1, 1));
            I += 2;
        end;
    end;

    // S is a Record, T a RecordRef that reads the table of S.
    procedure RunRF(Seq: Text; F: Integer; var S: Record "LT Y49 Blob State Row"; var T: RecordRef)
    var
        I: Integer;
    begin
        I := 1;
        while I < StrLen(Seq) do begin
            if Seq[I] = 's' then
                ActRF(S, T, F, CopyStr(Seq, I + 1, 1))
            else
                ActFR(T, S, F, CopyStr(Seq, I + 1, 1), S);
            I += 2;
        end;
    end;

    // S is a RecordRef (on the table of Base when temporary), T a Record.
    procedure RunFR(Seq: Text; F: Integer; var S: RecordRef; var T: Record "LT Y49 Blob State Row"; var Base: Record "LT Y49 Blob State Row")
    var
        I: Integer;
    begin
        I := 1;
        while I < StrLen(Seq) do begin
            if Seq[I] = 's' then
                ActFR(S, T, F, CopyStr(Seq, I + 1, 1), Base)
            else
                ActRF(T, S, F, CopyStr(Seq, I + 1, 1));
            I += 2;
        end;
    end;

    procedure RunFF(Seq: Text; F: Integer; var S: RecordRef; var T: RecordRef; var Base: Record "LT Y49 Blob State Row")
    var
        I: Integer;
    begin
        I := 1;
        while I < StrLen(Seq) do begin
            if Seq[I] = 's' then
                ActFF(S, T, F, CopyStr(Seq, I + 1, 1), Base)
            else
                ActFF(T, S, F, CopyStr(Seq, I + 1, 1), Base);
            I += 2;
        end;
    end;
}

page 97600 "LT Y49 Blob State Card"
{
    SourceTable = "LT Y49 Blob State Row";
    PageType = Card;
    layout { area(Content) { field(Id; Rec.Id) { } } }

    procedure Prep(Content: Text)
    var
        Lib: Codeunit "LT Y49 Blob State Lib";
    begin
        if Rec.IsTemporary() then
            Lib.FillTemp(Rec, Content);
    end;

    procedure RunSeq(Seq: Text; F: Integer; var S: Record "LT Y49 Blob State Row"): Text
    var
        Lib: Codeunit "LT Y49 Blob State Lib";
    begin
        Lib.RunRR(Seq, F, S, Rec);
        exit(Lib.PairRR(F, S, Rec));
    end;

    procedure ByVal(P: Record "LT Y49 Blob State Row"; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text): Text
    var
        Lib: Codeunit "LT Y49 Blob State Lib";
    begin
        Lib.RunRR(Seq, F, S, P);
        exit(Lib.PairRR(F, S, P));
    end;
}

page 97601 "LT Y49 Blob State Temp Card"
{
    SourceTable = "LT Y49 Blob State Row";
    SourceTableTemporary = true;
    PageType = Card;
    layout { area(Content) { field(Id; Rec.Id) { } } }

    procedure Prep(Content: Text)
    var
        Lib: Codeunit "LT Y49 Blob State Lib";
    begin
        if Rec.IsTemporary() then
            Lib.FillTemp(Rec, Content);
    end;

    procedure RunSeq(Seq: Text; F: Integer; var S: Record "LT Y49 Blob State Row"): Text
    var
        Lib: Codeunit "LT Y49 Blob State Lib";
    begin
        Lib.RunRR(Seq, F, S, Rec);
        exit(Lib.PairRR(F, S, Rec));
    end;

    procedure ByVal(P: Record "LT Y49 Blob State Row"; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text): Text
    var
        Lib: Codeunit "LT Y49 Blob State Lib";
    begin
        Lib.RunRR(Seq, F, S, P);
        exit(Lib.PairRR(F, S, P));
    end;
}

page 97602 "LT Y49 Blob State Part"
{
    SourceTable = "LT Y49 Blob State Row";
    PageType = ListPart;
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } } } }

    // The page's own record is the giver.
    procedure Open(St: Text; F: Integer)
    var
        Opener: Codeunit "LT Y49 Blob State Open";
    begin
        Opener.OpenRec(Rec, St, F);
    end;

    procedure RunGive(Seq: Text; F: Integer; var T: Record "LT Y49 Blob State Row"): Text
    var
        Lib: Codeunit "LT Y49 Blob State Lib";
    begin
        Lib.RunRR(Seq, F, Rec, T);
        exit(Lib.PairRR(F, Rec, T));
    end;

    procedure RunTake(Seq: Text; F: Integer; var S: Record "LT Y49 Blob State Row"): Text
    var
        Lib: Codeunit "LT Y49 Blob State Lib";
    begin
        Lib.RunRR(Seq, F, S, Rec);
        exit(Lib.PairRR(F, S, Rec));
    end;
}

page 97603 "LT Y49 Blob State Host"
{
    SourceTable = "LT Y49 Blob State Row";
    PageType = Card;
    layout { area(Content) { field(Id; Rec.Id) { } part(Sub; "LT Y49 Blob State Part") { } } }

    procedure PartGet(St: Text; Seq: Text; F: Integer; var T: Record "LT Y49 Blob State Row"): Text
    begin
        CurrPage.Sub.Page.Open(St, F);
        CurrPage.Sub.Page.GetRecord(T);
        exit(CurrPage.Sub.Page.RunGive(Seq, F, T));
    end;

    procedure PartSet(Seq: Text; F: Integer; var S: Record "LT Y49 Blob State Row"): Text
    begin
        CurrPage.Sub.Page.SetRecord(S);
        exit(CurrPage.Sub.Page.RunTake(Seq, F, S));
    end;
}

codeunit 97621 "LT Y49 Blob State Events"
{
    [IntegrationEvent(false, false)]
    procedure OnGive(P: Record "LT Y49 Blob State Row"; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text; var Res: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnGiveTemp(P: Record "LT Y49 Blob State Row" temporary; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text; var Res: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnGiveTwo(P: Record "LT Y49 Blob State Row"; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text; var Step: Integer; var Res: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnGiveRef(P: RecordRef; var S: RecordRef; F: Integer; Seq: Text; var Base: Record "LT Y49 Blob State Row"; var Res: Text)
    begin
    end;
}

codeunit 97622 "LT Y49 Blob State Box"
{
    SingleInstance = true;

    var
        On: Boolean;
        Field: Integer;
        Action: Text;
        Got: Text;

    procedure Start(F: Integer; A: Text)
    begin
        On := true;
        Field := F;
        Action := A;
        Got := '';
    end;

    procedure Stop(): Text
    begin
        On := false;
        exit(Got);
    end;

    procedure Take(var P: Record "LT Y49 Blob State Row")
    var
        Lib: Codeunit "LT Y49 Blob State Lib";
    begin
        if not On then
            exit;
        On := false;
        if Action <> '' then
            Lib.Act(P, Field, CopyStr(Action, 2, 1));
        Got := Lib.Got(P, Field) + ':' + Lib.Content(P, Field);
    end;
}

codeunit 97623 "LT Y49 Blob State Subscribers"
{
    var
        Lib: Codeunit "LT Y49 Blob State Lib";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob State Events", OnGive, '', false, false)]
    local procedure TakeGive(P: Record "LT Y49 Blob State Row"; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text; var Res: Text)
    begin
        Lib.RunRR(Seq, F, S, P);
        Res := Lib.PairRR(F, S, P);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob State Events", OnGiveTemp, '', false, false)]
    local procedure TakeGiveTemp(P: Record "LT Y49 Blob State Row" temporary; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text; var Res: Text)
    begin
        Lib.RunRR(Seq, F, S, P);
        Res := Lib.PairRR(F, S, P);
    end;

    // Two subscribers of one event: the first to run does the steps on its record, the second one reads its own.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob State Events", OnGiveTwo, '', false, false)]
    local procedure TakeTwoA(P: Record "LT Y49 Blob State Row"; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text; var Step: Integer; var Res: Text)
    begin
        Two(P, S, F, Seq, Step, Res);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob State Events", OnGiveTwo, '', false, false)]
    local procedure TakeTwoB(P: Record "LT Y49 Blob State Row"; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text; var Step: Integer; var Res: Text)
    begin
        Two(P, S, F, Seq, Step, Res);
    end;

    local procedure Two(var P: Record "LT Y49 Blob State Row"; var S: Record "LT Y49 Blob State Row"; F: Integer; Seq: Text; var Step: Integer; var Res: Text)
    begin
        Step += 1;
        if Step = 1 then
            Lib.RunRR(Seq, F, S, P)
        else
            Res := Lib.PairRR(F, S, P);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob State Events", OnGiveRef, '', false, false)]
    local procedure TakeRef(P: RecordRef; var S: RecordRef; F: Integer; Seq: Text; var Base: Record "LT Y49 Blob State Row"; var Res: Text)
    begin
        Lib.RunFF(Seq, F, S, P, Base);
        Res := Lib.PairFF(F, S, P);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT Y49 Blob State Row", OnAfterModifyEvent, '', false, false)]
    local procedure TakeTable(Rec: Record "LT Y49 Blob State Row"; xRec: Record "LT Y49 Blob State Row"; RunTrigger: Boolean)
    var
        Box: Codeunit "LT Y49 Blob State Box";
    begin
        Box.Take(Rec);
    end;
}

codeunit 97624 "LT Y49 Blob State Open"
{
    var
        Lib: Codeunit "LT Y49 Blob State Lib";

    procedure SeedText(St: Text): Text
    begin
        if St in ['e', 'f'] then
            exit('');
        exit('abc');
    end;

    procedure OpenRec(var S: Record "LT Y49 Blob State Row"; St: Text; F: Integer)
    begin
        Lib.Seed(SeedText(St));
        if S.IsTemporary() then
            Lib.FillTemp(S, SeedText(St))
        else
            Clear(S);
        S.Get(1);
        case St of
            'l', 'e':
                Lib.CalcF(S, F);
            's', 'f':
                begin
                    Lib.CalcF(S, F);
                    S.Modify();
                end;
            'w':
                Lib.WriteF(S, F, 'W');
        end;
        Commit();
    end;

    // The written state of a RecordRef is a field write from a record that wrote 'W'.
    procedure OpenRef(var R: RecordRef; St: Text; F: Integer; Temp: Boolean; var Base: Record "LT Y49 Blob State Row")
    var
        Tmp: Record "LT Y49 Blob State Row";
    begin
        Lib.Seed(SeedText(St));
        if Temp then begin
            Lib.FillTemp(Base, SeedText(St));
            R.GetTable(Base);
        end else
            R.Open(Database::"LT Y49 Blob State Row");
        R.Field(1).Value := 1;
        R.Find('=');
        case St of
            'l', 'e':
                R.Field(F).CalcField();
            's', 'f':
                begin
                    R.Field(F).CalcField();
                    R.Modify();
                end;
            'w':
                begin
                    Lib.WriteF(Tmp, F, 'W');
                    Lib.SetFR(R, Tmp, F);
                end;
        end;
        Commit();
    end;

}
