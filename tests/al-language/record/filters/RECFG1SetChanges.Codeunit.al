// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10646 (runner pull request 11262, review round 6).
// Area: a report and an XmlPort export while the group 1 filters change from one set of fields to another. The value is the
//   ids of the rows the object's OnAfterGetRecord saw.
//   Table "REC FG1 G1 Row" (declared in RECFG1SetChanges.Codeunit.al), rows 1 to 5: Flag = even, Tag = 6 - Id, Dec = Id,
//   Name = 'N' + Id. Every filter named below is set in filter group 1 by another variable of the table.
// Test names: Rep or Port _ F (no SetTableView) or H (SetTableView of a variable that never had a filter) _ change.
//   Flag = true is "flag", Dec = 3 "dec3", Dec 3..5 "dec35", Dec 1..3 "dec13", Name = 'N3' "name3".
//   change (set before SetTableView; changed before the run; changed in the first row):
//   BtoD3 (flag;;dec3 and no flag), BtoD35 (flag;;dec35 and no flag), BaddD35 (flag;;dec35), BtoN3 (flag;;name3 and no flag),
//   DtoB (dec13;;flag and no dec), D (dec13;;), N (name3;;), BD (flag, dec35;;), Back (flag;;no flag), BackD (dec13;;no dec),
//   BtoDtoB_pre (flag;dec35 and no flag;), BtoD3_pre (flag;dec3 and no flag;), BaddD35_pre (flag;dec35;),
//   DtoB_pre (dec13;flag and no dec;), BtoDrow_pre (flag;dec3;no flag).
// BC versions: 28.5 (measured with a standalone app, two equal runs); 27.5 and 29.0 by the corpus CI

table 63307 "REC FG1 G1 Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } field(3; Tag; Integer) { } field(4; Dec; Decimal) { } field(5; Name; Text[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 63318 "REC FG1 SC Set"
{
    SingleInstance = true;

    var
        Seen: Text;
        Calls: Integer;

    procedure Reset()
    var
        R: Record "REC FG1 G1 Row";
        I: Integer;
    begin
        Act('clear');
        R.Reset();
        R.DeleteAll();
        for I := 1 to 5 do begin
            R.Init();
            R.Id := I;
            R.Flag := I mod 2 = 0;
            R.Tag := 6 - I;
            R.Dec := I;
            R.Name := 'N' + Format(I);
            R.Insert();
        end;
        Seen := '';
        Calls := 0;
        Commit();
    end;

    procedure Add(T: Text)
    begin
        Seen += T + ' ';
    end;

    procedure First(): Boolean
    begin
        Calls += 1;
        exit(Calls = 1);
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;

    procedure Act(What: Text)
    var
        R: Record "REC FG1 G1 Row";
    begin
        R.FilterGroup(1);
        case What of
            'clear':
                begin
                    R.SetRange(Flag);
                    R.SetRange(Tag);
                    R.SetRange(Dec);
                    R.SetRange(Name);
                end;
            'flag':
                R.SetRange(Flag, true);
            'unflag':
                R.SetRange(Flag);
            'dec3':
                R.SetRange(Dec, 3);
            'dec13':
                R.SetRange(Dec, 1, 3);
            'dec35':
                R.SetRange(Dec, 3, 5);
            'undec':
                R.SetRange(Dec);
            'name3':
                R.SetRange(Name, 'N3');
            'tag1':
                R.SetRange(Tag, 1);
            'tag3':
                R.SetRange(Tag, 3);
            'tag5':
                R.SetRange(Tag, 5);
        end;
        R.FilterGroup(0);
    end;

    procedure Acts(List: Text)
    var
        Part: Text;
    begin
        foreach Part in List.Split(',') do
            if Part <> '' then
                Act(Part);
    end;
}

report 63303 "REC FG1 SC Rep"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    dataset
    {
        dataitem(Rows; "REC FG1 G1 Row")
        {
            trigger OnAfterGetRecord()
            var
                S: Codeunit "REC FG1 SC Set";
            begin
                S.Add(Format(Rows.Id));
                if S.First() then
                    S.Acts(InRow);
            end;
        }
    }
    var
        InRow: Text;

    procedure Change(List: Text)
    begin
        InRow := List;
    end;
}

xmlport 63303 "REC FG1 SC Port"
{
    Direction = Export;
    UseRequestPage = false;
    schema
    {
        textelement(Root)
        {
            tableelement(Rows; "REC FG1 G1 Row")
            {
                fieldelement(Id; Rows.Id) { }
                trigger OnAfterGetRecord()
                var
                    S: Codeunit "REC FG1 SC Set";
                begin
                    S.Add(Format(Rows.Id));
                    if S.First() then
                        S.Acts(InRow);
                end;
            }
        }
    }
    var
        InRow: Text;

    procedure Change(List: Text)
    begin
        InRow := List;
    end;
}

codeunit 63319 "REC FG1 SC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Rep_F_BtoD3()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        S.Acts('');
        V.Change('dec3,unflag');
        V.Run();
        Observer.Observe('Rep_F_BtoD3', S.Result());
        Observer.Expect('Rep_F_BtoD3', '2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_BtoD3()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        S.Acts('');
        V.Change('dec3,unflag');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_BtoD3', S.Result());
        Observer.Expect('Port_F_BtoD3', '2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_BtoD3()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('dec3,unflag');
        V.Run();
        Observer.Observe('Rep_H_BtoD3', S.Result());
        Observer.Expect('Rep_H_BtoD3', '2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_BtoD3()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('dec3,unflag');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_BtoD3', S.Result());
        Observer.Expect('Port_H_BtoD3', '2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_BtoD35()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        S.Acts('');
        V.Change('dec35,unflag');
        V.Run();
        Observer.Observe('Rep_F_BtoD35', S.Result());
        Observer.Expect('Rep_F_BtoD35', '2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_BtoD35()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        S.Acts('');
        V.Change('dec35,unflag');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_BtoD35', S.Result());
        Observer.Expect('Port_F_BtoD35', '2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_BtoD35()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('dec35,unflag');
        V.Run();
        Observer.Observe('Rep_H_BtoD35', S.Result());
        Observer.Expect('Rep_H_BtoD35', '2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_BtoD35()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('dec35,unflag');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_BtoD35', S.Result());
        Observer.Expect('Port_H_BtoD35', '2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_BaddD35()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        S.Acts('');
        V.Change('dec35');
        V.Run();
        Observer.Observe('Rep_F_BaddD35', S.Result());
        Observer.Expect('Rep_F_BaddD35', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_BaddD35()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        S.Acts('');
        V.Change('dec35');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_BaddD35', S.Result());
        Observer.Expect('Port_F_BaddD35', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_BaddD35()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('dec35');
        V.Run();
        Observer.Observe('Rep_H_BaddD35', S.Result());
        Observer.Expect('Rep_H_BaddD35', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_BaddD35()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('dec35');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_BaddD35', S.Result());
        Observer.Expect('Port_H_BaddD35', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_BtoN3()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        S.Acts('');
        V.Change('name3,unflag');
        V.Run();
        Observer.Observe('Rep_F_BtoN3', S.Result());
        Observer.Expect('Rep_F_BtoN3', '2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_BtoN3()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        S.Acts('');
        V.Change('name3,unflag');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_BtoN3', S.Result());
        Observer.Expect('Port_F_BtoN3', '2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_BtoN3()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('name3,unflag');
        V.Run();
        Observer.Observe('Rep_H_BtoN3', S.Result());
        Observer.Expect('Rep_H_BtoN3', '2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_BtoN3()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('name3,unflag');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_BtoN3', S.Result());
        Observer.Expect('Port_H_BtoN3', '2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_DtoB()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('dec13');
        S.Acts('');
        V.Change('flag,undec');
        V.Run();
        Observer.Observe('Rep_F_DtoB', S.Result());
        Observer.Expect('Rep_F_DtoB', '1 2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_DtoB()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('dec13');
        S.Acts('');
        V.Change('flag,undec');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_DtoB', S.Result());
        Observer.Expect('Port_F_DtoB', '1 2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_DtoB()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('dec13');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('flag,undec');
        V.Run();
        Observer.Observe('Rep_H_DtoB', S.Result());
        Observer.Expect('Rep_H_DtoB', '1 2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_DtoB()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('dec13');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('flag,undec');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_DtoB', S.Result());
        Observer.Expect('Port_H_DtoB', '1 2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_D()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('dec13');
        S.Acts('');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_F_D', S.Result());
        Observer.Expect('Rep_F_D', '1 2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_D()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('dec13');
        S.Acts('');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_D', S.Result());
        Observer.Expect('Port_F_D', '1 2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_D()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('dec13');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_H_D', S.Result());
        Observer.Expect('Rep_H_D', '1 2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_D()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('dec13');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_D', S.Result());
        Observer.Expect('Port_H_D', '1 2 3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_N()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('name3');
        S.Acts('');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_F_N', S.Result());
        Observer.Expect('Rep_F_N', '3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_N()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('name3');
        S.Acts('');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_N', S.Result());
        Observer.Expect('Port_F_N', '3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_N()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('name3');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_H_N', S.Result());
        Observer.Expect('Rep_H_N', '3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_N()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('name3');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_N', S.Result());
        Observer.Expect('Port_H_N', '3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_BD()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag,dec35');
        S.Acts('');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_F_BD', S.Result());
        Observer.Expect('Rep_F_BD', '4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_BD()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag,dec35');
        S.Acts('');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_BD', S.Result());
        Observer.Expect('Port_F_BD', '4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_BD()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag,dec35');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_H_BD', S.Result());
        Observer.Expect('Rep_H_BD', '4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_BD()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag,dec35');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_BD', S.Result());
        Observer.Expect('Port_H_BD', '4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_Back()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        S.Acts('');
        V.Change('unflag');
        V.Run();
        Observer.Observe('Rep_F_Back', S.Result());
        Observer.Expect('Rep_F_Back', '2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_Back()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        S.Acts('');
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_Back', S.Result());
        Observer.Expect('Port_F_Back', '2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_Back()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('unflag');
        V.Run();
        Observer.Observe('Rep_H_Back', S.Result());
        Observer.Expect('Rep_H_Back', '2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_Back()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_Back', S.Result());
        Observer.Expect('Port_H_Back', '2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_BackD()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('dec13');
        S.Acts('');
        V.Change('undec');
        V.Run();
        Observer.Observe('Rep_F_BackD', S.Result());
        Observer.Expect('Rep_F_BackD', '1 2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_BackD()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('dec13');
        S.Acts('');
        V.Change('undec');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_BackD', S.Result());
        Observer.Expect('Port_F_BackD', '1 2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_BackD()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('dec13');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('undec');
        V.Run();
        Observer.Observe('Rep_H_BackD', S.Result());
        Observer.Expect('Rep_H_BackD', '1 2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_BackD()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('dec13');
        V.SetTableView(Row);
        S.Acts('');
        V.Change('undec');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_BackD', S.Result());
        Observer.Expect('Port_H_BackD', '1 2 3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_BtoDtoB_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        S.Acts('dec35,unflag');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_F_BtoDtoB_pre', S.Result());
        Observer.Expect('Rep_F_BtoDtoB_pre', '3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_BtoDtoB_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        S.Acts('dec35,unflag');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_BtoDtoB_pre', S.Result());
        Observer.Expect('Port_F_BtoDtoB_pre', '3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_BtoDtoB_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('dec35,unflag');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_H_BtoDtoB_pre', S.Result());
        Observer.Expect('Rep_H_BtoDtoB_pre', '3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_BtoDtoB_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('dec35,unflag');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_BtoDtoB_pre', S.Result());
        Observer.Expect('Port_H_BtoDtoB_pre', '3 4 5 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_BtoD3_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        S.Acts('dec3,unflag');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_F_BtoD3_pre', S.Result());
        Observer.Expect('Rep_F_BtoD3_pre', '3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_BtoD3_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        S.Acts('dec3,unflag');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_BtoD3_pre', S.Result());
        Observer.Expect('Port_F_BtoD3_pre', '3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_BtoD3_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('dec3,unflag');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_H_BtoD3_pre', S.Result());
        Observer.Expect('Rep_H_BtoD3_pre', '3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_BtoD3_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('dec3,unflag');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_BtoD3_pre', S.Result());
        Observer.Expect('Port_H_BtoD3_pre', '3 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_BaddD35_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        S.Acts('dec35');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_F_BaddD35_pre', S.Result());
        Observer.Expect('Rep_F_BaddD35_pre', '4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_BaddD35_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        S.Acts('dec35');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_BaddD35_pre', S.Result());
        Observer.Expect('Port_F_BaddD35_pre', '4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_BaddD35_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('dec35');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_H_BaddD35_pre', S.Result());
        Observer.Expect('Rep_H_BaddD35_pre', '4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_BaddD35_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('dec35');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_BaddD35_pre', S.Result());
        Observer.Expect('Port_H_BaddD35_pre', '4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_DtoB_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('dec13');
        S.Acts('flag,undec');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_F_DtoB_pre', S.Result());
        Observer.Expect('Rep_F_DtoB_pre', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_DtoB_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('dec13');
        S.Acts('flag,undec');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_DtoB_pre', S.Result());
        Observer.Expect('Port_F_DtoB_pre', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_DtoB_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('dec13');
        V.SetTableView(Row);
        S.Acts('flag,undec');
        V.Change('');
        V.Run();
        Observer.Observe('Rep_H_DtoB_pre', S.Result());
        Observer.Expect('Rep_H_DtoB_pre', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_DtoB_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('dec13');
        V.SetTableView(Row);
        S.Acts('flag,undec');
        V.Change('');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_DtoB_pre', S.Result());
        Observer.Expect('Port_H_DtoB_pre', '2 4 ');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_F_BtoDrow_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        S.Acts('dec3');
        V.Change('unflag');
        V.Run();
        Observer.Observe('Rep_F_BtoDrow_pre', S.Result());
        Observer.Expect('Rep_F_BtoDrow_pre', '');
        Observer.Verify();
    end;

    [Test]
    procedure Port_F_BtoDrow_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        S.Acts('dec3');
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_F_BtoDrow_pre', S.Result());
        Observer.Expect('Port_F_BtoDrow_pre', '');
        Observer.Verify();
    end;

    [Test]
    procedure Rep_H_BtoDrow_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: Report "REC FG1 SC Rep";
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('dec3');
        V.Change('unflag');
        V.Run();
        Observer.Observe('Rep_H_BtoDrow_pre', S.Result());
        Observer.Expect('Rep_H_BtoDrow_pre', '');
        Observer.Verify();
    end;

    [Test]
    procedure Port_H_BtoDrow_pre()
    var
        S: Codeunit "REC FG1 SC Set";
        Row: Record "REC FG1 G1 Row";
        V: XmlPort "REC FG1 SC Port";
        Blob: Record "REC FG1 SL Blob" temporary;
        Os: OutStream;
        Observer: Codeunit "Probe Observer";
    begin
        S.Reset();
        Blob.Data.CreateOutStream(Os);
        S.Acts('flag');
        V.SetTableView(Row);
        S.Acts('dec3');
        V.Change('unflag');
        V.SetDestination(Os);
        V.Export();
        Observer.Observe('Port_H_BtoDrow_pre', S.Result());
        Observer.Expect('Port_H_BtoDrow_pre', '');
        Observer.Verify();
    end;
}
