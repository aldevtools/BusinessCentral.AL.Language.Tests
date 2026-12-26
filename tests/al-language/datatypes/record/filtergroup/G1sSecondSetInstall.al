// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects tables 72156-72168, codeunits 72652-72655
// Probe: the second company of an install session. The install code of an app runs once per company (OnInstallAppPerCompany), and the
//   Company Triggers of each company raise "System Initialization".OnAfterLogin first. Table items: Qty 1 to 6, DataPerCompany = true and false;
//   three variants of the second set: the same filter (Qty >= 3 both times), a different one (Qty >= 3, then Qty >= 5) and a disjoint one
//   (Qty >= 3, then Qty <= 4). Next to G1sInstallSessionTests.al (one company) and datatypes/record/filtergroup/FilterGroupSecondSet.al (the test session).
//   - InstallCode_*: the install code of the first company sets the group 1 filter through its own record variable; the install code of the
//     second company reads it with a new variable (pre), sets again through another new variable, and reads again (post).
//   - LoginSubscriber_*: an OnAfterLogin subscriber sets the group 1 filter through a record variable of its own in each company (the
//     first company's value, then the second company's value), reading before (pre) and after (post) with a new variable; the install code
//     of each company reads once (IN read) after that company's login, and the test session reads once more.
//   Every pre and post is 'g0f=<GetFilters group 0>;g0q=<GetFilter(Qty) group 0>;n0=<Count>;g1f=<GetFilters group 1>;g1q=<GetFilter(Qty) group 1>;n1=<Count with group 1 selected>'.
// Result (BC 27.5, 28.5, 29.0 give the same; the Expect lines are what BC did):
//   - the filter the first company set in group 1 is still there for a new variable in the second company, in the install code
//     and in the Company Triggers, for DataPerCompany = true and false (the company does not matter to a group 1 filter);
//   - the second company's SetFilter in group 1 replaces it (same as datatypes/record/filtergroup/FilterGroupSecondSet.al: no intersection); the same
//     filter leaves it as it is;
//   - the test session starts with none of the install code's filters (the table reads in full), but the subscriber's filter is set again by
//     its login: Qty >= 3 for the same variant, and the second company's value for the other two.
// Observation form: every test ends in Verify(); the values are what BC produced.
// BC versions: 27 - 29

table 72156 "LT G2 Log"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Entry; Text[100]) { }
        field(2; Detail; Text[250]) { }
    }

    keys { key(PK; Entry) { Clustered = true; } }
}


table 72157 "LT G2 INCS Item"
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


table 72158 "LT G2 INCD Item"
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


table 72159 "LT G2 INCJ Item"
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


table 72160 "LT G2 INGS Item"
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


table 72161 "LT G2 INGD Item"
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


table 72162 "LT G2 INGJ Item"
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


table 72163 "LT G2 LGCS Item"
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


table 72164 "LT G2 LGCD Item"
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


table 72165 "LT G2 LGCJ Item"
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


table 72166 "LT G2 LGGS Item"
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


table 72167 "LT G2 LGGD Item"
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


table 72168 "LT G2 LGGJ Item"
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


codeunit 72652 "LT G2 Install Helper"
{
    // The next ordinal (1, 2, 3) of the install or login code run of this kind; keeps a row per ordinal. Past 3 it records nothing.
    procedure NextOrd(Kind: Text): Integer
    var
        L: Record "LT G2 Log";
        N: Integer;
    begin
        for N := 1 to 3 do
            if not L.Get(Kind + ' run ' + Format(N)) then begin
                L.Entry := CopyStr(Kind + ' run ' + Format(N), 1, MaxStrLen(L.Entry));
                L.Detail := 'run';
                if L.Insert() then;
                exit(N);
            end;
        exit(4);
    end;

    procedure Log(Entry: Text; Detail: Text)
    var
        L: Record "LT G2 Log";
    begin
        L.Entry := CopyStr(Entry, 1, MaxStrLen(L.Entry));
        L.Detail := CopyStr(Detail, 1, MaxStrLen(L.Detail));
        if L.Insert() then;
    end;


    procedure SeedINCS()
    var
        R: Record "LT G2 INCS Item";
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
    procedure SeenINCS(var R: Record "LT G2 INCS Item"): Text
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
    procedure FreshINCS(): Text
    var
        R: Record "LT G2 INCS Item";
    begin
        exit(SeenINCS(R));
    end;


    procedure SeedINCD()
    var
        R: Record "LT G2 INCD Item";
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
    procedure SeenINCD(var R: Record "LT G2 INCD Item"): Text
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
    procedure FreshINCD(): Text
    var
        R: Record "LT G2 INCD Item";
    begin
        exit(SeenINCD(R));
    end;


    procedure SeedINCJ()
    var
        R: Record "LT G2 INCJ Item";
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
    procedure SeenINCJ(var R: Record "LT G2 INCJ Item"): Text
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
    procedure FreshINCJ(): Text
    var
        R: Record "LT G2 INCJ Item";
    begin
        exit(SeenINCJ(R));
    end;


    procedure SeedINGS()
    var
        R: Record "LT G2 INGS Item";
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
    procedure SeenINGS(var R: Record "LT G2 INGS Item"): Text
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
    procedure FreshINGS(): Text
    var
        R: Record "LT G2 INGS Item";
    begin
        exit(SeenINGS(R));
    end;


    procedure SeedINGD()
    var
        R: Record "LT G2 INGD Item";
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
    procedure SeenINGD(var R: Record "LT G2 INGD Item"): Text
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
    procedure FreshINGD(): Text
    var
        R: Record "LT G2 INGD Item";
    begin
        exit(SeenINGD(R));
    end;


    procedure SeedINGJ()
    var
        R: Record "LT G2 INGJ Item";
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
    procedure SeenINGJ(var R: Record "LT G2 INGJ Item"): Text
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
    procedure FreshINGJ(): Text
    var
        R: Record "LT G2 INGJ Item";
    begin
        exit(SeenINGJ(R));
    end;


    procedure SeedLGCS()
    var
        R: Record "LT G2 LGCS Item";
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
    procedure SeenLGCS(var R: Record "LT G2 LGCS Item"): Text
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
    procedure FreshLGCS(): Text
    var
        R: Record "LT G2 LGCS Item";
    begin
        exit(SeenLGCS(R));
    end;


    procedure SeedLGCD()
    var
        R: Record "LT G2 LGCD Item";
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
    procedure SeenLGCD(var R: Record "LT G2 LGCD Item"): Text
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
    procedure FreshLGCD(): Text
    var
        R: Record "LT G2 LGCD Item";
    begin
        exit(SeenLGCD(R));
    end;


    procedure SeedLGCJ()
    var
        R: Record "LT G2 LGCJ Item";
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
    procedure SeenLGCJ(var R: Record "LT G2 LGCJ Item"): Text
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
    procedure FreshLGCJ(): Text
    var
        R: Record "LT G2 LGCJ Item";
    begin
        exit(SeenLGCJ(R));
    end;


    procedure SeedLGGS()
    var
        R: Record "LT G2 LGGS Item";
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
    procedure SeenLGGS(var R: Record "LT G2 LGGS Item"): Text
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
    procedure FreshLGGS(): Text
    var
        R: Record "LT G2 LGGS Item";
    begin
        exit(SeenLGGS(R));
    end;


    procedure SeedLGGD()
    var
        R: Record "LT G2 LGGD Item";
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
    procedure SeenLGGD(var R: Record "LT G2 LGGD Item"): Text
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
    procedure FreshLGGD(): Text
    var
        R: Record "LT G2 LGGD Item";
    begin
        exit(SeenLGGD(R));
    end;


    procedure SeedLGGJ()
    var
        R: Record "LT G2 LGGJ Item";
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
    procedure SeenLGGJ(var R: Record "LT G2 LGGJ Item"): Text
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
    procedure FreshLGGJ(): Text
    var
        R: Record "LT G2 LGGJ Item";
    begin
        exit(SeenLGGJ(R));
    end;

}

codeunit 72654 "LT G2 Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Helper: Codeunit "LT G2 Install Helper";
        Ord: Integer;
        Flt: Text;
        SINCS: Record "LT G2 INCS Item";
        SINCD: Record "LT G2 INCD Item";
        SINCJ: Record "LT G2 INCJ Item";
        SINGS: Record "LT G2 INGS Item";
        SINGD: Record "LT G2 INGD Item";
        SINGJ: Record "LT G2 INGJ Item";
    begin
        Ord := Helper.NextOrd('IN');
        Helper.SeedINCS();
        Helper.SeedINCD();
        Helper.SeedINCJ();
        Helper.SeedINGS();
        Helper.SeedINGD();
        Helper.SeedINGJ();
        Helper.SeedLGCS();
        Helper.SeedLGCD();
        Helper.SeedLGCJ();
        Helper.SeedLGGS();
        Helper.SeedLGGD();
        Helper.SeedLGGJ();
        Helper.Log('IN' + Format(Ord) + ' INCS pre', Helper.FreshINCS());
        Flt := '>=3';
        SINCS.FilterGroup(1);
        SINCS.SetFilter(Qty, Flt);
        SINCS.FilterGroup(0);
        Helper.Log('IN' + Format(Ord) + ' INCS post', Helper.FreshINCS());
        Helper.Log('IN' + Format(Ord) + ' INCD pre', Helper.FreshINCD());
        Flt := '>=3';
        if Ord > 1 then
            Flt := '>=5';
        SINCD.FilterGroup(1);
        SINCD.SetFilter(Qty, Flt);
        SINCD.FilterGroup(0);
        Helper.Log('IN' + Format(Ord) + ' INCD post', Helper.FreshINCD());
        Helper.Log('IN' + Format(Ord) + ' INCJ pre', Helper.FreshINCJ());
        Flt := '>=3';
        if Ord > 1 then
            Flt := '<=4';
        SINCJ.FilterGroup(1);
        SINCJ.SetFilter(Qty, Flt);
        SINCJ.FilterGroup(0);
        Helper.Log('IN' + Format(Ord) + ' INCJ post', Helper.FreshINCJ());
        Helper.Log('IN' + Format(Ord) + ' INGS pre', Helper.FreshINGS());
        Flt := '>=3';
        SINGS.FilterGroup(1);
        SINGS.SetFilter(Qty, Flt);
        SINGS.FilterGroup(0);
        Helper.Log('IN' + Format(Ord) + ' INGS post', Helper.FreshINGS());
        Helper.Log('IN' + Format(Ord) + ' INGD pre', Helper.FreshINGD());
        Flt := '>=3';
        if Ord > 1 then
            Flt := '>=5';
        SINGD.FilterGroup(1);
        SINGD.SetFilter(Qty, Flt);
        SINGD.FilterGroup(0);
        Helper.Log('IN' + Format(Ord) + ' INGD post', Helper.FreshINGD());
        Helper.Log('IN' + Format(Ord) + ' INGJ pre', Helper.FreshINGJ());
        Flt := '>=3';
        if Ord > 1 then
            Flt := '<=4';
        SINGJ.FilterGroup(1);
        SINGJ.SetFilter(Qty, Flt);
        SINGJ.FilterGroup(0);
        Helper.Log('IN' + Format(Ord) + ' INGJ post', Helper.FreshINGJ());
        Helper.Log('IN' + Format(Ord) + ' LGCS read', Helper.FreshLGCS());
        Helper.Log('IN' + Format(Ord) + ' LGCD read', Helper.FreshLGCD());
        Helper.Log('IN' + Format(Ord) + ' LGCJ read', Helper.FreshLGCJ());
        Helper.Log('IN' + Format(Ord) + ' LGGS read', Helper.FreshLGGS());
        Helper.Log('IN' + Format(Ord) + ' LGGD read', Helper.FreshLGGD());
        Helper.Log('IN' + Format(Ord) + ' LGGJ read', Helper.FreshLGGJ());
    end;
}

codeunit 72653 "LT G2 Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Helper: Codeunit "LT G2 Install Helper";
        Ord: Integer;
        Flt: Text;
        SLGCS: Record "LT G2 LGCS Item";
        SLGCD: Record "LT G2 LGCD Item";
        SLGCJ: Record "LT G2 LGCJ Item";
        SLGGS: Record "LT G2 LGGS Item";
        SLGGD: Record "LT G2 LGGD Item";
        SLGGJ: Record "LT G2 LGGJ Item";
    begin
        Ord := Helper.NextOrd('LG');
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGCS pre', Helper.FreshLGCS());
        Flt := '>=3';
        SLGCS.FilterGroup(1);
        SLGCS.SetFilter(Qty, Flt);
        SLGCS.FilterGroup(0);
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGCS post', Helper.FreshLGCS());
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGCD pre', Helper.FreshLGCD());
        Flt := '>=3';
        if Ord > 1 then
            Flt := '>=5';
        SLGCD.FilterGroup(1);
        SLGCD.SetFilter(Qty, Flt);
        SLGCD.FilterGroup(0);
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGCD post', Helper.FreshLGCD());
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGCJ pre', Helper.FreshLGCJ());
        Flt := '>=3';
        if Ord > 1 then
            Flt := '<=4';
        SLGCJ.FilterGroup(1);
        SLGCJ.SetFilter(Qty, Flt);
        SLGCJ.FilterGroup(0);
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGCJ post', Helper.FreshLGCJ());
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGGS pre', Helper.FreshLGGS());
        Flt := '>=3';
        SLGGS.FilterGroup(1);
        SLGGS.SetFilter(Qty, Flt);
        SLGGS.FilterGroup(0);
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGGS post', Helper.FreshLGGS());
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGGD pre', Helper.FreshLGGD());
        Flt := '>=3';
        if Ord > 1 then
            Flt := '>=5';
        SLGGD.FilterGroup(1);
        SLGGD.SetFilter(Qty, Flt);
        SLGGD.FilterGroup(0);
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGGD post', Helper.FreshLGGD());
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGGJ pre', Helper.FreshLGGJ());
        Flt := '>=3';
        if Ord > 1 then
            Flt := '<=4';
        SLGGJ.FilterGroup(1);
        SLGGJ.SetFilter(Qty, Flt);
        SLGGJ.FilterGroup(0);
        if Ord <= 3 then
            Helper.Log('LG' + Format(Ord) + ' LGGJ post', Helper.FreshLGGJ());
    end;
}

codeunit 72655 "LT G2 Install Session Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Entry(Name: Text): Text
    var
        L: Record "LT G2 Log";
    begin
        if not L.Get(CopyStr(Name, 1, MaxStrLen(L.Entry))) then
            exit('No entry');
        exit(L.Detail);
    end;


    [Test]
    procedure SecondSet_InstallCode_PerCompany_Same()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('IN1 pre', Entry('IN1 INCS pre'));
        Observer.Observe('IN1 post', Entry('IN1 INCS post'));
        Observer.Observe('IN2 pre', Entry('IN2 INCS pre'));
        Observer.Observe('IN2 post', Entry('IN2 INCS post'));
        Observer.Observe('test session', Helper.FreshINCS());
        Observer.Expect('IN1 pre', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('IN1 post', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 pre', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 post', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('test session', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_InstallCode_PerCompany_Diff()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('IN1 pre', Entry('IN1 INCD pre'));
        Observer.Observe('IN1 post', Entry('IN1 INCD post'));
        Observer.Observe('IN2 pre', Entry('IN2 INCD pre'));
        Observer.Observe('IN2 post', Entry('IN2 INCD post'));
        Observer.Observe('test session', Helper.FreshINCD());
        Observer.Expect('IN1 pre', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('IN1 post', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 pre', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 post', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('test session', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_InstallCode_PerCompany_Disjoint()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('IN1 pre', Entry('IN1 INCJ pre'));
        Observer.Observe('IN1 post', Entry('IN1 INCJ post'));
        Observer.Observe('IN2 pre', Entry('IN2 INCJ pre'));
        Observer.Observe('IN2 post', Entry('IN2 INCJ post'));
        Observer.Observe('test session', Helper.FreshINCJ());
        Observer.Expect('IN1 pre', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('IN1 post', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 pre', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 post', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('test session', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_InstallCode_PerDatabase_Same()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('IN1 pre', Entry('IN1 INGS pre'));
        Observer.Observe('IN1 post', Entry('IN1 INGS post'));
        Observer.Observe('IN2 pre', Entry('IN2 INGS pre'));
        Observer.Observe('IN2 post', Entry('IN2 INGS post'));
        Observer.Observe('test session', Helper.FreshINGS());
        Observer.Expect('IN1 pre', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('IN1 post', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 pre', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 post', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('test session', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_InstallCode_PerDatabase_Diff()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('IN1 pre', Entry('IN1 INGD pre'));
        Observer.Observe('IN1 post', Entry('IN1 INGD post'));
        Observer.Observe('IN2 pre', Entry('IN2 INGD pre'));
        Observer.Observe('IN2 post', Entry('IN2 INGD post'));
        Observer.Observe('test session', Helper.FreshINGD());
        Observer.Expect('IN1 pre', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('IN1 post', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 pre', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 post', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('test session', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_InstallCode_PerDatabase_Disjoint()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('IN1 pre', Entry('IN1 INGJ pre'));
        Observer.Observe('IN1 post', Entry('IN1 INGJ post'));
        Observer.Observe('IN2 pre', Entry('IN2 INGJ pre'));
        Observer.Observe('IN2 post', Entry('IN2 INGJ post'));
        Observer.Observe('test session', Helper.FreshINGJ());
        Observer.Expect('IN1 pre', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Expect('IN1 post', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 pre', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 post', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('test session', 'g0f=;g0q=;n0=6;g1f=;g1q=;n1=6');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_LoginSubscriber_PerCompany_Same()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('LG1 pre', Entry('LG1 LGCS pre'));
        Observer.Observe('LG1 post', Entry('LG1 LGCS post'));
        Observer.Observe('LG2 pre', Entry('LG2 LGCS pre'));
        Observer.Observe('LG2 post', Entry('LG2 LGCS post'));
        Observer.Observe('IN1 read', Entry('IN1 LGCS read'));
        Observer.Observe('IN2 read', Entry('IN2 LGCS read'));
        Observer.Observe('test session', Helper.FreshLGCS());
        Observer.Expect('LG1 pre', 'g0f=;g0q=;n0=0;g1f=;g1q=;n1=0');
        Observer.Expect('LG1 post', 'g0f=;g0q=;n0=0;g1f=Qty: >=3;g1q=>=3;n1=0');
        Observer.Expect('LG2 pre', 'g0f=;g0q=;n0=0;g1f=Qty: >=3;g1q=>=3;n1=0');
        Observer.Expect('LG2 post', 'g0f=;g0q=;n0=0;g1f=Qty: >=3;g1q=>=3;n1=0');
        Observer.Expect('IN1 read', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 read', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('test session', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_LoginSubscriber_PerCompany_Diff()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('LG1 pre', Entry('LG1 LGCD pre'));
        Observer.Observe('LG1 post', Entry('LG1 LGCD post'));
        Observer.Observe('LG2 pre', Entry('LG2 LGCD pre'));
        Observer.Observe('LG2 post', Entry('LG2 LGCD post'));
        Observer.Observe('IN1 read', Entry('IN1 LGCD read'));
        Observer.Observe('IN2 read', Entry('IN2 LGCD read'));
        Observer.Observe('test session', Helper.FreshLGCD());
        Observer.Expect('LG1 pre', 'g0f=;g0q=;n0=0;g1f=;g1q=;n1=0');
        Observer.Expect('LG1 post', 'g0f=;g0q=;n0=0;g1f=Qty: >=3;g1q=>=3;n1=0');
        Observer.Expect('LG2 pre', 'g0f=;g0q=;n0=0;g1f=Qty: >=3;g1q=>=3;n1=0');
        Observer.Expect('LG2 post', 'g0f=;g0q=;n0=0;g1f=Qty: >=5;g1q=>=5;n1=0');
        Observer.Expect('IN1 read', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 read', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('test session', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_LoginSubscriber_PerCompany_Disjoint()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('LG1 pre', Entry('LG1 LGCJ pre'));
        Observer.Observe('LG1 post', Entry('LG1 LGCJ post'));
        Observer.Observe('LG2 pre', Entry('LG2 LGCJ pre'));
        Observer.Observe('LG2 post', Entry('LG2 LGCJ post'));
        Observer.Observe('IN1 read', Entry('IN1 LGCJ read'));
        Observer.Observe('IN2 read', Entry('IN2 LGCJ read'));
        Observer.Observe('test session', Helper.FreshLGCJ());
        Observer.Expect('LG1 pre', 'g0f=;g0q=;n0=0;g1f=;g1q=;n1=0');
        Observer.Expect('LG1 post', 'g0f=;g0q=;n0=0;g1f=Qty: >=3;g1q=>=3;n1=0');
        Observer.Expect('LG2 pre', 'g0f=;g0q=;n0=0;g1f=Qty: >=3;g1q=>=3;n1=0');
        Observer.Expect('LG2 post', 'g0f=;g0q=;n0=0;g1f=Qty: <=4;g1q=<=4;n1=0');
        Observer.Expect('IN1 read', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 read', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('test session', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_LoginSubscriber_PerDatabase_Same()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('LG1 pre', Entry('LG1 LGGS pre'));
        Observer.Observe('LG1 post', Entry('LG1 LGGS post'));
        Observer.Observe('LG2 pre', Entry('LG2 LGGS pre'));
        Observer.Observe('LG2 post', Entry('LG2 LGGS post'));
        Observer.Observe('IN1 read', Entry('IN1 LGGS read'));
        Observer.Observe('IN2 read', Entry('IN2 LGGS read'));
        Observer.Observe('test session', Helper.FreshLGGS());
        Observer.Expect('LG1 pre', 'g0f=;g0q=;n0=0;g1f=;g1q=;n1=0');
        Observer.Expect('LG1 post', 'g0f=;g0q=;n0=0;g1f=Qty: >=3;g1q=>=3;n1=0');
        Observer.Expect('LG2 pre', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('LG2 post', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN1 read', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 read', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('test session', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_LoginSubscriber_PerDatabase_Diff()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('LG1 pre', Entry('LG1 LGGD pre'));
        Observer.Observe('LG1 post', Entry('LG1 LGGD post'));
        Observer.Observe('LG2 pre', Entry('LG2 LGGD pre'));
        Observer.Observe('LG2 post', Entry('LG2 LGGD post'));
        Observer.Observe('IN1 read', Entry('IN1 LGGD read'));
        Observer.Observe('IN2 read', Entry('IN2 LGGD read'));
        Observer.Observe('test session', Helper.FreshLGGD());
        Observer.Expect('LG1 pre', 'g0f=;g0q=;n0=0;g1f=;g1q=;n1=0');
        Observer.Expect('LG1 post', 'g0f=;g0q=;n0=0;g1f=Qty: >=3;g1q=>=3;n1=0');
        Observer.Expect('LG2 pre', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('LG2 post', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('IN1 read', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 read', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Expect('test session', 'g0f=;g0q=;n0=2;g1f=Qty: >=5;g1q=>=5;n1=2');
        Observer.Verify();
    end;


    [Test]
    procedure SecondSet_LoginSubscriber_PerDatabase_Disjoint()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT G2 Install Helper";
    begin
        Observer.Observe('LG1 pre', Entry('LG1 LGGJ pre'));
        Observer.Observe('LG1 post', Entry('LG1 LGGJ post'));
        Observer.Observe('LG2 pre', Entry('LG2 LGGJ pre'));
        Observer.Observe('LG2 post', Entry('LG2 LGGJ post'));
        Observer.Observe('IN1 read', Entry('IN1 LGGJ read'));
        Observer.Observe('IN2 read', Entry('IN2 LGGJ read'));
        Observer.Observe('test session', Helper.FreshLGGJ());
        Observer.Expect('LG1 pre', 'g0f=;g0q=;n0=0;g1f=;g1q=;n1=0');
        Observer.Expect('LG1 post', 'g0f=;g0q=;n0=0;g1f=Qty: >=3;g1q=>=3;n1=0');
        Observer.Expect('LG2 pre', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('LG2 post', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('IN1 read', 'g0f=;g0q=;n0=4;g1f=Qty: >=3;g1q=>=3;n1=4');
        Observer.Expect('IN2 read', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Expect('test session', 'g0f=;g0q=;n0=4;g1f=Qty: <=4;g1q=<=4;n1=4');
        Observer.Verify();
    end;

}
