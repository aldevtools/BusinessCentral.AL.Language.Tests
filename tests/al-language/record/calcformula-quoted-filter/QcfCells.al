// The three row sets the cells were measured on. Amount is one bit for each row, so a sum names the rows that matched.
codeunit 97933 "QCF Cells"
{
    procedure SeedEight()
    begin
        Start();
        Add(1, '', '', 0, 0, 0, 0D, false, '{00000000-0000-0000-0000-000000000000}');
        Add(2, 'A', 'A', 1, 1, 1, 20260201D, true, '{00000000-0000-0000-0000-000000000001}');
        Add(3, 'B', 'B', 2, 2, 2, 20260102D, false, '{00000000-0000-0000-0000-000000000002}');
        Add(4, '10', ' ', 3, 1.5, 0, 0D, true, '{00000000-0000-0000-0000-000000000000}');
        Add(5, 'A1', 'A ', 0, 15, 1, 20260201D, false, '{00000000-0000-0000-0000-000000000001}');
        Add(6, 'ZZ', ' A', 1, 1000.5, 2, 20260102D, true, '{00000000-0000-0000-0000-000000000002}');
        Add(7, 'AB', 'AB', 2, 0, 0, 0D, false, '{00000000-0000-0000-0000-000000000000}');
        Add(8, 'C', 'a', 3, 1, 1, 20260301D, true, '{00000000-0000-0000-0000-000000000001}');
    end;

    procedure SeedFour()
    begin
        Start();
        Add(1, '', '', 0, 0, 0, 0D, false, '{00000000-0000-0000-0000-000000000000}');
        Add(2, 'A', 'A', 1, 1, 1, 20260201D, true, '{00000000-0000-0000-0000-000000000001}');
        Add(3, 'B', 'B', 2, 2, 2, 20260102D, false, '{00000000-0000-0000-0000-000000000002}');
        Add(4, 'C', ' A', 3, 1.5, 0, 0D, true, '{00000000-0000-0000-0000-000000000000}');
    end;

    procedure SeedThree()
    begin
        Start();
        Add(1, '', '', 0, 0, 0, 0D, false, '{00000000-0000-0000-0000-000000000000}');
        Add(2, '', '', 0, 1.5, 0, 20260201D, true, '{00000000-0000-0000-0000-000000000000}');
        Add(3, '', '', 0, 15, 0, 20260102D, false, '{00000000-0000-0000-0000-000000000000}');
    end;

    procedure Start()
    var
        R: Record "QCF Cell";
    begin
        GlobalLanguage(1033);
        R.DeleteAll();
    end;

    local procedure Add(Id: Integer; C: Code[10]; T: Text[10]; W: Integer; D: Decimal; O: Integer; DT: Date; B: Boolean; G: Text)
    var
        R: Record "QCF Cell";
    begin
        R.Id := Id;
        R.C := C;
        R.T := T;
        R.W := W;
        R.D := D;
        R.OB := O;
        R.ONB := O;
        R.OE := O;
        R.EB := Enum::"QCF Blank Member".FromInteger(O);
        R.EN := Enum::"QCF Full Member".FromInteger(O);
        R.DT := DT;
        R.B := B;
        R.G := G;
        R.Amount := Power(2, Id - 1);
        R.Insert();
    end;
}
