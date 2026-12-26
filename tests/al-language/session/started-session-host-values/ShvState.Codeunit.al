// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionHostValuesTests.al. Used by no other test.
codeunit 96086 "LT SHV State"
{
    SingleInstance = true;

    var
        Loaded: Boolean;
        Active: Boolean;
        CaseNo: Code[20];
        Depth: Integer;

    // What this session is: read once, at its first use, so that a later change of the arm row does not move it.
    procedure Get(var OutCase: Code[20]; var OutDepth: Integer): Boolean
    var
        Arm: Record "LT SHV Arm";
    begin
        if not Loaded then
            if Arm.Get('A') then
                if Arm.TestSession <> SessionId() then begin
                    Loaded := true;
                    Active := true;
                    CaseNo := Arm.CaseNo;
                    Depth := Arm.Depth;
                end;
        OutCase := CaseNo;
        OutDepth := Depth;
        exit(Active);
    end;

    procedure Place(Base: Text; D: Integer): Code[20]
    begin
        if D > 1 then
            exit(Base + Format(D));
        exit(Base);
    end;
}
