// Objects of the Database.CopyCompany event probe (CopyCompanyEventTests.al).
// "LT CCE Row" is per company; "LT CCE Shared" is one table for all companies.
table 92181 "LT CCE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; No; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

table 92182 "LT CCE Shared"
{
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; No; Integer) { }
    }

    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: every test codeunit of CopyCompanyEventTests.al (92187-92197) arms it first, which empties it
// In-memory log of the Company subscribers of codeunit 92184. It records only while a test of CopyCompanyEventTests.al has armed it, so
// Company writes of other tests leave it untouched. Delta counts only the companies of the name it is asked about, never all
// companies of the database: another runner session that creates or drops a company at the same time changed a global count (the
// 28.5 CI run of 2026-12-04 read co=+0 where the other legs read +1).
codeunit 92183 "LT CCE Log"
{
    SingleInstance = true;

    var
        Entries: List of [Text];
        Armed: Boolean;
        BaseKnown: Boolean;
        BaseCount: Integer;
        SetDisplay: Boolean;
        FailIn: Text;

    procedure Arm(NewSetDisplay: Boolean; NewFailIn: Text)
    begin
        Clear(Entries);
        BaseKnown := false;
        SetDisplay := NewSetDisplay;
        FailIn := NewFailIn;
        Armed := true;
    end;

    procedure Disarm()
    begin
        Armed := false;
        SetDisplay := false;
        FailIn := '';
    end;

    procedure IsArmed(): Boolean
    begin
        exit(Armed);
    end;

    procedure ShouldSetDisplay(): Boolean
    begin
        exit(SetDisplay);
    end;

    procedure ShouldFail(Where: Text): Boolean
    begin
        exit(FailIn = Where);
    end;

    procedure Add(Value: Text)
    begin
        Entries.Add(Value);
    end;

    // Companies of that name now, minus those at the first call after Arm.
    procedure Delta(Name: Text): Text
    var
        Company: Record Company;
        D: Integer;
    begin
        Company.SetRange(Name, CopyStr(Name, 1, MaxStrLen(Company.Name)));
        if not BaseKnown then begin
            BaseCount := Company.Count();
            BaseKnown := true;
        end;
        D := Company.Count() - BaseCount;
        if D >= 0 then
            exit('+' + Format(D));
        exit(Format(D));
    end;

    // The entries since Arm or the last Take, then empties the log.
    procedure Take(): Text
    var
        S: Text;
        R: Text;
    begin
        foreach S in Entries do
            R += S + ';';
        Clear(Entries);
        exit('[' + R + ']');
    end;
}

// Static subscribers to the Company record events and to the insert events of "LT CCE Row". Each one returns at once unless the log is armed.
// While armed, an entry is: event:Name|disp=Display Name|eval=Evaluation Company|bp=Business Profile Id|idnull=IsNullGuid(Id)|rt=RunTrigger|
// tmp=IsTemporary|co=companies of that name added since the first call after Arm|exists=Company.Get(Name)|rows="LT CCE Row" rows of that company (- when it does not exist).
codeunit 92184 "LT CCE Subs"
{
    var
        FailErr: Label 'LT CCE subscriber error in %1', Locked = true;

    local procedure State(Name: Text): Text
    var
        Company: Record Company;
        Row: Record "LT CCE Row";
        Log: Codeunit "LT CCE Log";
        Rows: Text;
    begin
        if Company.Get(Name) then begin
            Row.ChangeCompany(Name);
            Rows := Format(Row.Count());
        end else
            Rows := '-';
        exit('co=' + Log.Delta(Name) + '|exists=' + Format(Company.Get(Name)) + '|rows=' + Rows);
    end;

    local procedure Describe(Ev: Text; var Rec: Record Company; RunTrigger: Boolean): Text
    begin
        exit(Ev + ':' + Rec.Name + '|disp=' + Rec."Display Name" + '|eval=' + Format(Rec."Evaluation Company") + '|bp=' + Rec."Business Profile Id" +
            '|idnull=' + Format(IsNullGuid(Rec.Id)) + '|rt=' + Format(RunTrigger) + '|tmp=' + Format(Rec.IsTemporary) + '|' + State(Rec.Name));
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeInsertEvent', '', false, false)]
    local procedure CompanyBeforeInsert(var Rec: Record Company; RunTrigger: Boolean)
    var
        Log: Codeunit "LT CCE Log";
    begin
        if not Log.IsArmed() then
            exit;
        Log.Add(Describe('BeforeInsert', Rec, RunTrigger));
        if Log.ShouldSetDisplay() then
            Rec."Display Name" := 'LT CCE Set By Sub';
        if Log.ShouldFail('before') then
            Error(FailErr, 'before');
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterInsertEvent', '', false, false)]
    local procedure CompanyAfterInsert(var Rec: Record Company; RunTrigger: Boolean)
    var
        Log: Codeunit "LT CCE Log";
    begin
        if not Log.IsArmed() then
            exit;
        Log.Add(Describe('AfterInsert', Rec, RunTrigger));
        if Log.ShouldFail('after') then
            Error(FailErr, 'after');
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeModifyEvent', '', false, false)]
    local procedure CompanyBeforeModify(var Rec: Record Company; var xRec: Record Company; RunTrigger: Boolean)
    var
        Log: Codeunit "LT CCE Log";
    begin
        if Log.IsArmed() then
            Log.Add(Describe('BeforeModify', Rec, RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterModifyEvent', '', false, false)]
    local procedure CompanyAfterModify(var Rec: Record Company; var xRec: Record Company; RunTrigger: Boolean)
    var
        Log: Codeunit "LT CCE Log";
    begin
        if Log.IsArmed() then
            Log.Add(Describe('AfterModify', Rec, RunTrigger));
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeDeleteEvent', '', false, false)]
    local procedure CompanyBeforeDelete(var Rec: Record Company; RunTrigger: Boolean)
    var
        Log: Codeunit "LT CCE Log";
    begin
        if Log.IsArmed() then
            Log.Add('BeforeDelete:' + Rec.Name);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterDeleteEvent', '', false, false)]
    local procedure CompanyAfterDelete(var Rec: Record Company; RunTrigger: Boolean)
    var
        Log: Codeunit "LT CCE Log";
    begin
        if Log.IsArmed() then
            Log.Add('AfterDelete:' + Rec.Name);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnBeforeRenameEvent', '', false, false)]
    local procedure CompanyBeforeRename(var Rec: Record Company; var xRec: Record Company; RunTrigger: Boolean)
    var
        Log: Codeunit "LT CCE Log";
    begin
        if Log.IsArmed() then
            Log.Add('BeforeRename:' + Rec.Name);
    end;

    [EventSubscriber(ObjectType::Table, Database::Company, 'OnAfterRenameEvent', '', false, false)]
    local procedure CompanyAfterRename(var Rec: Record Company; var xRec: Record Company; RunTrigger: Boolean)
    var
        Log: Codeunit "LT CCE Log";
    begin
        if Log.IsArmed() then
            Log.Add('AfterRename:' + Rec.Name);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CCE Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure RowBeforeInsert(var Rec: Record "LT CCE Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT CCE Log";
    begin
        if Log.IsArmed() then
            Log.Add('RowBeforeInsert:' + Format(Rec.No));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT CCE Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure RowAfterInsert(var Rec: Record "LT CCE Row"; RunTrigger: Boolean)
    var
        Log: Codeunit "LT CCE Log";
    begin
        if Log.IsArmed() then
            Log.Add('RowAfterInsert:' + Format(Rec.No));
    end;
}

codeunit 92185 "LT CCE Helper"
{
    procedure Drop(Name: Text)
    var
        Company: Record Company;
        Log: Codeunit "LT CCE Log";
    begin
        Log.Disarm();
        if Company.Get(Name) then
            Company.Delete(true);
    end;

    // A company with three "LT CCE Row" rows (inserted while the log is disarmed).
    procedure MakeSource(Name: Text)
    var
        Company: Record Company;
        Row: Record "LT CCE Row";
        Log: Codeunit "LT CCE Log";
        i: Integer;
    begin
        Log.Disarm();
        Company.Init();
        Company.Name := CopyStr(Name, 1, MaxStrLen(Company.Name));
        Company."Display Name" := 'LT CCE Source Display';
        Company."Evaluation Company" := true;
        Company."Business Profile Id" := 'LT CCE Profile';
        Company.Insert();
        Row.ChangeCompany(Name);
        for i := 1 to 3 do begin
            Row.Init();
            Row.No := i;
            Row.Name := 'row ' + Format(i);
            Row.Insert();
        end;
    end;

    procedure Describe(Name: Text): Text
    var
        Company: Record Company;
        Row: Record "LT CCE Row";
    begin
        if not Company.Get(Name) then
            exit('no company');
        Row.ChangeCompany(Name);
        exit('disp=' + Company."Display Name" + '|eval=' + Format(Company."Evaluation Company") + '|rows=' + Format(Row.Count()));
    end;
}

codeunit 92186 "LT CCE Copy Runner"
{
    var
        SourceName: Text;
        DestinationName: Text;

    procedure Setup(Source: Text; Destination: Text)
    begin
        SourceName := Source;
        DestinationName := Destination;
    end;

    trigger OnRun()
    begin
        Database.CopyCompany(SourceName, DestinationName);
    end;
}
