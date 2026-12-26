// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope
// Fixtures used: own tables 97720 and 97721, codeunits 97721 and 97722
// Tables, log and resolver of the page CaptionClass tests
// local object: the CaptionClass of each field is what the tests check.
// The resolver answers only its own caption areas (LTCPS, LTCPE, LTCPQ), so other tests are not reached.
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

// singleinstance-shared-on-purpose: every test that reads this log empties it first, so no entry carries over.
table 97720 "LT CapPg Row"
{
    Caption = 'CapPg Row';

    fields
    {
        field(1; "No."; Code[10]) { Caption = 'No'; }
        field(2; "Line No."; Integer) { Caption = 'Line'; }
        field(10; XS; Code[20]) { Caption = 'rXS cap'; CaptionClass = ClsXS(); }
        field(11; XN; Code[20]) { Caption = 'rXN cap'; CaptionClass = ClsXN(); }
        field(12; XT; Code[20]) { Caption = 'rXT cap'; CaptionClass = ClsXT(); }
        field(13; X3; Code[20]) { Caption = 'rX3 cap'; CaptionClass = ClsX3(); }
        field(14; XE; Code[20]) { Caption = 'rXE cap'; CaptionClass = ClsXE(); }
        field(15; LS; Code[20]) { Caption = 'rLS cap'; CaptionClass = 'LTCPS,rls'; }
        field(16; CP; Code[20]) { Caption = 'rCP cap'; }
    }

    keys
    {
        key(PK; "No.") { }
    }

    local procedure ClsXS(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('rXS', "No.");
        exit('LTCPS,rxs');
    end;

    local procedure ClsXN(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('rXN', "No.");
        exit('LTCPQ,rxn');
    end;

    local procedure ClsXT(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('rXT', "No.");
        exit('rxt nocomma');
    end;

    local procedure ClsX3(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('rX3', "No.");
        exit('3,rx3 three');
    end;

    local procedure ClsXE(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('rXE', "No.");
        exit('LTCPE,rxe');
    end;
}

table 97721 "LT CapPg Line"
{
    Caption = 'CapPg Line';

    fields
    {
        field(1; "No."; Code[10]) { Caption = 'No'; }
        field(2; "Line No."; Integer) { Caption = 'Line'; }
        field(10; XS; Code[20]) { Caption = 'pXS cap'; CaptionClass = ClsXS(); }
        field(11; XN; Code[20]) { Caption = 'pXN cap'; CaptionClass = ClsXN(); }
        field(12; XT; Code[20]) { Caption = 'pXT cap'; CaptionClass = ClsXT(); }
        field(13; X3; Code[20]) { Caption = 'pX3 cap'; CaptionClass = ClsX3(); }
        field(14; XE; Code[20]) { Caption = 'pXE cap'; CaptionClass = ClsXE(); }
        field(15; LS; Code[20]) { Caption = 'pLS cap'; CaptionClass = 'LTCPS,pls'; }
        field(16; CP; Code[20]) { Caption = 'pCP cap'; }
    }

    keys
    {
        key(PK; "No.", "Line No.") { }
    }

    local procedure ClsXS(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('pXS', "No.");
        exit('LTCPS,pxs');
    end;

    local procedure ClsXN(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('pXN', "No.");
        exit('LTCPQ,pxn');
    end;

    local procedure ClsXT(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('pXT', "No.");
        exit('pxt nocomma');
    end;

    local procedure ClsX3(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('pX3', "No.");
        exit('3,px3 three');
    end;

    local procedure ClsXE(): Text
    var
        Log: Codeunit "LT CapPg Log";
    begin
        Log.Run('pXE', "No.");
        exit('LTCPE,pxe');
    end;
}

codeunit 97721 "LT CapPg Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Runs: Text;

    procedure Add(Entry: Text)
    begin
        if not Entries.Contains('[' + Entry + ']') then
            Entries += '[' + Entry + ']';
    end;

    procedure Run(Name: Text; No: Code[10])
    begin
        if No = '' then
            Runs += Name + ' e;'
        else
            Runs += Name + ' r;';
    end;

    procedure Take() Taken: Text
    begin
        Taken := Entries;
        Entries := '';
    end;

    procedure TakeRuns() Taken: Text
    var
        All: List of [Text];
        Seen: List of [Text];
        Name: Text;
        Other: Text;
        N: Integer;
    begin
        All := Runs.Split(';');
        Runs := '';
        foreach Name in All do
            if (Name <> '') and not Seen.Contains(Name) then begin
                Seen.Add(Name);
                N := 0;
                foreach Other in All do
                    if Other = Name then
                        N += 1;
                Taken += Name + '=' + Format(N) + ' ';
            end;
    end;
}

codeunit 97722 "LT CapPg Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', false, false)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    var
        Log: Codeunit "LT CapPg Log";
    begin
        if not (CaptionArea in ['LTCPS', 'LTCPE', 'LTCPQ']) then
            exit;
        Log.Add(CaptionExpr + '@' + Format(Language, 0, 9));
        if CaptionArea = 'LTCPS' then
            Caption := 'answer ' + CaptionExpr + ' ' + Format(Language, 0, 9);
        Resolved := CaptionArea <> 'LTCPQ';
    end;
}
