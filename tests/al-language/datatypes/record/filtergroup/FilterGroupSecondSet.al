// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects tables 72150-72155, codeunits 72650-72651
// Probe: a second Record variable sets a filter in filter group 1 on a table whose group 1 filter another variable of the same table already
//   set, in the same session (the shape of an app's Company Triggers that run in the second company of an install session; see
//   datatypes/record/filtergroup/G1sSecondSetInstall.al). Next to FilterGroupOtherVariable.al, which measured what a variable that never set a filter reads.
//   Variable A sets Qty >= 3 (FilterGroup(1); SetFilter; FilterGroup(0)). Then a new variable B of the table sets, in group 1, the same filter,
//   or Qty >= 5, or Qty <= 4. Six rows (Qty 1 to 6); a table with DataPerCompany = true and one with DataPerCompany = false; a database
//   record (not temporary). Every read is: GetFilters and GetFilter(Qty) in group 0 and in group 1, and Count with group 0 and with group 1
//   selected, on the variable P (existing before A), A, B, C (new after B) and a variable created in the reading call.
// Result (BC 27.5, 28.5, 29.0 give the same; the Expect lines are what BC did):
//   - the second SetFilter in group 1 REPLACES the first: it neither intersects nor adds a second filter. After B set Qty >= 5, every variable,
//     A's own and P's included, reads Qty: >=5 and Count 2; after B set Qty <= 4, every variable reads Qty: <=4 and Count 4 (rows 1 to 4,
//     not the empty intersection); after B set the same filter, nothing changes (Qty: >=3, Count 4).
//   - the filters of group 0 stay empty and Count is the same with group 0 and with group 1 selected.
//   - the same for DataPerCompany = true and false.
// Observation form: every test ends in Verify(); the values are what BC produced.
// BC versions: 27 - 29

table 72150 "LT G2 TSCS Item"
{
    DataClassification = SystemMetadata;
    DataPerCompany = true;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}


table 72151 "LT G2 TSCD Item"
{
    DataClassification = SystemMetadata;
    DataPerCompany = true;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}


table 72152 "LT G2 TSCJ Item"
{
    DataClassification = SystemMetadata;
    DataPerCompany = true;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}


table 72153 "LT G2 TSGS Item"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}


table 72154 "LT G2 TSGD Item"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}


table 72155 "LT G2 TSGJ Item"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Qty; Integer) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}


codeunit 72650 "LT G2 TS Helper"
{

    procedure SeedTSCS()
    var
        R: Record "LT G2 TSCS Item";
        N: Integer;
    begin
        for N := 1 to 6 do begin
            R.Init();
            R."No." := Format(N);
            R.Qty := N;
            if R.Insert() then;
        end;
    end;

    // Filters and counts a record reads: the filters of group 0 and group 1 as GetFilters and GetFilter(Qty), and Count with group 0 and with group 1 selected.
    procedure SeenTSCS(var R: Record "LT G2 TSCS Item"): Text
    var
        G0F: Text;
        G0Q: Text;
        G1F: Text;
        G1Q: Text;
        N0: Integer;
        N1: Integer;
    begin
        R.FilterGroup(0);
        G0F := R.GetFilters();
        G0Q := R.GetFilter(Qty);
        N0 := R.Count();
        R.FilterGroup(1);
        G1F := R.GetFilters();
        G1Q := R.GetFilter(Qty);
        N1 := R.Count();
        R.FilterGroup(0);
        exit(StrSubstNo('g0f=%1;g0q=%2;n0=%3;g1f=%4;g1q=%5;n1=%6', G0F, G0Q, N0, G1F, G1Q, N1));
    end;

    // The same through a record variable that is new in this call.
    procedure FreshTSCS(): Text
    var
        R: Record "LT G2 TSCS Item";
    begin
        exit(SeenTSCS(R));
    end;


    procedure SeedTSCD()
    var
        R: Record "LT G2 TSCD Item";
        N: Integer;
    begin
        for N := 1 to 6 do begin
            R.Init();
            R."No." := Format(N);
            R.Qty := N;
            if R.Insert() then;
        end;
    end;

    // Filters and counts a record reads: the filters of group 0 and group 1 as GetFilters and GetFilter(Qty), and Count with group 0 and with group 1 selected.
    procedure SeenTSCD(var R: Record "LT G2 TSCD Item"): Text
    var
        G0F: Text;
        G0Q: Text;
        G1F: Text;
        G1Q: Text;
        N0: Integer;
        N1: Integer;
    begin
        R.FilterGroup(0);
        G0F := R.GetFilters();
        G0Q := R.GetFilter(Qty);
        N0 := R.Count();
        R.FilterGroup(1);
        G1F := R.GetFilters();
        G1Q := R.GetFilter(Qty);
        N1 := R.Count();
        R.FilterGroup(0);
        exit(StrSubstNo('g0f=%1;g0q=%2;n0=%3;g1f=%4;g1q=%5;n1=%6', G0F, G0Q, N0, G1F, G1Q, N1));
    end;

    // The same through a record variable that is new in this call.
    procedure FreshTSCD(): Text
    var
        R: Record "LT G2 TSCD Item";
    begin
        exit(SeenTSCD(R));
    end;


    procedure SeedTSCJ()
    var
        R: Record "LT G2 TSCJ Item";
        N: Integer;
    begin
        for N := 1 to 6 do begin
            R.Init();
            R."No." := Format(N);
            R.Qty := N;
            if R.Insert() then;
        end;
    end;

    // Filters and counts a record reads: the filters of group 0 and group 1 as GetFilters and GetFilter(Qty), and Count with group 0 and with group 1 selected.
    procedure SeenTSCJ(var R: Record "LT G2 TSCJ Item"): Text
    var
        G0F: Text;
        G0Q: Text;
        G1F: Text;
        G1Q: Text;
        N0: Integer;
        N1: Integer;
    begin
        R.FilterGroup(0);
        G0F := R.GetFilters();
        G0Q := R.GetFilter(Qty);
        N0 := R.Count();
        R.FilterGroup(1);
        G1F := R.GetFilters();
        G1Q := R.GetFilter(Qty);
        N1 := R.Count();
        R.FilterGroup(0);
        exit(StrSubstNo('g0f=%1;g0q=%2;n0=%3;g1f=%4;g1q=%5;n1=%6', G0F, G0Q, N0, G1F, G1Q, N1));
    end;

    // The same through a record variable that is new in this call.
    procedure FreshTSCJ(): Text
    var
        R: Record "LT G2 TSCJ Item";
    begin
        exit(SeenTSCJ(R));
    end;


    procedure SeedTSGS()
    var
        R: Record "LT G2 TSGS Item";
        N: Integer;
    begin
        for N := 1 to 6 do begin
            R.Init();
            R."No." := Format(N);
            R.Qty := N;
            if R.Insert() then;
        end;
    end;

    // Filters and counts a record reads: the filters of group 0 and group 1 as GetFilters and GetFilter(Qty), and Count with group 0 and with group 1 selected.
    procedure SeenTSGS(var R: Record "LT G2 TSGS Item"): Text
    var
        G0F: Text;
        G0Q: Text;
        G1F: Text;
        G1Q: Text;
        N0: Integer;
        N1: Integer;
    begin
        R.FilterGroup(0);
        G0F := R.GetFilters();
        G0Q := R.GetFilter(Qty);
        N0 := R.Count();
        R.FilterGroup(1);
        G1F := R.GetFilters();
        G1Q := R.GetFilter(Qty);
        N1 := R.Count();
        R.FilterGroup(0);
        exit(StrSubstNo('g0f=%1;g0q=%2;n0=%3;g1f=%4;g1q=%5;n1=%6', G0F, G0Q, N0, G1F, G1Q, N1));
    end;

    // The same through a record variable that is new in this call.
    procedure FreshTSGS(): Text
    var
        R: Record "LT G2 TSGS Item";
    begin
        exit(SeenTSGS(R));
    end;


    procedure SeedTSGD()
    var
        R: Record "LT G2 TSGD Item";
        N: Integer;
    begin
        for N := 1 to 6 do begin
            R.Init();
            R."No." := Format(N);
            R.Qty := N;
            if R.Insert() then;
        end;
    end;

    // Filters and counts a record reads: the filters of group 0 and group 1 as GetFilters and GetFilter(Qty), and Count with group 0 and with group 1 selected.
    procedure SeenTSGD(var R: Record "LT G2 TSGD Item"): Text
    var
        G0F: Text;
        G0Q: Text;
        G1F: Text;
        G1Q: Text;
        N0: Integer;
        N1: Integer;
    begin
        R.FilterGroup(0);
        G0F := R.GetFilters();
        G0Q := R.GetFilter(Qty);
        N0 := R.Count();
        R.FilterGroup(1);
        G1F := R.GetFilters();
        G1Q := R.GetFilter(Qty);
        N1 := R.Count();
        R.FilterGroup(0);
        exit(StrSubstNo('g0f=%1;g0q=%2;n0=%3;g1f=%4;g1q=%5;n1=%6', G0F, G0Q, N0, G1F, G1Q, N1));
    end;

    // The same through a record variable that is new in this call.
    procedure FreshTSGD(): Text
    var
        R: Record "LT G2 TSGD Item";
    begin
        exit(SeenTSGD(R));
    end;


    procedure SeedTSGJ()
    var
        R: Record "LT G2 TSGJ Item";
        N: Integer;
    begin
        for N := 1 to 6 do begin
            R.Init();
            R."No." := Format(N);
            R.Qty := N;
            if R.Insert() then;
        end;
    end;

    // Filters and counts a record reads: the filters of group 0 and group 1 as GetFilters and GetFilter(Qty), and Count with group 0 and with group 1 selected.
    procedure SeenTSGJ(var R: Record "LT G2 TSGJ Item"): Text
    var
        G0F: Text;
        G0Q: Text;
        G1F: Text;
        G1Q: Text;
        N0: Integer;
        N1: Integer;
    begin
        R.FilterGroup(0);
        G0F := R.GetFilters();
        G0Q := R.GetFilter(Qty);
        N0 := R.Count();
        R.FilterGroup(1);
        G1F := R.GetFilters();
        G1Q := R.GetFilter(Qty);
        N1 := R.Count();
        R.FilterGroup(0);
        exit(StrSubstNo('g0f=%1;g0q=%2;n0=%3;g1f=%4;g1q=%5;n1=%6', G0F, G0Q, N0, G1F, G1Q, N1));
    end;

    // The same through a record variable that is new in this call.
    procedure FreshTSGJ(): Text
    var
        R: Record "LT G2 TSGJ Item";
    begin
        exit(SeenTSGJ(R));
    end;

}

codeunit 72651 "LT G2 Second Set Test Session"
{
    Subtype = Test;
    TestPermissions = Disabled;


    [Test]
    procedure SecondSet_PerCompany_Same()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 TS Helper";
        A: Record "LT G2 TSCS Item";
        B: Record "LT G2 TSCS Item";
        C: Record "LT G2 TSCS Item";
        P: Record "LT G2 TSCS Item";
    begin
        Helper.SeedTSCS();
        Observer.Observe('P before any set', Helper.SeenTSCS(P));
        A.FilterGroup(1);
        A.SetFilter(Qty, '>=3');
        A.FilterGroup(0);
        Observer.Observe('A after A', Helper.SeenTSCS(A));
        Observer.Observe('P after A', Helper.SeenTSCS(P));
        Observer.Observe('fresh after A', Helper.FreshTSCS());
        B.FilterGroup(1);
        B.SetFilter(Qty, '>=3');
        B.FilterGroup(0);
        Observer.Observe('B after B', Helper.SeenTSCS(B));
        Observer.Observe('A after B', Helper.SeenTSCS(A));
        Observer.Observe('P after B', Helper.SeenTSCS(P));
        Observer.Observe('C after B', Helper.SeenTSCS(C));
        Observer.Observe('fresh after B', Helper.FreshTSCS());
        Observer.Expect('P before any set', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('A after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('P after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('fresh after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('B after B', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('A after B', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('P after B', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('C after B', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('fresh after B', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_PerCompany_Diff()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 TS Helper";
        A: Record "LT G2 TSCD Item";
        B: Record "LT G2 TSCD Item";
        C: Record "LT G2 TSCD Item";
        P: Record "LT G2 TSCD Item";
    begin
        Helper.SeedTSCD();
        Observer.Observe('P before any set', Helper.SeenTSCD(P));
        A.FilterGroup(1);
        A.SetFilter(Qty, '>=3');
        A.FilterGroup(0);
        Observer.Observe('A after A', Helper.SeenTSCD(A));
        Observer.Observe('P after A', Helper.SeenTSCD(P));
        Observer.Observe('fresh after A', Helper.FreshTSCD());
        B.FilterGroup(1);
        B.SetFilter(Qty, '>=5');
        B.FilterGroup(0);
        Observer.Observe('B after B', Helper.SeenTSCD(B));
        Observer.Observe('A after B', Helper.SeenTSCD(A));
        Observer.Observe('P after B', Helper.SeenTSCD(P));
        Observer.Observe('C after B', Helper.SeenTSCD(C));
        Observer.Observe('fresh after B', Helper.FreshTSCD());
        Observer.Expect('P before any set', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('A after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('P after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('fresh after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('B after B', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('A after B', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('P after B', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('C after B', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('fresh after B', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_PerCompany_Disjoint()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 TS Helper";
        A: Record "LT G2 TSCJ Item";
        B: Record "LT G2 TSCJ Item";
        C: Record "LT G2 TSCJ Item";
        P: Record "LT G2 TSCJ Item";
    begin
        Helper.SeedTSCJ();
        Observer.Observe('P before any set', Helper.SeenTSCJ(P));
        A.FilterGroup(1);
        A.SetFilter(Qty, '>=3');
        A.FilterGroup(0);
        Observer.Observe('A after A', Helper.SeenTSCJ(A));
        Observer.Observe('P after A', Helper.SeenTSCJ(P));
        Observer.Observe('fresh after A', Helper.FreshTSCJ());
        B.FilterGroup(1);
        B.SetFilter(Qty, '<=4');
        B.FilterGroup(0);
        Observer.Observe('B after B', Helper.SeenTSCJ(B));
        Observer.Observe('A after B', Helper.SeenTSCJ(A));
        Observer.Observe('P after B', Helper.SeenTSCJ(P));
        Observer.Observe('C after B', Helper.SeenTSCJ(C));
        Observer.Observe('fresh after B', Helper.FreshTSCJ());
        Observer.Expect('P before any set', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('A after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('P after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('fresh after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('B after B', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('A after B', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('P after B', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('C after B', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('fresh after B', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_PerDatabase_Same()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 TS Helper";
        A: Record "LT G2 TSGS Item";
        B: Record "LT G2 TSGS Item";
        C: Record "LT G2 TSGS Item";
        P: Record "LT G2 TSGS Item";
    begin
        Helper.SeedTSGS();
        Observer.Observe('P before any set', Helper.SeenTSGS(P));
        A.FilterGroup(1);
        A.SetFilter(Qty, '>=3');
        A.FilterGroup(0);
        Observer.Observe('A after A', Helper.SeenTSGS(A));
        Observer.Observe('P after A', Helper.SeenTSGS(P));
        Observer.Observe('fresh after A', Helper.FreshTSGS());
        B.FilterGroup(1);
        B.SetFilter(Qty, '>=3');
        B.FilterGroup(0);
        Observer.Observe('B after B', Helper.SeenTSGS(B));
        Observer.Observe('A after B', Helper.SeenTSGS(A));
        Observer.Observe('P after B', Helper.SeenTSGS(P));
        Observer.Observe('C after B', Helper.SeenTSGS(C));
        Observer.Observe('fresh after B', Helper.FreshTSGS());
        Observer.Expect('P before any set', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('A after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('P after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('fresh after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('B after B', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('A after B', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('P after B', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('C after B', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('fresh after B', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_PerDatabase_Diff()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 TS Helper";
        A: Record "LT G2 TSGD Item";
        B: Record "LT G2 TSGD Item";
        C: Record "LT G2 TSGD Item";
        P: Record "LT G2 TSGD Item";
    begin
        Helper.SeedTSGD();
        Observer.Observe('P before any set', Helper.SeenTSGD(P));
        A.FilterGroup(1);
        A.SetFilter(Qty, '>=3');
        A.FilterGroup(0);
        Observer.Observe('A after A', Helper.SeenTSGD(A));
        Observer.Observe('P after A', Helper.SeenTSGD(P));
        Observer.Observe('fresh after A', Helper.FreshTSGD());
        B.FilterGroup(1);
        B.SetFilter(Qty, '>=5');
        B.FilterGroup(0);
        Observer.Observe('B after B', Helper.SeenTSGD(B));
        Observer.Observe('A after B', Helper.SeenTSGD(A));
        Observer.Observe('P after B', Helper.SeenTSGD(P));
        Observer.Observe('C after B', Helper.SeenTSGD(C));
        Observer.Observe('fresh after B', Helper.FreshTSGD());
        Observer.Expect('P before any set', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('A after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('P after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('fresh after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('B after B', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('A after B', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('P after B', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('C after B', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('fresh after B', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_PerDatabase_Disjoint()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 TS Helper";
        A: Record "LT G2 TSGJ Item";
        B: Record "LT G2 TSGJ Item";
        C: Record "LT G2 TSGJ Item";
        P: Record "LT G2 TSGJ Item";
    begin
        Helper.SeedTSGJ();
        Observer.Observe('P before any set', Helper.SeenTSGJ(P));
        A.FilterGroup(1);
        A.SetFilter(Qty, '>=3');
        A.FilterGroup(0);
        Observer.Observe('A after A', Helper.SeenTSGJ(A));
        Observer.Observe('P after A', Helper.SeenTSGJ(P));
        Observer.Observe('fresh after A', Helper.FreshTSGJ());
        B.FilterGroup(1);
        B.SetFilter(Qty, '<=4');
        B.FilterGroup(0);
        Observer.Observe('B after B', Helper.SeenTSGJ(B));
        Observer.Observe('A after B', Helper.SeenTSGJ(A));
        Observer.Observe('P after B', Helper.SeenTSGJ(P));
        Observer.Observe('C after B', Helper.SeenTSGJ(C));
        Observer.Observe('fresh after B', Helper.FreshTSGJ());
        Observer.Expect('P before any set', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('A after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('P after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('fresh after A', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('B after B', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('A after B', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('P after B', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('C after B', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('fresh after B', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Verify();
    end;

}
