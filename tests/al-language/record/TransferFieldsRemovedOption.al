// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own enum 87300, tables 87300-87304 and 87306-87308, codeunit 87305; tables "TFR S Removed",
//   "TFR T LiveInt" and "TFR T LiveSame" of TransferFieldsRemovedField.al
// Probe: runner issue 9782, next to TransferFieldsRemovedField.al. Measured on BC 27.5, 28.5 and 29.0; every literal asserted below is
//   what BC produced.
// Facts: Record.TransferFields where the SOURCE field is declared ObsoleteState = Removed and the target field of the same number is
//   live: an Option source into an Option target with the same members, with more members and with other member names, an Option
//   into a Code field, an Enum into an Enum, and Integer into
//   Integer and Boolean into Integer with InitPrimaryKeyFields false (the arguments the pinned cells do not cover), for each call form
//   (default, InitPrimaryKeyFields false, SkipFieldsNotMatchingType true). The target field is seeded to a non-default value before the
//   call. Control: the same Option and Enum fields live on both sides.
// Results: see the Expect lines of each test.
// BC versions: 27.5, 28.5, 29.0

enum 87300 "TFO Kind"
{
    Extensible = false;

    value(0; None) { }
    value(1; Alpha) { }
    value(2; Beta) { }
}

table 87300 "TFO Src Removed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Opt; Option)
        {
            OptionMembers = None,Alpha,Beta;
            ObsoleteState = Removed;
            ObsoleteReason = 'Probe: removed field';
            ObsoleteTag = '1.0';
        }
        field(6; Kind; Enum "TFO Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87301 "TFO Tgt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Opt; Option) { OptionMembers = None,Alpha,Beta; }
        field(6; Kind; Enum "TFO Kind") { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87302 "TFO Tgt More"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Opt; Option) { OptionMembers = None,Alpha,Beta,Gamma; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87303 "TFO Src Live"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Opt; Option) { OptionMembers = None,Alpha,Beta; }
        field(6; Kind; Enum "TFO Kind") { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87304 "TFO Src Removed Opt"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Opt; Option)
        {
            OptionMembers = None,Alpha,Beta;
            ObsoleteState = Removed;
            ObsoleteReason = 'Probe: removed field';
            ObsoleteTag = '1.0';
        }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87306 "TFO Src Removed Enum"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(6; Kind; Enum "TFO Kind") { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87307 "TFO Tgt Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Opt; Option) { OptionMembers = None,Red,Blue; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87308 "TFO Tgt Code"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Opt; Code[10]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 87305 "TFO TransferFields Option"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryRemovedOpt(var Src: Record "TFO Src Removed"; var Tgt: Record "TFO Tgt"; Mode: Integer)
    begin
        case Mode of
            0:
                Tgt.TransferFields(Src);
            1:
                Tgt.TransferFields(Src, true);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    [TryFunction]
    local procedure TryRemovedOptOnly(var Src: Record "TFO Src Removed Opt"; var Tgt: Record "TFO Tgt"; Mode: Integer)
    begin
        case Mode of
            0:
                Tgt.TransferFields(Src);
            1:
                Tgt.TransferFields(Src, true);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    [TryFunction]
    local procedure TryRemovedMore(var Src: Record "TFO Src Removed Opt"; var Tgt: Record "TFO Tgt More"; Mode: Integer)
    begin
        case Mode of
            0:
                Tgt.TransferFields(Src);
            1:
                Tgt.TransferFields(Src, true);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    [TryFunction]
    local procedure TryLive(var Src: Record "TFO Src Live"; var Tgt: Record "TFO Tgt"; Mode: Integer)
    begin
        case Mode of
            0:
                Tgt.TransferFields(Src);
            1:
                Tgt.TransferFields(Src, true);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    [TryFunction]
    local procedure TryLiveMore(var Src: Record "TFO Src Live"; var Tgt: Record "TFO Tgt More"; Mode: Integer)
    begin
        case Mode of
            0:
                Tgt.TransferFields(Src);
            1:
                Tgt.TransferFields(Src, true);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    [TryFunction]
    local procedure TryIntInt(var Src: Record "TFR S Removed"; var Tgt: Record "TFR T LiveSame"; Mode: Integer)
    begin
        case Mode of
            0:
                Tgt.TransferFields(Src);
            1:
                Tgt.TransferFields(Src, true);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    [TryFunction]
    local procedure TryBoolInt(var Src: Record "TFR S Removed"; var Tgt: Record "TFR T LiveInt"; Mode: Integer)
    begin
        case Mode of
            0:
                Tgt.TransferFields(Src);
            1:
                Tgt.TransferFields(Src, true);
            2:
                Tgt.TransferFields(Src, false);
            3:
                Tgt.TransferFields(Src, true, true);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    [TryFunction]
    local procedure TryRemovedEnum(var Src: Record "TFO Src Removed Enum"; var Tgt: Record "TFO Tgt"; Mode: Integer)
    begin
        case Mode of
            0:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
        end;
    end;

    [TryFunction]
    local procedure TryRemovedOther(var Src: Record "TFO Src Removed Opt"; var Tgt: Record "TFO Tgt Other"; Mode: Integer)
    begin
        case Mode of
            0:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    [TryFunction]
    local procedure TryRemovedCode(var Src: Record "TFO Src Removed Opt"; var Tgt: Record "TFO Tgt Code"; Mode: Integer)
    begin
        case Mode of
            0:
                Tgt.TransferFields(Src);
            2:
                Tgt.TransferFields(Src, false);
            4:
                Tgt.TransferFields(Src, false, true);
        end;
    end;

    local procedure Report(var Observer: Codeunit "Probe Observer"; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe('result', 'no error')
        else
            Observer.ObserveError('result');
    end;

    // a removed Option source field (the source also has a removed Enum field 6) into a live Option target field seeded to Beta, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedSourceOption_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryRemovedOpt(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Beta');
        Observer.Expect('kind', 'Beta');
        Observer.Verify();
    end;

    // a removed Option source field (the source also has a removed Enum field 6) into a live Option target field seeded to Beta, default arguments.
    [Test]
    procedure TransferFields_RemovedSourceOption_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryRemovedOpt(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Beta');
        Observer.Expect('kind', 'Beta');
        Observer.Verify();
    end;

    // a removed Option source field (the source also has a removed Enum field 6) into a live Option target field seeded to Beta, SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedSourceOption_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryRemovedOpt(Src, Tgt, 3));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Beta');
        Observer.Expect('kind', 'Beta');
        Observer.Verify();
    end;

    // a removed Option source field (the source also has a removed Enum field 6) into a live Option target field seeded to Beta, InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedSourceOption_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryRemovedOpt(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Beta');
        Observer.Expect('kind', 'Beta');
        Observer.Verify();
    end;

    // a removed Option source field (no other removed field) into a live Option target field seeded to Beta, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedSourceOptionOnly_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Opt";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryRemovedOptOnly(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Beta');
        Observer.Expect('kind', 'Beta');
        Observer.Verify();
    end;

    // a removed Option source field (no other removed field) into a live Option target field seeded to Beta, default arguments.
    [Test]
    procedure TransferFields_RemovedSourceOptionOnly_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Opt";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryRemovedOptOnly(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Beta');
        Observer.Expect('kind', 'Beta');
        Observer.Verify();
    end;

    // a removed Option source field into a live Option target field with one more member, seeded to Gamma, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedSourceOptionMoreMembers_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Opt";
        Tgt: Record "TFO Tgt More";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Gamma;
        Report(Observer, TryRemovedMore(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Gamma');
        Observer.Verify();
    end;

    // a removed Option source field into a live Option target field with one more member, seeded to Gamma, default arguments.
    [Test]
    procedure TransferFields_RemovedSourceOptionMoreMembers_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Opt";
        Tgt: Record "TFO Tgt More";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Gamma;
        Report(Observer, TryRemovedMore(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Gamma');
        Observer.Verify();
    end;

    // a removed Option source field into a live Option target field with one more member, seeded to Gamma, InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedSourceOptionMoreMembers_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Opt";
        Tgt: Record "TFO Tgt More";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Gamma;
        Report(Observer, TryRemovedMore(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Gamma');
        Observer.Verify();
    end;

    // a removed Integer source field into a live Integer target field seeded to 7, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedSourceIntegerToInteger_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFR S Removed";
        Tgt: Record "TFR T LiveSame";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F5 := 7;
        Report(Observer, TryIntInt(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f5', Format(Tgt.F5));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('f5', '7');
        Observer.Verify();
    end;

    // a removed Boolean source field into a live Integer target field seeded to 7, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedSourceBooleanToInteger_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFR S Removed";
        Tgt: Record "TFR T LiveInt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F2 := 7;
        Report(Observer, TryBoolInt(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f2', Format(Tgt.F2));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('f2', '7');
        Observer.Verify();
    end;

    // control: a live Option source field set to Alpha (and a live Enum field set to Alpha) into a live Option target field seeded to Beta, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_LiveOption_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Live";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Opt := Src.Opt::Alpha;
        Src.Kind := Src.Kind::Alpha;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryLive(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Alpha');
        Observer.Expect('kind', 'Alpha');
        Observer.Verify();
    end;

    // control: a live Option source field set to Alpha (and a live Enum field set to Alpha) into a live Option target field seeded to Beta, default arguments.
    [Test]
    procedure TransferFields_LiveOption_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Live";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Opt := Src.Opt::Alpha;
        Src.Kind := Src.Kind::Alpha;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryLive(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Alpha');
        Observer.Expect('kind', 'Alpha');
        Observer.Verify();
    end;

    // control: a live Option source field set to Alpha (and a live Enum field set to Alpha) into a live Option target field seeded to Beta, InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_LiveOption_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Live";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Opt := Src.Opt::Alpha;
        Src.Kind := Src.Kind::Alpha;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryLive(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Alpha');
        Observer.Expect('kind', 'Alpha');
        Observer.Verify();
    end;

    // control: a live Option source field set to Alpha into a live Option target field with one more member, seeded to Gamma, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_LiveOptionMoreMembers_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Live";
        Tgt: Record "TFO Tgt More";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Opt := Src.Opt::Alpha;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Gamma;
        Report(Observer, TryLiveMore(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Alpha');
        Observer.Verify();
    end;

    // control: a live Option source field set to Alpha into a live Option target field with one more member, seeded to Gamma, default arguments.
    [Test]
    procedure TransferFields_LiveOptionMoreMembers_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Live";
        Tgt: Record "TFO Tgt More";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Opt := Src.Opt::Alpha;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Gamma;
        Report(Observer, TryLiveMore(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Alpha');
        Observer.Verify();
    end;

    // a removed Enum source field (no other removed field) into a live Enum target field seeded to Beta, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedSourceEnumOnly_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Enum";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryRemovedEnum(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Beta');
        Observer.Expect('kind', 'Beta');
        Observer.Verify();
    end;

    // a removed Enum source field (no other removed field) into a live Enum target field seeded to Beta, default arguments.
    [Test]
    procedure TransferFields_RemovedSourceEnumOnly_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Enum";
        Tgt: Record "TFO Tgt";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Beta;
        Tgt.Kind := Tgt.Kind::Beta;
        Report(Observer, TryRemovedEnum(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Observe('kind', Format(Tgt.Kind));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Beta');
        Observer.Expect('kind', 'Beta');
        Observer.Verify();
    end;

    // a removed Option source field into a live Option target field with other member names, seeded to Blue, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedSourceOptionOtherMembers_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Opt";
        Tgt: Record "TFO Tgt Other";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Blue;
        Report(Observer, TryRemovedOther(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Blue');
        Observer.Verify();
    end;

    // a removed Option source field into a live Option target field with other member names, seeded to Blue, default arguments.
    [Test]
    procedure TransferFields_RemovedSourceOptionOtherMembers_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Opt";
        Tgt: Record "TFO Tgt Other";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := Tgt.Opt::Blue;
        Report(Observer, TryRemovedOther(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'Blue');
        Observer.Verify();
    end;

    // a removed Option source field into a live Code[10] target field seeded to KEEP, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedSourceOptionToCode_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Opt";
        Tgt: Record "TFO Tgt Code";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := 'KEEP';
        Report(Observer, TryRemovedCode(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'KEEP');
        Observer.Verify();
    end;

    // a removed Option source field into a live Code[10] target field seeded to KEEP, default arguments.
    [Test]
    procedure TransferFields_RemovedSourceOptionToCode_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Opt";
        Tgt: Record "TFO Tgt Code";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := 'KEEP';
        Report(Observer, TryRemovedCode(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'KEEP');
        Observer.Verify();
    end;

    // a removed Option source field into a live Code[10] target field seeded to KEEP, InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedSourceOptionToCode_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFO Src Removed Opt";
        Tgt: Record "TFO Tgt Code";
    begin
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Opt := 'KEEP';
        Report(Observer, TryRemovedCode(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('opt', Format(Tgt.Opt));
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('opt', 'KEEP');
        Observer.Verify();
    end;

}
