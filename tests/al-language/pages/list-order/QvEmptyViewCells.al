// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: ALT Shape 26, LT AI Log Mgt (AiFixtures.al); page 87341 and test codeunit 87342 here
// local object: the page shape (a List with OnAfterGetCurrRecord only and header fields outside the repeater) is what the cells measure
// Probe: writer QV, cells beside the QV matrix of open corpus PR 1962 (al-runner PR 10344, review round 1). A List opened for view on
//   an empty view (OnOpenPage filters Qty = 0, no row has it). A header field (a page global outside the repeater) is written and its
//   OnValidate calls CurrPage.Update(false); which row the page shows after it, and which triggers run. One fact changes from the
//   1962 cell QV_View_G0_Curr_Two per cell:
//   - QV_View_G0_Curr_Many: the new view has 25 rows (more than one window of 20 rows); Next walked past row 20, Last, First.
//   - QV_View_G0_Curr_Lookup_Two: the value comes from TestPage Lookup; the field's OnLookup writes Text := '2' and returns true.
//   - QV_View_G0_Curr_Lookup_One / QV_View_G0_Curr_Lookup_Many (runner issue 10361): as Lookup_Two, but the view of Qty 2 has 1 row
//     (R1003 deleted) or 25 rows (R2001 - R2023 added, more than one window of 20 rows); they also walk 24 Next and call Last.
//   - QV_View_G0_Curr_Stored_Two: the filters stay as they were; the OnValidate inserts two rows (through a second record variable)
//     that pass them.
// Log format as AiFixtures.al: O = OnOpenPage, C:<no> = OnAfterGetCurrRecord, L = the header field's OnLookup, A:filter / A:insert /
//   A:done = the header field's OnValidate before / after CurrPage.Update.
// Values: measured as a standalone app on a local BC 28.5 (the same objects); the corpus CI on BC 27.5, 28.5 and 29.0 decides.
// BC versions: 27.0+

page 87341 "LT QV Empty Curr Cells"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ALT Shape 26";
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(QtyFilter; QtyFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilter);
                    end;
                }
                field(QtyLookup; QtyLookup)
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    var
                        Log: Codeunit "LT AI Log Mgt";
                    begin
                        Log.Add('L');
                        Text := '2';
                        exit(true);
                    end;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyLookup);
                    end;
                }
                field(AddRows; AddRows)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "LT AI Log Mgt";
                        Row: Record "ALT Shape 26";
                    begin
                        Log.Add('A:insert');
                        Row.Init();
                        Row."No." := 'R3001';
                        Row.Qty := CurrentQty;
                        Row.Insert();
                        Row.Init();
                        Row."No." := 'R3002';
                        Row.Qty := CurrentQty;
                        Row.Insert();
                        CurrPage.Update(false);
                        Log.Add('A:done');
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('O');
        Rec.SetRange(Qty, CurrentQty);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        QtyFilter: Integer;
        QtyLookup: Integer;
        AddRows: Integer;
        CurrentQty: Integer;

    local procedure ApplyQty(NewQty: Integer)
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('A:filter');
        CurrentQty := NewQty;
        Rec.SetRange(Qty, NewQty);
        CurrPage.Update(false);
        Log.Add('A:done');
    end;
}

codeunit 87342 "LT QV Empty View Cells"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure QV_View_G0_Curr_Many()
    var
        Log: Codeunit "LT AI Log Mgt";
        Row: Record "ALT Shape 26";
        P: TestPage "LT QV Empty Curr Cells";
        i: Integer;
        Walk: Text;
    begin
        Initialize();
        for i := 1 to 25 do
            AddRow('R' + Format(2000 + i), 5);
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('open_current', P.NoCtl.Value());
        Log.Clear();
        P.QtyFilter.SetValue(5);
        Observer.Observe('update', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        Log.Clear();
        for i := 1 to 20 do
            Walk += Format(P.Next()) + ',';
        Observer.Observe('next20', Walk + '|' + P.NoCtl.Value() + '|' + Log.Dump());
        Log.Clear();
        Observer.Observe('last', Format(P.Last()) + '|' + P.NoCtl.Value() + '|' + Log.Dump());
        Log.Clear();
        Observer.Observe('first', Format(P.First()) + '|' + P.NoCtl.Value() + '|' + Log.Dump());
        P.Close();
        Observer.Observe('stored', Format(Row.Count()));
        Observer.Expect('open', 'O');
        Observer.Expect('open_current', '');
        Observer.Expect('update', 'A:filter;A:done;C:R2001');
        Observer.Expect('current', 'R2001');
        Observer.Expect('next20', 'Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,|R2021|C:R2002;C:R2003;C:R2004;C:R2005;C:R2006;C:R2007;C:R2008;C:R2009;C:R2010;C:R2011;C:R2012;C:R2013;C:R2014;C:R2015;C:R2016;C:R2017;C:R2018;C:R2019;C:R2020;C:R2021');
        Observer.Expect('last', 'Yes|R2025|C:R2025');
        Observer.Expect('first', 'Yes|R2001|C:R2001');
        Observer.Expect('stored', '32');
        Observer.Verify();
    end;

    [Test]
    procedure QV_View_G0_Curr_Lookup_Two()
    var
        Log: Codeunit "LT AI Log Mgt";
        Row: Record "ALT Shape 26";
        P: TestPage "LT QV Empty Curr Cells";
    begin
        Initialize();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('open_current', P.NoCtl.Value());
        Log.Clear();
        P.QtyLookup.Lookup();
        Observer.Observe('update', Log.Dump());
        Observer.Observe('control', P.QtyLookup.Value());
        Observer.Observe('current', P.NoCtl.Value());
        Log.Clear();
        Observer.Observe('next', Format(P.Next()) + '|' + P.NoCtl.Value() + '|' + Log.Dump());
        Observer.Observe('first', Format(P.First()) + '|' + P.NoCtl.Value());
        P.Close();
        Observer.Observe('stored', Format(Row.Count()));
        Observer.Expect('open', 'O');
        Observer.Expect('open_current', '');
        Observer.Expect('update', 'L;A:filter;A:done');
        Observer.Expect('control', '2');
        Observer.Expect('current', '');
        Observer.Expect('next', 'No|R1002|C:R1002');
        Observer.Expect('first', 'Yes|R1002');
        Observer.Expect('stored', '7');
        Observer.Verify();
    end;

    [Test]
    procedure QV_View_G0_Curr_Stored_Two()
    var
        Log: Codeunit "LT AI Log Mgt";
        Row: Record "ALT Shape 26";
        P: TestPage "LT QV Empty Curr Cells";
    begin
        Initialize();
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('open_current', P.NoCtl.Value());
        Log.Clear();
        P.AddRows.SetValue(1);
        Observer.Observe('update', Log.Dump());
        Observer.Observe('current', P.NoCtl.Value());
        Log.Clear();
        Observer.Observe('next', Format(P.Next()) + '|' + P.NoCtl.Value() + '|' + Log.Dump());
        Observer.Observe('first', Format(P.First()) + '|' + P.NoCtl.Value());
        P.Close();
        Observer.Observe('stored', Format(Row.Count()));
        Observer.Expect('open', 'O');
        Observer.Expect('open_current', '');
        Observer.Expect('update', 'A:insert;A:done;C:R3001');
        Observer.Expect('current', 'R3001');
        Observer.Expect('next', 'Yes|R3002|C:R3002');
        Observer.Expect('first', 'Yes|R3001');
        Observer.Expect('stored', '9');
        Observer.Verify();
    end;

    [Test]
    procedure QV_View_G0_Curr_Lookup_One()
    var
        Row: Record "ALT Shape 26";
    begin
        Initialize();
        Row.Get('R1003');
        Row.Delete();
        LookupCell();
        Observer.Observe('stored', Format(Row.Count()));
        Observer.Expect('open', 'O');
        Observer.Expect('open_current', '');
        Observer.Expect('update', 'L;A:filter;A:done');
        Observer.Expect('control', '2');
        Observer.Expect('current', '');
        Observer.Expect('next', 'No|R1002|C:R1002');
        Observer.Expect('first', 'Yes|R1002|');
        Observer.Expect('walk24', 'No,No,No,No,No,No,No,No,No,No,No,No,No,No,No,No,No,No,No,No,No,No,No,No,|R1002|');
        Observer.Expect('last', 'Yes|R1002|');
        Observer.Expect('stored', '6');
        Observer.Verify();
    end;

    [Test]
    procedure QV_View_G0_Curr_Lookup_Many()
    var
        Row: Record "ALT Shape 26";
        i: Integer;
    begin
        Initialize();
        for i := 1 to 23 do
            AddRow('R' + Format(2000 + i), 2);
        LookupCell();
        Observer.Observe('stored', Format(Row.Count()));
        Observer.Expect('open', 'O');
        Observer.Expect('open_current', '');
        Observer.Expect('update', 'L;A:filter;A:done');
        Observer.Expect('control', '2');
        Observer.Expect('current', '');
        Observer.Expect('next', 'No|R1002|C:R1002');
        Observer.Expect('first', 'Yes|R1002|');
        Observer.Expect('walk24', 'Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,Yes,|R2023|C:R1003;C:R2001;C:R2002;C:R2003;C:R2004;C:R2005;C:R2006;C:R2007;C:R2008;C:R2009;C:R2010;C:R2011;C:R2012;C:R2013;C:R2014;C:R2015;C:R2016;C:R2017;C:R2018;C:R2019;C:R2020;C:R2021;C:R2022;C:R2023');
        Observer.Expect('last', 'Yes|R2023|');
        Observer.Expect('stored', '30');
        Observer.Verify();
    end;

    // The Lookup_Two steps on the page, then Next, First, 24 Next and Last, each with the triggers it ran.
    local procedure LookupCell()
    var
        Log: Codeunit "LT AI Log Mgt";
        P: TestPage "LT QV Empty Curr Cells";
        i: Integer;
        Walk: Text;
    begin
        Log.Clear();
        P.OpenView();
        Observer.Observe('open', Log.Dump());
        Observer.Observe('open_current', P.NoCtl.Value());
        Log.Clear();
        P.QtyLookup.Lookup();
        Observer.Observe('update', Log.Dump());
        Observer.Observe('control', P.QtyLookup.Value());
        Observer.Observe('current', P.NoCtl.Value());
        Log.Clear();
        Observer.Observe('next', Format(P.Next()) + '|' + P.NoCtl.Value() + '|' + Log.Dump());
        Log.Clear();
        Observer.Observe('first', Format(P.First()) + '|' + P.NoCtl.Value() + '|' + Log.Dump());
        Log.Clear();
        for i := 1 to 24 do
            Walk += Format(P.Next()) + ',';
        Observer.Observe('walk24', Walk + '|' + P.NoCtl.Value() + '|' + Log.Dump());
        Log.Clear();
        Observer.Observe('last', Format(P.Last()) + '|' + P.NoCtl.Value() + '|' + Log.Dump());
        P.Close();
    end;

    // No rows but the seven of the 1962 cells (QvSeed there: R1001 Qty 1, R1002 - R1003 Qty 2, R1004 - R1007 Qty 4), an empty log
    // and no start key.
    local procedure Initialize()
    var
        Row: Record "ALT Shape 26";
        Log: Codeunit "LT AI Log Mgt";
    begin
        Row.DeleteAll();
        Log.Clear();
        Log.SetStartKey('');
        AddRow('R1001', 1);
        AddRow('R1002', 2);
        AddRow('R1003', 2);
        AddRow('R1004', 4);
        AddRow('R1005', 4);
        AddRow('R1006', 4);
        AddRow('R1007', 4);
    end;

    local procedure AddRow(No: Code[20]; Qty: Integer)
    var
        Row: Record "ALT Shape 26";
    begin
        Row.Init();
        Row."No." := No;
        Row.Qty := Qty;
        Row.Insert();
    end;
}
