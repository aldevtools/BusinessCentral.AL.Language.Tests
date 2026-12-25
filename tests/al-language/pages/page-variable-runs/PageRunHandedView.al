// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setrecord-method
// Scope: in-scope
// Fixtures used: Assert
//
// Probe: 698 cells measured on BC 28.5 with a standalone app; a test asserts the log of each of its cells.
// Topic: what a Card keeps of the filters, the key and the order of the record SetRecord hands it, and which row it opens on, by
// the way it is run (al-runner issue 11561).
// BC versions: 27, 28, 29
// local object: the pages, their triggers and the log are the thing under test (standing rule 2).
// singleinstance-shared-on-purpose: every cell resets the log (Seed calls Log.Start) before it uses it.
//
// The rules the cells show:
//   1. SetRecord hands the Card the field values of the record. No filter of any group, no key, no order and no descending field
//      comes along (what is given: fi, fo, k, kfi, kfo, ak, dk, d, da, g2, gf). The view of SetTableView stays (v, vi, vo).
//   2. The Card opens from the row Rec stood on when OnOpenPage started, not from the row OnOpenPage read. Where the view hides
//      that row it opens on the next row of the view. Run (not RunModal) over a temporary source keeps OnOpenPage's row, and so
//      does an open where the source has no row with that key.
//   3. After Run the variable has no record and no view: the second run opens as a new variable does. After RunModal it keeps
//      the row the page showed.
//   4. Rules 1 to 3 are the same in lookup mode, for a Run that a TestPage's Trap() catches, and with OnFindRecord and
//      OnNextRecord. A TestPage's own OpenEdit and OpenView keep OnOpenPage's row.
//
// A cell name: source (S stored, ST SourceTableTemporary), way of running, what OnOpenPage reads (N nothing, L last row, F first
// row), and what the variable was given (`case Given`), or for the last four ways the first Id of the table.
// A log: Rec.Id/Rec.Count() and [filters|filters of group 2|key|ascending|marked only] when OnOpenPage starts, the row OnOpenPage
// leaves, the row shown.

table 96331 "PVW Row"
{
    fields { field(1; Id; Integer) { } field(2; Grp; Integer) { } field(3; Val; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } key(G; Grp) { } }
}
codeunit 96332 "PVW Log"
{
    SingleInstance = true;
    var
        T: Text;
        Mv: Text;
        First: Integer;
    procedure Start(NewMove: Text; NewFirst: Integer)
    begin
        T := '';
        Mv := NewMove;
        First := NewFirst;
    end;
    procedure Add(S: Text) begin T += S + ';'; end;
    procedure Get(): Text begin exit(T); end;
    procedure Move(): Text begin exit(Mv); end;
    procedure FirstId(): Integer begin exit(First); end;
    procedure Fill(var Row: Record "PVW Row"; Id: Integer)
    begin
        Row.Id := Id;
        case Id of
            0: begin Row.Grp := 40; Row.Val := 30; end;
            1: begin Row.Grp := 20; Row.Val := 50; end;
            2: begin Row.Grp := 50; Row.Val := 10; end;
            3: begin Row.Grp := 10; Row.Val := 40; end;
            4: begin Row.Grp := 30; Row.Val := 20; end;
        end;
    end;
}
page 96333 "PVW S"
{
    PageType = Card;
    SourceTable = "PVW Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVW Log";
        G: Integer;
        F2: Text;
    begin
        G := Rec.FilterGroup();
        Rec.FilterGroup(2);
        F2 := Rec.GetFilters();
        Rec.FilterGroup(G);
        Log.Add(StrSubstNo('O%1/%2', Rec.Id, Rec.Count()) + '[' + Rec.GetFilters() + '|' + F2 + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending(), 0, 9) + '|' + Format(Rec.MarkedOnly(), 0, 9) + ']');
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('L%1', Rec.Id));
    end;
}
page 96334 "PVW SF"
{
    PageType = Card;
    SourceTable = "PVW Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVW Log";
        G: Integer;
        F2: Text;
    begin
        G := Rec.FilterGroup();
        Rec.FilterGroup(2);
        F2 := Rec.GetFilters();
        Rec.FilterGroup(G);
        Log.Add(StrSubstNo('O%1/%2', Rec.Id, Rec.Count()) + '[' + Rec.GetFilters() + '|' + F2 + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending(), 0, 9) + '|' + Format(Rec.MarkedOnly(), 0, 9) + ']');
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('L%1', Rec.Id));
    end;
    trigger OnFindRecord(Which: Text): Boolean begin exit(Rec.Find(Which)); end;
}
page 96335 "PVW SN"
{
    PageType = Card;
    SourceTable = "PVW Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVW Log";
        G: Integer;
        F2: Text;
    begin
        G := Rec.FilterGroup();
        Rec.FilterGroup(2);
        F2 := Rec.GetFilters();
        Rec.FilterGroup(G);
        Log.Add(StrSubstNo('O%1/%2', Rec.Id, Rec.Count()) + '[' + Rec.GetFilters() + '|' + F2 + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending(), 0, 9) + '|' + Format(Rec.MarkedOnly(), 0, 9) + ']');
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('L%1', Rec.Id));
    end;
    trigger OnNextRecord(Steps: Integer): Integer begin exit(Rec.Next(Steps)); end;
}
page 96336 "PVW SB"
{
    PageType = Card;
    SourceTable = "PVW Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVW Log";
        G: Integer;
        F2: Text;
    begin
        G := Rec.FilterGroup();
        Rec.FilterGroup(2);
        F2 := Rec.GetFilters();
        Rec.FilterGroup(G);
        Log.Add(StrSubstNo('O%1/%2', Rec.Id, Rec.Count()) + '[' + Rec.GetFilters() + '|' + F2 + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending(), 0, 9) + '|' + Format(Rec.MarkedOnly(), 0, 9) + ']');
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('L%1', Rec.Id));
    end;
    trigger OnFindRecord(Which: Text): Boolean begin exit(Rec.Find(Which)); end;
    trigger OnNextRecord(Steps: Integer): Integer begin exit(Rec.Next(Steps)); end;
}
page 96337 "PVW ST"
{
    PageType = Card;
    SourceTable = "PVW Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVW Log";
        G: Integer;
        F2: Text;
        i: Integer;
    begin
        G := Rec.FilterGroup();
        Rec.FilterGroup(2);
        F2 := Rec.GetFilters();
        Rec.FilterGroup(G);
        Log.Add(StrSubstNo('O%1/%2', Rec.Id, Rec.Count()) + '[' + Rec.GetFilters() + '|' + F2 + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending(), 0, 9) + '|' + Format(Rec.MarkedOnly(), 0, 9) + ']');
        if Rec.IsEmpty() then
            for i := Log.FirstId() to 4 do begin
                Log.Fill(Rec, i);
                Rec.Insert();
            end;
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('L%1', Rec.Id));
    end;
}
page 96338 "PVW STF"
{
    PageType = Card;
    SourceTable = "PVW Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVW Log";
        G: Integer;
        F2: Text;
        i: Integer;
    begin
        G := Rec.FilterGroup();
        Rec.FilterGroup(2);
        F2 := Rec.GetFilters();
        Rec.FilterGroup(G);
        Log.Add(StrSubstNo('O%1/%2', Rec.Id, Rec.Count()) + '[' + Rec.GetFilters() + '|' + F2 + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending(), 0, 9) + '|' + Format(Rec.MarkedOnly(), 0, 9) + ']');
        if Rec.IsEmpty() then
            for i := Log.FirstId() to 4 do begin
                Log.Fill(Rec, i);
                Rec.Insert();
            end;
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('L%1', Rec.Id));
    end;
    trigger OnFindRecord(Which: Text): Boolean begin exit(Rec.Find(Which)); end;
}
page 96339 "PVW STN"
{
    PageType = Card;
    SourceTable = "PVW Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVW Log";
        G: Integer;
        F2: Text;
        i: Integer;
    begin
        G := Rec.FilterGroup();
        Rec.FilterGroup(2);
        F2 := Rec.GetFilters();
        Rec.FilterGroup(G);
        Log.Add(StrSubstNo('O%1/%2', Rec.Id, Rec.Count()) + '[' + Rec.GetFilters() + '|' + F2 + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending(), 0, 9) + '|' + Format(Rec.MarkedOnly(), 0, 9) + ']');
        if Rec.IsEmpty() then
            for i := Log.FirstId() to 4 do begin
                Log.Fill(Rec, i);
                Rec.Insert();
            end;
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('L%1', Rec.Id));
    end;
    trigger OnNextRecord(Steps: Integer): Integer begin exit(Rec.Next(Steps)); end;
}
page 96340 "PVW STB"
{
    PageType = Card;
    SourceTable = "PVW Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    trigger OnOpenPage()
    var
        Log: Codeunit "PVW Log";
        G: Integer;
        F2: Text;
        i: Integer;
    begin
        G := Rec.FilterGroup();
        Rec.FilterGroup(2);
        F2 := Rec.GetFilters();
        Rec.FilterGroup(G);
        Log.Add(StrSubstNo('O%1/%2', Rec.Id, Rec.Count()) + '[' + Rec.GetFilters() + '|' + F2 + '|' + Rec.CurrentKey() + '|' + Format(Rec.Ascending(), 0, 9) + '|' + Format(Rec.MarkedOnly(), 0, 9) + ']');
        if Rec.IsEmpty() then
            for i := Log.FirstId() to 4 do begin
                Log.Fill(Rec, i);
                Rec.Insert();
            end;
        case Log.Move() of
            'L': if Rec.FindLast() then;
            'F': if Rec.FindFirst() then;
        end;
        Log.Add(StrSubstNo('L%1', Rec.Id));
    end;
    trigger OnFindRecord(Which: Text): Boolean begin exit(Rec.Find(Which)); end;
    trigger OnNextRecord(Steps: Integer): Integer begin exit(Rec.Next(Steps)); end;
}
codeunit 96341 "PVW S Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVW Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_RunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'm');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_M_N_0');
        Variable('N', 'b', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_M_N_b');
        Variable('N', 'fi', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_M_N_fi');
        Variable('N', 'fo', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_M_N_fo');
        Variable('N', 'k', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_M_N_k');
        Variable('N', 'kfi', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_M_N_kfi');
        Variable('N', 'kfo', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_M_N_kfo');
        Variable('N', 'ak', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_M_N_ak');
        Variable('N', 'dk', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_M_N_dk');
        Variable('N', 'd', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_M_N_d');
        Variable('N', 'mk', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_M_N_mk');
        Variable('N', 'g2', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_M_N_g2');
        Variable('N', 'gf', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_M_N_gf');
        Variable('N', 'v', false, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_M_N_v');
        Variable('N', 'vi', false, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O3/3[Id: 2..4||Id|true|false];L3;S3;-;', 'S_M_N_vi');
        Variable('N', 'vo', false, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_M_N_vo');
        Variable('N', 'da', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_M_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_RunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'm');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_M_L_0');
        Variable('L', 'b', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_M_L_b');
        Variable('L', 'fi', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_M_L_fi');
        Variable('L', 'fo', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_M_L_fo');
        Variable('L', 'k', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_M_L_k');
        Variable('L', 'kfi', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_M_L_kfi');
        Variable('L', 'kfo', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_M_L_kfo');
        Variable('L', 'ak', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_M_L_ak');
        Variable('L', 'dk', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_M_L_dk');
        Variable('L', 'd', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_M_L_d');
        Variable('L', 'mk', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_M_L_mk');
        Variable('L', 'g2', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_M_L_g2');
        Variable('L', 'gf', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_M_L_gf');
        Variable('L', 'v', false, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_M_L_v');
        Variable('L', 'vi', false, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O3/3[Id: 2..4||Id|true|false];L4;S3;-;', 'S_M_L_vi');
        Variable('L', 'vo', false, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_M_L_vo');
        Variable('L', 'da', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_M_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_Run_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'r');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_0');
        Variable('N', 'b', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_b');
        Variable('N', 'fi', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_fi');
        Variable('N', 'fo', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_fo');
        Variable('N', 'k', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_k');
        Variable('N', 'kfi', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_kfi');
        Variable('N', 'kfo', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_kfo');
        Variable('N', 'ak', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_ak');
        Variable('N', 'dk', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_dk');
        Variable('N', 'd', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_d');
        Variable('N', 'mk', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_mk');
        Variable('N', 'g2', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_g2');
        Variable('N', 'gf', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_gf');
        Variable('N', 'v', false, 'r');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_v');
        Variable('N', 'vi', false, 'r');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_vi');
        Variable('N', 'vo', false, 'r');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_vo');
        Variable('N', 'da', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_R_N_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_Run_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'r');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_0');
        Variable('L', 'b', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_b');
        Variable('L', 'fi', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_fi');
        Variable('L', 'fo', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_fo');
        Variable('L', 'k', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_k');
        Variable('L', 'kfi', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_kfi');
        Variable('L', 'kfo', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_kfo');
        Variable('L', 'ak', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_ak');
        Variable('L', 'dk', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_dk');
        Variable('L', 'd', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_d');
        Variable('L', 'mk', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_mk');
        Variable('L', 'g2', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_g2');
        Variable('L', 'gf', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_gf');
        Variable('L', 'v', false, 'r');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_v');
        Variable('L', 'vi', false, 'r');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_vi');
        Variable('L', 'vo', false, 'r');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_vo');
        Variable('L', 'da', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_R_L_da');
    end;
    [Test]
    procedure Stored_TrapThenRun_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 't');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_0');
        Variable('N', 'b', false, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_b');
        Variable('N', 'fi', false, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_fi');
        Variable('N', 'fo', false, 't');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_fo');
        Variable('N', 'k', false, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_k');
        Variable('N', 'kfi', false, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_kfi');
        Variable('N', 'kfo', false, 't');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_kfo');
        Variable('N', 'ak', false, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_ak');
        Variable('N', 'dk', false, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_dk');
        Variable('N', 'd', false, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_d');
        Variable('N', 'mk', false, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_mk');
        Variable('N', 'g2', false, 't');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_g2');
        Variable('N', 'gf', false, 't');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_gf');
        Variable('N', 'v', false, 't');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_v');
        Variable('N', 'vi', false, 't');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_vi');
        Variable('N', 'vo', false, 't');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_vo');
        Variable('N', 'da', false, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_T_N_da');
    end;
    [Test]
    procedure Stored_TrapThenRun_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 't');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_0');
        Variable('L', 'b', false, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_b');
        Variable('L', 'fi', false, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_fi');
        Variable('L', 'fo', false, 't');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_fo');
        Variable('L', 'k', false, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_k');
        Variable('L', 'kfi', false, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_kfi');
        Variable('L', 'kfo', false, 't');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_kfo');
        Variable('L', 'ak', false, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_ak');
        Variable('L', 'dk', false, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_dk');
        Variable('L', 'd', false, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_d');
        Variable('L', 'mk', false, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_mk');
        Variable('L', 'g2', false, 't');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_g2');
        Variable('L', 'gf', false, 't');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_gf');
        Variable('L', 'v', false, 't');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_v');
        Variable('L', 'vi', false, 't');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_vi');
        Variable('L', 'vo', false, 't');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_vo');
        Variable('L', 'da', false, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_T_L_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_LookupRunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', true, 'm');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LM_N_0');
        Variable('N', 'b', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LM_N_b');
        Variable('N', 'fi', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LM_N_fi');
        Variable('N', 'fo', true, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_LM_N_fo');
        Variable('N', 'k', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LM_N_k');
        Variable('N', 'kfi', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LM_N_kfi');
        Variable('N', 'kfo', true, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_LM_N_kfo');
        Variable('N', 'ak', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LM_N_ak');
        Variable('N', 'dk', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LM_N_dk');
        Variable('N', 'd', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LM_N_d');
        Variable('N', 'mk', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LM_N_mk');
        Variable('N', 'g2', true, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_LM_N_g2');
        Variable('N', 'gf', true, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_LM_N_gf');
        Variable('N', 'v', true, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_LM_N_v');
        Variable('N', 'vi', true, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O3/3[Id: 2..4||Id|true|false];L3;S3;-;', 'S_LM_N_vi');
        Variable('N', 'vo', true, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_LM_N_vo');
        Variable('N', 'da', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LM_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_LookupRunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', true, 'm');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LM_L_0');
        Variable('L', 'b', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LM_L_b');
        Variable('L', 'fi', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LM_L_fi');
        Variable('L', 'fo', true, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_LM_L_fo');
        Variable('L', 'k', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LM_L_k');
        Variable('L', 'kfi', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LM_L_kfi');
        Variable('L', 'kfo', true, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_LM_L_kfo');
        Variable('L', 'ak', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LM_L_ak');
        Variable('L', 'dk', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LM_L_dk');
        Variable('L', 'd', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LM_L_d');
        Variable('L', 'mk', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LM_L_mk');
        Variable('L', 'g2', true, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_LM_L_g2');
        Variable('L', 'gf', true, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_LM_L_gf');
        Variable('L', 'v', true, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_LM_L_v');
        Variable('L', 'vi', true, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O3/3[Id: 2..4||Id|true|false];L4;S3;-;', 'S_LM_L_vi');
        Variable('L', 'vo', true, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_LM_L_vo');
        Variable('L', 'da', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LM_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_LookupRun_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', true, 'r');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_0');
        Variable('N', 'b', true, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_b');
        Variable('N', 'fi', true, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_fi');
        Variable('N', 'fo', true, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_fo');
        Variable('N', 'k', true, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_k');
        Variable('N', 'kfi', true, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_kfi');
        Variable('N', 'kfo', true, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_kfo');
        Variable('N', 'ak', true, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_ak');
        Variable('N', 'dk', true, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_dk');
        Variable('N', 'd', true, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_d');
        Variable('N', 'mk', true, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_mk');
        Variable('N', 'g2', true, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_g2');
        Variable('N', 'gf', true, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_gf');
        Variable('N', 'v', true, 'r');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_v');
        Variable('N', 'vi', true, 'r');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_vi');
        Variable('N', 'vo', true, 'r');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_vo');
        Variable('N', 'da', true, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LR_N_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_LookupRun_OnOpenPageReadsLast()
    begin
        Variable('L', '0', true, 'r');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_0');
        Variable('L', 'b', true, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_b');
        Variable('L', 'fi', true, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_fi');
        Variable('L', 'fo', true, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_fo');
        Variable('L', 'k', true, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_k');
        Variable('L', 'kfi', true, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_kfi');
        Variable('L', 'kfo', true, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_kfo');
        Variable('L', 'ak', true, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_ak');
        Variable('L', 'dk', true, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_dk');
        Variable('L', 'd', true, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_d');
        Variable('L', 'mk', true, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_mk');
        Variable('L', 'g2', true, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_g2');
        Variable('L', 'gf', true, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_gf');
        Variable('L', 'v', true, 'r');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_v');
        Variable('L', 'vi', true, 'r');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_vi');
        Variable('L', 'vo', true, 'r');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_vo');
        Variable('L', 'da', true, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LR_L_da');
    end;
    [Test]
    procedure Stored_LookupTrapThenRun_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', true, 't');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_0');
        Variable('N', 'b', true, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_b');
        Variable('N', 'fi', true, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_fi');
        Variable('N', 'fo', true, 't');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_fo');
        Variable('N', 'k', true, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_k');
        Variable('N', 'kfi', true, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_kfi');
        Variable('N', 'kfo', true, 't');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_kfo');
        Variable('N', 'ak', true, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_ak');
        Variable('N', 'dk', true, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_dk');
        Variable('N', 'd', true, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_d');
        Variable('N', 'mk', true, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_mk');
        Variable('N', 'g2', true, 't');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_g2');
        Variable('N', 'gf', true, 't');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_gf');
        Variable('N', 'v', true, 't');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_v');
        Variable('N', 'vi', true, 't');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_vi');
        Variable('N', 'vo', true, 't');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_vo');
        Variable('N', 'da', true, 't');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LT_N_da');
    end;
    [Test]
    procedure Stored_LookupTrapThenRun_OnOpenPageReadsLast()
    begin
        Variable('L', '0', true, 't');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_0');
        Variable('L', 'b', true, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_b');
        Variable('L', 'fi', true, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_fi');
        Variable('L', 'fo', true, 't');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_fo');
        Variable('L', 'k', true, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_k');
        Variable('L', 'kfi', true, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_kfi');
        Variable('L', 'kfo', true, 't');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_kfo');
        Variable('L', 'ak', true, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_ak');
        Variable('L', 'dk', true, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_dk');
        Variable('L', 'd', true, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_d');
        Variable('L', 'mk', true, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_mk');
        Variable('L', 'g2', true, 't');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_g2');
        Variable('L', 'gf', true, 't');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_gf');
        Variable('L', 'v', true, 't');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_v');
        Variable('L', 'vi', true, 't');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_vi');
        Variable('L', 'vo', true, 't');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_vo');
        Variable('L', 'da', true, 't');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LT_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_PageRunById_OnOpenPageReadsNothing()
    begin
        Plain('PR', 'N', 0);
        Is('O0/5[||Id|true|false];L0;S0;', 'S_PR_N_0');
        Plain('PR', 'N', 1);
        Is('O0/4[||Id|true|false];L0;S1;', 'S_PR_N_1');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_PageRunById_OnOpenPageReadsLast()
    begin
        Plain('PR', 'L', 0);
        Is('O0/5[||Id|true|false];L4;S0;', 'S_PR_L_0');
        Plain('PR', 'L', 1);
        Is('O0/4[||Id|true|false];L4;S4;', 'S_PR_L_1');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_PageRunById_OnOpenPageReadsFirst()
    begin
        Plain('PR', 'F', 0);
        Is('O0/5[||Id|true|false];L0;S0;', 'S_PR_F_0');
        Plain('PR', 'F', 1);
        Is('O0/4[||Id|true|false];L1;S1;', 'S_PR_F_1');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_PageRunModalById_OnOpenPageReadsNothing()
    begin
        Plain('PM', 'N', 0);
        Is('O0/5[||Id|true|false];L0;S0;', 'S_PM_N_0');
        Plain('PM', 'N', 1);
        Is('O0/4[||Id|true|false];L0;S1;', 'S_PM_N_1');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_PageRunModalById_OnOpenPageReadsLast()
    begin
        Plain('PM', 'L', 0);
        Is('O0/5[||Id|true|false];L4;S0;', 'S_PM_L_0');
        Plain('PM', 'L', 1);
        Is('O0/4[||Id|true|false];L4;S4;', 'S_PM_L_1');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_PageRunModalById_OnOpenPageReadsFirst()
    begin
        Plain('PM', 'F', 0);
        Is('O0/5[||Id|true|false];L0;S0;', 'S_PM_F_0');
        Plain('PM', 'F', 1);
        Is('O0/4[||Id|true|false];L1;S1;', 'S_PM_F_1');
    end;
    [Test]
    procedure Stored_OpenEdit_OnOpenPageReadsNothing()
    begin
        Plain('OE', 'N', 0);
        Is('O0/5[||Id|true|false];L0;S0;', 'S_OE_N_0');
        Plain('OE', 'N', 1);
        Is('O0/4[||Id|true|false];L0;S1;', 'S_OE_N_1');
    end;
    [Test]
    procedure Stored_OpenEdit_OnOpenPageReadsLast()
    begin
        Plain('OE', 'L', 0);
        Is('O0/5[||Id|true|false];L4;S4;', 'S_OE_L_0');
        Plain('OE', 'L', 1);
        Is('O0/4[||Id|true|false];L4;S4;', 'S_OE_L_1');
    end;
    [Test]
    procedure Stored_OpenEdit_OnOpenPageReadsFirst()
    begin
        Plain('OE', 'F', 0);
        Is('O0/5[||Id|true|false];L0;S0;', 'S_OE_F_0');
        Plain('OE', 'F', 1);
        Is('O0/4[||Id|true|false];L1;S1;', 'S_OE_F_1');
    end;
    [Test]
    procedure Stored_OpenView_OnOpenPageReadsNothing()
    begin
        Plain('OV', 'N', 0);
        Is('O0/5[||Id|true|false];L0;S0;', 'S_OV_N_0');
        Plain('OV', 'N', 1);
        Is('O0/4[||Id|true|false];L0;S1;', 'S_OV_N_1');
    end;
    [Test]
    procedure Stored_OpenView_OnOpenPageReadsLast()
    begin
        Plain('OV', 'L', 0);
        Is('O0/5[||Id|true|false];L4;S4;', 'S_OV_L_0');
        Plain('OV', 'L', 1);
        Is('O0/4[||Id|true|false];L4;S4;', 'S_OV_L_1');
    end;
    [Test]
    procedure Stored_OpenView_OnOpenPageReadsFirst()
    begin
        Plain('OV', 'F', 0);
        Is('O0/5[||Id|true|false];L0;S0;', 'S_OV_F_0');
        Plain('OV', 'F', 1);
        Is('O0/4[||Id|true|false];L1;S1;', 'S_OV_F_1');
    end;
    local procedure Is(Expected: Text; Cell: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), Cell);
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVW Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 4 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Plain(Way: Text; Move: Text; FirstId: Integer)
    var
        TP: TestPage "PVW S";
    begin
        Seed(FirstId, Move);
        case Way of
            'PR': Page.Run(Page::"PVW S");
            'PM': Page.RunModal(Page::"PVW S");
            'OE': begin TP.OpenEdit(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
            'OV': begin TP.OpenView(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
        end;
    end;
    local procedure Variable(Move: Text; Given: Text; Lookup: Boolean; Kind: Text)
    var
        P: Page "PVW S";
        TP: TestPage "PVW S";
        Row: Record "PVW Row";
        i: Integer;
        Run: Integer;
    begin
        Seed(0, Move);
        case Given of
            'b': begin Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fi': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fo': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'k': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'kfi': begin Row.SetCurrentKey(Grp); Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'kfo': begin Row.SetCurrentKey(Grp); Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'ak': begin Row.SetCurrentKey(Val); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'dk': begin Row.SetCurrentKey(Grp); Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'd': begin Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'mk': begin for i := 2 to 4 do begin Row.Get(i); Row.Mark(true); end; Row.MarkedOnly(true); Row.Get(3); P.SetRecord(Row); end;
            'g2': begin Row.FilterGroup(2); Row.SetRange(Id, 2, 4); Row.FilterGroup(0); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'gf': begin Row.SetRange(Grp, 25, 55); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'v': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); end;
            'vi': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'vo': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'da': begin Row.SetCurrentKey(Grp); Row.SetAscending(Grp, false); Log.Fill(Row, 3); P.SetRecord(Row); end;
        end;
        if Lookup then
            P.LookupMode(true);
        for Run := 1 to 2 do begin
            case Kind of
                'm': P.RunModal();
                'r': P.Run();
                't': begin TP.Trap(); P.Run(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
            end;
            Log.Add('-');
        end;
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVW S")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVW S")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
}
codeunit 96342 "PVW SF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVW Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_OnFindRecord_RunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'm');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FM_N_0');
        Variable('N', 'b', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_FM_N_b');
        Variable('N', 'fi', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_FM_N_fi');
        Variable('N', 'fo', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_FM_N_fo');
        Variable('N', 'k', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_FM_N_k');
        Variable('N', 'kfi', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_FM_N_kfi');
        Variable('N', 'kfo', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_FM_N_kfo');
        Variable('N', 'ak', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_FM_N_ak');
        Variable('N', 'dk', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_FM_N_dk');
        Variable('N', 'd', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_FM_N_d');
        Variable('N', 'mk', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_FM_N_mk');
        Variable('N', 'g2', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_FM_N_g2');
        Variable('N', 'gf', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_FM_N_gf');
        Variable('N', 'v', false, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_FM_N_v');
        Variable('N', 'vi', false, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O3/3[Id: 2..4||Id|true|false];L3;S3;-;', 'S_FM_N_vi');
        Variable('N', 'vo', false, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_FM_N_vo');
        Variable('N', 'da', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_FM_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_OnFindRecord_RunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'm');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FM_L_0');
        Variable('L', 'b', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_FM_L_b');
        Variable('L', 'fi', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_FM_L_fi');
        Variable('L', 'fo', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_FM_L_fo');
        Variable('L', 'k', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_FM_L_k');
        Variable('L', 'kfi', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_FM_L_kfi');
        Variable('L', 'kfo', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_FM_L_kfo');
        Variable('L', 'ak', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_FM_L_ak');
        Variable('L', 'dk', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_FM_L_dk');
        Variable('L', 'd', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_FM_L_d');
        Variable('L', 'mk', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_FM_L_mk');
        Variable('L', 'g2', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_FM_L_g2');
        Variable('L', 'gf', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_FM_L_gf');
        Variable('L', 'v', false, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_FM_L_v');
        Variable('L', 'vi', false, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O3/3[Id: 2..4||Id|true|false];L4;S3;-;', 'S_FM_L_vi');
        Variable('L', 'vo', false, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_FM_L_vo');
        Variable('L', 'da', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_FM_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_OnFindRecord_Run_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'r');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_0');
        Variable('N', 'b', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_b');
        Variable('N', 'fi', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_fi');
        Variable('N', 'fo', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_fo');
        Variable('N', 'k', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_k');
        Variable('N', 'kfi', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_kfi');
        Variable('N', 'kfo', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_kfo');
        Variable('N', 'ak', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_ak');
        Variable('N', 'dk', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_dk');
        Variable('N', 'd', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_d');
        Variable('N', 'mk', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_mk');
        Variable('N', 'g2', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_g2');
        Variable('N', 'gf', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_gf');
        Variable('N', 'v', false, 'r');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_v');
        Variable('N', 'vi', false, 'r');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_vi');
        Variable('N', 'vo', false, 'r');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_vo');
        Variable('N', 'da', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_FR_N_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_OnFindRecord_Run_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'r');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_0');
        Variable('L', 'b', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_b');
        Variable('L', 'fi', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_fi');
        Variable('L', 'fo', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_fo');
        Variable('L', 'k', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_k');
        Variable('L', 'kfi', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_kfi');
        Variable('L', 'kfo', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_kfo');
        Variable('L', 'ak', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_ak');
        Variable('L', 'dk', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_dk');
        Variable('L', 'd', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_d');
        Variable('L', 'mk', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_mk');
        Variable('L', 'g2', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_g2');
        Variable('L', 'gf', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_gf');
        Variable('L', 'v', false, 'r');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_v');
        Variable('L', 'vi', false, 'r');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_vi');
        Variable('L', 'vo', false, 'r');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_vo');
        Variable('L', 'da', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_FR_L_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_OnFindRecord_LookupRunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', true, 'm');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_LFM_N_0');
        Variable('N', 'b', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LFM_N_b');
        Variable('N', 'fi', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LFM_N_fi');
        Variable('N', 'fo', true, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_LFM_N_fo');
        Variable('N', 'k', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LFM_N_k');
        Variable('N', 'kfi', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LFM_N_kfi');
        Variable('N', 'kfo', true, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_LFM_N_kfo');
        Variable('N', 'ak', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LFM_N_ak');
        Variable('N', 'dk', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LFM_N_dk');
        Variable('N', 'd', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LFM_N_d');
        Variable('N', 'mk', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LFM_N_mk');
        Variable('N', 'g2', true, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_LFM_N_g2');
        Variable('N', 'gf', true, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_LFM_N_gf');
        Variable('N', 'v', true, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_LFM_N_v');
        Variable('N', 'vi', true, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O3/3[Id: 2..4||Id|true|false];L3;S3;-;', 'S_LFM_N_vi');
        Variable('N', 'vo', true, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_LFM_N_vo');
        Variable('N', 'da', true, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_LFM_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_OnFindRecord_LookupRunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', true, 'm');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_LFM_L_0');
        Variable('L', 'b', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LFM_L_b');
        Variable('L', 'fi', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LFM_L_fi');
        Variable('L', 'fo', true, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_LFM_L_fo');
        Variable('L', 'k', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LFM_L_k');
        Variable('L', 'kfi', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LFM_L_kfi');
        Variable('L', 'kfo', true, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_LFM_L_kfo');
        Variable('L', 'ak', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LFM_L_ak');
        Variable('L', 'dk', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LFM_L_dk');
        Variable('L', 'd', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LFM_L_d');
        Variable('L', 'mk', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LFM_L_mk');
        Variable('L', 'g2', true, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_LFM_L_g2');
        Variable('L', 'gf', true, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_LFM_L_gf');
        Variable('L', 'v', true, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_LFM_L_v');
        Variable('L', 'vi', true, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O3/3[Id: 2..4||Id|true|false];L4;S3;-;', 'S_LFM_L_vi');
        Variable('L', 'vo', true, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_LFM_L_vo');
        Variable('L', 'da', true, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_LFM_L_da');
    end;
    local procedure Is(Expected: Text; Cell: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), Cell);
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVW Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 4 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Variable(Move: Text; Given: Text; Lookup: Boolean; Kind: Text)
    var
        P: Page "PVW SF";
        TP: TestPage "PVW SF";
        Row: Record "PVW Row";
        i: Integer;
        Run: Integer;
    begin
        Seed(0, Move);
        case Given of
            'b': begin Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fi': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fo': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'k': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'kfi': begin Row.SetCurrentKey(Grp); Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'kfo': begin Row.SetCurrentKey(Grp); Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'ak': begin Row.SetCurrentKey(Val); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'dk': begin Row.SetCurrentKey(Grp); Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'd': begin Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'mk': begin for i := 2 to 4 do begin Row.Get(i); Row.Mark(true); end; Row.MarkedOnly(true); Row.Get(3); P.SetRecord(Row); end;
            'g2': begin Row.FilterGroup(2); Row.SetRange(Id, 2, 4); Row.FilterGroup(0); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'gf': begin Row.SetRange(Grp, 25, 55); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'v': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); end;
            'vi': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'vo': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'da': begin Row.SetCurrentKey(Grp); Row.SetAscending(Grp, false); Log.Fill(Row, 3); P.SetRecord(Row); end;
        end;
        if Lookup then
            P.LookupMode(true);
        for Run := 1 to 2 do begin
            case Kind of
                'm': P.RunModal();
                'r': P.Run();
                't': begin TP.Trap(); P.Run(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
            end;
            Log.Add('-');
        end;
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVW SF")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVW SF")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
}
codeunit 96343 "PVW SN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVW Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_OnNextRecord_RunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'm');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NM_N_0');
        Variable('N', 'b', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_NM_N_b');
        Variable('N', 'fi', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_NM_N_fi');
        Variable('N', 'fo', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_NM_N_fo');
        Variable('N', 'k', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_NM_N_k');
        Variable('N', 'kfi', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_NM_N_kfi');
        Variable('N', 'kfo', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_NM_N_kfo');
        Variable('N', 'ak', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_NM_N_ak');
        Variable('N', 'dk', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_NM_N_dk');
        Variable('N', 'd', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_NM_N_d');
        Variable('N', 'mk', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_NM_N_mk');
        Variable('N', 'g2', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_NM_N_g2');
        Variable('N', 'gf', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_NM_N_gf');
        Variable('N', 'v', false, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_NM_N_v');
        Variable('N', 'vi', false, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O3/3[Id: 2..4||Id|true|false];L3;S3;-;', 'S_NM_N_vi');
        Variable('N', 'vo', false, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_NM_N_vo');
        Variable('N', 'da', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_NM_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_OnNextRecord_RunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'm');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NM_L_0');
        Variable('L', 'b', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_NM_L_b');
        Variable('L', 'fi', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_NM_L_fi');
        Variable('L', 'fo', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_NM_L_fo');
        Variable('L', 'k', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_NM_L_k');
        Variable('L', 'kfi', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_NM_L_kfi');
        Variable('L', 'kfo', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_NM_L_kfo');
        Variable('L', 'ak', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_NM_L_ak');
        Variable('L', 'dk', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_NM_L_dk');
        Variable('L', 'd', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_NM_L_d');
        Variable('L', 'mk', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_NM_L_mk');
        Variable('L', 'g2', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_NM_L_g2');
        Variable('L', 'gf', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_NM_L_gf');
        Variable('L', 'v', false, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_NM_L_v');
        Variable('L', 'vi', false, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O3/3[Id: 2..4||Id|true|false];L4;S3;-;', 'S_NM_L_vi');
        Variable('L', 'vo', false, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_NM_L_vo');
        Variable('L', 'da', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_NM_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_OnNextRecord_Run_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'r');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_0');
        Variable('N', 'b', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_b');
        Variable('N', 'fi', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_fi');
        Variable('N', 'fo', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_fo');
        Variable('N', 'k', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_k');
        Variable('N', 'kfi', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_kfi');
        Variable('N', 'kfo', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_kfo');
        Variable('N', 'ak', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_ak');
        Variable('N', 'dk', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_dk');
        Variable('N', 'd', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_d');
        Variable('N', 'mk', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_mk');
        Variable('N', 'g2', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_g2');
        Variable('N', 'gf', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_gf');
        Variable('N', 'v', false, 'r');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_v');
        Variable('N', 'vi', false, 'r');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_vi');
        Variable('N', 'vo', false, 'r');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_vo');
        Variable('N', 'da', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_NR_N_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_OnNextRecord_Run_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'r');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_0');
        Variable('L', 'b', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_b');
        Variable('L', 'fi', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_fi');
        Variable('L', 'fo', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_fo');
        Variable('L', 'k', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_k');
        Variable('L', 'kfi', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_kfi');
        Variable('L', 'kfo', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_kfo');
        Variable('L', 'ak', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_ak');
        Variable('L', 'dk', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_dk');
        Variable('L', 'd', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_d');
        Variable('L', 'mk', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_mk');
        Variable('L', 'g2', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_g2');
        Variable('L', 'gf', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_gf');
        Variable('L', 'v', false, 'r');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_v');
        Variable('L', 'vi', false, 'r');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_vi');
        Variable('L', 'vo', false, 'r');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_vo');
        Variable('L', 'da', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_NR_L_da');
    end;
    local procedure Is(Expected: Text; Cell: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), Cell);
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVW Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 4 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Variable(Move: Text; Given: Text; Lookup: Boolean; Kind: Text)
    var
        P: Page "PVW SN";
        TP: TestPage "PVW SN";
        Row: Record "PVW Row";
        i: Integer;
        Run: Integer;
    begin
        Seed(0, Move);
        case Given of
            'b': begin Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fi': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fo': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'k': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'kfi': begin Row.SetCurrentKey(Grp); Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'kfo': begin Row.SetCurrentKey(Grp); Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'ak': begin Row.SetCurrentKey(Val); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'dk': begin Row.SetCurrentKey(Grp); Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'd': begin Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'mk': begin for i := 2 to 4 do begin Row.Get(i); Row.Mark(true); end; Row.MarkedOnly(true); Row.Get(3); P.SetRecord(Row); end;
            'g2': begin Row.FilterGroup(2); Row.SetRange(Id, 2, 4); Row.FilterGroup(0); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'gf': begin Row.SetRange(Grp, 25, 55); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'v': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); end;
            'vi': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'vo': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'da': begin Row.SetCurrentKey(Grp); Row.SetAscending(Grp, false); Log.Fill(Row, 3); P.SetRecord(Row); end;
        end;
        if Lookup then
            P.LookupMode(true);
        for Run := 1 to 2 do begin
            case Kind of
                'm': P.RunModal();
                'r': P.Run();
                't': begin TP.Trap(); P.Run(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
            end;
            Log.Add('-');
        end;
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVW SN")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVW SN")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
}
codeunit 96344 "PVW SB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVW Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_BothFindTriggers_RunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'm');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BM_N_0');
        Variable('N', 'b', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_BM_N_b');
        Variable('N', 'fi', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_BM_N_fi');
        Variable('N', 'fo', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_BM_N_fo');
        Variable('N', 'k', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_BM_N_k');
        Variable('N', 'kfi', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_BM_N_kfi');
        Variable('N', 'kfo', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_BM_N_kfo');
        Variable('N', 'ak', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_BM_N_ak');
        Variable('N', 'dk', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_BM_N_dk');
        Variable('N', 'd', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_BM_N_d');
        Variable('N', 'mk', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_BM_N_mk');
        Variable('N', 'g2', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_BM_N_g2');
        Variable('N', 'gf', false, 'm');
        Is('O1/5[||Id|true|false];L1;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'S_BM_N_gf');
        Variable('N', 'v', false, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_BM_N_v');
        Variable('N', 'vi', false, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O3/3[Id: 2..4||Id|true|false];L3;S3;-;', 'S_BM_N_vi');
        Variable('N', 'vo', false, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'S_BM_N_vo');
        Variable('N', 'da', false, 'm');
        Is('O3/5[||Id|true|false];L3;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'S_BM_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Stored_BothFindTriggers_RunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'm');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BM_L_0');
        Variable('L', 'b', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_BM_L_b');
        Variable('L', 'fi', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_BM_L_fi');
        Variable('L', 'fo', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_BM_L_fo');
        Variable('L', 'k', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_BM_L_k');
        Variable('L', 'kfi', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_BM_L_kfi');
        Variable('L', 'kfo', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_BM_L_kfo');
        Variable('L', 'ak', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_BM_L_ak');
        Variable('L', 'dk', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_BM_L_dk');
        Variable('L', 'd', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_BM_L_d');
        Variable('L', 'mk', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_BM_L_mk');
        Variable('L', 'g2', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_BM_L_g2');
        Variable('L', 'gf', false, 'm');
        Is('O1/5[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'S_BM_L_gf');
        Variable('L', 'v', false, 'm');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_BM_L_v');
        Variable('L', 'vi', false, 'm');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O3/3[Id: 2..4||Id|true|false];L4;S3;-;', 'S_BM_L_vi');
        Variable('L', 'vo', false, 'm');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'S_BM_L_vo');
        Variable('L', 'da', false, 'm');
        Is('O3/5[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'S_BM_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_BothFindTriggers_Run_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'r');
        Is('O0/5[||Id|true|false];L0;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_0');
        Variable('N', 'b', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_b');
        Variable('N', 'fi', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_fi');
        Variable('N', 'fo', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_fo');
        Variable('N', 'k', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_k');
        Variable('N', 'kfi', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_kfi');
        Variable('N', 'kfo', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_kfo');
        Variable('N', 'ak', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_ak');
        Variable('N', 'dk', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_dk');
        Variable('N', 'd', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_d');
        Variable('N', 'mk', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_mk');
        Variable('N', 'g2', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_g2');
        Variable('N', 'gf', false, 'r');
        Is('O1/5[||Id|true|false];L1;S1;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_gf');
        Variable('N', 'v', false, 'r');
        Is('O0/3[Id: 2..4||Id|true|false];L0;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_v');
        Variable('N', 'vi', false, 'r');
        Is('O3/3[Id: 2..4||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_vi');
        Variable('N', 'vo', false, 'r');
        Is('O1/3[Id: 2..4||Id|true|false];L1;S2;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_vo');
        Variable('N', 'da', false, 'r');
        Is('O3/5[||Id|true|false];L3;S3;-;O0/5[||Id|true|false];L0;S0;-;', 'S_BR_N_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Stored_BothFindTriggers_Run_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'r');
        Is('O0/5[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_0');
        Variable('L', 'b', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_b');
        Variable('L', 'fi', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_fi');
        Variable('L', 'fo', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_fo');
        Variable('L', 'k', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_k');
        Variable('L', 'kfi', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_kfi');
        Variable('L', 'kfo', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_kfo');
        Variable('L', 'ak', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_ak');
        Variable('L', 'dk', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_dk');
        Variable('L', 'd', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_d');
        Variable('L', 'mk', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_mk');
        Variable('L', 'g2', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_g2');
        Variable('L', 'gf', false, 'r');
        Is('O1/5[||Id|true|false];L4;S1;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_gf');
        Variable('L', 'v', false, 'r');
        Is('O0/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_v');
        Variable('L', 'vi', false, 'r');
        Is('O3/3[Id: 2..4||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_vi');
        Variable('L', 'vo', false, 'r');
        Is('O1/3[Id: 2..4||Id|true|false];L4;S2;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_vo');
        Variable('L', 'da', false, 'r');
        Is('O3/5[||Id|true|false];L4;S3;-;O0/5[||Id|true|false];L4;S0;-;', 'S_BR_L_da');
    end;
    local procedure Is(Expected: Text; Cell: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), Cell);
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVW Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 4 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Variable(Move: Text; Given: Text; Lookup: Boolean; Kind: Text)
    var
        P: Page "PVW SB";
        TP: TestPage "PVW SB";
        Row: Record "PVW Row";
        i: Integer;
        Run: Integer;
    begin
        Seed(0, Move);
        case Given of
            'b': begin Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fi': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fo': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'k': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'kfi': begin Row.SetCurrentKey(Grp); Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'kfo': begin Row.SetCurrentKey(Grp); Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'ak': begin Row.SetCurrentKey(Val); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'dk': begin Row.SetCurrentKey(Grp); Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'd': begin Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'mk': begin for i := 2 to 4 do begin Row.Get(i); Row.Mark(true); end; Row.MarkedOnly(true); Row.Get(3); P.SetRecord(Row); end;
            'g2': begin Row.FilterGroup(2); Row.SetRange(Id, 2, 4); Row.FilterGroup(0); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'gf': begin Row.SetRange(Grp, 25, 55); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'v': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); end;
            'vi': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'vo': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'da': begin Row.SetCurrentKey(Grp); Row.SetAscending(Grp, false); Log.Fill(Row, 3); P.SetRecord(Row); end;
        end;
        if Lookup then
            P.LookupMode(true);
        for Run := 1 to 2 do begin
            case Kind of
                'm': P.RunModal();
                'r': P.Run();
                't': begin TP.Trap(); P.Run(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
            end;
            Log.Add('-');
        end;
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVW SB")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVW SB")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
}
codeunit 96345 "PVW ST Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVW Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_RunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'ST_M_N_0');
        Variable('N', 'fi', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_M_N_fi');
        Variable('N', 'fo', false, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'ST_M_N_fo');
        Variable('N', 'k', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_M_N_k');
        Variable('N', 'ak', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_M_N_ak');
        Variable('N', 'dk', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_M_N_dk');
        Variable('N', 'v', false, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'ST_M_N_v');
        Variable('N', 'da', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_M_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_RunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'ST_M_L_0');
        Variable('L', 'fi', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_M_L_fi');
        Variable('L', 'fo', false, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'ST_M_L_fo');
        Variable('L', 'k', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_M_L_k');
        Variable('L', 'ak', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_M_L_ak');
        Variable('L', 'dk', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_M_L_dk');
        Variable('L', 'v', false, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'ST_M_L_v');
        Variable('L', 'da', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_M_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_Run_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'r');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_N_0');
        Variable('N', 'fi', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_N_fi');
        Variable('N', 'fo', false, 'r');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_N_fo');
        Variable('N', 'k', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_N_k');
        Variable('N', 'ak', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_N_ak');
        Variable('N', 'dk', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_N_dk');
        Variable('N', 'v', false, 'r');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_N_v');
        Variable('N', 'da', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_N_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_Run_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'r');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_L_0');
        Variable('L', 'fi', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_L_fi');
        Variable('L', 'fo', false, 'r');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_L_fo');
        Variable('L', 'k', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_L_k');
        Variable('L', 'ak', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_L_ak');
        Variable('L', 'dk', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_L_dk');
        Variable('L', 'v', false, 'r');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_L_v');
        Variable('L', 'da', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_R_L_da');
    end;
    [Test]
    procedure Temporary_TrapThenRun_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 't');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_N_0');
        Variable('N', 'fi', false, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_N_fi');
        Variable('N', 'fo', false, 't');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_N_fo');
        Variable('N', 'k', false, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_N_k');
        Variable('N', 'ak', false, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_N_ak');
        Variable('N', 'dk', false, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_N_dk');
        Variable('N', 'v', false, 't');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_N_v');
        Variable('N', 'da', false, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_N_da');
    end;
    [Test]
    procedure Temporary_TrapThenRun_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 't');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_L_0');
        Variable('L', 'fi', false, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_L_fi');
        Variable('L', 'fo', false, 't');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_L_fo');
        Variable('L', 'k', false, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_L_k');
        Variable('L', 'ak', false, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_L_ak');
        Variable('L', 'dk', false, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_L_dk');
        Variable('L', 'v', false, 't');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_L_v');
        Variable('L', 'da', false, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_T_L_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_LookupRunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', true, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'ST_LM_N_0');
        Variable('N', 'fi', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_LM_N_fi');
        Variable('N', 'fo', true, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'ST_LM_N_fo');
        Variable('N', 'k', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_LM_N_k');
        Variable('N', 'ak', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_LM_N_ak');
        Variable('N', 'dk', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_LM_N_dk');
        Variable('N', 'v', true, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'ST_LM_N_v');
        Variable('N', 'da', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_LM_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_LookupRunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', true, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'ST_LM_L_0');
        Variable('L', 'fi', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_LM_L_fi');
        Variable('L', 'fo', true, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'ST_LM_L_fo');
        Variable('L', 'k', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_LM_L_k');
        Variable('L', 'ak', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_LM_L_ak');
        Variable('L', 'dk', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_LM_L_dk');
        Variable('L', 'v', true, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'ST_LM_L_v');
        Variable('L', 'da', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_LM_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_LookupRun_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', true, 'r');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_N_0');
        Variable('N', 'fi', true, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_N_fi');
        Variable('N', 'fo', true, 'r');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_N_fo');
        Variable('N', 'k', true, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_N_k');
        Variable('N', 'ak', true, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_N_ak');
        Variable('N', 'dk', true, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_N_dk');
        Variable('N', 'v', true, 'r');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_N_v');
        Variable('N', 'da', true, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_N_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_LookupRun_OnOpenPageReadsLast()
    begin
        Variable('L', '0', true, 'r');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_L_0');
        Variable('L', 'fi', true, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_L_fi');
        Variable('L', 'fo', true, 'r');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_L_fo');
        Variable('L', 'k', true, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_L_k');
        Variable('L', 'ak', true, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_L_ak');
        Variable('L', 'dk', true, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_L_dk');
        Variable('L', 'v', true, 'r');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_L_v');
        Variable('L', 'da', true, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LR_L_da');
    end;
    [Test]
    procedure Temporary_LookupTrapThenRun_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', true, 't');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_N_0');
        Variable('N', 'fi', true, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_N_fi');
        Variable('N', 'fo', true, 't');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_N_fo');
        Variable('N', 'k', true, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_N_k');
        Variable('N', 'ak', true, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_N_ak');
        Variable('N', 'dk', true, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_N_dk');
        Variable('N', 'v', true, 't');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_N_v');
        Variable('N', 'da', true, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_N_da');
    end;
    [Test]
    procedure Temporary_LookupTrapThenRun_OnOpenPageReadsLast()
    begin
        Variable('L', '0', true, 't');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_L_0');
        Variable('L', 'fi', true, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_L_fi');
        Variable('L', 'fo', true, 't');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_L_fo');
        Variable('L', 'k', true, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_L_k');
        Variable('L', 'ak', true, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_L_ak');
        Variable('L', 'dk', true, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_L_dk');
        Variable('L', 'v', true, 't');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_L_v');
        Variable('L', 'da', true, 't');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_LT_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_PageRunById_OnOpenPageReadsNothing()
    begin
        Plain('PR', 'N', 0);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_PR_N_0');
        Plain('PR', 'N', 1);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_PR_N_1');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_PageRunById_OnOpenPageReadsLast()
    begin
        Plain('PR', 'L', 0);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_PR_L_0');
        Plain('PR', 'L', 1);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_PR_L_1');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_PageRunById_OnOpenPageReadsFirst()
    begin
        Plain('PR', 'F', 0);
        Is('O0/0[||Id|true|false];L0;S0;', 'ST_PR_F_0');
        Plain('PR', 'F', 1);
        Is('O0/0[||Id|true|false];L1;S1;', 'ST_PR_F_1');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_PageRunModalById_OnOpenPageReadsNothing()
    begin
        Plain('PM', 'N', 0);
        Is('O0/0[||Id|true|false];L4;S0;', 'ST_PM_N_0');
        Plain('PM', 'N', 1);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_PM_N_1');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_PageRunModalById_OnOpenPageReadsLast()
    begin
        Plain('PM', 'L', 0);
        Is('O0/0[||Id|true|false];L4;S0;', 'ST_PM_L_0');
        Plain('PM', 'L', 1);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_PM_L_1');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_PageRunModalById_OnOpenPageReadsFirst()
    begin
        Plain('PM', 'F', 0);
        Is('O0/0[||Id|true|false];L0;S0;', 'ST_PM_F_0');
        Plain('PM', 'F', 1);
        Is('O0/0[||Id|true|false];L1;S1;', 'ST_PM_F_1');
    end;
    [Test]
    procedure Temporary_OpenEdit_OnOpenPageReadsNothing()
    begin
        Plain('OE', 'N', 0);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_OE_N_0');
        Plain('OE', 'N', 1);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_OE_N_1');
    end;
    [Test]
    procedure Temporary_OpenEdit_OnOpenPageReadsLast()
    begin
        Plain('OE', 'L', 0);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_OE_L_0');
        Plain('OE', 'L', 1);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_OE_L_1');
    end;
    [Test]
    procedure Temporary_OpenEdit_OnOpenPageReadsFirst()
    begin
        Plain('OE', 'F', 0);
        Is('O0/0[||Id|true|false];L0;S0;', 'ST_OE_F_0');
        Plain('OE', 'F', 1);
        Is('O0/0[||Id|true|false];L1;S1;', 'ST_OE_F_1');
    end;
    [Test]
    procedure Temporary_OpenView_OnOpenPageReadsNothing()
    begin
        Plain('OV', 'N', 0);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_OV_N_0');
        Plain('OV', 'N', 1);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_OV_N_1');
    end;
    [Test]
    procedure Temporary_OpenView_OnOpenPageReadsLast()
    begin
        Plain('OV', 'L', 0);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_OV_L_0');
        Plain('OV', 'L', 1);
        Is('O0/0[||Id|true|false];L4;S4;', 'ST_OV_L_1');
    end;
    [Test]
    procedure Temporary_OpenView_OnOpenPageReadsFirst()
    begin
        Plain('OV', 'F', 0);
        Is('O0/0[||Id|true|false];L0;S0;', 'ST_OV_F_0');
        Plain('OV', 'F', 1);
        Is('O0/0[||Id|true|false];L1;S1;', 'ST_OV_F_1');
    end;
    local procedure Is(Expected: Text; Cell: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), Cell);
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVW Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 4 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Plain(Way: Text; Move: Text; FirstId: Integer)
    var
        TP: TestPage "PVW ST";
    begin
        Seed(FirstId, Move);
        case Way of
            'PR': Page.Run(Page::"PVW ST");
            'PM': Page.RunModal(Page::"PVW ST");
            'OE': begin TP.OpenEdit(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
            'OV': begin TP.OpenView(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
        end;
    end;
    local procedure Variable(Move: Text; Given: Text; Lookup: Boolean; Kind: Text)
    var
        P: Page "PVW ST";
        TP: TestPage "PVW ST";
        Row: Record "PVW Row";
        i: Integer;
        Run: Integer;
    begin
        Seed(0, Move);
        case Given of
            'fi': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fo': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'k': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'ak': begin Row.SetCurrentKey(Val); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'dk': begin Row.SetCurrentKey(Grp); Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'v': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); end;
            'da': begin Row.SetCurrentKey(Grp); Row.SetAscending(Grp, false); Log.Fill(Row, 3); P.SetRecord(Row); end;
        end;
        if Lookup then
            P.LookupMode(true);
        for Run := 1 to 2 do begin
            case Kind of
                'm': P.RunModal();
                'r': P.Run();
                't': begin TP.Trap(); P.Run(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
            end;
            Log.Add('-');
        end;
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVW ST")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVW ST")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
}
codeunit 96346 "PVW STF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVW Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_OnFindRecord_RunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'ST_FM_N_0');
        Variable('N', 'fi', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_FM_N_fi');
        Variable('N', 'fo', false, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'ST_FM_N_fo');
        Variable('N', 'k', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_FM_N_k');
        Variable('N', 'ak', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_FM_N_ak');
        Variable('N', 'dk', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_FM_N_dk');
        Variable('N', 'v', false, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'ST_FM_N_v');
        Variable('N', 'da', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_FM_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_OnFindRecord_RunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'ST_FM_L_0');
        Variable('L', 'fi', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_FM_L_fi');
        Variable('L', 'fo', false, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'ST_FM_L_fo');
        Variable('L', 'k', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_FM_L_k');
        Variable('L', 'ak', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_FM_L_ak');
        Variable('L', 'dk', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_FM_L_dk');
        Variable('L', 'v', false, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'ST_FM_L_v');
        Variable('L', 'da', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_FM_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_OnFindRecord_Run_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'r');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_N_0');
        Variable('N', 'fi', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_N_fi');
        Variable('N', 'fo', false, 'r');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_N_fo');
        Variable('N', 'k', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_N_k');
        Variable('N', 'ak', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_N_ak');
        Variable('N', 'dk', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_N_dk');
        Variable('N', 'v', false, 'r');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_N_v');
        Variable('N', 'da', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_N_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_OnFindRecord_Run_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'r');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_L_0');
        Variable('L', 'fi', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_L_fi');
        Variable('L', 'fo', false, 'r');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_L_fo');
        Variable('L', 'k', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_L_k');
        Variable('L', 'ak', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_L_ak');
        Variable('L', 'dk', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_L_dk');
        Variable('L', 'v', false, 'r');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_L_v');
        Variable('L', 'da', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_FR_L_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_OnFindRecord_LookupRunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', true, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'ST_LFM_N_0');
        Variable('N', 'fi', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_LFM_N_fi');
        Variable('N', 'fo', true, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'ST_LFM_N_fo');
        Variable('N', 'k', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_LFM_N_k');
        Variable('N', 'ak', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_LFM_N_ak');
        Variable('N', 'dk', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_LFM_N_dk');
        Variable('N', 'v', true, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'ST_LFM_N_v');
        Variable('N', 'da', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_LFM_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_OnFindRecord_LookupRunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', true, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'ST_LFM_L_0');
        Variable('L', 'fi', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_LFM_L_fi');
        Variable('L', 'fo', true, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'ST_LFM_L_fo');
        Variable('L', 'k', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_LFM_L_k');
        Variable('L', 'ak', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_LFM_L_ak');
        Variable('L', 'dk', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_LFM_L_dk');
        Variable('L', 'v', true, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'ST_LFM_L_v');
        Variable('L', 'da', true, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_LFM_L_da');
    end;
    local procedure Is(Expected: Text; Cell: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), Cell);
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVW Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 4 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Variable(Move: Text; Given: Text; Lookup: Boolean; Kind: Text)
    var
        P: Page "PVW STF";
        TP: TestPage "PVW STF";
        Row: Record "PVW Row";
        i: Integer;
        Run: Integer;
    begin
        Seed(0, Move);
        case Given of
            'fi': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fo': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'k': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'ak': begin Row.SetCurrentKey(Val); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'dk': begin Row.SetCurrentKey(Grp); Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'v': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); end;
            'da': begin Row.SetCurrentKey(Grp); Row.SetAscending(Grp, false); Log.Fill(Row, 3); P.SetRecord(Row); end;
        end;
        if Lookup then
            P.LookupMode(true);
        for Run := 1 to 2 do begin
            case Kind of
                'm': P.RunModal();
                'r': P.Run();
                't': begin TP.Trap(); P.Run(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
            end;
            Log.Add('-');
        end;
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVW STF")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVW STF")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
}
codeunit 96347 "PVW STN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVW Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_OnNextRecord_RunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'ST_NM_N_0');
        Variable('N', 'fi', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_NM_N_fi');
        Variable('N', 'fo', false, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'ST_NM_N_fo');
        Variable('N', 'k', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_NM_N_k');
        Variable('N', 'ak', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_NM_N_ak');
        Variable('N', 'dk', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_NM_N_dk');
        Variable('N', 'v', false, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'ST_NM_N_v');
        Variable('N', 'da', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_NM_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_OnNextRecord_RunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'ST_NM_L_0');
        Variable('L', 'fi', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_NM_L_fi');
        Variable('L', 'fo', false, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'ST_NM_L_fo');
        Variable('L', 'k', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_NM_L_k');
        Variable('L', 'ak', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_NM_L_ak');
        Variable('L', 'dk', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_NM_L_dk');
        Variable('L', 'v', false, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'ST_NM_L_v');
        Variable('L', 'da', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_NM_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_OnNextRecord_Run_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'r');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_N_0');
        Variable('N', 'fi', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_N_fi');
        Variable('N', 'fo', false, 'r');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_N_fo');
        Variable('N', 'k', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_N_k');
        Variable('N', 'ak', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_N_ak');
        Variable('N', 'dk', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_N_dk');
        Variable('N', 'v', false, 'r');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_N_v');
        Variable('N', 'da', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_N_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_OnNextRecord_Run_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'r');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_L_0');
        Variable('L', 'fi', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_L_fi');
        Variable('L', 'fo', false, 'r');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_L_fo');
        Variable('L', 'k', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_L_k');
        Variable('L', 'ak', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_L_ak');
        Variable('L', 'dk', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_L_dk');
        Variable('L', 'v', false, 'r');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_L_v');
        Variable('L', 'da', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_NR_L_da');
    end;
    local procedure Is(Expected: Text; Cell: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), Cell);
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVW Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 4 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Variable(Move: Text; Given: Text; Lookup: Boolean; Kind: Text)
    var
        P: Page "PVW STN";
        TP: TestPage "PVW STN";
        Row: Record "PVW Row";
        i: Integer;
        Run: Integer;
    begin
        Seed(0, Move);
        case Given of
            'fi': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fo': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'k': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'ak': begin Row.SetCurrentKey(Val); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'dk': begin Row.SetCurrentKey(Grp); Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'v': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); end;
            'da': begin Row.SetCurrentKey(Grp); Row.SetAscending(Grp, false); Log.Fill(Row, 3); P.SetRecord(Row); end;
        end;
        if Lookup then
            P.LookupMode(true);
        for Run := 1 to 2 do begin
            case Kind of
                'm': P.RunModal();
                'r': P.Run();
                't': begin TP.Trap(); P.Run(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
            end;
            Log.Add('-');
        end;
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVW STN")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVW STN")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
}
codeunit 96348 "PVW STB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Log: Codeunit "PVW Log";
        Assert: Codeunit Assert;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_BothFindTriggers_RunModal_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L0;S0;-;', 'ST_BM_N_0');
        Variable('N', 'fi', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_BM_N_fi');
        Variable('N', 'fo', false, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L1;S1;-;', 'ST_BM_N_fo');
        Variable('N', 'k', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_BM_N_k');
        Variable('N', 'ak', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_BM_N_ak');
        Variable('N', 'dk', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_BM_N_dk');
        Variable('N', 'v', false, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L2;S2;-;', 'ST_BM_N_v');
        Variable('N', 'da', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L3;S3;-;', 'ST_BM_N_da');
    end;
    [Test]
    [HandlerFunctions('ModalH')]
    procedure Temporary_BothFindTriggers_RunModal_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'm');
        Is('O0/0[||Id|true|false];L4;S0;-;O0/5[||Id|true|false];L4;S0;-;', 'ST_BM_L_0');
        Variable('L', 'fi', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_BM_L_fi');
        Variable('L', 'fo', false, 'm');
        Is('O1/0[||Id|true|false];L4;S1;-;O1/5[||Id|true|false];L4;S1;-;', 'ST_BM_L_fo');
        Variable('L', 'k', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_BM_L_k');
        Variable('L', 'ak', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_BM_L_ak');
        Variable('L', 'dk', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_BM_L_dk');
        Variable('L', 'v', false, 'm');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S2;-;O2/3[Id: 2..4||Id|true|false];L4;S2;-;', 'ST_BM_L_v');
        Variable('L', 'da', false, 'm');
        Is('O3/0[||Id|true|false];L4;S3;-;O3/5[||Id|true|false];L4;S3;-;', 'ST_BM_L_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_BothFindTriggers_Run_OnOpenPageReadsNothing()
    begin
        Variable('N', '0', false, 'r');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_N_0');
        Variable('N', 'fi', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_N_fi');
        Variable('N', 'fo', false, 'r');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_N_fo');
        Variable('N', 'k', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_N_k');
        Variable('N', 'ak', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_N_ak');
        Variable('N', 'dk', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_N_dk');
        Variable('N', 'v', false, 'r');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_N_v');
        Variable('N', 'da', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_N_da');
    end;
    [Test]
    [HandlerFunctions('RunH')]
    procedure Temporary_BothFindTriggers_Run_OnOpenPageReadsLast()
    begin
        Variable('L', '0', false, 'r');
        Is('O0/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_L_0');
        Variable('L', 'fi', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_L_fi');
        Variable('L', 'fo', false, 'r');
        Is('O1/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_L_fo');
        Variable('L', 'k', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_L_k');
        Variable('L', 'ak', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_L_ak');
        Variable('L', 'dk', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_L_dk');
        Variable('L', 'v', false, 'r');
        Is('O0/0[Id: 2..4||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_L_v');
        Variable('L', 'da', false, 'r');
        Is('O3/0[||Id|true|false];L4;S4;-;O0/0[||Id|true|false];L4;S4;-;', 'ST_BR_L_da');
    end;
    local procedure Is(Expected: Text; Cell: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), Cell);
    end;
    local procedure Seed(FirstId: Integer; Move: Text)
    var
        Row: Record "PVW Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := FirstId to 4 do begin
            Log.Fill(Row, i);
            Row.Insert();
        end;
        Log.Start(Move, FirstId);
    end;
    local procedure Variable(Move: Text; Given: Text; Lookup: Boolean; Kind: Text)
    var
        P: Page "PVW STB";
        TP: TestPage "PVW STB";
        Row: Record "PVW Row";
        i: Integer;
        Run: Integer;
    begin
        Seed(0, Move);
        case Given of
            'fi': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'fo': begin Row.SetRange(Id, 2, 4); Log.Fill(Row, 1); P.SetRecord(Row); end;
            'k': begin Row.SetCurrentKey(Grp); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'ak': begin Row.SetCurrentKey(Val); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'dk': begin Row.SetCurrentKey(Grp); Row.Ascending(false); Log.Fill(Row, 3); P.SetRecord(Row); end;
            'v': begin Row.SetRange(Id, 2, 4); P.SetTableView(Row); end;
            'da': begin Row.SetCurrentKey(Grp); Row.SetAscending(Grp, false); Log.Fill(Row, 3); P.SetRecord(Row); end;
        end;
        if Lookup then
            P.LookupMode(true);
        for Run := 1 to 2 do begin
            case Kind of
                'm': P.RunModal();
                'r': P.Run();
                't': begin TP.Trap(); P.Run(); Log.Add('S' + TP.IdCtl.Value()); TP.Close(); end;
            end;
            Log.Add('-');
        end;
    end;
    [ModalPageHandler]
    procedure ModalH(var P: TestPage "PVW STB")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
    [PageHandler]
    procedure RunH(var P: TestPage "PVW STB")
    begin
        Log.Add('S' + P.IdCtl.Value());
    end;
}
