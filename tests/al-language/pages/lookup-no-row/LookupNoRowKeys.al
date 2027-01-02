// What CurrPage.SetSelectionFilter leaves after a page variable's modal page closed on no row, by primary key shape and by
// the filters the page's Rec holds (al-runner issue 10579).
table 73840 "LT NR KA One"
{
    fields { field(1; "No"; Code[10]) { } field(2; Grp; Code[10]) { } }
    keys { key(PK; "No") { Clustered = true; } }
}
table 73841 "LT NR KA Two"
{
    fields { field(1; "No"; Code[10]) { } field(2; Grp; Code[10]) { } field(3; "Line"; Integer) { } }
    keys { key(PK; "No", "Line") { Clustered = true; } }
}
page 73840 "LT NR KA K2L"
{
    PageType = List;
    SourceTable = "LT NR KA Two";

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    procedure Sel(var Line: Record "LT NR KA Two")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
page 73841 "LT NR KA K2W"
{
    PageType = Worksheet;
    SourceTable = "LT NR KA Two";

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    procedure Sel(var Line: Record "LT NR KA Two")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
page 73842 "LT NR KA VG"
{
    PageType = List;
    SourceTable = "LT NR KA One";
    SourceTableView = where(Grp = const('V'));

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    procedure Sel(var Line: Record "LT NR KA One")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
page 73843 "LT NR KA VS"
{
    PageType = Worksheet;
    SourceTable = "LT NR KA One";
    SourceTableView = sorting(Grp, "No") order(descending) where(Grp = filter('V*'));

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    procedure Sel(var Line: Record "LT NR KA One")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
page 73844 "LT NR KA VK"
{
    PageType = List;
    SourceTable = "LT NR KA One";
    SourceTableView = where("No" = const('V'));

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    procedure Sel(var Line: Record "LT NR KA One")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
page 73845 "LT NR KA K2V"
{
    PageType = List;
    SourceTable = "LT NR KA Two";
    SourceTableView = where("Line" = const(5));

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    procedure Sel(var Line: Record "LT NR KA Two")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
table 73842 "LT NR KB One"
{
    fields { field(1; "No"; Code[10]) { } field(2; Grp; Code[10]) { } }
    keys { key(PK; "No") { Clustered = true; } }
}
table 73843 "LT NR KB Two"
{
    fields { field(1; "No"; Code[10]) { } field(2; Grp; Code[10]) { } field(3; "Line"; Integer) { } }
    keys { key(PK; "No", "Line") { Clustered = true; } }
}
page 73846 "LT NR KB PL"
{
    PageType = List;
    SourceTable = "LT NR KB One";

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    procedure Sel(var Line: Record "LT NR KB One")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
page 73847 "LT NR KB K2"
{
    PageType = List;
    SourceTable = "LT NR KB Two";

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    procedure Sel(var Line: Record "LT NR KB Two")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
page 73848 "LT NR KB VR"
{
    PageType = List;
    SourceTable = "LT NR KB One";
    SourceTableView = where("No" = filter('V*'));

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    procedure Sel(var Line: Record "LT NR KB One")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
page 73849 "LT NR KB OO"
{
    PageType = List;
    SourceTable = "LT NR KB One";

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    begin
        Rec.SetRange("No", 'V');
    end;

    procedure Sel(var Line: Record "LT NR KB One")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
page 73850 "LT NR KB OG"
{
    PageType = List;
    SourceTable = "LT NR KB One";

    layout { area(Content) { repeater(R) { field(No; Rec."No") { ApplicationArea = All; } field(Grp; Rec.Grp) { ApplicationArea = All; } } } }

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange("No", 'V');
        Rec.FilterGroup(0);
    end;

    procedure Sel(var Line: Record "LT NR KB One")
    begin
        CurrPage.SetSelectionFilter(Line);
    end;
}
codeunit 73840 "LT NR Key Tests"
{
    Subtype = Test;

    var
        Obs: Text;

    [ModalPageHandler]
    procedure HK2L(var P: TestPage "LT NR KA K2L")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HK2W(var P: TestPage "LT NR KA K2W")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HVG(var P: TestPage "LT NR KA VG")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HVS(var P: TestPage "LT NR KA VS")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HVK(var P: TestPage "LT NR KA VK")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HK2V(var P: TestPage "LT NR KA K2V")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HPL(var P: TestPage "LT NR KB PL")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HK2(var P: TestPage "LT NR KB K2")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HVR(var P: TestPage "LT NR KB VR")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HOO(var P: TestPage "LT NR KB OO")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HOG(var P: TestPage "LT NR KB OG")
    begin
        Obs += 'first=' + Format(P.First()) + ';';
        P.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('HK2L')]
    procedure K2L_C()
    var
        Line: Record "LT NR KA Two";
        SelLine: Record "LT NR KA Two";
        SetLine: Record "LT NR KA Two";
        Pg: Page "LT NR KA K2L";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1,%2;', SelLine."No", SelLine."Line");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: '''', Line: 0};m=No;key=,0;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HK2W')]
    procedure K2W_C()
    var
        Line: Record "LT NR KA Two";
        SelLine: Record "LT NR KA Two";
        SetLine: Record "LT NR KA Two";
        Pg: Page "LT NR KA K2W";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1,%2;', SelLine."No", SelLine."Line");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: '''', Line: 0};m=No;key=,0;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HVG')]
    procedure VG_C()
    var
        Line: Record "LT NR KA One";
        SelLine: Record "LT NR KA One";
        SetLine: Record "LT NR KA One";
        Pg: Page "LT NR KA VG";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: ''''};m=No;key=;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HVS')]
    procedure VS_C()
    var
        Line: Record "LT NR KA One";
        SelLine: Record "LT NR KA One";
        SetLine: Record "LT NR KA One";
        Pg: Page "LT NR KA VS";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: ''''};m=No;key=;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HVK')]
    procedure VK_C()
    var
        Line: Record "LT NR KA One";
        SelLine: Record "LT NR KA One";
        SetLine: Record "LT NR KA One";
        Pg: Page "LT NR KA VK";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: V};m=No;key=;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HK2V')]
    procedure K2V_C()
    var
        Line: Record "LT NR KA Two";
        SelLine: Record "LT NR KA Two";
        SetLine: Record "LT NR KA Two";
        Pg: Page "LT NR KA K2V";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1,%2;', SelLine."No", SelLine."Line");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: '''', Line: 5};m=No;key=,0;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HK2L')]
    procedure K2L_SR()
    var
        Line: Record "LT NR KA Two";
        SelLine: Record "LT NR KA Two";
        SetLine: Record "LT NR KA Two";
        Pg: Page "LT NR KA K2L";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        SetLine."No" := 'S';
        SetLine."Line" := 7;
        Pg.SetRecord(SetLine);
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1,%2;', SelLine."No", SelLine."Line");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: S, Line: 7};m=No;key=,0;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HK2W')]
    procedure K2W_SR()
    var
        Line: Record "LT NR KA Two";
        SelLine: Record "LT NR KA Two";
        SetLine: Record "LT NR KA Two";
        Pg: Page "LT NR KA K2W";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        SetLine."No" := 'S';
        SetLine."Line" := 7;
        Pg.SetRecord(SetLine);
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1,%2;', SelLine."No", SelLine."Line");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: S, Line: 7};m=No;key=,0;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HVG')]
    procedure VG_SR()
    var
        Line: Record "LT NR KA One";
        SelLine: Record "LT NR KA One";
        SetLine: Record "LT NR KA One";
        Pg: Page "LT NR KA VG";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        SetLine."No" := 'S';
        Pg.SetRecord(SetLine);
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: S};m=No;key=;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HK2L')]
    procedure K2L_DF()
    var
        Line: Record "LT NR KA Two";
        SelLine: Record "LT NR KA Two";
        SetLine: Record "LT NR KA Two";
        Pg: Page "LT NR KA K2L";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        
        Obs := '';
        SelLine.SetRange("No", 'X');
        SelLine.SetRange("Line", 3);
        SelLine.SetRange(Grp, 'g');
        SelLine."No" := 'K';
        SelLine."Line" := 9;
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1,%2;', SelLine."No", SelLine."Line");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: '''', Line: 0};m=No;key=K,9;count=0;' then
            Error(Obs);
    end;
    [Test]
    [HandlerFunctions('HPL')]
    procedure PL_STV_Const()
    var
        Line: Record "LT NR KB One";
        SelLine: Record "LT NR KB One";
        SetLine: Record "LT NR KB One";
        Pg: Page "LT NR KB PL";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        SetLine.SetRange("No", 'V');
        Pg.SetTableView(SetLine);
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: V};m=No;key=;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HPL')]
    procedure PL_STV_Wild()
    var
        Line: Record "LT NR KB One";
        SelLine: Record "LT NR KB One";
        SetLine: Record "LT NR KB One";
        Pg: Page "LT NR KB PL";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        SetLine.SetFilter("No", 'V*');
        Pg.SetTableView(SetLine);
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: ''''};m=No;key=;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HPL')]
    procedure PL_STV_Or()
    var
        Line: Record "LT NR KB One";
        SelLine: Record "LT NR KB One";
        SetLine: Record "LT NR KB One";
        Pg: Page "LT NR KB PL";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        SetLine.SetFilter("No", 'V|W');
        Pg.SetTableView(SetLine);
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: ''''};m=No;key=;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HPL')]
    procedure PL_STV_Grp()
    var
        Line: Record "LT NR KB One";
        SelLine: Record "LT NR KB One";
        SetLine: Record "LT NR KB One";
        Pg: Page "LT NR KB PL";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        SetLine.SetRange(Grp, 'V');
        Pg.SetTableView(SetLine);
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: ''''};m=No;key=;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HK2')]
    procedure K2_STV_Line()
    var
        Line: Record "LT NR KB Two";
        SelLine: Record "LT NR KB Two";
        SetLine: Record "LT NR KB Two";
        Pg: Page "LT NR KB K2";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        SetLine.SetRange("Line", 5);
        Pg.SetTableView(SetLine);
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1,%2;', SelLine."No", SelLine."Line");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: '''', Line: 5};m=No;key=,0;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HVR')]
    procedure VR_C()
    var
        Line: Record "LT NR KB One";
        SelLine: Record "LT NR KB One";
        SetLine: Record "LT NR KB One";
        Pg: Page "LT NR KB VR";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: ''''};m=No;key=;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HOO')]
    procedure OO_C()
    var
        Line: Record "LT NR KB One";
        SelLine: Record "LT NR KB One";
        SetLine: Record "LT NR KB One";
        Pg: Page "LT NR KB OO";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: V};m=No;key=;count=0;' then
            Error(Obs);
    end;

    [Test]
    [HandlerFunctions('HOG')]
    procedure OG_C()
    var
        Line: Record "LT NR KB One";
        SelLine: Record "LT NR KB One";
        SetLine: Record "LT NR KB One";
        Pg: Page "LT NR KB OG";
        Result: Action;
    begin
        Line.DeleteAll();
        Line."No" := 'A';
        Line.Grp := 'A';
        Line.Insert();
        Obs := '';
        Pg.LookupMode(true);
        Result := Pg.RunModal();
        Obs += 'result=' + Format(Result) + ';';
        Pg.Sel(SelLine);
        Obs += 'filters={' + SelLine.GetFilters() + '};m=' + Format(SelLine.MarkedOnly()) + ';';
        Obs += StrSubstNo('key=%1;', SelLine."No");
        Obs += 'count=' + Format(SelLine.Count()) + ';';
        if Obs <> 'first=No;result=LookupCancel;filters={No: V};m=No;key=;count=0;' then
            Error(Obs);
    end;
}
