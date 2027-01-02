// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/sessionsettings/sessionsettings-init-method
// Scope: in-scope
// Fixtures used: none
// Part of the probe in SessionSettingsRowTests.al. Used by no other test.
// local object: the test must commit and run in another session
table 99950 "LT SSI Step"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[20]) { }
        field(2; Txt; Text[2000]) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

codeunit 99950 "LT SSI Tool"
{
    // What SessionSettings.Init answers now.
    procedure Now(): Text
    var
        SS: SessionSettings;
    begin
        SS.Init();
        exit(Format(SS.LanguageId()) + '/' + Format(SS.LocaleId()) + '/' + SS.TimeZone());
    end;

    // What the User Personalization row holds for this user.
    procedure Row(): Text
    var
        Pers: Record "User Personalization";
    begin
        if not Pers.Get(UserSecurityId()) then
            exit('no row');
        exit(Format(Pers."Language ID") + '/' + Format(Pers."Locale ID") + '/' + Pers."Time Zone");
    end;

    procedure Both(): Text
    var
        S: Text;
    begin
        S := Now();
        exit(S + ' row=' + Row());
    end;

    procedure SetRow(Lang: Integer; Loc: Integer; Zone: Text)
    var
        Pers: Record "User Personalization";
    begin
        if not Pers.Get(UserSecurityId()) then begin
            Pers.Init();
            Pers."User SID" := UserSecurityId();
            Pers.Insert();
        end;
        Pers."Language ID" := Lang;
        Pers."Locale ID" := Loc;
        Pers."Time Zone" := CopyStr(Zone, 1, MaxStrLen(Pers."Time Zone"));
        Pers.Modify();
    end;

    procedure SetGerman()
    begin
        SetRow(1031, 1031, 'Tokyo Standard Time');
    end;

    // The committed state every cell starts from.
    procedure Reset()
    begin
        SetRow(1033, 1033, 'UTC');
        Commit();
    end;

    // The row as it was before the test, to put back.
    procedure Save(var Saved: Record "User Personalization"): Boolean
    begin
        exit(Saved.Get(UserSecurityId()));
    end;

    procedure Restore(var Saved: Record "User Personalization"; HadRow: Boolean)
    var
        Pers: Record "User Personalization";
    begin
        if Pers.Get(UserSecurityId()) then begin
            if HadRow then begin
                Pers."Language ID" := Saved."Language ID";
                Pers."Locale ID" := Saved."Locale ID";
                Pers."Time Zone" := Saved."Time Zone";
                Pers.Modify();
            end else
                Pers.Delete();
        end else
            if HadRow then begin
                Pers := Saved;
                Pers.Insert();
            end;
        Commit();
    end;
}

codeunit 99951 "LT SSI Change Fail"
{
    trigger OnRun()
    var
        Tool: Codeunit "LT SSI Tool";
    begin
        Tool.SetGerman();
        Error('planned');
    end;
}

codeunit 99952 "LT SSI Change Read Fail"
{
    trigger OnRun()
    var
        Tool: Codeunit "LT SSI Tool";
        Keep: Codeunit "LT SSI Keep";
    begin
        Tool.SetGerman();
        Keep.Put(Tool.Both());
        Error('planned');
    end;
}

codeunit 99953 "LT SSI Change Ok"
{
    trigger OnRun()
    var
        Tool: Codeunit "LT SSI Tool";
        Keep: Codeunit "LT SSI Keep";
    begin
        Tool.SetGerman();
        Keep.Put(Tool.Both());
    end;
}

codeunit 99954 "LT SSI Keep"
{
    SingleInstance = true;

    var
        Kept: Text;

    procedure Put(T: Text)
    begin
        Kept := T;
    end;

    procedure Take(): Text
    begin
        exit(Kept);
    end;
}

// The codeunit of the started session: what it does is in the row MODE.
codeunit 99955 "LT SSI Ran"
{
    trigger OnRun()
    var
        Step: Record "LT SSI Step";
        Tool: Codeunit "LT SSI Tool";
        Keep: Codeunit "LT SSI Keep";
        Mode: Text;
        Start: Text;
        Uncommitted: Text;
        Committed: Text;
        Inside: Text;
        RolledBack: Text;
    begin
        Step.Get('MODE');
        Mode := Step.Txt;
        Start := Tool.Both();
        case Mode of
            'UNC':
                begin
                    Tool.SetGerman();
                    Uncommitted := Tool.Both();
                    Commit();
                    Committed := Tool.Both();
                end;
            'UNCLANG':
                begin
                    Tool.SetRow(1031, 1033, 'UTC');
                    Uncommitted := Tool.Both();
                end;
            'ROLL':
                begin
                    if Codeunit.Run(Codeunit::"LT SSI Change Fail") then;
                    RolledBack := Tool.Both();
                end;
            'ROLLREAD':
                begin
                    if Codeunit.Run(Codeunit::"LT SSI Change Read Fail") then;
                    Inside := Keep.Take();
                    RolledBack := Tool.Both();
                end;
        end;
        Put('START', Start);
        Put('UNCOMMITTED', Uncommitted);
        Put('COMMITTED', Committed);
        Put('INSIDE', Inside);
        Put('ROLLEDBACK', RolledBack);
        Commit();
    end;

    local procedure Put(Name: Code[20]; Value: Text)
    var
        Step: Record "LT SSI Step";
    begin
        if Value = '' then
            exit;
        Step.PK := Name;
        Step.Txt := CopyStr(Value, 1, MaxStrLen(Step.Txt));
        Step.Insert();
    end;
}
