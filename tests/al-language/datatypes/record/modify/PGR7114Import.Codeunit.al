// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 95960-95965 (PG R7114 *)
// local object: the page's Editable/ModifyAllowed shape and the table's Blob field are what the test checks, and the action's code commits
// Probe: from al-runner issue 7114 (follow-up of testpage/RmReadOnlyBlob.al): an editable List and an editable Card (Editable and ModifyAllowed
//   left true) over a table with a Blob field that no stream writes. An action calls a codeunit that Gets the row into its own record
//   variable, sets Status and Doc No. and runs Modify(true), without and with a Commit after it; the action never touches Rec. Contrast: an
//   action that writes the Blob of Rec through a stream. Observed: the stored row after the action and after Close, and the log of the
//   page's OnModifyRecord (P.MODR) and the table's OnModify (T.MOD).
// Result (BC 27.5, 28.5 and 29.0 alike): an action that changes the row through its own record variable leaves Rec as no change for
//   the page: the page runs no OnModifyRecord and no Modify, after the action or at Close, with and without a Commit in the action, on the
//   List and the Card; the stored row keeps what the action stored, and the page shows it after the action. An action that writes the
//   Blob of Rec through a stream is saved right after the action (P.MODR;T.MOD), and nothing more at Close.
// BC versions: 27+ (tested by the corpus CI matrix)

table 95960 "PG R7114 File"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Status; Option) { OptionMembers = Open,Imported; }
        field(3; "Doc No."; Code[20]) { }
        field(4; Content; Blob) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "PG R7114 Log";
    begin
        Log.Add('T.MOD(' + Format(Status) + '/' + "Doc No." + ')');
    end;
}

page 95961 "PG R7114 List"
{
    PageType = List;
    SourceTable = "PG R7114 File";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field("Doc No."; Rec."Doc No.") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ImportNoCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Import: Codeunit "PG R7114 Import";
                begin
                    Import.Import(Rec."Code", false);
                end;
            }
            action(ImportCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Import: Codeunit "PG R7114 Import";
                begin
                    Import.Import(Rec."Code", true);
                end;
            }
            action(WriteBlob)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    OutS: OutStream;
                begin
                    Rec.Content.CreateOutStream(OutS);
                    OutS.WriteText('written');
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "PG R7114 Log";
    begin
        Log.Add('P.MODR(' + Format(Rec.Status) + '/' + Rec."Doc No." + ')');
        exit(true);
    end;
}

page 95962 "PG R7114 Card"
{
    PageType = Card;
    SourceTable = "PG R7114 File";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Status; Rec.Status) { ApplicationArea = All; }
            field("Doc No."; Rec."Doc No.") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ImportNoCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Import: Codeunit "PG R7114 Import";
                begin
                    Import.Import(Rec."Code", false);
                end;
            }
            action(ImportCommit)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Import: Codeunit "PG R7114 Import";
                begin
                    Import.Import(Rec."Code", true);
                end;
            }
            action(WriteBlob)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    OutS: OutStream;
                begin
                    Rec.Content.CreateOutStream(OutS);
                    OutS.WriteText('written');
                end;
            }
        }
    }

    trigger OnModifyRecord(): Boolean
    var
        Log: Codeunit "PG R7114 Log";
    begin
        Log.Add('P.MODR(' + Format(Rec.Status) + '/' + Rec."Doc No." + ')');
        exit(true);
    end;
}

codeunit 95963 "PG R7114 Import"
{
    procedure Import(FileCode: Code[10]; WithCommit: Boolean)
    var
        F: Record "PG R7114 File";
    begin
        F.Get(FileCode);
        F.Status := F.Status::Imported;
        F."Doc No." := 'DOC1';
        F.Modify(true);
        if WithCommit then
            Commit();
    end;
}

codeunit 95964 "PG R7114 Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        F: Record "PG R7114 File";
        Log: Codeunit "PG R7114 Log";
    begin
        F.DeleteAll();
        F."Code" := 'F1';
        F.Insert();
        F."Code" := 'F2';
        F.Insert();
        Log.Reset();
    end;

    local procedure Stored(): Text
    var
        F: Record "PG R7114 File";
    begin
        F.Get('F1');
        F.CalcFields(Content);
        exit(Format(F.Status) + '/' + F."Doc No." + '/blob=' + Format(F.Content.HasValue()));
    end;

    // Act: 1 = ImportNoCommit, 2 = ImportCommit, 3 = WriteBlob.
    local procedure RunList(var Observer: Codeunit "Probe Observer"; Act: Integer)
    var
        P: TestPage "PG R7114 List";
        Log: Codeunit "PG R7114 Log";
    begin
        P.OpenEdit();
        P.GoToKey('F1');
        Log.Reset();
        case Act of
            1:
                P.ImportNoCommit.Invoke();
            2:
                P.ImportCommit.Invoke();
            3:
                P.WriteBlob.Invoke();
        end;
        Observer.Observe('stored after action', Stored());
        Observer.Observe('log action', Log.Get());
        Observer.Observe('shown after action', P.Status.Value() + '/' + P."Doc No.".Value());
        Log.Reset();
        P.Close();
        Observer.Observe('stored after close', Stored());
        Observer.Observe('log close', Log.Get());
    end;

    local procedure RunCard(var Observer: Codeunit "Probe Observer"; Act: Integer)
    var
        P: TestPage "PG R7114 Card";
        Log: Codeunit "PG R7114 Log";
    begin
        P.OpenEdit();
        P.GoToKey('F1');
        Log.Reset();
        case Act of
            1:
                P.ImportNoCommit.Invoke();
            2:
                P.ImportCommit.Invoke();
            3:
                P.WriteBlob.Invoke();
        end;
        Observer.Observe('stored after action', Stored());
        Observer.Observe('log action', Log.Get());
        Observer.Observe('shown after action', P.Status.Value() + '/' + P."Doc No.".Value());
        Log.Reset();
        P.Close();
        Observer.Observe('stored after close', Stored());
        Observer.Observe('log close', Log.Get());
    end;

    [Test]
    procedure PG7114_EditableList_ActionModifiesOwnVar_NoCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunList(Observer, 1);
        Observer.Expect('stored after action', 'Imported/DOC1/blob=No');
        Observer.Expect('log action', 'T.MOD(Imported/DOC1)');
        Observer.Expect('shown after action', 'Imported/DOC1');
        Observer.Expect('stored after close', 'Imported/DOC1/blob=No');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure PG7114_EditableList_ActionModifiesOwnVar_Commit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunList(Observer, 2);
        Observer.Expect('stored after action', 'Imported/DOC1/blob=No');
        Observer.Expect('log action', 'T.MOD(Imported/DOC1)');
        Observer.Expect('shown after action', 'Imported/DOC1');
        Observer.Expect('stored after close', 'Imported/DOC1/blob=No');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure PG7114_EditableList_ActionWritesBlobOfRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunList(Observer, 3);
        Observer.Expect('stored after action', 'Open//blob=Yes');
        Observer.Expect('log action', 'P.MODR(Open/);T.MOD(Open/)');
        Observer.Expect('shown after action', 'Open/');
        Observer.Expect('stored after close', 'Open//blob=Yes');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure PG7114_EditableCard_ActionModifiesOwnVar_NoCommit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunCard(Observer, 1);
        Observer.Expect('stored after action', 'Imported/DOC1/blob=No');
        Observer.Expect('log action', 'T.MOD(Imported/DOC1)');
        Observer.Expect('shown after action', 'Imported/DOC1');
        Observer.Expect('stored after close', 'Imported/DOC1/blob=No');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure PG7114_EditableCard_ActionModifiesOwnVar_Commit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunCard(Observer, 2);
        Observer.Expect('stored after action', 'Imported/DOC1/blob=No');
        Observer.Expect('log action', 'T.MOD(Imported/DOC1)');
        Observer.Expect('shown after action', 'Imported/DOC1');
        Observer.Expect('stored after close', 'Imported/DOC1/blob=No');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [Test]
    procedure PG7114_EditableCard_ActionWritesBlobOfRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunCard(Observer, 3);
        Observer.Expect('stored after action', 'Open//blob=Yes');
        Observer.Expect('log action', 'P.MODR(Open/);T.MOD(Open/)');
        Observer.Expect('shown after action', 'Open/');
        Observer.Expect('stored after close', 'Open//blob=Yes');
        Observer.Expect('log close', '');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    // ---- Writer UK (NP lane, 2026-10-29): LastUsedRowVersion and MinimumActiveRowVersion after an Insert followed by each kind of read or write,
    // inside the open write transaction and after Commit. Only relations to the previous value are asserted, never absolute values. ----

    local procedure UkStart(var Last0: BigInteger; var Min0: BigInteger)
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
    begin
        A.DeleteAll();
        B.DeleteAll();
        Commit();
        B.Id := 1;
        B.Insert();
        Commit();
        Last0 := LastUsedRowVersion();
        Min0 := MinimumActiveRowVersion();
    end;

    local procedure Relation(Value: BigInteger; Other: BigInteger): Text
    begin
        if Value = Other then
            exit('same');
        if Value > Other then
            exit('greater');
        exit('less');
    end;

    local procedure UkSnap(var Observer: Codeunit "Probe Observer"; Name: Text; var PrevLast: BigInteger; var PrevMin: BigInteger; Last0: BigInteger; Min0: BigInteger)
    var
        Last: BigInteger;
        Min: BigInteger;
    begin
        Last := LastUsedRowVersion();
        Min := MinimumActiveRowVersion();
        Observer.Observe(Name + ': last vs previous', Relation(Last, PrevLast));
        Observer.Observe(Name + ': min vs start', Relation(Min, Min0));
        Observer.Observe(Name + ': write transaction', Format(IsInWriteTransaction()));
        PrevLast := Last;
        PrevMin := Min;
    end;

    local procedure UK_ModifyThenRead_Body(var Observer: Codeunit "Probe Observer")
    var
        B: Record "LT UK Row B";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        UkStart(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        B.Get(1);
        B.Amount := 3;
        B.Modify();
        UkSnap(Observer, 'modify', PrevLast, PrevMin, Last0, Min0);
        B.FindFirst();
        UkSnap(Observer, 'read', PrevLast, PrevMin, Last0, Min0);
        B.Amount := 4;
        B.Modify();
        UkSnap(Observer, 'second modify', PrevLast, PrevMin, Last0, Min0);
        Commit();
        UkSnap(Observer, 'commit', PrevLast, PrevMin, Last0, Min0);
        Observer.Expect('modify: last vs previous', 'greater');
        Observer.Expect('modify: min vs start', 'same');
        Observer.Expect('modify: write transaction', 'Yes');
        Observer.Expect('read: last vs previous', 'same');
        Observer.Expect('read: min vs start', 'same');
        Observer.Expect('read: write transaction', 'Yes');
        Observer.Expect('second modify: last vs previous', 'greater');
        Observer.Expect('second modify: min vs start', 'same');
        Observer.Expect('second modify: write transaction', 'Yes');
        Observer.Expect('commit: last vs previous', 'same');
        Observer.Expect('commit: min vs start', 'same');
        Observer.Expect('commit: write transaction', 'No');
    end;

    [Test]
    procedure UK_ModifyThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            UK_ModifyThenRead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        UK_ModifyThenRead_Body(Observer);
        Observer.Verify();
    end;

    local procedure SetBlob(var P: Record "LT PnA SF P"; Txt: Text)
    var
        OutS: OutStream;
    begin
        P.Data.CreateOutStream(OutS);
        OutS.WriteText(Txt);
    end;

    [Test]
    procedure Modify_StampsOnlyWhenStoredFieldDiffers()
    var
        Observer: Codeunit "Probe Observer";
        P: Record "LT PnA SF P";
        At1: DateTime;
        Created1: DateTime;
        Id1: Guid;
    begin
        P.DeleteAll();
        P.Code := 'A';
        P.Val := 1;
        SetBlob(P, 'abc');
        P.Insert();
        P.Get('A');
        At1 := P.SystemModifiedAt;
        Created1 := P.SystemCreatedAt;
        Id1 := P.SystemId;
        Sleep(30);

        P.Modify();
        P.Get('A');
        Observer.Observe('unchanged-modify-keeps-stamp', Format(P.SystemModifiedAt = At1));

        P.Val := 2;
        P.Modify();
        P.Get('A');
        Observer.Observe('changed-int-restamps', Format(P.SystemModifiedAt > At1));
        Observer.Observe('changed-int-createdat-same', Format(P.SystemCreatedAt = Created1));
        Observer.Observe('changed-int-systemid-same', Format(P.SystemId = Id1));
        At1 := P.SystemModifiedAt;
        Sleep(30);

        P.Get('A');
        P.Val := 2;
        P.Modify();
        P.Get('A');
        Observer.Observe('same-value-assigned-keeps-stamp', Format(P.SystemModifiedAt = At1));

        P.CalcFields(Data);
        SetBlob(P, 'abc');
        P.Modify();
        P.Get('A');
        Observer.Observe('same-blob-content-keeps-stamp', Format(P.SystemModifiedAt = At1));

        P.CalcFields(Data);
        SetBlob(P, 'abd');
        P.Modify();
        P.Get('A');
        Observer.Observe('other-blob-content-restamps', Format(P.SystemModifiedAt > At1));
        P.DeleteAll();
        Observer.Expect('unchanged-modify-keeps-stamp', 'Yes');
        Observer.Expect('changed-int-restamps', 'Yes');
        Observer.Expect('changed-int-createdat-same', 'Yes');
        Observer.Expect('changed-int-systemid-same', 'Yes');
        Observer.Expect('same-value-assigned-keeps-stamp', 'Yes');
        Observer.Expect('same-blob-content-keeps-stamp', 'No');
        Observer.Expect('other-blob-content-restamps', 'Yes');
        Observer.Verify();
    end;

    local procedure KeyTime(var K: Record "LT RH Time Key Row"): Text
    begin
        exit(K."Entry Code" + '|' + Format(K."Entry Time", 0, 9) + '|' + Format(K."Entry Time" - 000000T) + '|' + K.Note);
    end;

    local procedure GetTime(var Observer: Codeunit "Probe Observer"; Name: Text; Code: Code[20]; T: Time)
    var
        K: Record "LT RH Time Key Row";
    begin
        if K.Get(Code, T) then
            Observer.Observe(Name, 'found|' + KeyTime(K))
        else
            Observer.Observe(Name, 'not found');
    end;

    [Test]
    procedure RH_TimeKey_Milliseconds_ModifyRenameDelete()
    var
        Observer: Codeunit "Probe Observer";
        K: Record "LT RH Time Key Row";
    begin
        K.DeleteAll();
        K.Init();
        K."Entry Code" := 'A';
        K."Entry Time" := 100000T + 1;
        K.Note := 'first';
        K.Insert();
        K.Note := 'modified';
        Observer.Observe('modify var', Format(K.Modify()));
        GetTime(Observer, 'after modify', 'A', 100000T);

        K.Get('A', 100000T + 1);
        Observer.Observe('rename', Format(K.Rename('A', 120000T + 1)));
        Observer.Observe('var after rename', KeyTime(K));
        GetTime(Observer, 'get renamed .000', 'A', 120000T);
        GetTime(Observer, 'get old .000', 'A', 100000T);

        K.Init();
        K."Entry Code" := 'A';
        K."Entry Time" := 120000T + 1;
        Observer.Observe('delete unrounded', Format(K.Delete()));
        K.Reset();
        Observer.Observe('count after delete', Format(K.Count()));
        Observer.Expect('modify var', 'Yes');
        Observer.Expect('after modify', 'found|A|10:00:00|36000000|modified');
        Observer.Expect('rename', 'Yes');
        Observer.Expect('var after rename', 'A|12:00:00.001|43200001|modified');
        Observer.Expect('get renamed .000', 'found|A|12:00:00|43200000|modified');
        Observer.Expect('get old .000', 'not found');
        Observer.Expect('delete unrounded', 'Yes');
        Observer.Expect('count after delete', '0');
        Observer.Verify();
    end;

    // Error texts can carry a media id or a session id: both change per run.
    local procedure ScrubIds(Value: Text): Text
    begin
        Value := Between(Value, 'ID=''', '''');
        Value := Between(Value, 'session ID: ''', '''');
        exit(Value);
    end;

    local procedure Between(Value: Text; StartText: Text; EndText: Text): Text
    var
        StartPos: Integer;
        Rest: Text;
        EndPos: Integer;
    begin
        StartPos := StrPos(Value, StartText);
        if StartPos = 0 then
            exit(Value);
        Rest := CopyStr(Value, StartPos + StrLen(StartText));
        EndPos := StrPos(Rest, EndText);
        if EndPos = 0 then
            exit(Value);
        exit(CopyStr(Value, 1, StartPos + StrLen(StartText) - 1) + 'x' + CopyStr(Rest, EndPos));
    end;

    local procedure Run(Name: Text; Step: Text; Arg: Text; RowId: Integer; MediaGuid: Guid)
    var
        StepCu: Codeunit "LT Y48 TM Step";
    begin
        StepCu.SetStep(Step, Arg, RowId, MediaGuid);
        ClearLastError();
        if StepCu.Run() then
            Observer.Observe(Name, 'ok:' + StepCu.GetResult())
        else
            Observer.Observe(Name, 'error:' + ScrubIds(GetLastErrorText()) + '|' + GetLastErrorCode());
        LastGuid := StepCu.GetMediaGuid();
    end;

    local procedure TmRow(Id: Guid): Text
    var
        TM: Record "Tenant Media";
        Company: Text;
    begin
        if not TM.Get(Id) then
            exit('no row');
        TM.CalcFields(Content);
        if TM."Company Name" = CompanyName() then
            Company := '<CompanyName()>'
        else
            Company := '[' + TM."Company Name" + ']';
        exit('Description=' + TM.Description + '|Mime Type=' + TM."Mime Type" + '|File Name=' + TM."File Name" + '|Height=' + Format(TM.Height) +
            '|Width=' + Format(TM.Width) + '|Company Name=' + Company + '|Prohibit Cache=' + Format(TM."Prohibit Cache") +
            '|Creating User empty=' + Format(TM."Creating User" = '') + '|Expiration empty=' + Format(TM."Expiration Date" = 0DT) +
            '|Security Token empty=' + Format(TM."Security Token" = '') + '|len=' + Format(TM.Content.Length()));
    end;

    [TryFunction]
    local procedure TryExportRow(var Row: Record "LT Y48 TM Row"; var TempBlob: Codeunit "Temp Blob")
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Row.Pic.ExportStream(OutS);
    end;

    local procedure Exported(Ok: Boolean; var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        T: Text;
    begin
        if not Ok then
            exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.ReadText(T);
        exit('ok len=' + Format(TempBlob.Length()) + ' text=' + T);
    end;

    local procedure Export(var Row: Record "LT Y48 TM Row"): Text
    var
        TempBlob: Codeunit "Temp Blob";
    begin
        ClearLastError();
        exit(Exported(TryExportRow(Row, TempBlob), TempBlob));
    end;

    [Test]
    procedure TM_ModifyClearContent()
    var
        Row: Record "LT Y48 TM Row";
        Id: Guid;
        NullGuid: Guid;
    begin
        Clear(Observer);
        Run('own import', 'own import', 'mime', 21, NullGuid);
        Id := LastGuid;
        Observer.Observe('tm row before', TmRow(Id));
        Run('clear content', 'tm clear content', '', 0, Id);
        Observer.Observe('tm row after clear', TmRow(Id));
        Row.Get(21);
        Observer.Observe('after clear: hasvalue', Format(Row.Pic.HasValue()));
        Observer.Observe('after clear: mediaid = id', Format(Row.Pic.MediaId() = Id));
        Observer.Observe('after clear: export', Export(Row));

        Run('own import 2', 'own import', 'mime', 22, NullGuid);
        Id := LastGuid;
        Run('change description', 'tm description', '', 0, Id);
        Observer.Observe('tm row after description', TmRow(Id));
        Row.Get(22);
        Observer.Observe('after description: hasvalue', Format(Row.Pic.HasValue()));
        Observer.Observe('after description: export', Export(Row));
        Observer.Expect('own import', 'ok:imported');
        Observer.Expect('tm row before', 'Description=test.txt|Mime Type=text/plain|File Name=|Height=0|Width=0|Company Name=<CompanyName()>|Prohibit Cache=No|Creating User empty=Yes|Expiration empty=Yes|Security Token empty=Yes|len=38');
        Observer.Expect('clear content', 'ok:Yes');
        Observer.Expect('tm row after clear', 'Description=test.txt|Mime Type=text/plain|File Name=|Height=0|Width=0|Company Name=<CompanyName()>|Prohibit Cache=No|Creating User empty=Yes|Expiration empty=Yes|Security Token empty=Yes|len=0');
        Observer.Expect('after clear: hasvalue', 'Yes');
        Observer.Expect('after clear: mediaid = id', 'Yes');
        Observer.Expect('after clear: export', 'ok len=0 text=');
        Observer.Expect('own import 2', 'ok:imported');
        Observer.Expect('change description', 'ok:Yes');
        Observer.Expect('tm row after description', 'Description=changed|Mime Type=text/plain|File Name=|Height=0|Width=0|Company Name=<CompanyName()>|Prohibit Cache=No|Creating User empty=Yes|Expiration empty=Yes|Security Token empty=Yes|len=38');
        Observer.Expect('after description: hasvalue', 'Yes');
        Observer.Expect('after description: export', 'ok len=38 text=Test content for attachment ABC123xyz0');
        Observer.Verify();
    end;

    var
        Observer: Codeunit "Probe Observer";
        LastGuid: Guid;
        Log: Codeunit "LT PnA TX Log";

    [Test]
    procedure Modify_RunTrigger_AndXRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT PnA TX";
    begin
        R.DeleteAll(false);
        R.Code := 'A';
        R.Val := 1;
        R.Insert(false);
        Log.Reset();
        R.Val := 2;
        R.Modify(false);
        Observer.Observe('modify-false', Log.Get());
        Log.Reset();
        R.Val := 3;
        R.Modify(true);
        Observer.Observe('modify-true', Log.Get());
        Log.Reset();
        R.Val := 4;
        R.Modify();
        Observer.Observe('modify-default', Log.Get());
        Log.Reset();
        R.Modify(true);
        Observer.Observe('modify-true-unchanged', Log.Get());
        Observer.Expect('modify-false', '');
        Observer.Expect('modify-true', 'base-modify:3>3;ext-modify:77>3');
        Observer.Expect('modify-default', '');
        Observer.Expect('modify-true-unchanged', 'base-modify:4>4;ext-modify:77>4');
        Observer.Verify();
    end;

    local procedure Seed(Rows: Integer)
    var
        Item: Record "LT PnG Item";
        i: Integer;
    begin
        Item.DeleteAll();
        for i := 1 to Rows do begin
            Item.Init();
            Item."No." := 'U' + Format(i);
            Item.Name := 'Upd ' + Format(i);
            Item.Qty := i;
            Item.Insert();
        end;
    end;

    [Test]
    procedure ListModifyWithAndWithoutUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnG Log";
        List: TestPage "LT PnG List";
    begin
        Seed(3);
        List.OpenEdit();
        List.GoToKey('U2');
        Log.Reset();
        List.ModifyNoUpdate.Invoke();
        Observer.Observe('no-update-name', List.NameCtl.Value());
        Observer.Observe('no-update-log', Log.Dump());
        List.GoToKey('U3');
        Log.Reset();
        List.ModifyWithUpdate.Invoke();
        Observer.Observe('update-name', List.NameCtl.Value());
        Observer.Observe('update-log', Log.Dump());
        List.Close();
        Observer.Expect('no-update-name', 'Changed');
        Observer.Expect('no-update-log', 'List.AGR(U2,Upd 2);List.AGR(U2,Changed);List.AGR(U2,Changed);List.AGR(U3,Upd 3);List.AGR(U2,Changed);List.AGR(U1,Upd 1);List.AGR(U2,Changed);List.AGR(U2,Changed);List.AGCR(U2,U2)');
        Observer.Expect('update-name', 'Changed');
        Observer.Expect('update-log', 'List.AGR(U3,Upd 3);List.AGR(U3,Changed);List.AGR(U3,Changed);List.AGR(U2,Changed);List.AGR(U1,Upd 1);List.AGR(U3,Changed);List.AGR(U3,Changed);List.AGCR(U3,U3)');
        Observer.Verify();
    end;
}

codeunit 95965 "PG R7114 Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += ';';
        Entries += Entry;
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}
