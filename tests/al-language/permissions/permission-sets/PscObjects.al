// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Fixtures of PscCompose.al, PscWildcard.al and PscObjectTests.al. The sets are in PscSets.al.
// "PSC Levels" answers per table with four characters, in the order Read, Insert, Modify, Delete:
// D = the direct operation is allowed, i = only through code with a Permissions property, - = neither.
// With SetExactPermissionSet only D and - are asked.

table 72656 "PSC T1" { fields { field(1; "Code"; Code[10]) { } } keys { key(PK; "Code") { Clustered = true; } } }
table 72657 "PSC T2" { fields { field(1; "Code"; Code[10]) { } } keys { key(PK; "Code") { Clustered = true; } } }
table 72658 "PSC T3" { fields { field(1; "Code"; Code[10]) { } } keys { key(PK; "Code") { Clustered = true; } } }
table 72659 "PSC T4" { fields { field(1; "Code"; Code[10]) { } } keys { key(PK; "Code") { Clustered = true; } } }
table 72660 "PSC T5" { fields { field(1; "Code"; Code[10]) { } } keys { key(PK; "Code") { Clustered = true; } } }
table 72661 "PSC T6" { fields { field(1; "Code"; Code[10]) { } } keys { key(PK; "Code") { Clustered = true; } } }

codeunit 72781 "PSC Elevator"
{
    Permissions = tabledata "PSC T1" = rimd, tabledata "PSC T2" = rimd, tabledata "PSC T3" = rimd,
        tabledata "PSC T4" = rimd, tabledata "PSC T5" = rimd, tabledata "PSC T6" = rimd,
        tabledata "User Setup" = rimd, tabledata "Approval Entry" = rimd, tabledata "No. Series" = rimd;

    procedure Act(TableNo: Integer; Op: Integer)
    var
        RecRef: RecordRef;
    begin
        RecRef.Open(TableNo);
        case Op of
            1:
                if RecRef.FindFirst() then;
            2:
                begin
                    if TableNo <> Database::"Approval Entry" then
                        RecRef.Field(1).Value := 'NEW';
                    RecRef.Insert();
                end;
            3:
                begin
                    if TableNo <> Database::"Approval Entry" then
                        RecRef.Field(1).Value := 'SEED';
                    RecRef.Modify();
                end;
            4:
                begin
                    if TableNo <> Database::"Approval Entry" then
                        RecRef.Field(1).Value := 'SEED';
                    RecRef.Delete();
                end;
        end;
    end;
}

codeunit 72659 "PSC Levels"
{
    var
        PermissionsMock: Codeunit "Permissions Mock";

    // First and Second are Role IDs (Set or SetExactPermissionSet, then Assign). Tables: codes, comma separated.
    procedure Measure(Exact: Boolean; First: Code[20]; Second: Code[20]; Tables: Text) Result: Text
    var
        Codes: List of [Text];
        Code: Text;
        TableNo: Integer;
        Op: Integer;
    begin
        Seed();
        PermissionsMock.Start();
        if Exact then
            PermissionsMock.SetExactPermissionSet(First)
        else
            PermissionsMock.Set(First);
        if Second <> '' then
            PermissionsMock.Assign(Second);
        Codes := Tables.Split(',');
        foreach Code in Codes do begin
            TableNo := TableOf(Code);
            if Result <> '' then
                Result += ' ';
            Result += Code + '=';
            for Op := 1 to 4 do
                Result += LevelOf(TableNo, Op, not Exact);
        end;
        PermissionsMock.Stop();
    end;

    local procedure TableOf(Code: Text): Integer
    begin
        case Code of
            'T1':
                exit(Database::"PSC T1");
            'T2':
                exit(Database::"PSC T2");
            'T3':
                exit(Database::"PSC T3");
            'T4':
                exit(Database::"PSC T4");
            'T5':
                exit(Database::"PSC T5");
            'T6':
                exit(Database::"PSC T6");
            'US':
                exit(Database::"User Setup");
            'AE':
                exit(Database::"Approval Entry");
            'NS':
                exit(Database::"No. Series");
        end;
        Error('unknown table code %1', Code);
    end;

    local procedure Seed()
    var
        T1: Record "PSC T1";
        T2: Record "PSC T2";
        T3: Record "PSC T3";
        T4: Record "PSC T4";
        T5: Record "PSC T5";
        T6: Record "PSC T6";
    begin
        T1.DeleteAll();
        T1.Code := 'SEED';
        T1.Insert();
        T2.DeleteAll();
        T2.Code := 'SEED';
        T2.Insert();
        T3.DeleteAll();
        T3.Code := 'SEED';
        T3.Insert();
        T4.DeleteAll();
        T4.Code := 'SEED';
        T4.Insert();
        T5.DeleteAll();
        T5.Code := 'SEED';
        T5.Insert();
        T6.DeleteAll();
        T6.Code := 'SEED';
        T6.Insert();
        Commit();
    end;

    local procedure LevelOf(TableNo: Integer; Op: Integer; Elevate: Boolean): Text
    var
        Elevator: Codeunit "PSC Elevator";
        RecRef: RecordRef;
        Outcome: Text;
    begin
        // The operation runs inside asserterror and is rolled back, allowed or not.
        asserterror begin
            RecRef.Open(TableNo);
            case Op of
                1:
                    if RecRef.FindFirst() then;
                2:
                    begin
                        if TableNo <> Database::"Approval Entry" then
                            RecRef.Field(1).Value := 'NEW';
                        RecRef.Insert();
                    end;
                3:
                    begin
                        if TableNo <> Database::"Approval Entry" then
                            RecRef.Field(1).Value := 'SEED';
                        RecRef.Modify();
                    end;
                4:
                    begin
                        if TableNo <> Database::"Approval Entry" then
                            RecRef.Field(1).Value := 'SEED';
                        RecRef.Delete();
                    end;
            end;
            Error('ALLOWED');
        end;
        Outcome := Classify();
        if Outcome <> '-' then
            exit(Outcome);
        if Elevate then begin
            asserterror begin
                Elevator.Act(TableNo, Op);
                Error('ALLOWED');
            end;
            Outcome := Classify();
            if Outcome = 'D' then
                exit('i');
        end;
        exit(Outcome);
    end;

    // A missing record (Microsoft tables are not seeded) means the permission check passed.
    local procedure Classify(): Text
    var
        ErrorText: Text;
        ErrCode: Text;
    begin
        ErrorText := GetLastErrorText();
        ErrCode := GetLastErrorCode();
        ClearLastError();
        if ErrorText.Contains('permissions prevented') then
            exit('-');
        if (ErrorText = 'ALLOWED') or (ErrCode = 'DB:RecordNotFound') then
            exit('D');
        exit('<' + CopyStr(ErrorText, 1, 60) + '>');
    end;
}

// Objects of PscObjectTests.al: every test has objects of its own (Execute is checked the first time a session loads one).
codeunit 72664 "PSC K1E" { trigger OnRun() begin end; }
codeunit 72665 "PSC K1O" { trigger OnRun() begin end; }
codeunit 72666 "PSC K2E" { trigger OnRun() begin end; }
codeunit 72667 "PSC K2O" { trigger OnRun() begin end; }
codeunit 72782 "PSC K3E" { trigger OnRun() begin end; }
codeunit 72784 "PSC K3O" { trigger OnRun() begin end; }
codeunit 72670 "PSC K4E" { trigger OnRun() begin end; }
codeunit 72671 "PSC K4O" { trigger OnRun() begin end; }
codeunit 72672 "PSC K5E" { trigger OnRun() begin end; }
codeunit 72673 "PSC K5O" { trigger OnRun() begin end; }
codeunit 72674 "PSC K6E" { trigger OnRun() begin end; }
codeunit 72675 "PSC K6O" { trigger OnRun() begin end; }
codeunit 72676 "PSC K7E" { trigger OnRun() begin end; }
codeunit 72677 "PSC K7O" { trigger OnRun() begin end; }
report 72770 "PSC R K1E" { ProcessingOnly = true; UseRequestPage = false; }
report 72771 "PSC R K1O" { ProcessingOnly = true; UseRequestPage = false; }
report 72772 "PSC R K5E" { ProcessingOnly = true; UseRequestPage = false; }
report 72773 "PSC R K5O" { ProcessingOnly = true; UseRequestPage = false; }
report 72774 "PSC R K6E" { ProcessingOnly = true; UseRequestPage = false; }
report 72775 "PSC R K6O" { ProcessingOnly = true; UseRequestPage = false; }
page 72780 "PSC P K1E" { PageType = Card; ApplicationArea = All; layout { area(Content) { } } }
page 72781 "PSC P K1O" { PageType = Card; ApplicationArea = All; layout { area(Content) { } } }
page 72782 "PSC P K5E" { PageType = Card; ApplicationArea = All; layout { area(Content) { } } }
page 72783 "PSC P K5O" { PageType = Card; ApplicationArea = All; layout { area(Content) { } } }
page 72784 "PSC P K6E" { PageType = Card; ApplicationArea = All; layout { area(Content) { } } }
page 72785 "PSC P K6O" { PageType = Card; ApplicationArea = All; layout { area(Content) { } } }
// run before the permissions are narrowed: it loads codeunit 44 ReportManagement, which Report.Run needs
report 72789 "PSC R WARM" { ProcessingOnly = true; UseRequestPage = false; }

// reports alone
report 72776 "PSC R N1A" { ProcessingOnly = true; UseRequestPage = false; }
report 72777 "PSC R N1B" { ProcessingOnly = true; UseRequestPage = false; }
report 72778 "PSC R N2A" { ProcessingOnly = true; UseRequestPage = false; }
report 72779 "PSC R N2B" { ProcessingOnly = true; UseRequestPage = false; }
report 72780 "PSC R N3A" { ProcessingOnly = true; UseRequestPage = false; }
report 72781 "PSC R N3B" { ProcessingOnly = true; UseRequestPage = false; }

// indirect execute: D is run by the test, V is run through "PSC Caller"
codeunit 72785 "PSC XO D" { trigger OnRun() begin end; }
codeunit 72787 "PSC XO V" { trigger OnRun() begin end; }
codeunit 72793 "PSC MX D" { trigger OnRun() begin end; }
codeunit 72796 "PSC MX V" { trigger OnRun() begin end; }
codeunit 72797 "PSC XM D" { trigger OnRun() begin end; }
codeunit 72685 "PSC XM V" { trigger OnRun() begin end; }
codeunit 72686 "PSC XX D" { trigger OnRun() begin end; }
codeunit 72687 "PSC XX V" { trigger OnRun() begin end; }
codeunit 72688 "PSC Caller"
{
    procedure Go(Id: Integer)
    begin
        Codeunit.Run(Id);
    end;
}
codeunit 72798 "PSC GX V" { trigger OnRun() begin end; }
codeunit 72690 "PSC NG V" { trigger OnRun() begin end; }
report 72782 "PSC R XO" { ProcessingOnly = true; UseRequestPage = false; }
report 72783 "PSC R MX" { ProcessingOnly = true; UseRequestPage = false; }
page 72786 "PSC P XO" { PageType = Card; ApplicationArea = All; layout { area(Content) { } } }
page 72787 "PSC P MX" { PageType = Card; ApplicationArea = All; layout { area(Content) { } } }
