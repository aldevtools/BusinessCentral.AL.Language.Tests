// Fixtures of "LT VTM Src Tests" (96982), the cells that decide whether `V := X` shares the temporary table of X.
// After `V := X` a row is inserted through X and one through V, and each is counted through both (Pair).
// State 0: X has no rows before the assignment; state 1: one row.

tableextension 96981 "LT VTM Src Share Ext" extends "LT VTM Src Row"
{
    fields
    {
        field(96980; XTrig; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Share: Codeunit "LT VTM Src Share";
                Log: Codeunit "LT VTM Src Log";
                V: Variant;
            begin
                if Log.State() = 1 then
                    Share.AddRow(Rec, 1);
                V := xRec;
                Log.SetResult(Share.Pair(V, xRec) + ' rec=' + Format(Rec.Count()));
            end;
        }
    }

    procedure RecByValueParameter(State: Integer): Text
    var
        Share: Codeunit "LT VTM Src Share";
    begin
        if State = 1 then
            Share.AddRow(Rec, 1);
        exit(Share.FromParameter(Rec) + ' rec=' + Format(Rec.Count()));
    end;

    procedure RecThroughVariantAndBack(State: Integer): Text
    var
        Share: Codeunit "LT VTM Src Share";
        R: Record "LT VTM Src Row" temporary;
        V: Variant;
        V2: Variant;
    begin
        if State = 1 then
            Share.AddRow(Rec, 1);
        V := Rec;
        R := V;
        V2 := R;
        exit(Share.Pair(V2, R) + ' v=' + Format(Share.CountOf(V)) + ' rec=' + Format(Rec.Count()));
    end;
}

codeunit 96987 "LT VTM Src Share"
{
    var
        Obs: Codeunit "LT VTM Src Obs";
        Glob: Record "LT VTM Src Row" temporary;
        GlobSource: Record "LT VTM Src Row" temporary;

    procedure AddRow(var R: Record "LT VTM Src Row" temporary; NewId: Integer)
    begin
        Obs.InsRec(R, NewId);
    end;

    procedure CountOf(var V: Variant): Integer
    begin
        exit(Obs.CV(V));
    end;

    procedure Pair(var V: Variant; var X: Record "LT VTM Src Row" temporary) T: Text
    begin
        T := 'v0=' + Format(Obs.CV(V)) + ' x0=' + Format(X.Count());
        Obs.InsRec(X, 61);
        T += ' insX(v=' + Format(Obs.CV(V)) + ' x=' + Format(X.Count()) + ')';
        Obs.Ins(V, 51);
        T += ' insV(v=' + Format(Obs.CV(V)) + ' x=' + Format(X.Count()) + ')';
    end;

    procedure FromParameter(P: Record "LT VTM Src Row" temporary): Text
    var
        V: Variant;
    begin
        V := P;
        exit(Pair(V, P));
    end;

    procedure CopyShareLocal(State: Integer): Text
    var
        Source: Record "LT VTM Src Row" temporary;
        X: Record "LT VTM Src Row" temporary;
        V: Variant;
    begin
        if State = 1 then
            AddRow(Source, 1);
        X.Copy(Source, true);
        V := X;
        exit(Pair(V, X) + ' src=' + Format(Source.Count()));
    end;

    procedure CopyShareGlobal(State: Integer): Text
    var
        V: Variant;
    begin
        if State = 1 then
            AddRow(GlobSource, 1);
        Glob.Copy(GlobSource, true);
        V := Glob;
        exit(Pair(V, Glob) + ' src=' + Format(GlobSource.Count()));
    end;

    procedure CopyShareSource(State: Integer): Text
    var
        X: Record "LT VTM Src Row" temporary;
        Other: Record "LT VTM Src Row" temporary;
        V: Variant;
    begin
        if State = 1 then
            AddRow(X, 1);
        Other.Copy(X, true);
        V := X;
        exit(Pair(V, X) + ' other=' + Format(Other.Count()));
    end;

    procedure RecordRefHandle(State: Integer): Text
    var
        X: Record "LT VTM Src Row" temporary;
        Ref: RecordRef;
        V: Variant;
    begin
        if State = 1 then
            AddRow(X, 1);
        Ref.GetTable(X);
        V := X;
        exit(Pair(V, X) + ' ref=' + Format(Ref.Count()));
    end;

    procedure EarlierVariant(State: Integer): Text
    var
        X: Record "LT VTM Src Row" temporary;
        V: Variant;
        Earlier: Variant;
    begin
        if State = 1 then
            AddRow(X, 1);
        Earlier := X;
        V := X;
        exit(Pair(V, X) + ' earlier=' + Format(Obs.CV(Earlier)));
    end;

    procedure PassedByVarBefore(State: Integer): Text
    var
        X: Record "LT VTM Src Row" temporary;
        V: Variant;
    begin
        if State = 1 then
            AddRow(X, 1);
        Touch(X);
        V := X;
        exit(Pair(V, X));
    end;

    local procedure Touch(var P: Record "LT VTM Src Row" temporary)
    begin
        if P.FindFirst() then;
    end;

    procedure RecordResultThroughVariantAndBack(State: Integer): Text
    var
        R: Record "LT VTM Src Row" temporary;
        V: Variant;
        V2: Variant;
    begin
        if State = 1 then
            AddRow(GlobSource, 1);
        V := Held();
        R := V;
        V2 := R;
        exit(Pair(V2, R) + ' v=' + Format(Obs.CV(V)) + ' src=' + Format(GlobSource.Count()));
    end;

    local procedure Held(): Variant
    var
        V: Variant;
    begin
        V := GlobSource;
        exit(V);
    end;
}

codeunit 96988 "LT VTM Src Share Run"
{
    TableNo = "LT VTM Src Row";

    trigger OnRun()
    var
        Share: Codeunit "LT VTM Src Share";
        Log: Codeunit "LT VTM Src Log";
        R: Record "LT VTM Src Row" temporary;
        V: Variant;
    begin
        if Log.State() = 1 then
            Share.AddRow(Rec, 1);
        if Log.Taker() = 1 then
            R.Copy(Rec, true)
        else
            R := Rec;
        V := R;
        Log.SetResult(Share.Pair(V, R) + ' rec=' + Format(Rec.Count()));
    end;
}

page 96980 "LT VTM Src XRec Page"
{
    PageType = List;
    SourceTable = "LT VTM Src Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Share: Codeunit "LT VTM Src Share";
        Log: Codeunit "LT VTM Src Log";
        V: Variant;
    begin
        if Log.State() = 1 then
            Share.AddRow(Rec, 1);
        V := xRec;
        Log.SetResult(Share.Pair(V, xRec) + ' rec=' + Format(Rec.Count()));
    end;
}

page 96981 "LT VTM Src Part"
{
    PageType = ListPart;
    SourceTable = "LT VTM Src Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    procedure FromPart()
    var
        Share: Codeunit "LT VTM Src Share";
        Log: Codeunit "LT VTM Src Log";
        V: Variant;
    begin
        if Log.State() = 1 then
            Share.AddRow(Rec, 1);
        V := Rec;
        Log.SetResult(Share.Pair(V, Rec));
    end;
}

page 96982 "LT VTM Src Part Host"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            part(Lines; "LT VTM Src Part") { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Lines.Page.FromPart();
    end;
}

report 96980 "LT VTM Src Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT VTM Src Row")
        {
            UseTemporary = true;

            trigger OnPreDataItem()
            var
                Share: Codeunit "LT VTM Src Share";
                Log: Codeunit "LT VTM Src Log";
                V: Variant;
            begin
                if Log.State() = 1 then
                    Share.AddRow(Row, 1);
                V := Row;
                Log.SetResult(Share.Pair(V, Row));
                CurrReport.Break();
            end;
        }
    }
}

xmlport 96980 "LT VTM Src XmlPort"
{
    schema
    {
        textelement(root)
        {
            tableelement(Row; "LT VTM Src Row")
            {
                UseTemporary = true;
                fieldelement(Id; Row.Id) { }
            }
        }
    }

    procedure FromElement(State: Integer): Text
    var
        Share: Codeunit "LT VTM Src Share";
        V: Variant;
    begin
        if State = 1 then
            Share.AddRow(Row, 1);
        V := Row;
        exit(Share.Pair(V, Row));
    end;
}
