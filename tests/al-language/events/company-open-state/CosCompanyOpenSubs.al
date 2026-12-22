// Fixtures of CosCompanyOpenTests.al: the app under test's company-open subscribers (ids below XApp A's 86537 on purpose).
table 70239 "LT COS Result"
{
    DataPerCompany = false;
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;
    fields
    {
        field(1; PK; Code[20]) { }
        field(2; Val; Text[250]) { }
    }
    keys { key(K; PK) { } }
}

table 70240 "LT COS Import"
{
    fields
    {
        field(1; PK; Code[10]) { }
        field(2; B; Blob) { }
    }
    keys { key(K; PK) { } }
}

xmlport 70239 "LT COS Import Port"
{
    Direction = Import;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Tab; "LT COS Import")
            {
                UseTemporary = true;
                MinOccurs = Zero;
                fieldelement(PK; Tab.PK) { }
            }
        }
    }
}

codeunit 70240 "LT COS Empty"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    trigger OnRun()
    begin
    end;
}

codeunit 70241 "LT COS Ran"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    trigger OnRun()
    var
        R: Record "LT COS Result";
    begin
        R.PK := 'RAN';
        R.Val := 'yes';
        R.Insert();
    end;
}

codeunit 70239 "LT COS Subs"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure OnOpen()
    begin
        Run('OPEN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnCompleted()
    begin
        Run('COMPL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnLogin()
    begin
        Run('LOGIN');
    end;

    local procedure Run(Ev: Text)
    var
        St: Codeunit "LT COS XA State";
        R: Record "LT COS Result";
        Stp: Text;
        Res: Text;
        Acted: Text;
    begin
        St.Load();
        Stp := St.Step(Ev);
        if Stp = '' then
            exit;
        Acted := St.Acted();
        if Stp = 'ERROR' then
            Error('LT COS unguarded');
        if not TryStep(Stp, Res) then begin
            Res := 'ERR ' + GetLastErrorCode() + ' | ' + GetLastErrorText();
            ClearLastError();
        end;
        // A set that took effect would refuse the writes below: end it (only reached when nothing was pending).
        if (CopyStr(Stp, 1, 2) = 'TX') and (Format(CurrentTransactionType) <> 'UpdateNoLocks') then begin
            Commit();
            CurrentTransactionType(TransactionType::UpdateNoLocks);
        end;
        R.PK := 'ORDER';
        R.Val := CopyStr(Acted, 1, 250);
        R.Insert();
        Res := Res.Replace('An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.', 'STOPPED');
        R.PK := 'RES';
        R.Val := CopyStr(Res, 1, 250);
        R.Insert();
    end;

    // What a set of another transaction type gave: the error code of a refused set, and the type read back.
    procedure SetType(Stp: Text) Res: Text
    begin
        if TrySetType(Stp) then
            Res := 'set, reads '
        else begin
            Res := 'ERR ' + GetLastErrorCode() + ', reads ';
            ClearLastError();
        end;
        Res += Format(CurrentTransactionType);
    end;

    [TryFunction]
    local procedure TrySetType(Stp: Text)
    begin
        case Stp of
            'TXUPDATE':
                CurrentTransactionType(TransactionType::Update);
            'TXSNAPSHOT':
                CurrentTransactionType(TransactionType::Snapshot);
            'TXBROWSE':
                CurrentTransactionType(TransactionType::Browse);
            'TXREPORT':
                CurrentTransactionType(TransactionType::Report);
        end;
    end;

    [TryFunction]
    local procedure TryStep(Stp: Text; var Res: Text)
    var
        Tmp: Record "LT COS Import" temporary;
        InS: InStream;
        OutS: OutStream;
        Id: Integer;
        V: BigInteger;
    begin
        case Stp of
            'SESSION':
                Res := 'returns ' + Format(StartSession(Id, Codeunit::"LT COS Empty"), 0, 9);
            'RUN':
                if Codeunit.Run(Codeunit::"LT COS Empty") then
                    Res := 'true'
                else
                    Res := 'false ' + GetLastErrorCode() + ' | ' + GetLastErrorText();
            'XMLPORT':
                begin
                    Tmp.B.CreateOutStream(OutS, TextEncoding::UTF8);
                    OutS.WriteText('<?xml version="1.0" encoding="UTF-8"?><Root></Root>');
                    Tmp.B.CreateInStream(InS, TextEncoding::UTF8);
                    if Xmlport.Import(Xmlport::"LT COS Import Port", InS) then
                        Res := 'true'
                    else
                        Res := 'false ' + GetLastErrorCode() + ' | ' + GetLastErrorText();
                end;
            'INWRITE':
                Res := Format(Database.IsInWriteTransaction(), 0, 9);
            'MINROW':
                begin
                    V := Database.MinimumActiveRowVersion();
                    Res := 'positive ' + Format(V > 0, 0, 9);
                end;
            'TXTYPE':
                begin
                    CurrentTransactionType(TransactionType::UpdateNoLocks);
                    Res := 'set, reads ' + Format(CurrentTransactionType);
                end;
            'TXUPDATE', 'TXSNAPSHOT', 'TXBROWSE', 'TXREPORT':
                Res := SetType(Stp);
        end;
    end;
}

