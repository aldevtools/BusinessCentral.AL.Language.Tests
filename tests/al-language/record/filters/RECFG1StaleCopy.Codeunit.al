// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// local object: each cell has its own table, because a filter in group 1 can stay on a table for the session
// Probe: al-runner issue 10646 (runner pull request 11262).
// Area: what a variable copied from a filter in group 1 reads after another variable removes that filter.
//   a: the setter removes it. b: a second variable changes the filter first and removes it. c: a second variable
//   changes it and the setter removes it. The copy is made by Copy, :=, CopyFilters or GetTable/SetTable.
//   Read back: the copy (C), the setter (A), the second variable (B) and a fresh variable (D).
//   "Held" cells: the setter is a variable of a single instance codeunit.
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI)

table 63127 "REC FG1 ST a COPY"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63128 "REC FG1 ST a ASSIGN"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63129 "REC FG1 ST a CF"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63130 "REC FG1 ST a RR"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63131 "REC FG1 ST b COPY"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63132 "REC FG1 ST b ASSIGN"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63133 "REC FG1 ST b CF"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63134 "REC FG1 ST b RR"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63135 "REC FG1 ST c COPY"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63136 "REC FG1 ST c ASSIGN"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63137 "REC FG1 ST c CF"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63138 "REC FG1 ST c RR"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63139 "REC FG1 ST a COPY pre"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63140 "REC FG1 ST b COPY pre"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63141 "REC FG1 ST held a COPY"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63142 "REC FG1 ST held a ASSIGN"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63143 "REC FG1 ST held a CF"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63144 "REC FG1 ST held a RR"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63145 "REC FG1 ST held b COPY"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63146 "REC FG1 ST held b ASSIGN"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63147 "REC FG1 ST held b CF"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63148 "REC FG1 ST held b RR"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63149 "REC FG1 ST held c COPY"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63150 "REC FG1 ST held c ASSIGN"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63151 "REC FG1 ST held c CF"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 63152 "REC FG1 ST held c RR"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63283 "REC FG1 Stale Holder"
{
    SingleInstance = true;

    var
        A0: Record "REC FG1 ST held a COPY";
        A1: Record "REC FG1 ST held a ASSIGN";
        A2: Record "REC FG1 ST held a CF";
        A3: Record "REC FG1 ST held a RR";
        A4: Record "REC FG1 ST held b COPY";
        A5: Record "REC FG1 ST held b ASSIGN";
        A6: Record "REC FG1 ST held b CF";
        A7: Record "REC FG1 ST held b RR";
        A8: Record "REC FG1 ST held c COPY";
        A9: Record "REC FG1 ST held c ASSIGN";
        A10: Record "REC FG1 ST held c CF";
        A11: Record "REC FG1 ST held c RR";

    procedure Set0()
    var
        Sd: Record "REC FG1 ST held a COPY";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A0.FilterGroup(1); A0.SetRange(Flag, false); A0.FilterGroup(0);
    end;

    procedure Run0(): Text
    var
        B, C, D : Record "REC FG1 ST held a COPY";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        C.Copy(A0);
        A0.FilterGroup(1); A0.SetRange(Flag); A0.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A0.Count()) + ' g0={' + A0.GetFilters() + '}'; A0.FilterGroup(1); O += ' g1={' + A0.GetFilters() + '} c1=' + Format(A0.Count()) + ' '; A0.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set1()
    var
        Sd: Record "REC FG1 ST held a ASSIGN";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A1.FilterGroup(1); A1.SetRange(Flag, false); A1.FilterGroup(0);
    end;

    procedure Run1(): Text
    var
        B, C, D : Record "REC FG1 ST held a ASSIGN";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        C := A1;
        A1.FilterGroup(1); A1.SetRange(Flag); A1.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A1.Count()) + ' g0={' + A1.GetFilters() + '}'; A1.FilterGroup(1); O += ' g1={' + A1.GetFilters() + '} c1=' + Format(A1.Count()) + ' '; A1.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set2()
    var
        Sd: Record "REC FG1 ST held a CF";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A2.FilterGroup(1); A2.SetRange(Flag, false); A2.FilterGroup(0);
    end;

    procedure Run2(): Text
    var
        B, C, D : Record "REC FG1 ST held a CF";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        C.CopyFilters(A2);
        A2.FilterGroup(1); A2.SetRange(Flag); A2.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A2.Count()) + ' g0={' + A2.GetFilters() + '}'; A2.FilterGroup(1); O += ' g1={' + A2.GetFilters() + '} c1=' + Format(A2.Count()) + ' '; A2.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set3()
    var
        Sd: Record "REC FG1 ST held a RR";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A3.FilterGroup(1); A3.SetRange(Flag, false); A3.FilterGroup(0);
    end;

    procedure Run3(): Text
    var
        B, C, D : Record "REC FG1 ST held a RR";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        R.GetTable(A3); R.SetTable(C);
        A3.FilterGroup(1); A3.SetRange(Flag); A3.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A3.Count()) + ' g0={' + A3.GetFilters() + '}'; A3.FilterGroup(1); O += ' g1={' + A3.GetFilters() + '} c1=' + Format(A3.Count()) + ' '; A3.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set4()
    var
        Sd: Record "REC FG1 ST held b COPY";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A4.FilterGroup(1); A4.SetRange(Flag, false); A4.FilterGroup(0);
    end;

    procedure Run4(): Text
    var
        B, C, D : Record "REC FG1 ST held b COPY";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C.Copy(B);
        B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A4.Count()) + ' g0={' + A4.GetFilters() + '}'; A4.FilterGroup(1); O += ' g1={' + A4.GetFilters() + '} c1=' + Format(A4.Count()) + ' '; A4.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set5()
    var
        Sd: Record "REC FG1 ST held b ASSIGN";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A5.FilterGroup(1); A5.SetRange(Flag, false); A5.FilterGroup(0);
    end;

    procedure Run5(): Text
    var
        B, C, D : Record "REC FG1 ST held b ASSIGN";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C := B;
        B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A5.Count()) + ' g0={' + A5.GetFilters() + '}'; A5.FilterGroup(1); O += ' g1={' + A5.GetFilters() + '} c1=' + Format(A5.Count()) + ' '; A5.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set6()
    var
        Sd: Record "REC FG1 ST held b CF";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A6.FilterGroup(1); A6.SetRange(Flag, false); A6.FilterGroup(0);
    end;

    procedure Run6(): Text
    var
        B, C, D : Record "REC FG1 ST held b CF";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C.CopyFilters(B);
        B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A6.Count()) + ' g0={' + A6.GetFilters() + '}'; A6.FilterGroup(1); O += ' g1={' + A6.GetFilters() + '} c1=' + Format(A6.Count()) + ' '; A6.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set7()
    var
        Sd: Record "REC FG1 ST held b RR";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A7.FilterGroup(1); A7.SetRange(Flag, false); A7.FilterGroup(0);
    end;

    procedure Run7(): Text
    var
        B, C, D : Record "REC FG1 ST held b RR";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        R.GetTable(B); R.SetTable(C);
        B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A7.Count()) + ' g0={' + A7.GetFilters() + '}'; A7.FilterGroup(1); O += ' g1={' + A7.GetFilters() + '} c1=' + Format(A7.Count()) + ' '; A7.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set8()
    var
        Sd: Record "REC FG1 ST held c COPY";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A8.FilterGroup(1); A8.SetRange(Flag, false); A8.FilterGroup(0);
    end;

    procedure Run8(): Text
    var
        B, C, D : Record "REC FG1 ST held c COPY";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C.Copy(B);
        A8.FilterGroup(1); A8.SetRange(Flag); A8.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A8.Count()) + ' g0={' + A8.GetFilters() + '}'; A8.FilterGroup(1); O += ' g1={' + A8.GetFilters() + '} c1=' + Format(A8.Count()) + ' '; A8.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set9()
    var
        Sd: Record "REC FG1 ST held c ASSIGN";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A9.FilterGroup(1); A9.SetRange(Flag, false); A9.FilterGroup(0);
    end;

    procedure Run9(): Text
    var
        B, C, D : Record "REC FG1 ST held c ASSIGN";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C := B;
        A9.FilterGroup(1); A9.SetRange(Flag); A9.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A9.Count()) + ' g0={' + A9.GetFilters() + '}'; A9.FilterGroup(1); O += ' g1={' + A9.GetFilters() + '} c1=' + Format(A9.Count()) + ' '; A9.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set10()
    var
        Sd: Record "REC FG1 ST held c CF";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A10.FilterGroup(1); A10.SetRange(Flag, false); A10.FilterGroup(0);
    end;

    procedure Run10(): Text
    var
        B, C, D : Record "REC FG1 ST held c CF";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C.CopyFilters(B);
        A10.FilterGroup(1); A10.SetRange(Flag); A10.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A10.Count()) + ' g0={' + A10.GetFilters() + '}'; A10.FilterGroup(1); O += ' g1={' + A10.GetFilters() + '} c1=' + Format(A10.Count()) + ' '; A10.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;

    procedure Set11()
    var
        Sd: Record "REC FG1 ST held c RR";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A11.FilterGroup(1); A11.SetRange(Flag, false); A11.FilterGroup(0);
    end;

    procedure Run11(): Text
    var
        B, C, D : Record "REC FG1 ST held c RR";
        R: RecordRef;
        O: Text;
    begin
        O := 'start D=' + Format(D.Count()) + ' ';
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        R.GetTable(B); R.SetTable(C);
        A11.FilterGroup(1); A11.SetRange(Flag); A11.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A11.Count()) + ' g0={' + A11.GetFilters() + '}'; A11.FilterGroup(1); O += ' g1={' + A11.GetFilters() + '} c1=' + Format(A11.Count()) + ' '; A11.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        exit(O);
    end;
}

codeunit 63284 "REC FG1 Stale Copy"
{
    Subtype = Test;

    [Test]
    procedure Group1_Stale_a_Copy()
    var
        A, B, C, D, Sd : Record "REC FG1 ST a COPY";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        C.Copy(A);
        A.FilterGroup(1); A.SetRange(Flag); A.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_a_COPY', O);
        Observer.Expect('STALE_S_a_COPY', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_a_Assign()
    var
        A, B, C, D, Sd : Record "REC FG1 ST a ASSIGN";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        C := A;
        A.FilterGroup(1); A.SetRange(Flag); A.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_a_ASSIGN', O);
        Observer.Expect('STALE_S_a_ASSIGN', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_a_CopyFilters()
    var
        A, B, C, D, Sd : Record "REC FG1 ST a CF";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        C.CopyFilters(A);
        A.FilterGroup(1); A.SetRange(Flag); A.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_a_CF', O);
        Observer.Expect('STALE_S_a_CF', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_a_SetTable()
    var
        A, B, C, D, Sd : Record "REC FG1 ST a RR";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        R.GetTable(A); R.SetTable(C);
        A.FilterGroup(1); A.SetRange(Flag); A.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_a_RR', O);
        Observer.Expect('STALE_S_a_RR', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_b_Copy()
    var
        A, B, C, D, Sd : Record "REC FG1 ST b COPY";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C.Copy(B);
        B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_b_COPY', O);
        Observer.Expect('STALE_S_b_COPY', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_b_Assign()
    var
        A, B, C, D, Sd : Record "REC FG1 ST b ASSIGN";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C := B;
        B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_b_ASSIGN', O);
        Observer.Expect('STALE_S_b_ASSIGN', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_b_CopyFilters()
    var
        A, B, C, D, Sd : Record "REC FG1 ST b CF";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C.CopyFilters(B);
        B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_b_CF', O);
        Observer.Expect('STALE_S_b_CF', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_b_SetTable()
    var
        A, B, C, D, Sd : Record "REC FG1 ST b RR";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        R.GetTable(B); R.SetTable(C);
        B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_b_RR', O);
        Observer.Expect('STALE_S_b_RR', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_c_Copy()
    var
        A, B, C, D, Sd : Record "REC FG1 ST c COPY";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C.Copy(B);
        A.FilterGroup(1); A.SetRange(Flag); A.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_c_COPY', O);
        Observer.Expect('STALE_S_c_COPY', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_c_Assign()
    var
        A, B, C, D, Sd : Record "REC FG1 ST c ASSIGN";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C := B;
        A.FilterGroup(1); A.SetRange(Flag); A.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_c_ASSIGN', O);
        Observer.Expect('STALE_S_c_ASSIGN', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_c_CopyFilters()
    var
        A, B, C, D, Sd : Record "REC FG1 ST c CF";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C.CopyFilters(B);
        A.FilterGroup(1); A.SetRange(Flag); A.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_c_CF', O);
        Observer.Expect('STALE_S_c_CF', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_c_SetTable()
    var
        A, B, C, D, Sd : Record "REC FG1 ST c RR";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        R.GetTable(B); R.SetTable(C);
        A.FilterGroup(1); A.SetRange(Flag); A.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_c_RR', O);
        Observer.Expect('STALE_S_c_RR', '| C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_a_Copy_ReadBefore()
    var
        A, B, C, D, Sd : Record "REC FG1 ST a COPY pre";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        C.Copy(A);
        O += 'pre C=' + Format(C.Count()) + ' ';
        C.FilterGroup(1); O += 'g1={' + C.GetFilters() + '} '; C.FilterGroup(0);
        A.FilterGroup(1); A.SetRange(Flag); A.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_a_COPY_pre', O);
        Observer.Expect('STALE_S_a_COPY_pre', 'pre C=2 g1={Flag: No} | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_b_Copy_ReadBefore()
    var
        A, B, C, D, Sd : Record "REC FG1 ST b COPY pre";
        R: RecordRef;
        Observer: Codeunit "Probe Observer";
        I: Integer;
        O: Text;
    begin
        Sd.DeleteAll();
        for I := 1 to 6 do begin
            Sd.Id := I;
            Sd.Tag := I mod 2;
            Sd.Flag := I > 2;
            Sd.Insert();
        end;
        A.FilterGroup(1); A.SetRange(Flag, false); A.FilterGroup(0);
        B.FilterGroup(1); B.SetRange(Flag, true); B.FilterGroup(0);
        C.Copy(B);
        O += 'pre C=' + Format(C.Count()) + ' ';
        C.FilterGroup(1); O += 'g1={' + C.GetFilters() + '} '; C.FilterGroup(0);
        B.FilterGroup(1); B.SetRange(Flag); B.FilterGroup(0);
        O += '| C c=' + Format(C.Count()) + ' g0={' + C.GetFilters() + '}'; C.FilterGroup(1); O += ' g1={' + C.GetFilters() + '} c1=' + Format(C.Count()) + ' '; C.FilterGroup(0);
        O += '| A c=' + Format(A.Count()) + ' g0={' + A.GetFilters() + '}'; A.FilterGroup(1); O += ' g1={' + A.GetFilters() + '} c1=' + Format(A.Count()) + ' '; A.FilterGroup(0);
        O += '| B c=' + Format(B.Count()) + ' g0={' + B.GetFilters() + '}'; B.FilterGroup(1); O += ' g1={' + B.GetFilters() + '} c1=' + Format(B.Count()) + ' '; B.FilterGroup(0);
        O += '| D c=' + Format(D.Count()) + ' g0={' + D.GetFilters() + '}'; D.FilterGroup(1); O += ' g1={' + D.GetFilters() + '} c1=' + Format(D.Count()) + ' '; D.FilterGroup(0);
        Observer.Observe('STALE_S_b_COPY_pre', O);
        Observer.Expect('STALE_S_b_COPY_pre', 'pre C=4 g1={Flag: Yes} | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_a_Copy()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set0();
        O := Holder.Run0();
        Observer.Observe('STALE_E_a_COPY', O);
        Observer.Expect('STALE_E_a_COPY', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_a_Assign()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set1();
        O := Holder.Run1();
        Observer.Observe('STALE_E_a_ASSIGN', O);
        Observer.Expect('STALE_E_a_ASSIGN', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_a_CopyFilters()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set2();
        O := Holder.Run2();
        Observer.Observe('STALE_E_a_CF', O);
        Observer.Expect('STALE_E_a_CF', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_a_SetTable()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set3();
        O := Holder.Run3();
        Observer.Observe('STALE_E_a_RR', O);
        Observer.Expect('STALE_E_a_RR', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_b_Copy()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set4();
        O := Holder.Run4();
        Observer.Observe('STALE_E_b_COPY', O);
        Observer.Expect('STALE_E_b_COPY', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_b_Assign()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set5();
        O := Holder.Run5();
        Observer.Observe('STALE_E_b_ASSIGN', O);
        Observer.Expect('STALE_E_b_ASSIGN', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_b_CopyFilters()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set6();
        O := Holder.Run6();
        Observer.Observe('STALE_E_b_CF', O);
        Observer.Expect('STALE_E_b_CF', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_b_SetTable()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set7();
        O := Holder.Run7();
        Observer.Observe('STALE_E_b_RR', O);
        Observer.Expect('STALE_E_b_RR', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_c_Copy()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set8();
        O := Holder.Run8();
        Observer.Observe('STALE_E_c_COPY', O);
        Observer.Expect('STALE_E_c_COPY', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_c_Assign()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set9();
        O := Holder.Run9();
        Observer.Observe('STALE_E_c_ASSIGN', O);
        Observer.Expect('STALE_E_c_ASSIGN', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_c_CopyFilters()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set10();
        O := Holder.Run10();
        Observer.Observe('STALE_E_c_CF', O);
        Observer.Expect('STALE_E_c_CF', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_Stale_Held_c_SetTable()
    var
        Holder: Codeunit "REC FG1 Stale Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        Holder.Set11();
        O := Holder.Run11();
        Observer.Observe('STALE_E_c_RR', O);
        Observer.Expect('STALE_E_c_RR', 'start D=2 | C c=6 g0={} g1={} c1=6 | A c=6 g0={} g1={} c1=6 | B c=6 g0={} g1={} c1=6 | D c=6 g0={} g1={} c1=6 ');
        Observer.Verify();
    end;
}
