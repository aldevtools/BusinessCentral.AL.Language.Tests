// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-changecompany-method
// Scope: in-scope
// Fixtures for NciNamedCompanyTests.al. Per-company install code puts rows A/10 and B/20 into the first company of the Company
//   table and row C/30 into the last one. Per-database install code (no company chosen) then reads both companies through a
//   record that names them, and reads a record that names none. Each read is a TryFunction; the log row is written after it,
//   into a DataPerCompany = false table, and the first run of the event wins. Subscribers, not a Subtype = Install codeunit.
// BC versions: 27 - 29

table 75437 "LT NCI Rows"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; Amount; Integer) { }
    }

    keys { key(PK; K) { Clustered = true; } }
}

table 75438 "LT NCI Captioned"
{
    DataClassification = SystemMetadata;
    Caption = 'Other Words';

    fields
    {
        field(1; K; Code[10]) { }
        field(2; Amount; Integer) { }
    }

    keys { key(PK; K) { Clustered = true; } }
}

table 75439 "LT NCI Read"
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

codeunit 75438 "LT NCI Subs"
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
        Seed75437(Company.Name);
        Seed75438(Company.Name);
    end;

    local procedure Seed75437(Other: Text[30])
    var
        R: Record "LT NCI Rows";
    begin
        R.K := 'A';
        R.Amount := 10;
        Note('75437 insert A', Format(R.Insert()));
        R.K := 'B';
        R.Amount := 20;
        Note('75437 insert B', Format(R.Insert()));
        Clear(R);
        Note('75437 changecompany', Format(R.ChangeCompany(Other)));
        R.K := 'C';
        R.Amount := 30;
        Note('75437 insert C other', Format(R.Insert()));
    end;

    local procedure Seed75438(Other: Text[30])
    var
        R: Record "LT NCI Captioned";
    begin
        R.K := 'A';
        R.Amount := 10;
        Note('75438 insert A', Format(R.Insert()));
        R.K := 'B';
        R.Amount := 20;
        Note('75438 insert B', Format(R.Insert()));
        Clear(R);
        Note('75438 changecompany', Format(R.ChangeCompany(Other)));
        R.K := 'C';
        R.Amount := 30;
        Note('75438 insert C other', Format(R.Insert()));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Extension Triggers", 'OnInstallAppPerDatabase', '', false, false)]
    local procedure InstallPerDatabase()
    var
        Company: Record Company;
    begin
        if Session.GetExecutionContext() <> ExecutionContext::Install then
            exit;
        Company.FindFirst();
        First := Company.Name;
        Company.FindLast();
        Last := Company.Name;
        Note('company name blank', Format(CompanyName() = ''));
        AppTables();
        MsTables();
    end;

    var
        First: Text[30];
        Last: Text[30];

    local procedure AppTables()
    var
        Ops: List of [Text];
        Op: Text;
        Facts: Text;
    begin
        Ops.Add('IsEmpty');
        Ops.Add('Count');
        Ops.Add('Count filtered');
        Ops.Add('FindFirst');
        Ops.Add('FindLast');
        Ops.Add('Find -');
        Ops.Add('Find = found');
        Ops.Add('Find = none');
        Ops.Add('Get found');
        Ops.Add('Get none');
        Ops.Add('FindSet Next');
        foreach Op in Ops do begin
            Facts := '';
            Put('75437 rec session', Op, TryRec75437(Op, First, 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75437 rec other', Op, TryRec75437(Op, Last, 'C', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75437 open session', Op, TryRef(75437, Op, 'open', First, 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75437 open other', Op, TryRef(75437, Op, 'open', Last, 'C', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75437 refcc session', Op, TryRef(75437, Op, 'refcc', First, 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75437 refcc other', Op, TryRef(75437, Op, 'refcc', Last, 'C', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75437 none-rec', Op, TryRec75437(Op, '', 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75437 none-ref', Op, TryRef(75437, Op, '', '', 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75438 rec session', Op, TryRec75438(Op, First, 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75438 rec other', Op, TryRec75438(Op, Last, 'C', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75438 open session', Op, TryRef(75438, Op, 'open', First, 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75438 open other', Op, TryRef(75438, Op, 'open', Last, 'C', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75438 refcc session', Op, TryRef(75438, Op, 'refcc', First, 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75438 refcc other', Op, TryRef(75438, Op, 'refcc', Last, 'C', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75438 none-rec', Op, TryRec75438(Op, '', 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('75438 none-ref', Op, TryRef(75438, Op, '', '', 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('88570 rec session', Op, TryRec88570(Op, First, 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('88570 rec other', Op, TryRec88570(Op, Last, 'C', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('88570 open session', Op, TryRef(88570, Op, 'open', First, 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('88570 open other', Op, TryRef(88570, Op, 'open', Last, 'C', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('88570 refcc session', Op, TryRef(88570, Op, 'refcc', First, 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('88570 refcc other', Op, TryRef(88570, Op, 'refcc', Last, 'C', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('88570 none-rec', Op, TryRec88570(Op, '', 'A', Facts), Facts);
        end;
        foreach Op in Ops do begin
            Facts := '';
            Put('88570 none-ref', Op, TryRef(88570, Op, '', '', 'A', Facts), Facts);
        end;
    end;

    local procedure MsTables()
    begin
        PutMs(50, 'open', First, '50 open session');
        PutMs(50, 'open', Last, '50 open other');
        PutMs(50, 'refcc', First, '50 refcc session');
        PutMs(50, 'refcc', Last, '50 refcc other');
        PutMs(308, 'open', First, '308 open session');
        PutMs(308, 'open', Last, '308 open other');
        PutMs(308, 'refcc', First, '308 refcc session');
        PutMs(308, 'refcc', Last, '308 refcc other');
    end;

    local procedure PutMs(TableNo: Integer; Via: Text; Company: Text[30]; Grp: Text)
    var
        Facts: Text;
        Ok: Boolean;
    begin
        Facts := '';
        Put(Grp, 'IsEmpty', TryMs(TableNo, 'IsEmpty', Via, Company, Facts), Facts);
        Facts := '';
        Ok := TryMs(TableNo, 'Count', Via, Company, Facts);
        Put(Grp, 'Count', Ok, Facts);
        if Ok then
            Put(Grp, 'Count is 0', true, Format(Facts = '0'));
        Facts := '';
        Put(Grp, 'FindFirst', TryMs(TableNo, 'FindFirst', Via, Company, Facts), Facts);
    end;

    local procedure Note(Cell: Text; Facts: Text)
    begin
        Put('seed', Cell, true, Facts);
    end;

    local procedure Put(Grp: Text; Cell: Text; Ok: Boolean; Facts: Text)
    var
        Log: Record "LT NCI Read";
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

    [TryFunction]
    local procedure TryRec75437(Op: Text; Company: Text; FirstKey: Code[10]; var Facts: Text)
    var
        R: Record "LT NCI Rows";
        Found: Boolean;
        Step: Integer;
    begin
        if Company <> '' then
            R.ChangeCompany(CopyStr(Company, 1, 30));
        case Op of
            'IsEmpty':
                Facts := Format(R.IsEmpty());
            'Count':
                Facts := Format(R.Count());
            'Count filtered':
                begin
                    R.SetFilter(K, '<>%1', 'A');
                    Facts := Format(R.Count());
                end;
            'FindFirst':
                begin
                    Found := R.FindFirst();
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'FindLast':
                begin
                    Found := R.FindLast();
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Find -':
                begin
                    Found := R.Find('-');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Find = found':
                begin
                    R.K := FirstKey;
                    Found := R.Find('=');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Find = none':
                begin
                    R.K := 'Z';
                    Found := R.Find('=');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Get found':
                begin
                    Found := R.Get(FirstKey);
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Get none':
                begin
                    Found := R.Get('Z');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'FindSet Next':
                begin
                    Found := R.FindSet();
                    Facts := Format(Found);
                    if Found then
                        repeat
                            Facts += ' ' + R.K + '/' + Format(R.Amount);
                            Step := R.Next();
                            Facts += ' next=' + Format(Step);
                        until Step = 0;
                end;
        end;
    end;

    [TryFunction]
    local procedure TryRec75438(Op: Text; Company: Text; FirstKey: Code[10]; var Facts: Text)
    var
        R: Record "LT NCI Captioned";
        Found: Boolean;
        Step: Integer;
    begin
        if Company <> '' then
            R.ChangeCompany(CopyStr(Company, 1, 30));
        case Op of
            'IsEmpty':
                Facts := Format(R.IsEmpty());
            'Count':
                Facts := Format(R.Count());
            'Count filtered':
                begin
                    R.SetFilter(K, '<>%1', 'A');
                    Facts := Format(R.Count());
                end;
            'FindFirst':
                begin
                    Found := R.FindFirst();
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'FindLast':
                begin
                    Found := R.FindLast();
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Find -':
                begin
                    Found := R.Find('-');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Find = found':
                begin
                    R.K := FirstKey;
                    Found := R.Find('=');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Find = none':
                begin
                    R.K := 'Z';
                    Found := R.Find('=');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Get found':
                begin
                    Found := R.Get(FirstKey);
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Get none':
                begin
                    Found := R.Get('Z');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'FindSet Next':
                begin
                    Found := R.FindSet();
                    Facts := Format(Found);
                    if Found then
                        repeat
                            Facts += ' ' + R.K + '/' + Format(R.Amount);
                            Step := R.Next();
                            Facts += ' next=' + Format(Step);
                        until Step = 0;
                end;
        end;
    end;

    [TryFunction]
    local procedure TryRec88570(Op: Text; Company: Text; FirstKey: Code[10]; var Facts: Text)
    var
        R: Record "LT NCI XA Rows";
        Found: Boolean;
        Step: Integer;
    begin
        if Company <> '' then
            R.ChangeCompany(CopyStr(Company, 1, 30));
        case Op of
            'IsEmpty':
                Facts := Format(R.IsEmpty());
            'Count':
                Facts := Format(R.Count());
            'Count filtered':
                begin
                    R.SetFilter(K, '<>%1', 'A');
                    Facts := Format(R.Count());
                end;
            'FindFirst':
                begin
                    Found := R.FindFirst();
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'FindLast':
                begin
                    Found := R.FindLast();
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Find -':
                begin
                    Found := R.Find('-');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Find = found':
                begin
                    R.K := FirstKey;
                    Found := R.Find('=');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Find = none':
                begin
                    R.K := 'Z';
                    Found := R.Find('=');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Get found':
                begin
                    Found := R.Get(FirstKey);
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'Get none':
                begin
                    Found := R.Get('Z');
                    Facts := Format(Found) + ' ' + R.K + '/' + Format(R.Amount);
                end;
            'FindSet Next':
                begin
                    Found := R.FindSet();
                    Facts := Format(Found);
                    if Found then
                        repeat
                            Facts += ' ' + R.K + '/' + Format(R.Amount);
                            Step := R.Next();
                            Facts += ' next=' + Format(Step);
                        until Step = 0;
                end;
        end;
    end;

    // Via: 'open' = RecordRef.Open(No, false, Company), 'refcc' = RecordRef.ChangeCompany, '' = no company named.
    [TryFunction]
    local procedure TryRef(TableNo: Integer; Op: Text; Via: Text; Company: Text; FirstKey: Code[10]; var Facts: Text)
    var
        R: RecordRef;
        F1: FieldRef;
        F2: FieldRef;
        Id: RecordId;
        Found: Boolean;
        Step: Integer;
    begin
        if Via = 'open' then
            R.Open(TableNo, false, CopyStr(Company, 1, 30))
        else begin
            R.Open(TableNo);
            if Via = 'refcc' then
                R.ChangeCompany(CopyStr(Company, 1, 30));
        end;
        F1 := R.Field(1);
        F2 := R.Field(2);
        case Op of
            'IsEmpty':
                Facts := Format(R.IsEmpty());
            'Count':
                Facts := Format(R.Count());
            'Count filtered':
                begin
                    F1.SetFilter('<>%1', 'A');
                    Facts := Format(R.Count());
                end;
            'FindFirst':
                begin
                    Found := R.FindFirst();
                    Facts := Format(Found) + ' ' + Format(F1.Value()) + '/' + Format(F2.Value());
                end;
            'FindLast':
                begin
                    Found := R.FindLast();
                    Facts := Format(Found) + ' ' + Format(F1.Value()) + '/' + Format(F2.Value());
                end;
            'Find -':
                begin
                    Found := R.Find('-');
                    Facts := Format(Found) + ' ' + Format(F1.Value()) + '/' + Format(F2.Value());
                end;
            'Find = found':
                begin
                    F1.Value := FirstKey;
                    Found := R.Find('=');
                    Facts := Format(Found) + ' ' + Format(F1.Value()) + '/' + Format(F2.Value());
                end;
            'Find = none':
                begin
                    F1.Value := 'Z';
                    Found := R.Find('=');
                    Facts := Format(Found) + ' ' + Format(F1.Value()) + '/' + Format(F2.Value());
                end;
            'Get found':
                begin
                    F1.Value := FirstKey;
                    Id := R.RecordId();
                    Clear(F1);
                    F1 := R.Field(1);
                    F1.Value := '';
                    Found := R.Get(Id);
                    Facts := Format(Found) + ' ' + Format(F1.Value()) + '/' + Format(F2.Value());
                end;
            'Get none':
                begin
                    F1.Value := 'Z';
                    Id := R.RecordId();
                    Clear(F1);
                    F1 := R.Field(1);
                    F1.Value := '';
                    Found := R.Get(Id);
                    Facts := Format(Found) + ' ' + Format(F1.Value()) + '/' + Format(F2.Value());
                end;
            'FindSet Next':
                begin
                    Found := R.FindSet();
                    Facts := Format(Found);
                    if Found then
                        repeat
                            Facts += ' ' + Format(F1.Value()) + '/' + Format(F2.Value());
                            Step := R.Next();
                            Facts += ' next=' + Format(Step);
                        until Step = 0;
                end;
        end;
    end;

    // Microsoft tables. Their rows differ between versions and artifacts: the row count is logged ('Count'), and the tests
    // assert only that IsEmpty, 'Count is 0' and FindFirst of this install agree.
    [TryFunction]
    local procedure TryMs(TableNo: Integer; Op: Text; Via: Text; Company: Text; var Facts: Text)
    var
        R: RecordRef;
    begin
        if Via = 'open' then
            R.Open(TableNo, false, CopyStr(Company, 1, 30))
        else begin
            R.Open(TableNo);
            R.ChangeCompany(CopyStr(Company, 1, 30));
        end;
        case Op of
            'IsEmpty':
                Facts := Format(R.IsEmpty());
            'Count':
                Facts := Format(R.Count());
            'FindFirst':
                Facts := Format(R.FindFirst());
        end;
    end;
}
