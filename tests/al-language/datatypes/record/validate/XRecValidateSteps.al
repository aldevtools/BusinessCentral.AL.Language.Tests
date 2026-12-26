// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 56330..56331 and 50317..50320 (LT XHC Line, LT XHC Other, LT XHC Log, LT XHC Mgt,
//   LT XHC Subs, LT XHC Steps Tests)
// local object: the field triggers, table triggers, table procedure and subscriber that read xRec are what is under test.
// Probe (al-runner pull request 10203, review round 1; al-runner issue 6924): what whole-record writes and inner-trigger work do to Rec
//   and xRec of the outer field trigger. Rows L1 (No. OLDNO, Cost 1, Name N1) and L2 (NO2, 2, N2); Get L1, Name := 'MID',
//   Validate(Ref). The Ref trigger (T, T2) calls a codeunit that does Validate("No.", 'NO1') (inner trigger N, N2) and then the table
//   procedure UpdateCost, which does the whole write of the cell, logs P and raises OnBeforeUpdateCost(var Line; xLine by value) (S).
//   Every site logs xRec and Rec as Key/No./Cost/Name. Cells:
//   - whole write in UpdateCost: none; Rec := copy with the same key; Rec := a record with another key; TransferFields from the same
//     table with the same key, with another key (default and with InitPrimaryKeyFields false), from another table;
//     RecordRef.SetTable with the same key and with another key;
//   - inner trigger work in the No. trigger: a field assignment, Modify(true), Get of another row, Rename, Delete(true); Modify, Get and
//     Rename again without the whole write.
// Facts:
//   - the outer xRec at P, S and T2 is L1/OLDNO/1/MID in every cell: no whole write and no inner trigger work changes it;
//   - Rec at P is what the write left (for example L2/NO2/2/N2 after Rec := other key, L1/NO2/2/N2 after TransferFields(other, false));
//   - Modify(true), Rename and Delete(true) inside the inner trigger run OnModify, OnRename and OnDelete with xRec = the record at that
//     point (L1/NO1/1/MID); after Rename the inner trigger's own xRec is the record before the rename, the outer xRec stays;
//   - Get of another row inside the inner trigger changes Rec, not xRec.
// BC versions: 27.5, 28.5, 29.0

table 56330 "LT XHC Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[20]) { }
        field(2; Ref; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XHC Log";
                Mgt: Codeunit "LT XHC Mgt";
            begin
                Log.Add('T x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
                Mgt.ValidateRef(Rec);
                Log.Add('T2 x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
            end;
        }
        field(3; "No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XHC Log";
            begin
                Log.Add('N x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
                case Log.Inner() of
                    'modify':
                        Rec.Modify(true);
                    'get':
                        Rec.Get('L2');
                    'rename':
                        Rec.Rename('L9');
                    'delete':
                        Rec.Delete(true);
                    'assign':
                        Name := 'INNER';
                end;
                Log.Add('N2 x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
            end;
        }
        field(4; Cost; Decimal) { }
        field(5; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "LT XHC Log";
    begin
        Log.Add('M x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT XHC Log";
    begin
        Log.Add('R x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XHC Log";
    begin
        Log.Add('D x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
    end;

    procedure Fmt(R: Record "LT XHC Line"): Text
    begin
        exit(R."Key" + '/' + R."No." + '/' + Format(R.Cost) + '/' + R.Name);
    end;

    procedure UpdateCost()
    var
        Log: Codeunit "LT XHC Log";
        Other: Record "LT XHC Line";
        OtherTable: Record "LT XHC Other";
        RecRef: RecordRef;
    begin
        case Log.Mode() of
            'assign-same':
                begin
                    Other := Rec;
                    Other.Cost := 5;
                    Rec := Other;
                end;
            'assign-other-key':
                begin
                    Other.Get('L2');
                    Rec := Other;
                end;
            'tf-same-key':
                begin
                    Other := Rec;
                    Other.Cost := 5;
                    Rec.TransferFields(Other);
                end;
            'tf-other-key':
                begin
                    Other.Get('L2');
                    Rec.TransferFields(Other);
                end;
            'tf-other-key-nopk':
                begin
                    Other.Get('L2');
                    Rec.TransferFields(Other, false);
                end;
            'tf-other-table':
                begin
                    OtherTable.Get('O1');
                    Rec.TransferFields(OtherTable);
                end;
            'settable-same':
                begin
                    RecRef.GetTable(Rec);
                    RecRef.Field(4).Value := 7;
                    RecRef.SetTable(Rec);
                end;
            'settable-other-key':
                begin
                    Other.Get('L2');
                    RecRef.GetTable(Other);
                    RecRef.SetTable(Rec);
                end;
        end;
        Log.Add('P x=' + Fmt(xRec) + ' r=' + Fmt(Rec));
        OnBeforeUpdateCost(Rec, xRec);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnBeforeUpdateCost(var Line: Record "LT XHC Line"; xLine: Record "LT XHC Line")
    begin
    end;
}

table 56331 "LT XHC Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[20]) { }
        field(3; "No."; Code[20]) { }
        field(4; Cost; Decimal) { }
        field(5; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

codeunit 50317 "LT XHC Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        CurMode: Text;
        CurInner: Text;

    procedure Reset(NewMode: Text; NewInner: Text)
    begin
        Lines := '';
        CurMode := NewMode;
        CurInner := NewInner;
    end;

    procedure Mode(): Text
    begin
        exit(CurMode);
    end;

    procedure Inner(): Text
    begin
        exit(CurInner);
    end;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Text(): Text
    begin
        exit(Lines);
    end;
}

codeunit 50318 "LT XHC Mgt"
{
    procedure ValidateRef(var Line: Record "LT XHC Line")
    begin
        Line.Validate("No.", 'NO1');
        Line.UpdateCost();
    end;
}

codeunit 50319 "LT XHC Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XHC Line", 'OnBeforeUpdateCost', '', false, false)]
    local procedure OnBeforeUpdateCost(var Line: Record "LT XHC Line"; xLine: Record "LT XHC Line")
    var
        Log: Codeunit "LT XHC Log";
    begin
        Log.Add('S x=' + Line.Fmt(xLine) + ' r=' + Line.Fmt(Line));
    end;
}

codeunit 50320 "LT XHC Steps Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XHC Log";

    local procedure Run(Mode: Text; Inner: Text; var Observer: Codeunit "Probe Observer")
    var
        Line: Record "LT XHC Line";
        Stored: Record "LT XHC Line";
        OtherTable: Record "LT XHC Other";
    begin
        Line.DeleteAll();
        OtherTable.DeleteAll();
        Seed('L1', 'OLDNO', 1, 'N1');
        Seed('L2', 'NO2', 2, 'N2');
        OtherTable."Key" := 'O1';
        OtherTable."No." := 'ONO';
        OtherTable.Cost := 3;
        OtherTable.Name := 'ON';
        OtherTable.Insert(false);
        Log.Reset(Mode, Inner);
        Line.Get('L1');
        Line.Name := 'MID';
        Line.Validate(Ref, 'R');
        Observer.Observe('log', Log.Text());
        Observer.Observe('rec', Line.Fmt(Line));
        Observer.Observe('rows', Format(Stored.Count()));
        if Stored.Get('L1') then
            Observer.Observe('L1', Stored.Fmt(Stored))
        else
            Observer.Observe('L1', 'none');
    end;

    local procedure Seed(KeyValue: Code[20]; NoValue: Code[20]; CostValue: Decimal; NameValue: Text[30])
    var
        Line: Record "LT XHC Line";
    begin
        Line."Key" := KeyValue;
        Line."No." := NoValue;
        Line.Cost := CostValue;
        Line.Name := NameValue;
        Line.Insert(false);
    end;

    [Test]
    procedure Write_None()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('none', '', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L1/NO1/1/MID;S x=L1/OLDNO/1/MID r=L1/NO1/1/MID;T2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;');
        Observer.Expect('rec', 'L1/NO1/1/MID');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_AssignSameKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('assign-same', '', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L1/NO1/5/MID;S x=L1/OLDNO/1/MID r=L1/NO1/5/MID;T2 x=L1/OLDNO/1/MID r=L1/NO1/5/MID;');
        Observer.Expect('rec', 'L1/NO1/5/MID');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_AssignOtherKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('assign-other-key', '', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L2/NO2/2/N2;S x=L1/OLDNO/1/MID r=L2/NO2/2/N2;T2 x=L1/OLDNO/1/MID r=L2/NO2/2/N2;');
        Observer.Expect('rec', 'L2/NO2/2/N2');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_TransferFieldsSameKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('tf-same-key', '', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L1/NO1/5/MID;S x=L1/OLDNO/1/MID r=L1/NO1/5/MID;T2 x=L1/OLDNO/1/MID r=L1/NO1/5/MID;');
        Observer.Expect('rec', 'L1/NO1/5/MID');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_TransferFieldsOtherKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('tf-other-key', '', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L2/NO2/2/N2;S x=L1/OLDNO/1/MID r=L2/NO2/2/N2;T2 x=L1/OLDNO/1/MID r=L2/NO2/2/N2;');
        Observer.Expect('rec', 'L2/NO2/2/N2');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_TransferFieldsOtherKeyNoPk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('tf-other-key-nopk', '', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L1/NO2/2/N2;S x=L1/OLDNO/1/MID r=L1/NO2/2/N2;T2 x=L1/OLDNO/1/MID r=L1/NO2/2/N2;');
        Observer.Expect('rec', 'L1/NO2/2/N2');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_TransferFieldsOtherTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('tf-other-table', '', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=O1/ONO/3/ON;S x=L1/OLDNO/1/MID r=O1/ONO/3/ON;T2 x=L1/OLDNO/1/MID r=O1/ONO/3/ON;');
        Observer.Expect('rec', 'O1/ONO/3/ON');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_SetTableSameKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('settable-same', '', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L1/NO1/7/MID;S x=L1/OLDNO/1/MID r=L1/NO1/7/MID;T2 x=L1/OLDNO/1/MID r=L1/NO1/7/MID;');
        Observer.Expect('rec', 'L1/NO1/7/MID');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Write_SetTableOtherKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('settable-other-key', '', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L2/NO2/2/N2;S x=L1/OLDNO/1/MID r=L2/NO2/2/N2;T2 x=L1/OLDNO/1/MID r=L2/NO2/2/N2;');
        Observer.Expect('rec', 'L2/NO2/2/N2');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Inner_Assign()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('assign-same', 'assign', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/INNER;P x=L1/OLDNO/1/MID r=L1/NO1/5/INNER;S x=L1/OLDNO/1/MID r=L1/NO1/5/INNER;T2 x=L1/OLDNO/1/MID r=L1/NO1/5/INNER;');
        Observer.Expect('rec', 'L1/NO1/5/INNER');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Inner_Modify()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('assign-same', 'modify', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;M x=L1/NO1/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L1/NO1/5/MID;S x=L1/OLDNO/1/MID r=L1/NO1/5/MID;T2 x=L1/OLDNO/1/MID r=L1/NO1/5/MID;');
        Observer.Expect('rec', 'L1/NO1/5/MID');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/NO1/1/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Inner_GetOther()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('assign-same', 'get', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L2/NO2/2/N2;P x=L1/OLDNO/1/MID r=L2/NO2/5/N2;S x=L1/OLDNO/1/MID r=L2/NO2/5/N2;T2 x=L1/OLDNO/1/MID r=L2/NO2/5/N2;');
        Observer.Expect('rec', 'L2/NO2/5/N2');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Inner_Rename()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('assign-same', 'rename', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;R x=L1/NO1/1/MID r=L9/NO1/1/MID;N2 x=L1/NO1/1/MID r=L9/NO1/1/MID;P x=L1/OLDNO/1/MID r=L9/NO1/5/MID;S x=L1/OLDNO/1/MID r=L9/NO1/5/MID;T2 x=L1/OLDNO/1/MID r=L9/NO1/5/MID;');
        Observer.Expect('rec', 'L9/NO1/5/MID');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Inner_Delete()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('assign-same', 'delete', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;D x=L1/NO1/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L1/NO1/5/MID;S x=L1/OLDNO/1/MID r=L1/NO1/5/MID;T2 x=L1/OLDNO/1/MID r=L1/NO1/5/MID;');
        Observer.Expect('rec', 'L1/NO1/5/MID');
        Observer.Expect('rows', '1');
        Observer.Expect('L1', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Inner_Modify_NoWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('none', 'modify', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;M x=L1/NO1/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;P x=L1/OLDNO/1/MID r=L1/NO1/1/MID;S x=L1/OLDNO/1/MID r=L1/NO1/1/MID;T2 x=L1/OLDNO/1/MID r=L1/NO1/1/MID;');
        Observer.Expect('rec', 'L1/NO1/1/MID');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/NO1/1/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Inner_GetOther_NoWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('none', 'get', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;N2 x=L1/OLDNO/1/MID r=L2/NO2/2/N2;P x=L1/OLDNO/1/MID r=L2/NO2/2/N2;S x=L1/OLDNO/1/MID r=L2/NO2/2/N2;T2 x=L1/OLDNO/1/MID r=L2/NO2/2/N2;');
        Observer.Expect('rec', 'L2/NO2/2/N2');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'L1/OLDNO/1/N1');
        Observer.Verify();
    end;

    [Test]
    procedure Inner_Rename_NoWrite()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Run('none', 'rename', Observer);
        Observer.Expect('log', 'T x=L1/OLDNO/1/MID r=L1/OLDNO/1/MID;N x=L1/OLDNO/1/MID r=L1/NO1/1/MID;R x=L1/NO1/1/MID r=L9/NO1/1/MID;N2 x=L1/NO1/1/MID r=L9/NO1/1/MID;P x=L1/OLDNO/1/MID r=L9/NO1/1/MID;S x=L1/OLDNO/1/MID r=L9/NO1/1/MID;T2 x=L1/OLDNO/1/MID r=L9/NO1/1/MID;');
        Observer.Expect('rec', 'L9/NO1/1/MID');
        Observer.Expect('rows', '2');
        Observer.Expect('L1', 'none');
        Observer.Verify();
    end;
}
