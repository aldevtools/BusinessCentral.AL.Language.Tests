// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-entering-criteria-in-filters
// Scope: in-scope. Range and comparison filters over Code and Text values with letters with diacritics, on every path that filters:
//   key, FlowField, CalcFormula with a quoted literal and with a FlowFilter, query, report, XmlPort, page and temporary record.
// Fixtures used: Probe Observer (codeunit 69160); own objects 99600-99605 (tables 99603-99605, queries 99600-99601, report 99600,
//   xmlport 99600, page 99600), test codeunit 99601
// Probe: the values and the filters are from al-runner issue 12244 (measured there on Windows BC 27.5 and 29.2). Every literal asserted
//   below is what BC 28.5 produced; the corpus CI matrix checks it on all versions.
// Facts: each path gives the rows of the stored key, in its order.
// Not asserted: the order of a temporary record and the rows of <Ä1 on it. BC on Linux (28.5) put Å before Ä there; the measurement on
//   Windows gave the order of the stored record.
// BC versions: 27, 28, 29

// local object: its own keys, views and triggers are what the test measures
table 99603 "FC Path Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; C; Code[20]) { }
        field(3; T; Text[20]) { }
        field(4; LookupC; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("FC Path Look".C where("Code" = field("Code")));
        }
        field(5; LookupT; Text[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("FC Path Look".T where("Code" = field("Code")));
        }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
        key(KC; C) { }
        key(KT; T) { }
    }
}

// local object: its own keys, views and triggers are what the test measures
table 99604 "FC Path Look"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; C; Code[20]) { }
        field(3; T; Text[20]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

// local object: its own keys, views and triggers are what the test measures
table 99605 "FC Path Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; FlowFilterC; Code[20]) { FieldClass = FlowFilter; }
        field(3; FlowFilterT; Text[20]) { FieldClass = FlowFilter; }
        field(4; ConstRangeC; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FC Path Row" where(C = filter('A.1..AB')));
        }
        field(5; ConstRangeT; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FC Path Row" where(T = filter('A.1..AB')));
        }
        field(6; ConstLessC; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FC Path Row" where(C = filter('<Ä1')));
        }
        field(7; ConstLessT; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FC Path Row" where(T = filter('<Ä1')));
        }
        field(8; FlowCntC; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FC Path Row" where(C = field(FlowFilterC)));
        }
        field(9; FlowCntT; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FC Path Row" where(T = field(FlowFilterT)));
        }
        field(10; Out; Blob) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

// local object: its own keys, views and triggers are what the test measures
query 99600 "FC Path Query Code"
{
    OrderBy = ascending(C);

    elements
    {
        dataitem(R; "FC Path Row")
        {
            column(C; C) { }
            filter(FilterC; C) { }
        }
    }
}

// local object: its own keys, views and triggers are what the test measures
query 99601 "FC Path Query Text"
{
    OrderBy = ascending(T);

    elements
    {
        dataitem(R; "FC Path Row")
        {
            column(T; T) { }
            filter(FilterT; T) { }
        }
    }
}

// local object: its own keys, views and triggers are what the test measures
report 99600 "FC Path Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(R; "FC Path Row")
        {
            trigger OnAfterGetRecord()
            begin
                Collected += R."Code" + '|';
            end;
        }
    }

    var
        Collected: Text;

    procedure Result(): Text
    begin
        exit(Collected);
    end;
}

// local object: its own keys, views and triggers are what the test measures
xmlport 99600 "FC Path Export"
{
    Direction = Export;
    Format = VariableText;
    TextEncoding = UTF8;

    schema
    {
        textelement(Root)
        {
            tableelement(R; "FC Path Row")
            {
                fieldelement(Value; R."Code") { }
            }
        }
    }
}

// local object: its own keys, views and triggers are what the test measures
page 99600 "FC Path List"
{
    PageType = List;
    SourceTable = "FC Path Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(C; Rec.C) { ApplicationArea = All; }
                field(T; Rec.T) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 99601 "Filter Collation Paths"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Values31(): Text
    begin
        exit('A|A.1|A-1|A_1|A 1|A1|Ä1|Á1|À1|AA|AB|AC|Ab|Ä|E|É1|E1|F|N|Ñ1|O|Ö1|P|SS|ß|Å1|Ø1|Z|Z1|1|10|9');
    end;

    local procedure AllInOrder(): Text
    begin
        exit('1|10|9|A|Ä|A 1|A.1|A_1|A1|A-1|Á1|À1|Ä1|Å1|AA|AB|AC|E|E1|É1|F|N|Ñ1|O|Ö1|Ø1|P|ß|SS|Z|Z1|');
    end;

    // The rows of each of the three filters, A.1..AB, <Ä1 and Ä.. .
    local procedure InRange(): Text
    begin
        exit('A.1|A_1|A1|A-1|Á1|À1|Ä1|Å1|AA|AB|');
    end;

    local procedure BelowA(): Text
    begin
        exit('1|10|9|A|Ä|A 1|A.1|A_1|A1|A-1|Á1|À1|');
    end;

    local procedure FromA(): Text
    begin
        exit('Ä|A 1|A.1|A_1|A1|A-1|Á1|À1|Ä1|Å1|AA|AB|AC|E|E1|É1|F|N|Ñ1|O|Ö1|Ø1|P|ß|SS|Z|Z1|');
    end;

    local procedure ExpectedCodeAndText(): Text
    begin
        exit('A.1..AB code ' + InRange() + ' text ' + InRange() + ' ; <Ä1 code ' + BelowA() + ' text ' + BelowA() +
            ' ; Ä.. code ' + FromA() + ' text ' + FromA() + ' ; ');
    end;

    local procedure ExpectedByView(): Text
    begin
        exit('A.1..AB 1 : ' + InRange() + ' ; A.1..AB 2 : ' + InRange() + ' ; <Ä1 1 : ' + BelowA() + ' ; <Ä1 2 : ' + BelowA() +
            ' ; Ä.. 1 : ' + FromA() + ' ; Ä.. 2 : ' + FromA() + ' ; ');
    end;

    local procedure FilterList(): List of [Text]
    var
        Result: List of [Text];
    begin
        Result.Add('A.1..AB');
        Result.Add('<Ä1');
        Result.Add('Ä..');
        exit(Result);
    end;

    local procedure Check(Observed: Text; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Observed);
        Observer.Expect('rows', Expected);
        Observer.Verify();
    end;

    local procedure Seed(Values: Text)
    var
        R: Record "FC Path Row";
        Look: Record "FC Path Look";
        V: Text;
    begin
        R.DeleteAll();
        Look.DeleteAll();
        foreach V in Values.Split('|') do begin
            R.Init();
            R."Code" := CopyStr(V, 1, 20);
            if not R.Get(R."Code") then begin
                R.C := R."Code";
                R.T := CopyStr(V, 1, 20);
                R.Insert();
                Look."Code" := R."Code";
                Look.C := R.C;
                Look.T := R.T;
                Look.Insert();
            end;
        end;
    end;

    local procedure Rows(var R: Record "FC Path Row") Result: Text
    begin
        if R.FindSet() then
            repeat
                Result += R."Code" + '|';
            until R.Next() = 0;
    end;

    local procedure RowsT(var R: Record "FC Path Row") Result: Text
    begin
        if R.FindSet() then
            repeat
                Result += R.T + '|';
            until R.Next() = 0;
    end;

    local procedure KeyOrders(var R: Record "FC Path Row") Result: Text
    begin
        R.Reset();
        Result := 'pk ' + Rows(R);
        R.SetCurrentKey(C);
        Result += ' code ' + Rows(R);
        R.Reset();
        R.SetCurrentKey(T);
        Result += ' text ' + RowsT(R);
    end;

    [Test]
    procedure KeyOrderOfTheValues()
    var
        R: Record "FC Path Row";
    begin
        Seed(Values31());
        Check(KeyOrders(R), 'pk ' + AllInOrder() + ' code ' + AllInOrder() + ' text ' + AllInOrder());
    end;

    [Test]
    procedure QueryOrderWithoutFilter()
    var
        QC: Query "FC Path Query Code";
        QT: Query "FC Path Query Text";
        Result: Text;
    begin
        Seed(Values31());
        QC.Open();
        while QC.Read() do
            Result += QC.C + '|';
        QC.Close();
        Result += ' text ';
        QT.Open();
        while QT.Read() do
            Result += QT.T + '|';
        QT.Close();
        Check(Result, AllInOrder() + ' text ' + AllInOrder());
    end;

    [Test]
    procedure QueryFilter()
    var
        QC: Query "FC Path Query Code";
        QT: Query "FC Path Query Text";
        F: Text;
        Result: Text;
    begin
        Seed(Values31());
        foreach F in FilterList() do begin
            Result += F + ' code ';
            QC.SetFilter(FilterC, F);
            QC.Open();
            while QC.Read() do
                Result += QC.C + '|';
            QC.Close();
            Result += ' text ';
            QT.SetFilter(FilterT, F);
            QT.Open();
            while QT.Read() do
                Result += QT.T + '|';
            QT.Close();
            Result += ' ; ';
        end;
        Check(Result, ExpectedCodeAndText());
    end;

    [Test]
    procedure SecondaryKeyFilter()
    var
        R: Record "FC Path Row";
        F: Text;
        Result: Text;
    begin
        Seed(Values31());
        foreach F in FilterList() do begin
            R.Reset();
            R.SetCurrentKey(C);
            R.SetFilter(C, F);
            Result += F + ' code ' + Rows(R);
            R.Reset();
            R.SetCurrentKey(T);
            R.SetFilter(T, F);
            Result += ' text ' + RowsT(R) + ' ; ';
        end;
        Check(Result, ExpectedCodeAndText());
    end;

    [Test]
    procedure TemporaryRangeRows()
    var
        R: Record "FC Path Row";
        TempR: Record "FC Path Row" temporary;
        Missing: Text;
        V: Text;
    begin
        Seed(Values31());
        if R.FindSet() then
            repeat
                TempR := R;
                TempR.Insert();
            until R.Next() = 0;
        TempR.SetFilter(C, 'A.1..AB');
        foreach V in InRange().TrimEnd('|').Split('|') do begin
            TempR.SetRange("Code", CopyStr(V, 1, 20));
            if TempR.IsEmpty() then
                Missing += V + '|';
        end;
        TempR.SetRange("Code");
        Check(Format(TempR.Count()) + ' missing ' + Missing, '10 missing ');
    end;

    [Test]
    procedure SetRangeAndFilterGroup()
    var
        R: Record "FC Path Row";
        Result: Text;
    begin
        Seed(Values31());
        R.SetRange(C, 'A.1', 'AB');
        Result := 'setrange code ' + Rows(R);
        R.Reset();
        R.SetRange(T, 'A.1', 'AB');
        Result += ' text ' + Rows(R);
        R.Reset();
        R.FilterGroup(2);
        R.SetFilter(C, 'A.1..AB');
        R.FilterGroup(0);
        Result += ' group code ' + Rows(R);
        R.Reset();
        R.FilterGroup(2);
        R.SetFilter(T, 'A.1..AB');
        R.FilterGroup(0);
        Result += ' group text ' + Rows(R);
        Check(Result, 'setrange code ' + InRange() + ' text ' + InRange() + ' group code ' + InRange() + ' group text ' + InRange());
    end;

    [Test]
    procedure LookupFlowFieldFilter()
    var
        R: Record "FC Path Row";
        F: Text;
        Result: Text;
    begin
        Seed(Values31());
        foreach F in FilterList() do begin
            R.Reset();
            R.SetFilter(LookupC, F);
            Result += F + ' code ' + Rows(R);
            R.Reset();
            R.SetFilter(LookupT, F);
            Result += ' text ' + Rows(R) + ' ; ';
        end;
        Check(Result, ExpectedCodeAndText());
    end;

    local procedure NewHead(var H: Record "FC Path Head")
    begin
        H.DeleteAll();
        H."Code" := 'H';
        H.Insert();
    end;

    [Test]
    procedure CalcFormulaQuotedLiteral()
    var
        H: Record "FC Path Head";
    begin
        Seed(Values31());
        NewHead(H);
        H.CalcFields(ConstRangeC, ConstRangeT, ConstLessC, ConstLessT);
        Check(
            StrSubstNo('range code=%1 text=%2 less code=%3 text=%4', H.ConstRangeC, H.ConstRangeT, H.ConstLessC, H.ConstLessT),
            'range code=10 text=10 less code=12 text=12');
    end;

    [Test]
    procedure CalcFormulaFlowFilter()
    var
        H: Record "FC Path Head";
        F: Text;
        Result: Text;
    begin
        Seed(Values31());
        NewHead(H);
        foreach F in FilterList() do begin
            H.SetFilter(FlowFilterC, F);
            H.SetFilter(FlowFilterT, F);
            H.CalcFields(FlowCntC, FlowCntT);
            Result += StrSubstNo('%1 code=%2 text=%3 ; ', F, H.FlowCntC, H.FlowCntT);
        end;
        Check(Result, 'A.1..AB code=10 text=10 ; <Ä1 code=12 text=12 ; Ä.. code=27 text=27 ; ');
    end;

    [Test]
    procedure ReportTableView()
    var
        R: Record "FC Path Row";
        Rep: Report "FC Path Report";
        F: Text;
        Result: Text;
        I: Integer;
    begin
        Seed(Values31());
        foreach F in FilterList() do
            for I := 1 to 2 do begin
                Clear(Rep);
                R.Reset();
                if I = 1 then begin
                    R.SetCurrentKey(C);
                    R.SetFilter(C, F);
                end else begin
                    R.SetCurrentKey(T);
                    R.SetFilter(T, F);
                end;
                Rep.SetTableView(R);
                Rep.RunModal();
                Result += StrSubstNo('%1 %2 : %3 ; ', F, I, Rep.Result());
            end;
        Check(Result, ExpectedByView());
    end;

    [Test]
    procedure XmlPortTableView()
    var
        R: Record "FC Path Row";
        H: Record "FC Path Head";
        Port: XmlPort "FC Path Export";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        F: Text;
        Result: Text;
        I: Integer;
    begin
        Seed(Values31());
        foreach F in FilterList() do
            for I := 1 to 2 do begin
                NewHead(H);
                Clear(Port);
                R.Reset();
                if I = 1 then begin
                    R.SetCurrentKey(C);
                    R.SetFilter(C, F);
                end else begin
                    R.SetCurrentKey(T);
                    R.SetFilter(T, F);
                end;
                Port.SetTableView(R);
                H.Out.CreateOutStream(OutS, TextEncoding::UTF8);
                Port.SetDestination(OutS);
                Port.Export();
                H.Out.CreateInStream(InS, TextEncoding::UTF8);
                Result += StrSubstNo('%1 %2 : ', F, I);
                while not InS.EOS() do begin
                    InS.ReadText(Line);
                    Result += Line.TrimStart('"').TrimEnd('"') + '|';
                end;
                Result += ' ; ';
            end;
        Check(Result, ExpectedByView());
    end;

    [Test]
    procedure PageFilter()
    var
        List: TestPage "FC Path List";
        F: Text;
        Result: Text;
        I: Integer;
    begin
        Seed(Values31());
        foreach F in FilterList() do
            for I := 1 to 2 do begin
                List.OpenView();
                if I = 1 then
                    List.Filter.SetFilter(C, F)
                else
                    List.Filter.SetFilter(T, F);
                Result += StrSubstNo('%1 %2 : ', F, I);
                if List.First() then
                    repeat
                        Result += List."Code".Value() + '|';
                    until not List.Next();
                Result += ' ; ';
                List.Close();
            end;
        Check(Result, ExpectedByView());
    end;

    [Test]
    procedure AeInCodeRange()
    var
        R: Record "FC Path Row";
        F: Text;
        Result: Text;
        ToAB: Text;
        FromAE: Text;
    begin
        Seed(Values31() + '|Æ|Æ1|AE1|AF');
        Result := 'order ' + KeyOrders(R);
        foreach F in 'A..AE|AE..AF|Æ..Æ1|AB..Æ|..Æ|Æ..|<Æ|>Æ|A.1..AB|=Æ'.Split('|') do begin
            R.Reset();
            R.SetFilter(C, F);
            Result += ' ; ' + F + ' : ' + Rows(R);
        end;
        ToAB := '1|10|9|A|Ä|A 1|A.1|A_1|A1|A-1|Á1|À1|Ä1|Å1|AA|AB|AC|';
        FromAE := 'E|E1|É1|F|N|Ñ1|O|Ö1|Ø1|P|ß|SS|Z|Z1|';
        Check(Result,
            'order pk ' + ToAB + 'Æ|Æ1|AF|' + FromAE + ' code ' + ToAB + 'Æ|Æ1|AF|' + FromAE + ' text ' + ToAB + 'Æ|Æ1|AF|' + FromAE +
            ' ; A..AE : A|Ä|A 1|A.1|A_1|A1|A-1|Á1|À1|Ä1|Å1|AA|AB|AC|Æ| ; AE..AF : Æ|Æ1|AF| ; Æ..Æ1 : Æ|Æ1| ; AB..Æ : AB|AC|Æ|' +
            ' ; ..Æ : ' + ToAB + 'Æ| ; Æ.. : Æ|Æ1|AF|' + FromAE + ' ; <Æ : ' + ToAB + ' ; >Æ : Æ1|AF|' + FromAE +
            ' ; A.1..AB : ' + InRange() + ' ; =Æ : Æ|');
    end;
}
