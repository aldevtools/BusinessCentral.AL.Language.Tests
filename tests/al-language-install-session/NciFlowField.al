// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-flowfields
// Scope: in-scope
// Fixtures for NciFlowFieldTests.al. Per-company install code puts rows into the first company of the Company table and
//   into the last one. Per-database install code (no company chosen) then reads them with FlowFields, CalcFields and
//   CountApprox, and reads Microsoft tables, through records that name a company and records that name none. Each read is
//   a TryFunction; the log row is written after it, into a DataPerCompany = false table, and the first run of the event
//   wins. A number of rows of a Microsoft table differs between artifacts: the log holds only "more than 0".
// BC versions: 27 - 29

table 79274 "LT NCF Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; No; Integer) { }
        field(3; Amount; Integer) { }
        field(4; Words; Text[30]) { }
    }

    keys { key(PK; K, No) { Clustered = true; } }
}

table 79285 "LT NCF Global Line"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; No; Integer) { }
    }

    keys { key(PK; K, No) { Clustered = true; } }
}

table 79275 "LT NCF Shared"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; No; Integer) { }
        field(3; "Has Line"; Boolean) { FieldClass = FlowField; CalcFormula = exist("LT NCF Line" where(K = field(K))); }
    }

    keys { key(PK; K) { Clustered = true; } }
}

table 79276 "LT NCF Shared Empty"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; No; Integer) { }
    }

    keys { key(PK; K) { Clustered = true; } }
}

table 79277 "LT NCF Leaf"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; No; Integer) { }
    }

    keys { key(PK; K, No) { Clustered = true; } }
}

table 79278 "LT NCF Mid"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; No; Integer) { }
        field(3; "Has Leaf"; Boolean) { FieldClass = FlowField; CalcFormula = exist("LT NCF Leaf" where(K = field(K))); }
    }

    keys { key(PK; K, No) { Clustered = true; } }
}

table 79286 "LT NCF Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; Amount; Integer) { }
        field(3; Picture; Blob) { }
        field(4; "To Date"; Date) { }
        field(10; "Line Count"; Integer) { FieldClass = FlowField; CalcFormula = count("LT NCF Line" where(K = field(K))); }
        field(11; "Has Line"; Boolean) { FieldClass = FlowField; CalcFormula = exist("LT NCF Line" where(K = field(K))); }
        field(12; "Line Sum"; Integer) { FieldClass = FlowField; CalcFormula = sum("LT NCF Line".Amount where(K = field(K))); }
        field(13; "Line Words"; Text[30]) { FieldClass = FlowField; CalcFormula = lookup("LT NCF Line".Words where(K = field(K))); }
        field(14; "Line Max"; Integer) { FieldClass = FlowField; CalcFormula = max("LT NCF Line".Amount where(K = field(K))); }
        field(15; "Leaf Count"; Integer) { FieldClass = FlowField; CalcFormula = count("LT NCF Leaf" where(K = field(K))); }
        field(16; "Mid Plain"; Integer) { FieldClass = FlowField; CalcFormula = count("LT NCF Mid"); }
        field(17; "Mid With Leaf"; Integer) { FieldClass = FlowField; CalcFormula = count("LT NCF Mid" where("Has Leaf" = const(true))); }
        field(18; "Mid By Leaf Count"; Integer) { FieldClass = FlowField; CalcFormula = count("LT NCF Mid" where(No = field("Leaf Count"))); }
        field(20; "Global Count"; Integer) { FieldClass = FlowField; CalcFormula = count("LT NCF Global Line" where(K = field(K))); }
        field(21; "Has Global"; Boolean) { FieldClass = FlowField; CalcFormula = exist("LT NCF Global Line" where(K = field(K))); }
        field(22; "Shared Plain"; Integer) { FieldClass = FlowField; CalcFormula = count("LT NCF Shared"); }
        field(23; "Shared By Line Count"; Integer) { FieldClass = FlowField; CalcFormula = count("LT NCF Shared" where(No = field("Line Count"))); }
        field(24; "Empty By Line Count"; Integer) { FieldClass = FlowField; CalcFormula = count("LT NCF Shared Empty" where(No = field("Line Count"))); }
        field(32; "Period At"; Integer) { FieldClass = FlowField; CalcFormula = count("Accounting Period" where("Starting Date" = field("To Date"))); }
        field(30; "Period Count"; Integer) { FieldClass = FlowField; CalcFormula = count("Accounting Period"); }
        field(31; "Has Period"; Boolean) { FieldClass = FlowField; CalcFormula = exist("Accounting Period"); }
        field(40; "Series Count"; Integer) { FieldClass = FlowField; CalcFormula = count("No. Series"); }
        field(41; "Has Series"; Boolean) { FieldClass = FlowField; CalcFormula = exist("No. Series"); }
    }

    keys { key(PK; K) { Clustered = true; } }
}

table 79287 "LT NCF Read"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; Grp; Text[60]) { }
        field(2; Cell; Text[60]) { }
        field(3; Facts; Text[250]) { }
        field(4; "Error Code"; Text[100]) { }
    }

    keys { key(PK; Grp, Cell) { Clustered = true; } }
}

codeunit 79282 "LT NCF Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerCompany', '', false, false)]
    local procedure InstallPerCompany()
    var
        Company: Record Company;
        First: Text[30];
    begin
        if Session.GetExecutionContext() <> ExecutionContext::Install then
            exit;
        Company.FindFirst();
        First := Company.Name;
        Company.FindLast();
        if (CompanyName() <> First) or (Company.Name = First) then
            exit;
        Head('', 'A', 10);
        Head('', 'B', 20);
        Head(Company.Name, 'C', 30);
        Line('', 'A', 1, 4);
        Line('', 'A', 2, 3);
        Line(Company.Name, 'C', 1, 5);
        Line(Company.Name, 'C', 2, 6);
        Line(Company.Name, 'C', 3, 7);
        GlobalRows('A', 1);
        GlobalRows('C', 4);
        SharedRow('A');
        SharedRow('B');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerDatabase', '', false, false)]
    local procedure InstallPerDatabase()
    begin
        if Session.GetExecutionContext() <> ExecutionContext::Install then
            exit;
        Measure();
    end;

    local procedure Measure()
    var
        Company: Record Company;
        First: Text[30];
        Last: Text[30];
    begin
        Company.FindFirst();
        First := Company.Name;
        Company.FindLast();
        Last := Company.Name;
        Heads('head first', First, 'A');
        Heads('head last', Last, 'C');
        Heads('head none', '', 'A');
        Refs('ref first', First, 'A');
        Refs('ref none', '', 'A');
        MsTables('3901', 3901, First, Last);
        MsTables('8888', 8888, First, Last);
        MsTables('50', 50, First, Last);
        NoCompanySources();
        Sorted('sort line', First, 'line');
        Sorted('sort global', First, 'global');
        Sorted('sort 50', First, '50');
    end;

    local procedure Head(Other: Text[30]; Name: Code[10]; Number: Integer)
    var
        R: Record "LT NCF Head";
        S: OutStream;
    begin
        if Other <> '' then
            R.ChangeCompany(Other);
        R.K := Name;
        R.Amount := Number;
        R."To Date" := ToDate(Name);
        R.Picture.CreateOutStream(S);
        S.WriteText('picture ' + Name);
        if R.Insert() then;
    end;

    // A carries the start of an accounting period, the other rows a date that starts none.
    local procedure ToDate(Name: Code[10]): Date
    var
        Period: Record "Accounting Period";
    begin
        if (Name = 'A') and Period.FindFirst() then
            exit(Period."Starting Date");
        exit(19000101D);
    end;

    local procedure SharedRow(Name: Code[10])
    var
        R: Record "LT NCF Shared";
    begin
        R.K := Name;
        if R.Insert() then;
    end;

    local procedure Line(Other: Text[30]; Name: Code[10]; No: Integer; Number: Integer)
    var
        R: Record "LT NCF Line";
    begin
        if Other <> '' then
            R.ChangeCompany(Other);
        R.K := Name;
        R.No := No;
        R.Amount := Number;
        R.Words := 'words ' + Name + Format(No);
        if R.Insert() then;
    end;

    local procedure GlobalRows(Name: Code[10]; Rows: Integer)
    var
        R: Record "LT NCF Global Line";
        No: Integer;
    begin
        for No := 1 to Rows do begin
            R.K := Name;
            R.No := No;
            if R.Insert() then;
        end;
    end;

    local procedure Heads(Grp: Text; Company: Text[30]; FirstKey: Code[10])
    var
        Ops: List of [Text];
        Op: Text;
        Facts: Text;
    begin
        Ops.AddRange('CountApprox', 'CountApprox filtered', 'CountApprox no match', 'CountApprox FF app', 'Count');
        Ops.AddRange('CalcFields app', 'CalcFields global', 'CalcFields 50', 'CalcFields 308', 'CalcFields blob', 'CalcFields none key');
        Ops.AddRange('Count FF app', 'Count FF number', 'Count FF global', 'Count FF 50', 'Count FF 308', 'Count FF 50 no');
        Ops.AddRange('IsEmpty FF app', 'IsEmpty FF 50', 'FindFirst FF app', 'FindFirst FF 50');
        Ops.AddRange('FindSet FF app', 'FindSet FF global', 'FindSet FF 50', 'FindSet FF 308');
        Ops.AddRange('FindSet auto app', 'FindSet auto global', 'FindSet auto 50', 'FindSet auto 308', 'Get auto app', 'Get auto 50');
        // CalcFields of the Blob with no company fails the whole install: the TryFunction does not catch its error (leg 1).
        if (Company = '') and (CompanyName() = '') then
            Ops.Remove('CalcFields blob');
        foreach Op in Ops do begin
            Facts := '';
            Put(Grp, Op, TryHead(Op, Company, FirstKey, Facts), Facts);
        end;
    end;

    [TryFunction]
    local procedure TryHead(Op: Text; Company: Text[30]; FirstKey: Code[10]; var Facts: Text)
    var
        R: Record "LT NCF Head";
    begin
        if Company <> '' then
            R.ChangeCompany(Company);
        case Op of
            'CountApprox':
                Facts := Format(R.CountApprox());
            'CountApprox filtered':
                begin
                    R.SetFilter(K, '<>%1', 'A');
                    Facts := Format(R.CountApprox());
                end;
            'CountApprox no match':
                begin
                    R.SetRange(K, 'Z');
                    Facts := Format(R.CountApprox());
                end;
            'CountApprox FF app':
                begin
                    R.SetRange("Has Line", true);
                    Facts := Format(R.CountApprox());
                end;
            'Count':
                Facts := Format(R.Count());
            'CalcFields app':
                begin
                    R.K := FirstKey;
                    R.CalcFields("Line Count", "Has Line", "Line Sum", "Line Words", "Line Max");
                    Facts := StrSubstNo('%1 %2 %3 %4 %5', R."Line Count", R."Has Line", R."Line Sum", R."Line Words", R."Line Max");
                end;
            'CalcFields none key':
                begin
                    R.K := 'Z';
                    R.CalcFields("Line Count", "Has Line", "Line Sum", "Line Words", "Line Max");
                    Facts := StrSubstNo('%1 %2 %3 %4 %5', R."Line Count", R."Has Line", R."Line Sum", R."Line Words", R."Line Max");
                end;
            'CalcFields global':
                begin
                    R.K := FirstKey;
                    R.CalcFields("Global Count");
                    Facts := Format(R."Global Count");
                end;
            'CalcFields 50':
                begin
                    R.CalcFields("Period Count", "Has Period");
                    Facts := StrSubstNo('%1 %2', R."Period Count" > 0, R."Has Period");
                end;
            'CalcFields 308':
                begin
                    R.CalcFields("Series Count", "Has Series");
                    Facts := StrSubstNo('%1 %2', R."Series Count" > 0, R."Has Series");
                end;
            'CalcFields blob':
                begin
                    R.K := FirstKey;
                    R.CalcFields(Picture);
                    Facts := Format(R.Picture.HasValue());
                end;
            'Count FF app':
                begin
                    R.SetRange("Has Line", true);
                    Facts := Format(R.Count());
                end;
            'Count FF number':
                begin
                    R.SetFilter("Line Count", '>=2');
                    Facts := Format(R.Count());
                end;
            'Count FF global':
                begin
                    R.SetRange("Has Global", true);
                    Facts := Format(R.Count());
                end;
            'Count FF 50':
                begin
                    R.SetRange("Has Period", true);
                    Facts := Format(R.Count());
                end;
            'Count FF 50 no':
                begin
                    R.SetRange("Has Period", false);
                    Facts := Format(R.Count());
                end;
            'Count FF 308':
                begin
                    R.SetRange("Has Series", true);
                    Facts := Format(R.Count());
                end;
            'IsEmpty FF app':
                begin
                    R.SetRange("Has Line", true);
                    Facts := Format(R.IsEmpty());
                end;
            'IsEmpty FF 50':
                begin
                    R.SetRange("Has Period", true);
                    Facts := Format(R.IsEmpty());
                end;
            'FindFirst FF app':
                begin
                    R.SetRange("Has Line", true);
                    Facts := Format(R.FindFirst()) + ' ' + R.K;
                end;
            'FindFirst FF 50':
                begin
                    R.SetRange("Has Period", true);
                    Facts := Format(R.FindFirst()) + ' ' + R.K;
                end;
            'FindSet FF app':
                begin
                    R.SetRange("Has Line", true);
                    Facts := Walk(R);
                end;
            'FindSet FF global':
                begin
                    R.SetRange("Has Global", true);
                    Facts := Walk(R);
                end;
            'FindSet FF 50':
                begin
                    R.SetRange("Has Period", true);
                    Facts := Walk(R);
                end;
            'FindSet FF 308':
                begin
                    R.SetRange("Has Series", true);
                    Facts := Walk(R);
                end;
            'FindSet auto app':
                begin
                    R.SetAutoCalcFields("Line Count", "Has Line", "Line Sum", "Line Words", "Line Max");
                    Facts := Walk(R);
                end;
            'FindSet auto global':
                begin
                    R.SetAutoCalcFields("Global Count");
                    Facts := Walk(R);
                end;
            'FindSet auto 50':
                begin
                    R.SetAutoCalcFields("Period Count", "Has Period");
                    Facts := Walk(R);
                end;
            'FindSet auto 308':
                begin
                    R.SetAutoCalcFields("Series Count", "Has Series");
                    Facts := Walk(R);
                end;
            'Get auto app':
                begin
                    R.SetAutoCalcFields("Line Count");
                    Facts := Format(R.Get(FirstKey)) + ' ' + Format(R."Line Count");
                end;
            'Get auto 50':
                begin
                    R.SetAutoCalcFields("Period Count");
                    Facts := Format(R.Get(FirstKey)) + ' ' + Format(R."Period Count" > 0);
                end;
        end;
    end;

    local procedure Walk(var R: Record "LT NCF Head") Facts: Text
    begin
        if not R.FindSet() then
            exit('none');
        repeat
            Facts += StrSubstNo('%1: %2 %3 %4 %5 %6', R.K, R."Line Count", R."Has Line", R."Line Sum", R."Line Words", R."Line Max");
            Facts += StrSubstNo(' g%1 p%2 %3 s%4 %5; ', R."Global Count", R."Period Count" > 0, R."Has Period", R."Series Count" > 0, R."Has Series");
        until R.Next() = 0;
    end;

    local procedure Refs(Grp: Text; Company: Text[30]; FirstKey: Code[10])
    var
        Ops: List of [Text];
        Op: Text;
        Facts: Text;
    begin
        Ops.AddRange('CountApprox', 'CalcField app', 'CalcField 50', 'Count FF app', 'Count FF 50', 'FindSet auto app', 'FindSet auto 50');
        foreach Op in Ops do begin
            Facts := '';
            Put(Grp, Op, TryRef(Op, Company, FirstKey, Facts), Facts);
        end;
    end;

    [TryFunction]
    local procedure TryRef(Op: Text; Company: Text[30]; FirstKey: Code[10]; var Facts: Text)
    var
        R: RecordRef;
        F: FieldRef;
        Number: Integer;
    begin
        R.Open(Database::"LT NCF Head", false, Company);
        case Op of
            'CountApprox':
                Facts := Format(R.CountApprox());
            'CalcField app':
                begin
                    F := R.Field(1);
                    F.Value := FirstKey;
                    F := R.Field(10);
                    F.CalcField();
                    Facts := Format(F.Value());
                end;
            'CalcField 50':
                begin
                    F := R.Field(30);
                    F.CalcField();
                    Number := F.Value();
                    Facts := Format(Number > 0);
                end;
            'Count FF app':
                begin
                    F := R.Field(11);
                    F.SetRange(true);
                    Facts := Format(R.Count());
                end;
            'Count FF 50':
                begin
                    F := R.Field(31);
                    F.SetRange(true);
                    Facts := Format(R.Count());
                end;
            'FindSet auto app':
                begin
                    R.SetAutoCalcFields(10);
                    F := R.Field(10);
                    if R.FindSet() then
                        repeat
                            Facts += Format(F.Value()) + ' ';
                        until R.Next() = 0;
                end;
            'FindSet auto 50':
                begin
                    R.SetAutoCalcFields(30);
                    F := R.Field(30);
                    if R.FindSet() then
                        repeat
                            Number := F.Value();
                            Facts += Format(Number > 0) + ' ';
                        until R.Next() = 0;
                end;
        end;
    end;

    local procedure MsTables(Grp: Text; TableNo: Integer; First: Text[30]; Last: Text[30])
    var
        Ops: List of [Text];
        Op: Text;
    begin
        Ops.AddRange('IsEmpty', 'FindFirst', 'Count', 'CountApprox');
        foreach Op in Ops do begin
            PutMs(Grp, 'open first ', TableNo, Op, First, false);
            PutMs(Grp, 'open last ', TableNo, Op, Last, false);
            PutMs(Grp, 'change first ', TableNo, Op, First, true);
            PutMs(Grp, 'none ', TableNo, Op, '', false);
        end;
    end;

    local procedure PutMs(Grp: Text; Via: Text; TableNo: Integer; Op: Text; Company: Text[30]; Change: Boolean)
    var
        Facts: Text;
        Ok: Boolean;
    begin
        Ok := TryMs(TableNo, Op, Company, Change, Facts);
        Put(Grp, Via + Op, Ok, Facts);
        if Ok and (Op in ['Count', 'CountApprox']) then
            Put(Grp, Via + Op + ' is 0', true, Format(Facts = '0'));
    end;

    [TryFunction]
    local procedure TryMs(TableNo: Integer; Op: Text; Company: Text[30]; Change: Boolean; var Facts: Text)
    var
        R: RecordRef;
    begin
        if Change then begin
            R.Open(TableNo);
            R.ChangeCompany(Company);
        end else
            R.Open(TableNo, false, Company);
        case Op of
            'IsEmpty':
                Facts := Format(R.IsEmpty());
            'FindFirst':
                Facts := Format(R.FindFirst());
            'Count':
                Facts := Format(R.Count());
            'CountApprox':
                Facts := Format(R.CountApprox());
        end;
    end;

    // A record that names no company: FlowFields over one more per-company table, over a shared table and compared with a
    // FlowField of the record. A condition on a FlowField of a shared source table is not here: it fails the install.
    local procedure NoCompanySources()
    var
        Numbers: List of [Integer];
        Number: Integer;
        Facts: Text;
    begin
        Numbers.AddRange(10, 15, 16, 17, 18, 22, 23, 24);
        foreach Number in Numbers do begin
            Facts := '';
            Put('none ff', 'CalcFields ' + Format(Number), TryCalc(Number, false, Facts), Facts);
            Facts := '';
            Put('none ff', 'FieldRef ' + Format(Number), TryCalc(Number, true, Facts), Facts);
        end;
    end;

    [TryFunction]
    local procedure TryCalc(Number: Integer; ByRef: Boolean; var Facts: Text)
    var
        R: Record "LT NCF Head";
        RecRef: RecordRef;
        F: FieldRef;
    begin
        R.K := 'A';
        if ByRef then begin
            RecRef.GetTable(R);
            F := RecRef.Field(Number);
            F.CalcField();
            Facts := Format(F.Value());
            exit;
        end;
        case Number of
            10:
                begin
                    R.CalcFields("Line Count");
                    Facts := Format(R."Line Count");
                end;
            15:
                begin
                    R.CalcFields("Leaf Count");
                    Facts := Format(R."Leaf Count");
                end;
            16:
                begin
                    R.CalcFields("Mid Plain");
                    Facts := Format(R."Mid Plain");
                end;
            17:
                begin
                    R.CalcFields("Mid With Leaf");
                    Facts := Format(R."Mid With Leaf");
                end;
            18:
                begin
                    R.CalcFields("Mid By Leaf Count");
                    Facts := Format(R."Mid By Leaf Count");
                end;
            22:
                begin
                    R.CalcFields("Shared Plain");
                    Facts := Format(R."Shared Plain");
                end;
            23:
                begin
                    R.CalcFields("Shared By Line Count");
                    Facts := Format(R."Shared By Line Count");
                end;
            24:
                begin
                    R.CalcFields("Empty By Line Count");
                    Facts := Format(R."Empty By Line Count");
                end;
        end;
    end;

    // Reads of a named company in the order of a FlowField.
    local procedure Sorted(Grp: Text; Company: Text[30]; KeyName: Text)
    var
        Ops: List of [Text];
        Op: Text;
        Facts: Text;
    begin
        Ops.AddRange('FindSet', 'FindSet desc', 'FindFirst', 'FindLast', 'Find -', 'Find +');
        foreach Op in Ops do begin
            Facts := '';
            Put(Grp, Op, TrySorted(Op, Company, KeyName, Facts), Facts);
        end;
    end;

    [TryFunction]
    local procedure TrySorted(Op: Text; Company: Text[30]; KeyName: Text; var Facts: Text)
    var
        R: Record "LT NCF Head";
    begin
        R.ChangeCompany(Company);
        case KeyName of
            'line':
                R.SetCurrentKey("Line Count");
            'global':
                R.SetCurrentKey("Global Count");
            '50':
                R.SetCurrentKey("Period At");
        end;
        case Op of
            'FindSet', 'FindSet desc':
                begin
                    if Op = 'FindSet desc' then
                        R.Ascending(false);
                    if R.FindSet() then
                        repeat
                            Facts += R.K + ' ';
                        until R.Next() = 0;
                end;
            'FindFirst':
                if R.FindFirst() then
                    Facts := Filled(R);
            'FindLast':
                if R.FindLast() then
                    Facts := Filled(R);
            'Find -':
                if R.Find('-') then
                    Facts := Filled(R);
            'Find +':
                if R.Find('+') then
                    Facts := Filled(R);
        end;
    end;

    // The row and the three FlowFields a sort can fill.
    local procedure Filled(var R: Record "LT NCF Head"): Text
    begin
        exit(StrSubstNo('%1 %2/%3/%4', R.K, R."Line Count", R."Global Count", R."Period At" > 0));
    end;

    local procedure Put(Grp: Text; Cell: Text; Ok: Boolean; Facts: Text)
    var
        Log: Record "LT NCF Read";
    begin
        Log.Grp := CopyStr(Grp, 1, MaxStrLen(Log.Grp));
        Log.Cell := CopyStr(Cell, 1, MaxStrLen(Log.Cell));
        if Ok then
            Log.Facts := CopyStr(Facts, 1, MaxStrLen(Log.Facts))
        else begin
            Log.Facts := CopyStr('error: ' + GetLastErrorText(), 1, MaxStrLen(Log.Facts));
            Log."Error Code" := CopyStr(GetLastErrorCode(), 1, MaxStrLen(Log."Error Code"));
        end;
        if Log.Insert() then;
    end;
}
