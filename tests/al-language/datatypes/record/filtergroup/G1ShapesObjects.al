enum 84450 "G1T Kind"
{
    Extensible = false;
    value(0; " ") { }
    value(1; A) { }
    value(2; B) { }
    value(3; C) { }
}

table 84450 "G1T Parent"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Kind; Enum "G1T Kind") { }
    }
    keys { key(PK; Code) { } }
}

table 84451 "G1T Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Kind; Enum "G1T Kind") { }
        field(4; "Parent Code"; Code[10]) { }
        field(5; Amount; Decimal) { }
        field(11; "Lookup Kind"; Enum "G1T Kind")
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1T Parent".Kind where(Code = field("Parent Code")));
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

table 84452 "G1T Other"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Kind; Enum "G1T Kind") { }
        field(4; "Parent Code"; Code[10]) { }
        field(5; Amount; Decimal) { }
        field(11; "Lookup Kind"; Enum "G1T Kind")
        {
            FieldClass = FlowField;
            CalcFormula = lookup("G1T Parent".Kind where(Code = field("Parent Code")));
        }
    }
    keys
    {
        key(PK; Id) { }
    }
}

// Makes one call under a set in filter group 1 and returns what it saw. Kind 'S': the set is on a stored field; 'L': on a lookup
// FlowField. The variable S (and S2 for the other table) is the holder of the set.
codeunit 84453 "REC G1T Calls"
{
    var
        S: Record "G1T Row";
        S2: Record "G1T Other";
        Out: TextBuilder;
        Kind: Text;

    procedure Run(Call: Text; K: Text): Text
    begin
        Kind := K;
        Clear(Out);
        ClearLastError();
        asserterror Body(Call);
        if GetLastErrorText() <> 'OK' then
            Out.Append(StrSubstNo(' ERR %1', GetLastErrorText()));
        TakeBack();
        TakeBackOther();
        exit(Out.ToText());
    end;

    // What fresh variables of both tables see: the group 1 filters, then Count and the rows.
    procedure State(): Text
    var
        T: Record "G1T Row";
        U: Record "G1T Other";
        RowSet: Text;
        OtherSet: Text;
    begin
        T.FilterGroup(1);
        RowSet := T.GetFilters();
        T.FilterGroup(0);
        U.FilterGroup(1);
        OtherSet := U.GetFilters();
        U.FilterGroup(0);
        exit(StrSubstNo('[%1]%2:%3 [%4]%5:%6', RowSet, T.Count(), Ids(T), OtherSet, U.Count(), IdsOther(U)));
    end;

    local procedure TakeBack()
    begin
        S.FilterGroup(1);
        S.SetRange(Id);
        S.SetRange(Tag);
        S.SetRange(Kind);
        S.SetRange("Lookup Kind");
        S.FilterGroup(0);
    end;

    local procedure TakeBackOther()
    begin
        S2.FilterGroup(1);
        S2.SetRange(Id);
        S2.SetRange(Tag);
        S2.SetRange(Kind);
        S2.SetRange("Lookup Kind");
        S2.FilterGroup(0);
    end;

    // Takes back any set and writes rows 1 to 6 (Tag and Amount equal Id).
    procedure Setup()
    var
        P: Record "G1T Parent";
        R: Record "G1T Row";
        O: Record "G1T Other";
        I: Integer;
    begin
        Clear(S);
        Clear(S2);
        TakeBack();
        TakeBackOther();
        P.DeleteAll();
        R.DeleteAll();
        O.DeleteAll();
        AddParent('PA', Enum::"G1T Kind"::A);
        AddParent('PB', Enum::"G1T Kind"::B);
        AddParent('PC', Enum::"G1T Kind"::C);
        for I := 1 to 6 do begin
            R.Init();
            R.Id := I;
            R.Tag := I;
            R.Amount := I;
            case I of
                1, 3, 5:
                    R.Kind := Enum::"G1T Kind"::A;
                6:
                    R.Kind := Enum::"G1T Kind"::C;
                else
                    R.Kind := Enum::"G1T Kind"::B;
            end;
            R."Parent Code" := SelectStr(I, 'PB,PA,PC,PA,PA,PB');
            R.Insert();
            O.TransferFields(R);
            O.Insert();
        end;
        Commit();
    end;

    local procedure AddParent(C: Code[10]; K: Enum "G1T Kind")
    var
        P: Record "G1T Parent";
    begin
        P.Code := C;
        P.Kind := K;
        P.Insert();
    end;

    local procedure SetIt(var T: Record "G1T Row")
    begin
        T.FilterGroup(1);
        if Kind = 'S' then
            T.SetFilter(Kind, '<>%1&<>%2', Enum::"G1T Kind"::B, Enum::"G1T Kind"::C)
        else
            T.SetFilter("Lookup Kind", '<>%1&<>%2', Enum::"G1T Kind"::B, Enum::"G1T Kind"::C);
        T.FilterGroup(0);
    end;

    local procedure SetItOther(var T: Record "G1T Other")
    begin
        T.FilterGroup(1);
        if Kind = 'S' then
            T.SetFilter(Kind, '<>%1&<>%2', Enum::"G1T Kind"::B, Enum::"G1T Kind"::C)
        else
            T.SetFilter("Lookup Kind", '<>%1&<>%2', Enum::"G1T Kind"::B, Enum::"G1T Kind"::C);
        T.FilterGroup(0);
    end;

    // Every change the call makes to rows is rolled back by the error at the end.
    local procedure Body(Call: Text)
    var
        R: Record "G1T Row";
    begin
        case CopyStr(Call, 1, 2) of
            'C1':
                begin
                    SetIt(S);
                    Misc(Call);
                end;
            'C2':
                TempRef(Call);
            'C3':
                begin
                    SetIt(S);
                    Transfer(Call);
                end;
            'C4':
                Loops(Call);
            'C5':
                CopyOne(Call);
            'C6':
                Views(Call);
            'C7':
                Copies(Call);
            'C8':
                begin
                    SetIt(S);
                    Holder(Call);
                end;
            'C9':
                begin
                    SetIt(S);
                    Load(Call);
                end;
        end;
        Third();
        TakeBack();
        Dump();
        Error('OK');
    end;

    local procedure Third()
    var
        T3: Record "G1T Row";
    begin
        Out.Append(StrSubstNo('|3 %1:%2|s %3', T3.Count(), Ids(T3), Ids(S)));
    end;

    local procedure Dump()
    var
        W: Record "G1T Row";
    begin
        Out.Append('|w ');
        if W.FindSet() then
            repeat
                Out.Append(Format(W.Id));
                if (W.Tag <> W.Id) or (W.Amount <> W.Id) then
                    Out.Append(StrSubstNo('(%1;%2)', W.Tag, W.Amount));
            until W.Next() = 0;
    end;

    local procedure Ids(var X: Record "G1T Row") T: Text
    begin
        if X.FindSet() then
            repeat
                T += Format(X.Id);
            until X.Next() = 0;
    end;

    local procedure IdsOther(var X: Record "G1T Other") T: Text
    begin
        if X.FindSet() then
            repeat
                T += Format(X.Id);
            until X.Next() = 0;
    end;

    local procedure Obs(var X: Record "G1T Row")
    var
        G: Integer;
        F0: Text;
        F1: Text;
    begin
        F0 := X.GetFilters();
        G := X.FilterGroup();
        X.FilterGroup(1);
        F1 := X.GetFilters();
        X.FilterGroup(G);
        Out.Append(StrSubstNo('|f0 %1|f1 %2', F0, F1));
        Out.Append(StrSubstNo('|n %1:', X.Count()));
        Out.Append(Ids(X));
    end;

    local procedure ObsOther(var X: Record "G1T Other")
    var
        G: Integer;
        F0: Text;
        F1: Text;
        T3: Record "G1T Other";
    begin
        F0 := X.GetFilters();
        G := X.FilterGroup();
        X.FilterGroup(1);
        F1 := X.GetFilters();
        X.FilterGroup(G);
        Out.Append(StrSubstNo('|of0 %1|of1 %2', F0, F1));
        Out.Append(StrSubstNo('|on %1:', X.Count()));
        Out.Append(IdsOther(X));
        Out.Append(StrSubstNo('|o3 %1:%2', T3.Count(), IdsOther(T3)));
    end;

    local procedure Ref(var RR: RecordRef)
    var
        G: Integer;
        F0: Text;
        F1: Text;
        T: Text;
    begin
        F0 := RR.GetFilters();
        G := RR.FilterGroup();
        RR.FilterGroup(1);
        F1 := RR.GetFilters();
        RR.FilterGroup(G);
        Out.Append(StrSubstNo('|f0 %1|f1 %2', F0, F1));
        Out.Append(StrSubstNo('|n %1:', RR.Count()));
        if RR.FindSet() then
            repeat
                T += Format(RR.Field(1).Value);
            until RR.Next() = 0;
        Out.Append(T);
    end;

    local procedure Res(V: Variant)
    begin
        Out.Append(StrSubstNo('|r %1', V));
    end;

    local procedure Vals(var X: Record "G1T Row")
    begin
        Out.Append(StrSubstNo('|val %1,%2,%3,%4', X.Id, X.Tag, X.Kind, X.Amount));
    end;

    // ---- 1: Consistent, DeleteLink, CopyLinks
    local procedure Misc(Call: Text)
    var
        R: Record "G1T Row";
        L: Record "G1T Row";
        N: Integer;
    begin
        case Call of
            'C1ConsistentTrue':
                R.Consistent(true);
            'C1ConsistentFalse':
                begin
                    R.Consistent(false);
                    R.Consistent(true);
                end;
            'C1DeleteLink':
                begin
                    R.Get(6);
                    N := R.AddLink('http://a');
                    R.AddLink('http://b');
                    R.DeleteLink(N);
                    Res(R.HasLinks());
                    Vals(R);
                end;
            'C1DeleteLinkNoRow':
                begin
                    N := R.AddLink('http://a');
                    R.DeleteLink(N);
                    Res(R.HasLinks());
                end;
            'C1CopyLinks':
                begin
                    L.Get(1);
                    L.AddLink('http://a');
                    R.Get(6);
                    R.CopyLinks(L);
                    Res(R.HasLinks());
                    Vals(R);
                end;
            'C1CopyLinksFromHolder':
                begin
                    S.Get(1);
                    S.AddLink('http://a');
                    R.Get(6);
                    R.CopyLinks(S);
                    Res(R.HasLinks());
                    Vals(R);
                end;
        end;
        Obs(R);
    end;

    // ---- 2: temporary RecordRef
    local procedure FillRef(var RR: RecordRef)
    var
        All: Record "G1T Row";
        F: FieldRef;
    begin
        RR.Open(Database::"G1T Row", true);
        All.FindSet();
        repeat
            RR.Init();
            F := RR.Field(1);
            F.Value := All.Id;
            F := RR.Field(2);
            F.Value := All.Tag;
            F := RR.Field(3);
            F.Value := All.Kind;
            F := RR.Field(4);
            F.Value := All."Parent Code";
            F := RR.Field(5);
            F.Value := All.Amount;
            RR.Insert();
        until All.Next() = 0;
        if RR.FindFirst() then;
    end;

    local procedure NewRow(var RR: RecordRef; Id: Integer; K: Enum "G1T Kind"; P: Code[10])
    var
        F: FieldRef;
    begin
        RR.Init();
        F := RR.Field(1);
        F.Value := Id;
        F := RR.Field(2);
        F.Value := Id;
        F := RR.Field(3);
        F.Value := K;
        F := RR.Field(4);
        F.Value := P;
        F := RR.Field(5);
        F.Value := Id;
        Res(RR.Insert());
    end;

    local procedure TempRef(Call: Text)
    var
        RR: RecordRef;
        TR: Record "G1T Row" temporary;
        TE: Record "G1T Row" temporary;
        DB: Record "G1T Row";
        All: Record "G1T Row";
        F: FieldRef;
        Rid: RecordId;
        T: Text;
    begin
        All.Get(6);
        Rid := All.RecordId();
        All.Reset();
        if Call = 'C2GetTable' then begin
            All.FindSet();
            repeat
                TR := All;
                TR.Insert();
            until All.Next() = 0;
        end else
            FillRef(RR);
        SetIt(S);
        case Call of
            'C2None':
                ;
            'C2SetRange':
                begin
                    F := RR.Field(1);
                    F.SetRange(2, 5);
                end;
            'C2FindSet':
                begin
                    Res(RR.FindSet());
                    Res(RR.Field(1).Value);
                end;
            'C2Count':
                Res(RR.Count());
            'C2Insert':
                begin
                    NewRow(RR, 7, Enum::"G1T Kind"::A, 'PA');
                    NewRow(RR, 8, Enum::"G1T Kind"::B, 'PB');
                    Res(RR.Field(1).Value);
                end;
            'C2Delete':
                begin
                    Res(RR.Get(Rid));
                    Res(RR.Field(1).Value);
                    Res(RR.Delete());
                end;
            'C2DeleteAll':
                RR.DeleteAll();
            'C2FieldValue':
                begin
                    Res(RR.Field(1).Value);
                    F := RR.Field(2);
                    F.Value := 60;
                    Res(RR.Field(2).Value);
                    Res(RR.Get(Rid));
                    Res(RR.Field(2).Value);
                end;
            'C2SetTableTemp':
                begin
                    Res(RR.FindFirst());
                    RR.SetTable(TE);
                    Vals(TE);
                    Obs(TE);
                end;
            'C2SetTableDb':
                begin
                    Res(RR.FindFirst());
                    RR.SetTable(DB);
                    Vals(DB);
                    Obs(DB);
                end;
            'C2GetTable':
                begin
                    RR.GetTable(TR);
                    Res(RR.IsTemporary());
                end;
        end;
        Ref(RR);
        Third();
        TakeBack();
        if RR.FindSet() then
            repeat
                T += Format(RR.Field(1).Value);
            until RR.Next() = 0;
        Out.Append('|t ' + T);
    end;

    // ---- 3: TransferFields
    local procedure Transfer(Call: Text)
    var
        R: Record "G1T Row";
        O: Record "G1T Row";
        T: Record "G1T Row" temporary;
        P: Record "G1T Other";
    begin
        case Call of
            'C3FromFiltered':
                begin
                    O.SetRange(Id, 2, 4);
                    O.FindLast();
                    R.TransferFields(O);
                    Vals(R);
                    Obs(O);
                end;
            'C3FromHolder':
                begin
                    S.Get(6);
                    R.TransferFields(S);
                    Vals(R);
                end;
            'C3IntoFiltered':
                begin
                    R.SetRange(Id, 2, 4);
                    O.Get(6);
                    R.TransferFields(O);
                    Vals(R);
                end;
            'C3IntoFilteredNoInit':
                begin
                    R.SetRange(Id, 2, 4);
                    O.Get(6);
                    R.TransferFields(O, false);
                    Vals(R);
                end;
            'C3FromOtherSet':
                begin
                    SetItOther(S2);
                    P.SetRange(Id, 2, 6);
                    P.FindLast();
                    R.TransferFields(P);
                    Vals(R);
                    ObsOther(P);
                end;
            'C3FromTempFiltered':
                begin
                    O.Get(6);
                    T := O;
                    T.Insert();
                    T.SetRange(Id, 2, 6);
                    R.TransferFields(T);
                    Vals(R);
                end;
        end;
        Obs(R);
    end;

    // ---- 4: Next
    local procedure Walk(var X: Record "G1T Row"; Step: Integer; Mode: Integer)
    var
        N: Integer;
    begin
        // Mode 1: the set is made after the first row; 2: taken back after the first row; 0: nothing.
        Out.Append('|loop ' + Format(X.Id));
        if Mode = 1 then
            SetIt(S);
        if Mode = 2 then
            TakeBack();
        while (X.Next(Step) <> 0) and (N < 12) do begin
            N += 1;
            Out.Append(Format(X.Id));
        end;
    end;

    local procedure Loops(Call: Text)
    var
        R: Record "G1T Row";
        O: Record "G1T Row";
        T: Record "G1T Row" temporary;
        RR: RecordRef;
        N: Integer;
    begin
        case Call of
            'C4BeforeFindSet':
                begin
                    Res(R.FindSet());
                    Walk(R, 1, 1);
                end;
            'C4BeforeFind':
                begin
                    Res(R.Find('-'));
                    Walk(R, 1, 1);
                end;
            'C4BeforeFindFirst':
                begin
                    Res(R.FindFirst());
                    Walk(R, 1, 1);
                end;
            'C4BeforeFindLast':
                begin
                    Res(R.FindLast());
                    Walk(R, -1, 1);
                end;
            'C4BeforeRef':
                begin
                    RR.Open(Database::"G1T Row");
                    Res(RR.FindSet());
                    Out.Append('|loop ' + Format(RR.Field(1).Value));
                    SetIt(S);
                    while (RR.Next() <> 0) and (N < 12) do begin
                        N += 1;
                        Out.Append(Format(RR.Field(1).Value));
                    end;
                    Ref(RR);
                end;
            'C4BeforeTemp':
                begin
                    O.FindSet();
                    repeat
                        T := O;
                        T.Insert();
                    until O.Next() = 0;
                    Res(T.FindSet());
                    Walk(T, 1, 1);
                    Obs(T);
                end;
            'C4TakeBackFindSet':
                begin
                    SetIt(S);
                    Res(R.FindSet());
                    Walk(R, 1, 2);
                end;
            'C4TakeBackFindFirst':
                begin
                    SetIt(S);
                    Res(R.FindFirst());
                    Walk(R, 1, 2);
                end;
            'C4TakeBackFindLast':
                begin
                    SetIt(S);
                    Res(R.FindLast());
                    Walk(R, -1, 2);
                end;
            'C4TakeBackRef':
                begin
                    SetIt(S);
                    RR.Open(Database::"G1T Row");
                    Res(RR.FindSet());
                    Out.Append('|loop ' + Format(RR.Field(1).Value));
                    TakeBack();
                    while (RR.Next() <> 0) and (N < 12) do begin
                        N += 1;
                        Out.Append(Format(RR.Field(1).Value));
                    end;
                    Ref(RR);
                end;
            'C4AssignGetOutside':
                begin
                    SetIt(S);
                    O.Get(3);
                    R := O;
                    Walk(R, 1, 0);
                end;
            'C4AssignFindSet':
                begin
                    SetIt(S);
                    O.FindSet();
                    R := O;
                    Walk(R, 1, 0);
                end;
            'C4AssignPositionedBefore':
                begin
                    O.FindSet();
                    SetIt(S);
                    R := O;
                    Walk(R, 1, 0);
                end;
            'C4AssignFromHolder':
                begin
                    SetIt(S);
                    S.Get(3);
                    R := S;
                    Walk(R, 1, 0);
                end;
            'C4AssignAfterOwnFind':
                begin
                    Res(R.FindSet());
                    SetIt(S);
                    O.Get(3);
                    R := O;
                    Walk(R, 1, 0);
                end;
            'C4KeyOnlyNext':
                begin
                    SetIt(S);
                    R.Id := 3;
                    Walk(R, 1, 0);
                end;
        end;
        Obs(R);
    end;

    // ---- 5: CopyFilter into group 1
    local procedure CopyOne(Call: Text)
    var
        R: Record "G1T Row";
        O: Record "G1T Row";
        P: Record "G1T Other";
    begin
        O.SetRange(Id, 2, 5);
        if Kind = 'S' then
            O.SetRange(Kind, Enum::"G1T Kind"::A, Enum::"G1T Kind"::B)
        else
            O.SetRange("Lookup Kind", Enum::"G1T Kind"::A, Enum::"G1T Kind"::B);
        case Call of
            'C5SameTable':
                begin
                    SetIt(S);
                    R.FilterGroup(1);
                    O.CopyFilter(Id, R.Tag);
                    R.FilterGroup(0);
                end;
            'C5NoSetSame':
                begin
                    R.FilterGroup(1);
                    O.CopyFilter(Id, R.Tag);
                    R.FilterGroup(0);
                end;
            'C5OtherWithSet':
                begin
                    SetIt(S);
                    SetItOther(S2);
                    P.FilterGroup(1);
                    O.CopyFilter(Id, P.Tag);
                    P.FilterGroup(0);
                    ObsOther(P);
                end;
            'C5OtherNoSet':
                begin
                    SetIt(S);
                    P.FilterGroup(1);
                    O.CopyFilter(Id, P.Tag);
                    P.FilterGroup(0);
                    ObsOther(P);
                end;
            'C5SetField':
                begin
                    SetIt(S);
                    R.FilterGroup(1);
                    if Kind = 'S' then
                        O.CopyFilter(Kind, R.Kind)
                    else
                        O.CopyFilter("Lookup Kind", R."Lookup Kind");
                    R.FilterGroup(0);
                end;
            'C5SetFieldFromUnfiltered':
                begin
                    SetIt(S);
                    O.Reset();
                    R.FilterGroup(1);
                    if Kind = 'S' then
                        O.CopyFilter(Kind, R.Kind)
                    else
                        O.CopyFilter("Lookup Kind", R."Lookup Kind");
                    R.FilterGroup(0);
                end;
            'C5HolderTarget':
                begin
                    SetIt(S);
                    S.FilterGroup(1);
                    O.CopyFilter(Id, S.Tag);
                    S.FilterGroup(0);
                end;
        end;
        Obs(R);
    end;

    // ---- 6: SetView / SetRecFilter in group 1
    local procedure Views(Call: Text)
    var
        R: Record "G1T Row";
        H: Record "G1T Row";
        RR: RecordRef;
    begin
        case Call of
            'C6HolderSetView':
                begin
                    SetIt(S);
                    S.FilterGroup(1);
                    S.SetView('where(Tag=filter(2..5))');
                    S.FilterGroup(0);
                end;
            'C6HolderSetViewEmpty':
                begin
                    SetIt(S);
                    S.FilterGroup(1);
                    S.SetView('');
                    S.FilterGroup(0);
                end;
            'C6HolderSetViewSetField':
                begin
                    SetIt(S);
                    S.FilterGroup(1);
                    if Kind = 'S' then
                        S.SetView('where(Kind=filter(A|B))')
                    else
                        S.SetView('where(Lookup Kind=filter(A|B))');
                    S.FilterGroup(0);
                end;
            'C6HolderSetRecFilter':
                begin
                    SetIt(S);
                    S.Get(2);
                    S.FilterGroup(1);
                    S.SetRecFilter();
                    S.FilterGroup(0);
                end;
            'C6NoSetSetView':
                begin
                    H.FilterGroup(1);
                    H.SetView('where(Tag=filter(2..5))');
                    H.FilterGroup(0);
                    Obs(H);
                end;
            'C6NoSetSetViewEmpty':
                begin
                    H.FilterGroup(1);
                    H.SetView('');
                    H.FilterGroup(0);
                    Obs(H);
                end;
            'C6NoSetSetRecFilter':
                begin
                    H.Get(2);
                    H.FilterGroup(1);
                    H.SetRecFilter();
                    H.FilterGroup(0);
                    Obs(H);
                end;
            'C6NoSetRefSetView':
                begin
                    RR.Open(Database::"G1T Row");
                    RR.FilterGroup(1);
                    RR.SetView('where(Tag=filter(2..5))');
                    RR.FilterGroup(0);
                    Ref(RR);
                end;
            'C6NoSetViewThenTakeBack':
                begin
                    H.FilterGroup(1);
                    H.SetView('where(Tag=filter(2..5))');
                    H.FilterGroup(0);
                    TakeBack();
                    Obs(H);
                end;
        end;
        Obs(R);
    end;

    // ---- 7: Copy / CopyFilters from a source with its own group 1 filters
    local procedure Copies(Call: Text)
    var
        R: Record "G1T Row";
        H: Record "G1T Row";
        O: Record "G1T Row";
        TS: Record "G1T Row" temporary;
        TT: Record "G1T Row" temporary;
    begin
        case Call of
            'C7CopyHolder':
                begin
                    SetIt(S);
                    R.Copy(S);
                end;
            'C7CopyFiltersHolder':
                begin
                    SetIt(S);
                    R.CopyFilters(S);
                end;
            'C7CopyHolderTakeBack':
                begin
                    SetIt(S);
                    R.Copy(S);
                    TakeBack();
                end;
            'C7CopyFiltersHolderTakeBack':
                begin
                    SetIt(S);
                    R.CopyFilters(S);
                    TakeBack();
                end;
            'C7CopySecond':
                begin
                    SetIt(S);
                    H.FilterGroup(1);
                    H.SetRange(Tag, 2, 4);
                    H.FilterGroup(0);
                    R.Copy(H);
                    Obs(H);
                end;
            'C7CopyFiltersSecond':
                begin
                    SetIt(S);
                    H.FilterGroup(1);
                    H.SetRange(Tag, 2, 4);
                    H.FilterGroup(0);
                    R.CopyFilters(H);
                    Obs(H);
                end;
            'C7CopyTempSource', 'C7CopyFiltersTempSource', 'C7CopyTempTemp', 'C7CopyFiltersTempTemp':
                begin
                    O.FindSet();
                    repeat
                        TS := O;
                        TS.Insert();
                        TT := O;
                        TT.Insert();
                    until O.Next() = 0;
                    SetIt(S);
                    TS.FilterGroup(1);
                    TS.SetRange(Tag, 2, 4);
                    TS.FilterGroup(0);
                    case Call of
                        'C7CopyTempSource':
                            R.Copy(TS);
                        'C7CopyFiltersTempSource':
                            R.CopyFilters(TS);
                        'C7CopyTempTemp':
                            begin
                                TT.Copy(TS);
                                Obs(TT);
                            end;
                        'C7CopyFiltersTempTemp':
                            begin
                                TT.CopyFilters(TS);
                                Obs(TT);
                            end;
                    end;
                    Obs(TS);
                end;
            'C7NoSetTempSource':
                begin
                    O.FindSet();
                    repeat
                        TS := O;
                        TS.Insert();
                    until O.Next() = 0;
                    TS.FilterGroup(1);
                    TS.SetRange(Tag, 2, 4);
                    TS.FilterGroup(0);
                    Obs(TS);
                end;
        end;
        Obs(R);
    end;

    // ---- 8: the holder by value
    local procedure Holder(Call: Text)
    var
        R: Record "G1T Row";
    begin
        ByValue(Call, S);
        Out.Append('|after');
        Obs(R);
        Out.Append('|caller');
        Obs(S);
    end;

    local procedure ByValue(Call: Text; X: Record "G1T Row")
    var
        Y: Record "G1T Row";
        RR: RecordRef;
        F: FieldRef;
    begin
        case Call of
            'C8Callee':
                Obs(X);
            'C8CalleeGroup0':
                begin
                    X.SetRange(Tag, 2, 4);
                    Obs(X);
                end;
            'C8CalleeGroup1Add':
                begin
                    X.FilterGroup(1);
                    X.SetRange(Tag, 2, 4);
                    X.FilterGroup(0);
                    Obs(X);
                    Third();
                end;
            'C8CalleeTakeBack':
                begin
                    X.FilterGroup(1);
                    X.SetRange(Kind);
                    X.SetRange("Lookup Kind");
                    X.FilterGroup(0);
                    Obs(X);
                    Third();
                end;
            'C8CalleeReset':
                begin
                    X.Reset();
                    Obs(X);
                end;
            'C8CalleeHolderTakesBack':
                begin
                    TakeBack();
                    Obs(X);
                end;
            'C8GetTable':
                begin
                    RR.GetTable(X);
                    Ref(RR);
                end;
            'C8SetTable':
                begin
                    RR.GetTable(X);
                    RR.SetTable(Y);
                    Obs(Y);
                end;
            'C8GetTableTakeBack':
                begin
                    RR.GetTable(X);
                    TakeBack();
                    Ref(RR);
                end;
            'C8SetTableTakeBack':
                begin
                    RR.GetTable(X);
                    RR.SetTable(Y);
                    TakeBack();
                    Obs(Y);
                end;
            'C8RefGroup1Add':
                begin
                    RR.GetTable(X);
                    RR.FilterGroup(1);
                    F := RR.Field(2);
                    F.SetRange(2, 4);
                    RR.FilterGroup(0);
                    Ref(RR);
                    Third();
                end;
            'C8SetTableIntoCopy':
                begin
                    RR.Open(Database::"G1T Row");
                    Res(RR.FindFirst());
                    RR.SetTable(X);
                    Vals(X);
                    Obs(X);
                end;
        end;
    end;

    // ---- 9: RecordId, LoadFields, SetLoadFields
    local procedure Load(Call: Text)
    var
        R: Record "G1T Row";
        O: Record "G1T Row";
        RR: RecordRef;
        TR: RecordRef;
        Rid: RecordId;
    begin
        case Call of
            'C9RefRecordId':
                begin
                    RR.Open(Database::"G1T Row");
                    Res(RR.FindFirst());
                    Res(RR.RecordId());
                end;
            'C9TempRefRecordId':
                begin
                    O.Get(6);
                    TR.GetTable(O);
                    RR.Open(Database::"G1T Row", true);
                    RR.Field(1).Value := 6;
                    RR.Insert();
                    Res(RR.FindFirst());
                    Res(RR.RecordId());
                end;
            'C9LoadFields':
                begin
                    Res(R.Get(6));
                    Res(R.LoadFields(Amount));
                    Res(R.AreFieldsLoaded(Amount));
                    Vals(R);
                end;
            'C9SetLoadFields':
                begin
                    R.SetLoadFields(Tag);
                    Res(R.Get(6));
                    Res(R.AreFieldsLoaded(Tag));
                    Vals(R);
                end;
            'C9SetLoadFieldsAfterGet':
                begin
                    Res(R.Get(6));
                    Res(R.SetLoadFields(Tag));
                    Res(R.Get(6));
                    Vals(R);
                end;
            'C9JitLoad':
                begin
                    R.SetLoadFields(Tag);
                    Res(R.Get(6));
                    Res(R.Amount);
                    Res(R.AreFieldsLoaded(Amount));
                    Vals(R);
                end;
            'C9RefLoadFields':
                begin
                    O.Get(6);
                    Rid := O.RecordId();
                    RR.Open(Database::"G1T Row");
                    RR.SetLoadFields(2);
                    Res(RR.Get(Rid));
                    Res(RR.LoadFields(5));
                    Res(RR.Field(5).Value);
                end;
        end;
    end;
}
