// Further ways to the implicit Rec (and to a result of an assigned Variant) for "LT VTM Src Tests".

tableextension 96980 "LT VTM Src Row Ext" extends "LT VTM Src Row"
{
    procedure FromExtensionMethod(Taker: Integer; State: Integer): Text
    var
        Run: Codeunit "LT VTM Src Run";
        Obs: Codeunit "LT VTM Src Obs";
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(Rec);
        if Taker = 5 then
            exit(Obs.TakeVar(Rec) + ' s=' + Format(Rec.Count()));
        V := Rec;
        exit(Run.Steps(V, Rec, true, Taker, State));
    end;

    procedure RecPassedByVar(Taker: Integer; State: Integer): Text
    var
        Rec2: Codeunit "LT VTM Src Rec";
    begin
        exit(Rec2.FromVarParameter(Rec, Taker, State));
    end;

    procedure RecAsRecordResult(Taker: Integer; State: Integer): Text
    var
        Run: Codeunit "LT VTM Src Run";
        Obs: Codeunit "LT VTM Src Obs";
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(Rec);
        if Taker = 5 then
            exit(Obs.TakeVar(Itself()) + ' s=' + Format(Rec.Count()));
        V := Itself();
        exit(Run.Steps(V, Rec, true, Taker, State));
    end;

    local procedure Itself(): Record "LT VTM Src Row" temporary
    begin
        exit(Rec);
    end;
}

codeunit 96986 "LT VTM Src Rec"
{
    TableNo = "LT VTM Src Row";

    trigger OnRun()
    var
        Run: Codeunit "LT VTM Src Run";
        Obs: Codeunit "LT VTM Src Obs";
        Log: Codeunit "LT VTM Src Log";
        V: Variant;
    begin
        if Log.State() = 1 then
            Obs.Fill(Rec);
        if Log.Taker() = 5 then begin
            Log.SetResult(Obs.TakeVar(Rec) + ' s=' + Format(Rec.Count()));
            exit;
        end;
        V := Rec;
        Log.SetResult(Run.Steps(V, Rec, true, Log.Taker(), Log.State()));
    end;

    procedure FromVarParameter(var P: Record "LT VTM Src Row" temporary; Taker: Integer; State: Integer): Text
    var
        Run: Codeunit "LT VTM Src Run";
        Obs: Codeunit "LT VTM Src Obs";
        V: Variant;
    begin
        if State = 1 then
            Obs.Fill(P);
        if Taker = 5 then
            exit(Obs.TakeVar(P) + ' s=' + Format(P.Count()));
        V := P;
        exit(Run.Steps(V, P, true, Taker, State));
    end;

    procedure ViaExtensionMethod(Taker: Integer; State: Integer): Text
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        exit(Tmp.FromExtensionMethod(Taker, State));
    end;

    procedure ViaRecPassedByVar(Taker: Integer; State: Integer): Text
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        exit(Tmp.RecPassedByVar(Taker, State));
    end;

    procedure ViaRecAsRecordResult(Taker: Integer; State: Integer): Text
    var
        Tmp: Record "LT VTM Src Row" temporary;
    begin
        exit(Tmp.RecAsRecordResult(Taker, State));
    end;

    procedure ViaOnRun(Taker: Integer; State: Integer): Text
    var
        Tmp: Record "LT VTM Src Row" temporary;
        Log: Codeunit "LT VTM Src Log";
    begin
        Log.Start(Taker, State);
        Codeunit.Run(Codeunit::"LT VTM Src Rec", Tmp);
        exit(Log.Result());
    end;

    procedure ViaPageProcedureRec(Taker: Integer; State: Integer): Text
    var
        Log: Codeunit "LT VTM Src Log";
        P: TestPage "LT VTM Src Temp Page 2";
    begin
        Log.Start(Taker, State);
        P.OpenView();
        P.Close();
        exit(Log.Result());
    end;

    // The result of a procedure that returns a local Variant, assigned from an empty record and written once.
    procedure LocalHeldUse(How: Integer): Text
    var
        R: RecordRef;
        Rec2: Record "LT VTM Src Row" temporary;
        Obs: Codeunit "LT VTM Src Obs";
    begin
        case How of
            1:
                begin
                    R.GetTable(LocalHeld());
                    exit('got=' + Format(R.Count()));
                end;
            2:
                exit(Obs.TakeVar(LocalHeld()));
            3:
                begin
                    Rec2 := LocalHeld();
                    exit('rec=' + Format(Rec2.Count()));
                end;
            4:
                begin
                    Rec2.Copy(LocalHeld(), true);
                    exit('copy=' + Format(Rec2.Count()));
                end;
        end;
    end;

    local procedure LocalHeld(): Variant
    var
        Tmp: Record "LT VTM Src Row" temporary;
        Obs: Codeunit "LT VTM Src Obs";
        V: Variant;
    begin
        V := Tmp;
        Obs.Ins(V, 1);
        exit(V);
    end;
}

page 96989 "LT VTM Src Temp Page 2"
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
    begin
        Act();
    end;

    local procedure Act()
    var
        Src: Codeunit "LT VTM Src Rec";
        Log: Codeunit "LT VTM Src Log";
    begin
        Log.SetResult(Src.FromVarParameter(Rec, Log.Taker(), Log.State()));
    end;
}
