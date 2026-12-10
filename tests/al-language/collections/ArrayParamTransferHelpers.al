// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-arrays
// Scope: in-scope
// Fixtures used: none (helper objects of the ArrayParamTransfer*D.al files)
// Probe: written against local BC 29.0, 28.5 and 27.5 service tiers (a standalone extension first, then this file); every literal asserted below is what those tiers produced. Other BC versions are checked by the corpus CI matrix.
// Context: al-runner issue 10634 (array parameters of another shape); pull request 10204.
// Helper objects of ArrayParamTransfer1D.al to ArrayParamTransfer4D.al: a codeunit with the snapshot procedures, an interface with an implementation, an event publisher and its subscriber. Each array parameter has the declared shape of the transfer file.
// BC versions: 27, 28, 29

interface "LT Array Transfer Itf"
{
    procedure Snap1V(var M: array[5] of Integer): Text;
    procedure Snap2V(var M: array[3, 4] of Integer): Text;
    procedure Snap3V(var M: array[2, 3, 4] of Integer): Text;
    procedure Snap4V(var M: array[2, 2, 2, 2] of Integer): Text;
}

codeunit 84010 "LT Array Transfer Other"
{
    var
        Got: Integer;

    [TryFunction]
    local procedure TryGet1D(var M: array[5] of Integer; i1: Integer)
    begin
        Got := M[i1];
    end;

    local procedure Read1D(var M: array[5] of Integer; i1: Integer): Text
    begin
        if TryGet1D(M, i1) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    procedure Snap1DV(var M: array[5] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' last=' + Read1D(M, ArrayLen(M, 1));
        R += ' declared=' + Read1D(M, 5);
        M[1] := 9000;
        R += ' written=' + Format(M[1]);
        exit(R);
    end;

    procedure Snap1DB(M: array[5] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' last=' + Read1D(M, ArrayLen(M, 1));
        R += ' declared=' + Read1D(M, 5);
        M[1] := 9000;
        R += ' written=' + Format(M[1]);
        exit(R);
    end;

    [TryFunction]
    local procedure TryGet2D(var M: array[3, 4] of Integer; i1: Integer; i2: Integer)
    begin
        Got := M[i1, i2];
    end;

    local procedure Read2D(var M: array[3, 4] of Integer; i1: Integer; i2: Integer): Text
    begin
        if TryGet2D(M, i1, i2) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    procedure Snap2DV(var M: array[3, 4] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' last=' + Read2D(M, ArrayLen(M, 1), ArrayLen(M, 2));
        R += ' declared=' + Read2D(M, 3, 4);
        M[1, 1] := 9000;
        R += ' written=' + Format(M[1, 1]);
        exit(R);
    end;

    procedure Snap2DB(M: array[3, 4] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' last=' + Read2D(M, ArrayLen(M, 1), ArrayLen(M, 2));
        R += ' declared=' + Read2D(M, 3, 4);
        M[1, 1] := 9000;
        R += ' written=' + Format(M[1, 1]);
        exit(R);
    end;

    [TryFunction]
    local procedure TryGet3D(var M: array[2, 3, 4] of Integer; i1: Integer; i2: Integer; i3: Integer)
    begin
        Got := M[i1, i2, i3];
    end;

    local procedure Read3D(var M: array[2, 3, 4] of Integer; i1: Integer; i2: Integer; i3: Integer): Text
    begin
        if TryGet3D(M, i1, i2, i3) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    procedure Snap3DV(var M: array[2, 3, 4] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' last=' + Read3D(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3));
        R += ' declared=' + Read3D(M, 2, 3, 4);
        M[1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1]);
        exit(R);
    end;

    procedure Snap3DB(M: array[2, 3, 4] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' last=' + Read3D(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3));
        R += ' declared=' + Read3D(M, 2, 3, 4);
        M[1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1]);
        exit(R);
    end;

    [TryFunction]
    local procedure TryGet4D(var M: array[2, 2, 2, 2] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer)
    begin
        Got := M[i1, i2, i3, i4];
    end;

    local procedure Read4D(var M: array[2, 2, 2, 2] of Integer; i1: Integer; i2: Integer; i3: Integer; i4: Integer): Text
    begin
        if TryGet4D(M, i1, i2, i3, i4) then
            exit(Format(Got));
        exit(GetLastErrorCode());
    end;

    procedure Snap4DV(var M: array[2, 2, 2, 2] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' d4=' + Format(ArrayLen(M, 4));
        R += ' last=' + Read4D(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3), ArrayLen(M, 4));
        R += ' declared=' + Read4D(M, 2, 2, 2, 2);
        M[1, 1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1, 1]);
        exit(R);
    end;

    procedure Snap4DB(M: array[2, 2, 2, 2] of Integer): Text
    var
        R: Text;
    begin
        R := 'all=' + Format(ArrayLen(M));
        R += ' d1=' + Format(ArrayLen(M, 1));
        R += ' d2=' + Format(ArrayLen(M, 2));
        R += ' d3=' + Format(ArrayLen(M, 3));
        R += ' d4=' + Format(ArrayLen(M, 4));
        R += ' last=' + Read4D(M, ArrayLen(M, 1), ArrayLen(M, 2), ArrayLen(M, 3), ArrayLen(M, 4));
        R += ' declared=' + Read4D(M, 2, 2, 2, 2);
        M[1, 1, 1, 1] := 9000;
        R += ' written=' + Format(M[1, 1, 1, 1]);
        exit(R);
    end;

}

codeunit 84011 "LT Array Transfer Impl" implements "LT Array Transfer Itf"
{

    procedure Snap1V(var M: array[5] of Integer): Text
    var
        Other: Codeunit "LT Array Transfer Other";
    begin
        exit(Other.Snap1DV(M));
    end;

    procedure Snap2V(var M: array[3, 4] of Integer): Text
    var
        Other: Codeunit "LT Array Transfer Other";
    begin
        exit(Other.Snap2DV(M));
    end;

    procedure Snap3V(var M: array[2, 3, 4] of Integer): Text
    var
        Other: Codeunit "LT Array Transfer Other";
    begin
        exit(Other.Snap3DV(M));
    end;

    procedure Snap4V(var M: array[2, 2, 2, 2] of Integer): Text
    var
        Other: Codeunit "LT Array Transfer Other";
    begin
        exit(Other.Snap4DV(M));
    end;

}

codeunit 84012 "LT Array Transfer Pub"
{

    procedure Raise1(var M: array[5] of Integer): Text
    var
        Result: Text;
    begin
        OnSnap1(M, Result);
        exit(Result);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSnap1(var M: array[5] of Integer; var Result: Text)
    begin
    end;

    procedure Raise2(var M: array[3, 4] of Integer): Text
    var
        Result: Text;
    begin
        OnSnap2(M, Result);
        exit(Result);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSnap2(var M: array[3, 4] of Integer; var Result: Text)
    begin
    end;

    procedure Raise3(var M: array[2, 3, 4] of Integer): Text
    var
        Result: Text;
    begin
        OnSnap3(M, Result);
        exit(Result);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSnap3(var M: array[2, 3, 4] of Integer; var Result: Text)
    begin
    end;

    procedure Raise4(var M: array[2, 2, 2, 2] of Integer): Text
    var
        Result: Text;
    begin
        OnSnap4(M, Result);
        exit(Result);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnSnap4(var M: array[2, 2, 2, 2] of Integer; var Result: Text)
    begin
    end;

}

codeunit 84013 "LT Array Transfer Sub"
{

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Array Transfer Pub", 'OnSnap1', '', false, false)]
    local procedure Sub1(var M: array[5] of Integer; var Result: Text)
    var
        Other: Codeunit "LT Array Transfer Other";
    begin
        Result := Other.Snap1DV(M);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Array Transfer Pub", 'OnSnap2', '', false, false)]
    local procedure Sub2(var M: array[3, 4] of Integer; var Result: Text)
    var
        Other: Codeunit "LT Array Transfer Other";
    begin
        Result := Other.Snap2DV(M);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Array Transfer Pub", 'OnSnap3', '', false, false)]
    local procedure Sub3(var M: array[2, 3, 4] of Integer; var Result: Text)
    var
        Other: Codeunit "LT Array Transfer Other";
    begin
        Result := Other.Snap3DV(M);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Array Transfer Pub", 'OnSnap4', '', false, false)]
    local procedure Sub4(var M: array[2, 2, 2, 2] of Integer; var Result: Text)
    var
        Other: Codeunit "LT Array Transfer Other";
    begin
        Result := Other.Snap4DV(M);
    end;

}
