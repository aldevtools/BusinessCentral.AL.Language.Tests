// Fixtures of ListRowMoves.al and ListRowGone.al: the page trigger log, one SingleInstance codeunit per test codeunit (87001..87006).
// The six bodies are the same. No page may follow them in this file: the fixture-owner check reads it as their body.
codeunit 87000 "LT MV Trace"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Nums: List of [Integer];
        Xs: List of [Integer];

    procedure Add(Kind: Text; Num: Integer; X: Integer)
    begin
        Kinds.Add(Kind);
        Nums.Add(Num);
        Xs.Add(X);
    end;

    local procedure Show(V: Integer): Text
    begin
        exit(Format(V / 10, 0, 9));
    end;

    local procedure Step(J: Integer; D: Integer; XD: Integer): Boolean
    begin
        if J >= Kinds.Count() then
            exit(false);
        if Kinds.Get(J + 1) <> Kinds.Get(J) then
            exit(false);
        exit((Nums.Get(J + 1) - Nums.Get(J) = D) and (Xs.Get(J + 1) - Xs.Get(J) = XD));
    end;

    procedure Take() Result: Text
    var
        I: Integer;
        J: Integer;
        D: Integer;
        XD: Integer;
    begin
        I := 1;
        while I <= Kinds.Count() do begin
            J := I;
            if I < Kinds.Count() then begin
                D := Nums.Get(I + 1) - Nums.Get(I);
                XD := Xs.Get(I + 1) - Xs.Get(I);
                if ((D = 10) or (D = -10)) and ((XD = D) or (XD = 0)) then
                    while Step(J, D, XD) do
                        J += 1;
            end;
            if Result <> '' then
                Result += ';';
            Result += Kinds.Get(I) + Show(Nums.Get(I));
            if J > I then
                Result += '..' + Show(Nums.Get(J));
            Result += 'x' + Show(Xs.Get(I));
            if (J > I) and (Xs.Get(J) <> Xs.Get(I)) then
                Result += '..' + Show(Xs.Get(J));
            I := J + 1;
        end;
        Clear(Kinds);
        Clear(Nums);
        Clear(Xs);
    end;
}

codeunit 87008 "LT MV Trace LN"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Nums: List of [Integer];
        Xs: List of [Integer];

    procedure Add(Kind: Text; Num: Integer; X: Integer)
    begin
        Kinds.Add(Kind);
        Nums.Add(Num);
        Xs.Add(X);
    end;

    local procedure Show(V: Integer): Text
    begin
        exit(Format(V / 10, 0, 9));
    end;

    local procedure Step(J: Integer; D: Integer; XD: Integer): Boolean
    begin
        if J >= Kinds.Count() then
            exit(false);
        if Kinds.Get(J + 1) <> Kinds.Get(J) then
            exit(false);
        exit((Nums.Get(J + 1) - Nums.Get(J) = D) and (Xs.Get(J + 1) - Xs.Get(J) = XD));
    end;

    procedure Take() Result: Text
    var
        I: Integer;
        J: Integer;
        D: Integer;
        XD: Integer;
    begin
        I := 1;
        while I <= Kinds.Count() do begin
            J := I;
            if I < Kinds.Count() then begin
                D := Nums.Get(I + 1) - Nums.Get(I);
                XD := Xs.Get(I + 1) - Xs.Get(I);
                if ((D = 10) or (D = -10)) and ((XD = D) or (XD = 0)) then
                    while Step(J, D, XD) do
                        J += 1;
            end;
            if Result <> '' then
                Result += ';';
            Result += Kinds.Get(I) + Show(Nums.Get(I));
            if J > I then
                Result += '..' + Show(Nums.Get(J));
            Result += 'x' + Show(Xs.Get(I));
            if (J > I) and (Xs.Get(J) <> Xs.Get(I)) then
                Result += '..' + Show(Xs.Get(J));
            I := J + 1;
        end;
        Clear(Kinds);
        Clear(Nums);
        Clear(Xs);
    end;
}

codeunit 87009 "LT MV Trace P"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Nums: List of [Integer];
        Xs: List of [Integer];

    procedure Add(Kind: Text; Num: Integer; X: Integer)
    begin
        Kinds.Add(Kind);
        Nums.Add(Num);
        Xs.Add(X);
    end;

    local procedure Show(V: Integer): Text
    begin
        exit(Format(V / 10, 0, 9));
    end;

    local procedure Step(J: Integer; D: Integer; XD: Integer): Boolean
    begin
        if J >= Kinds.Count() then
            exit(false);
        if Kinds.Get(J + 1) <> Kinds.Get(J) then
            exit(false);
        exit((Nums.Get(J + 1) - Nums.Get(J) = D) and (Xs.Get(J + 1) - Xs.Get(J) = XD));
    end;

    procedure Take() Result: Text
    var
        I: Integer;
        J: Integer;
        D: Integer;
        XD: Integer;
    begin
        I := 1;
        while I <= Kinds.Count() do begin
            J := I;
            if I < Kinds.Count() then begin
                D := Nums.Get(I + 1) - Nums.Get(I);
                XD := Xs.Get(I + 1) - Xs.Get(I);
                if ((D = 10) or (D = -10)) and ((XD = D) or (XD = 0)) then
                    while Step(J, D, XD) do
                        J += 1;
            end;
            if Result <> '' then
                Result += ';';
            Result += Kinds.Get(I) + Show(Nums.Get(I));
            if J > I then
                Result += '..' + Show(Nums.Get(J));
            Result += 'x' + Show(Xs.Get(I));
            if (J > I) and (Xs.Get(J) <> Xs.Get(I)) then
                Result += '..' + Show(Xs.Get(J));
            I := J + 1;
        end;
        Clear(Kinds);
        Clear(Nums);
        Clear(Xs);
    end;
}

codeunit 87007 "LT MV Trace PN"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Nums: List of [Integer];
        Xs: List of [Integer];

    procedure Add(Kind: Text; Num: Integer; X: Integer)
    begin
        Kinds.Add(Kind);
        Nums.Add(Num);
        Xs.Add(X);
    end;

    local procedure Show(V: Integer): Text
    begin
        exit(Format(V / 10, 0, 9));
    end;

    local procedure Step(J: Integer; D: Integer; XD: Integer): Boolean
    begin
        if J >= Kinds.Count() then
            exit(false);
        if Kinds.Get(J + 1) <> Kinds.Get(J) then
            exit(false);
        exit((Nums.Get(J + 1) - Nums.Get(J) = D) and (Xs.Get(J + 1) - Xs.Get(J) = XD));
    end;

    procedure Take() Result: Text
    var
        I: Integer;
        J: Integer;
        D: Integer;
        XD: Integer;
    begin
        I := 1;
        while I <= Kinds.Count() do begin
            J := I;
            if I < Kinds.Count() then begin
                D := Nums.Get(I + 1) - Nums.Get(I);
                XD := Xs.Get(I + 1) - Xs.Get(I);
                if ((D = 10) or (D = -10)) and ((XD = D) or (XD = 0)) then
                    while Step(J, D, XD) do
                        J += 1;
            end;
            if Result <> '' then
                Result += ';';
            Result += Kinds.Get(I) + Show(Nums.Get(I));
            if J > I then
                Result += '..' + Show(Nums.Get(J));
            Result += 'x' + Show(Xs.Get(I));
            if (J > I) and (Xs.Get(J) <> Xs.Get(I)) then
                Result += '..' + Show(Xs.Get(J));
            I := J + 1;
        end;
        Clear(Kinds);
        Clear(Nums);
        Clear(Xs);
    end;
}

codeunit 87010 "LT MV Trace GL"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Nums: List of [Integer];
        Xs: List of [Integer];

    procedure Add(Kind: Text; Num: Integer; X: Integer)
    begin
        Kinds.Add(Kind);
        Nums.Add(Num);
        Xs.Add(X);
    end;

    local procedure Show(V: Integer): Text
    begin
        exit(Format(V / 10, 0, 9));
    end;

    local procedure Step(J: Integer; D: Integer; XD: Integer): Boolean
    begin
        if J >= Kinds.Count() then
            exit(false);
        if Kinds.Get(J + 1) <> Kinds.Get(J) then
            exit(false);
        exit((Nums.Get(J + 1) - Nums.Get(J) = D) and (Xs.Get(J + 1) - Xs.Get(J) = XD));
    end;

    procedure Take() Result: Text
    var
        I: Integer;
        J: Integer;
        D: Integer;
        XD: Integer;
    begin
        I := 1;
        while I <= Kinds.Count() do begin
            J := I;
            if I < Kinds.Count() then begin
                D := Nums.Get(I + 1) - Nums.Get(I);
                XD := Xs.Get(I + 1) - Xs.Get(I);
                if ((D = 10) or (D = -10)) and ((XD = D) or (XD = 0)) then
                    while Step(J, D, XD) do
                        J += 1;
            end;
            if Result <> '' then
                Result += ';';
            Result += Kinds.Get(I) + Show(Nums.Get(I));
            if J > I then
                Result += '..' + Show(Nums.Get(J));
            Result += 'x' + Show(Xs.Get(I));
            if (J > I) and (Xs.Get(J) <> Xs.Get(I)) then
                Result += '..' + Show(Xs.Get(J));
            I := J + 1;
        end;
        Clear(Kinds);
        Clear(Nums);
        Clear(Xs);
    end;
}

codeunit 87011 "LT MV Trace GP"
{
    SingleInstance = true;

    var
        Kinds: List of [Text];
        Nums: List of [Integer];
        Xs: List of [Integer];

    procedure Add(Kind: Text; Num: Integer; X: Integer)
    begin
        Kinds.Add(Kind);
        Nums.Add(Num);
        Xs.Add(X);
    end;

    local procedure Show(V: Integer): Text
    begin
        exit(Format(V / 10, 0, 9));
    end;

    local procedure Step(J: Integer; D: Integer; XD: Integer): Boolean
    begin
        if J >= Kinds.Count() then
            exit(false);
        if Kinds.Get(J + 1) <> Kinds.Get(J) then
            exit(false);
        exit((Nums.Get(J + 1) - Nums.Get(J) = D) and (Xs.Get(J + 1) - Xs.Get(J) = XD));
    end;

    procedure Take() Result: Text
    var
        I: Integer;
        J: Integer;
        D: Integer;
        XD: Integer;
    begin
        I := 1;
        while I <= Kinds.Count() do begin
            J := I;
            if I < Kinds.Count() then begin
                D := Nums.Get(I + 1) - Nums.Get(I);
                XD := Xs.Get(I + 1) - Xs.Get(I);
                if ((D = 10) or (D = -10)) and ((XD = D) or (XD = 0)) then
                    while Step(J, D, XD) do
                        J += 1;
            end;
            if Result <> '' then
                Result += ';';
            Result += Kinds.Get(I) + Show(Nums.Get(I));
            if J > I then
                Result += '..' + Show(Nums.Get(J));
            Result += 'x' + Show(Xs.Get(I));
            if (J > I) and (Xs.Get(J) <> Xs.Get(I)) then
                Result += '..' + Show(Xs.Get(J));
            I := J + 1;
        end;
        Clear(Kinds);
        Clear(Nums);
        Clear(Xs);
    end;
}
