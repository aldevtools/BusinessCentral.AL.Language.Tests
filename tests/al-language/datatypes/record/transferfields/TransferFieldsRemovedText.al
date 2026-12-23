// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 87960-87964, table extensions 87965-87966 on Sales Shipment Header and
//   Sales Header, codeunit 87967; round 2: own tables 87968-87972, table extensions 87973-87974 on Customer and Contact (field 87990), codeunit 87975;
//   round 3: own table 87976, codeunit 87977; round 4: own table 87978 "TFX Live Src Text30", codeunit 87979 "TFX TransferFields Narrow"; round 5: codeunit 87980 "TFX TransferFields Other Var"
// local object: the facts are about fields declared ObsoleteState = Removed, which only a table's or table extension's own definition can declare
// Probe: al-runner issues 10194, 10187 and 10001, after datatypes/record/transferfields/TransferFieldsRemovedField.al and TransferFieldsRemovedOption.al. Source and target
//   tables are of one app; the cross-app cells of removed Code[10] and Text[30] fields are in record/transferfields-cross-app/. Every literal
//   asserted below is what BC 29.0 produced; the CI of this pull request measures 27.5, 28.5 and 29.0.
// Facts: Record.TransferFields where the SOURCE field is declared ObsoleteState = Removed and the target field of the same number is
//   live, for Code and Text fields of any length on both sides: removed Code[10], Code[20], Code[100], Text[30], Text[140] and Text[2048]
//   source fields into Code[5], Code[250], Text[5] and Text[2048] target fields (two of the Text[2048] fields ObsoleteState = Pending),
//   for each call form (default, InitPrimaryKeyFields true or false, SkipFieldsNotMatchingType true) and from a temporary source record.
//   Every target field is seeded to a non-blank value before the call and keeps it; nothing raises; the live fields are copied, the
//   primary key unless InitPrimaryKeyFields is false. The same for table extension fields of one app on two Base Application tables
//   (a removed Code[20] field on Sales Shipment Header into a live Code[20] field on Sales Header). Round 5: the row is inserted by another variable and only Get, or SetRange and FindFirst, is called on the source; the Commit cells insert and commit by a helper variable, read with Get after the Commit, and remove and commit the rows again in Cleanup().
//   Round 3: the same default call from a source buffer that is never inserted, inserted and modified, read back with Get (all three
//   temporary), or stored and filled by TransferFields from a second record; a live Code[10] source field into a live Code[20] field is the control. Round 4: three live controls into the live Code[5] field of table TFX Db Tgt Code5: a live Text[30] with 8 characters raises DB:TypeMisMatch and keeps Keep=3; a live Text[30] with 2 characters copies; a live Code[10] with 10 characters raises DB:TypeMisMatch.
// Results: see the Expect lines of each test. Claim: the comment above each test, with its name, states the cell it pins and its Expect lines are the claim; the tests carry no separate CLAIM line.
// BC versions: 27.5, 28.5, 29.0

table 87960 "TFX Src Removed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(11; C10; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(12; C20; Code[20]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(13; T30; Text[30]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(14; T140; Text[140]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(15; T2048; Text[2048]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(16; C100; Code[100]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87961 "TFX Tgt Code5"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(11; F11; Code[5]) { }
        field(12; F12; Code[5]) { }
        field(13; F13; Code[5]) { }
        field(14; F14; Code[5]) { }
        field(15; F15; Code[5]) { }
        field(16; F16; Code[5]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87962 "TFX Tgt Code250"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(11; F11; Code[250]) { }
        field(12; F12; Code[250]) { }
        field(13; F13; Code[250]) { }
        field(14; F14; Code[250]) { }
        field(15; F15; Code[250]) { }
        field(16; F16; Code[250]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87963 "TFX Tgt Text5"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(11; F11; Text[5]) { }
        field(12; F12; Text[5]) { }
        field(13; F13; Text[5]) { }
        field(14; F14; Text[5]) { }
        field(15; F15; Text[5]) { }
        field(16; F16; Text[5]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87964 "TFX Tgt Text2048"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(11; F11; Text[2048]) { ObsoleteState = Pending; ObsoleteReason = 'Probe: pending field'; ObsoleteTag = '1.0'; }
        field(12; F12; Text[2048]) { }
        field(13; F13; Text[2048]) { ObsoleteState = Pending; ObsoleteReason = 'Probe: pending field'; ObsoleteTag = '1.0'; }
        field(14; F14; Text[2048]) { }
        field(15; F15; Text[2048]) { }
        field(16; F16; Text[2048]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 87965 "TFX Sales Shpt Header" extends "Sales Shipment Header"
{
    fields
    {
        field(87960; "TFX Ticket"; Code[20]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 87966 "TFX Sales Header" extends "Sales Header"
{
    fields
    {
        field(87960; "TFX Ticket"; Code[20]) { }
    }
}

codeunit 87967 "TFX TransferFields Text Code"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryCode5(var Src: Record "TFX Src Removed"; var Tgt: Record "TFX Tgt Code5"; Mode: Integer)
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
    local procedure TryCode250(var Src: Record "TFX Src Removed"; var Tgt: Record "TFX Tgt Code250"; Mode: Integer)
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
    local procedure TryText5(var Src: Record "TFX Src Removed"; var Tgt: Record "TFX Tgt Text5"; Mode: Integer)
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
    local procedure TryText2048(var Src: Record "TFX Src Removed"; var Tgt: Record "TFX Tgt Text2048"; Mode: Integer)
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
    local procedure TrySalesHeader(var SalesShipmentHeader: Record "Sales Shipment Header"; var SalesHeader: Record "Sales Header"; Mode: Integer)
    begin
        case Mode of
            0:
                SalesHeader.TransferFields(SalesShipmentHeader);
            1:
                SalesHeader.TransferFields(SalesShipmentHeader, true);
            2:
                SalesHeader.TransferFields(SalesShipmentHeader, false);
            3:
                SalesHeader.TransferFields(SalesShipmentHeader, true, true);
            4:
                SalesHeader.TransferFields(SalesShipmentHeader, false, true);
        end;
    end;

    local procedure Initialize()
    var
        Src: Record "TFX Src Removed";
        SalesShipmentHeader: Record "Sales Shipment Header";
        SalesHeader: Record "Sales Header";
        TgtCode5: Record "TFX Tgt Code5";
        TgtCode250: Record "TFX Tgt Code250";
        TgtText5: Record "TFX Tgt Text5";
        TgtText2048: Record "TFX Tgt Text2048";
    begin
        Src.DeleteAll();
        SalesShipmentHeader.DeleteAll();
        SalesHeader.DeleteAll();
        TgtCode5.DeleteAll();
        TgtCode250.DeleteAll();
        TgtText5.DeleteAll();
        TgtText2048.DeleteAll();
    end;

    local procedure Report(var Observer: Codeunit "Probe Observer"; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe('result', 'no error')
        else
            Observer.ObserveError('result');
    end;

    // removed Code and Text source fields into live Code[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode5_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode5(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Code[5] target fields seeded to K<field no.>, InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode5_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode5(Src, Tgt, 1));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Code[5] target fields seeded to K<field no.>, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode5_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode5(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Code[5] target fields seeded to K<field no.>, SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode5_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode5(Src, Tgt, 3));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Code[5] target fields seeded to K<field no.>, InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode5_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode5(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source record into live Code[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode5_TemporarySource()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Tgt.TransferFields(Src);
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Code[250] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode250_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code250";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode250(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Code[250] target fields seeded to K<field no.>, InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode250_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code250";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode250(Src, Tgt, 1));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Code[250] target fields seeded to K<field no.>, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode250_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code250";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode250(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Code[250] target fields seeded to K<field no.>, SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode250_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code250";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode250(Src, Tgt, 3));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Code[250] target fields seeded to K<field no.>, InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode250_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code250";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode250(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source record into live Code[250] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode250_TemporarySource()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Code250";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Tgt.TransferFields(Src);
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Text[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText5_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText5(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Text[5] target fields seeded to K<field no.>, InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText5_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText5(Src, Tgt, 1));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Text[5] target fields seeded to K<field no.>, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText5_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText5(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Text[5] target fields seeded to K<field no.>, SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText5_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText5(Src, Tgt, 3));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Text[5] target fields seeded to K<field no.>, InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText5_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText5(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source record into live Text[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText5_TemporarySource()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Text5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Tgt.TransferFields(Src);
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Text[2048] target fields (fields 11 and 13 ObsoleteState = Pending) seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText2048_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text2048";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText2048(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Text[2048] target fields (fields 11 and 13 ObsoleteState = Pending) seeded to K<field no.>, InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText2048_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text2048";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText2048(Src, Tgt, 1));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Text[2048] target fields (fields 11 and 13 ObsoleteState = Pending) seeded to K<field no.>, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText2048_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text2048";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText2048(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Text[2048] target fields (fields 11 and 13 ObsoleteState = Pending) seeded to K<field no.>, SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText2048_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text2048";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText2048(Src, Tgt, 3));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields into live Text[2048] target fields (fields 11 and 13 ObsoleteState = Pending) seeded to K<field no.>, InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText2048_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text2048";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText2048(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source record into live Text[2048] target fields (fields 11 and 13 ObsoleteState = Pending) seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText2048_TemporarySource()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Text2048";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Tgt.TransferFields(Src);
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // a removed Code[20] table extension field on Sales Shipment Header into the live Code[20] table extension field of the same number on
    // Sales Header, seeded to KEEP, default arguments.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoSalesHeader_Default()
    var
        Observer: Codeunit "Probe Observer";
        SalesShipmentHeader: Record "Sales Shipment Header";
        SalesHeader: Record "Sales Header";
    begin
        Initialize();
        SalesShipmentHeader."No." := 'INV1';
        SalesShipmentHeader."Sell-to Customer Name" := 'Probe';
        SalesHeader."No." := 'SH1';
        SalesHeader."TFX Ticket" := 'KEEP';
        Report(Observer, TrySalesHeader(SalesShipmentHeader, SalesHeader, 0));
        Observer.Observe('no', SalesHeader."No.");
        Observer.Observe('name', SalesHeader."Sell-to Customer Name");
        Observer.Observe('ticket', SalesHeader."TFX Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'INV1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[20] table extension field on Sales Shipment Header into the live Code[20] table extension field of the same number on
    // Sales Header, seeded to KEEP, InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoSalesHeader_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        SalesShipmentHeader: Record "Sales Shipment Header";
        SalesHeader: Record "Sales Header";
    begin
        Initialize();
        SalesShipmentHeader."No." := 'INV1';
        SalesShipmentHeader."Sell-to Customer Name" := 'Probe';
        SalesHeader."No." := 'SH1';
        SalesHeader."TFX Ticket" := 'KEEP';
        Report(Observer, TrySalesHeader(SalesShipmentHeader, SalesHeader, 1));
        Observer.Observe('no', SalesHeader."No.");
        Observer.Observe('name', SalesHeader."Sell-to Customer Name");
        Observer.Observe('ticket', SalesHeader."TFX Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'INV1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[20] table extension field on Sales Shipment Header into the live Code[20] table extension field of the same number on
    // Sales Header, seeded to KEEP, InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoSalesHeader_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        SalesShipmentHeader: Record "Sales Shipment Header";
        SalesHeader: Record "Sales Header";
    begin
        Initialize();
        SalesShipmentHeader."No." := 'INV1';
        SalesShipmentHeader."Sell-to Customer Name" := 'Probe';
        SalesHeader."No." := 'SH1';
        SalesHeader."TFX Ticket" := 'KEEP';
        Report(Observer, TrySalesHeader(SalesShipmentHeader, SalesHeader, 2));
        Observer.Observe('no', SalesHeader."No.");
        Observer.Observe('name', SalesHeader."Sell-to Customer Name");
        Observer.Observe('ticket', SalesHeader."TFX Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'SH1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[20] table extension field on Sales Shipment Header into the live Code[20] table extension field of the same number on
    // Sales Header, seeded to KEEP, SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoSalesHeader_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        SalesShipmentHeader: Record "Sales Shipment Header";
        SalesHeader: Record "Sales Header";
    begin
        Initialize();
        SalesShipmentHeader."No." := 'INV1';
        SalesShipmentHeader."Sell-to Customer Name" := 'Probe';
        SalesHeader."No." := 'SH1';
        SalesHeader."TFX Ticket" := 'KEEP';
        Report(Observer, TrySalesHeader(SalesShipmentHeader, SalesHeader, 3));
        Observer.Observe('no', SalesHeader."No.");
        Observer.Observe('name', SalesHeader."Sell-to Customer Name");
        Observer.Observe('ticket', SalesHeader."TFX Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'INV1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[20] table extension field on Sales Shipment Header into the live Code[20] table extension field of the same number on
    // Sales Header, seeded to KEEP, InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoSalesHeader_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        SalesShipmentHeader: Record "Sales Shipment Header";
        SalesHeader: Record "Sales Header";
    begin
        Initialize();
        SalesShipmentHeader."No." := 'INV1';
        SalesShipmentHeader."Sell-to Customer Name" := 'Probe';
        SalesHeader."No." := 'SH1';
        SalesHeader."TFX Ticket" := 'KEEP';
        Report(Observer, TrySalesHeader(SalesShipmentHeader, SalesHeader, 4));
        Observer.Observe('no', SalesHeader."No.");
        Observer.Observe('name', SalesHeader."Sell-to Customer Name");
        Observer.Observe('ticket', SalesHeader."TFX Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'SH1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEP');
        Observer.Verify();
    end;
}

// ---- Round 2: the shape of al-runner issue 10194. A removed Code[10] source field declared by a table extension of ONE app on Customer and a live
// field of the same number on Contact (Base Application's CustCont-Update calls Contact.TransferFields(Cust)), and a removed Code[10] field of an own
// table into live fields of the same number of other types, with the source record read from the database (Get, FindFirst) and, for comparison,
// built in memory. Own tables 87968-87972, table extensions 87973-87974 (field 87990), codeunit 87975.
table 87968 "TFX Db Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Removed; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87969 "TFX Db Tgt Code20"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Live; Code[20]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87970 "TFX Db Tgt Code10"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Live; Code[10]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87971 "TFX Db Tgt Code5"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Live; Code[5]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 87972 "TFX Db Tgt Text30"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Live; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 87973 "TFX Customer Removed" extends Customer
{
    fields
    {
        field(87990; "TFX Db Ticket"; Code[10]) { ObsoleteState = Removed; ObsoleteReason = 'Probe: removed field'; ObsoleteTag = '1.0'; }
    }
}

tableextension 87974 "TFX Contact Live" extends Contact
{
    fields
    {
        field(87990; "TFX Db Ticket"; Code[20]) { }
    }
}

codeunit 87975 "TFX TransferFields Db Source"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryCode20(var Src: Record "TFX Db Src"; var Tgt: Record "TFX Db Tgt Code20"; Mode: Integer)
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
    local procedure TryCode10(var Src: Record "TFX Db Src"; var Tgt: Record "TFX Db Tgt Code10"; Mode: Integer)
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
    local procedure TryCode5(var Src: Record "TFX Db Src"; var Tgt: Record "TFX Db Tgt Code5"; Mode: Integer)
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
    local procedure TryText30(var Src: Record "TFX Db Src"; var Tgt: Record "TFX Db Tgt Text30"; Mode: Integer)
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
    local procedure TryContact(var Cust: Record Customer; var Cont: Record Contact; Mode: Integer)
    begin
        case Mode of
            0:
                Cont.TransferFields(Cust);
            1:
                Cont.TransferFields(Cust, true);
            2:
                Cont.TransferFields(Cust, false);
            3:
                Cont.TransferFields(Cust, true, true);
            4:
                Cont.TransferFields(Cust, false, true);
        end;
    end;

    local procedure Initialize()
    var
        Src: Record "TFX Db Src";
        Cust: Record Customer;
        TgtCode20: Record "TFX Db Tgt Code20";
        TgtCode10: Record "TFX Db Tgt Code10";
        TgtCode5: Record "TFX Db Tgt Code5";
        TgtText30: Record "TFX Db Tgt Text30";
    begin
        Src.DeleteAll();
        Cust.SetRange("No.", 'TFXC1');
        Cust.DeleteAll();
        TgtCode20.DeleteAll();
        TgtCode10.DeleteAll();
        TgtCode5.DeleteAll();
        TgtText30.DeleteAll();
    end;

    local procedure Report(var Observer: Codeunit "Probe Observer"; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe('result', 'no error')
        else
            Observer.ObserveError('result');
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is stored in the database and read back with Get; default arguments.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_Get_Default()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cust.Insert(false);
        Clear(Cust);
        Cust.Get('TFXC1');
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 0));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXC1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is stored in the database and read back with Get; InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_Get_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cust.Insert(false);
        Clear(Cust);
        Cust.Get('TFXC1');
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 1));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXC1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is stored in the database and read back with Get; InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_Get_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cust.Insert(false);
        Clear(Cust);
        Cust.Get('TFXC1');
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 2));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXK1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is stored in the database and read back with Get; SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_Get_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cust.Insert(false);
        Clear(Cust);
        Cust.Get('TFXC1');
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 3));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXC1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is stored in the database and read back with Get; InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_Get_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cust.Insert(false);
        Clear(Cust);
        Cust.Get('TFXC1');
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 4));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXK1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is stored in the database and read back with FindFirst; default arguments.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_FindFirst_Default()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cust.Insert(false);
        Clear(Cust);
        Cust.SetRange("No.", 'TFXC1');
        Cust.FindFirst();
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 0));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXC1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is stored in the database and read back with FindFirst; InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_FindFirst_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cust.Insert(false);
        Clear(Cust);
        Cust.SetRange("No.", 'TFXC1');
        Cust.FindFirst();
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 1));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXC1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is stored in the database and read back with FindFirst; InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_FindFirst_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cust.Insert(false);
        Clear(Cust);
        Cust.SetRange("No.", 'TFXC1');
        Cust.FindFirst();
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 2));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXK1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is stored in the database and read back with FindFirst; SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_FindFirst_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cust.Insert(false);
        Clear(Cust);
        Cust.SetRange("No.", 'TFXC1');
        Cust.FindFirst();
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 3));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXC1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is stored in the database and read back with FindFirst; InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_FindFirst_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cust.Insert(false);
        Clear(Cust);
        Cust.SetRange("No.", 'TFXC1');
        Cust.FindFirst();
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 4));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXK1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the Customer is built in memory, not inserted; default arguments.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_InMemory_Default()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        Cust."No." := 'TFXC1';
        Cust.Name := 'Probe';
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont, 0));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXC1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code20, seeded to KEEP; the source
    // is stored in the database and read back with Get; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode20_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode20(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code20, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode20_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode20(Src, Tgt, 1));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code20, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode20_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode20(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code20, seeded to KEEP; the source
    // is stored in the database and read back with Get; SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode20_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode20(Src, Tgt, 3));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code20, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode20_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode20(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code10, seeded to KEEP; the source
    // is stored in the database and read back with Get; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode10_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code10";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode10(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code10, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode10_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code10";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode10(Src, Tgt, 1));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code10, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode10_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code10";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode10(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code10, seeded to KEEP; the source
    // is stored in the database and read back with Get; SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode10_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code10";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode10(Src, Tgt, 3));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code10, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode10_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code10";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode10(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code5, seeded to KEEP; the source
    // is stored in the database and read back with Get; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode5_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode5(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code5, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode5_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode5(Src, Tgt, 1));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code5, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode5_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode5(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code5, seeded to KEEP; the source
    // is stored in the database and read back with Get; SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode5_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode5(Src, Tgt, 3));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code5, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode5_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode5(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Text30, seeded to KEEP; the source
    // is stored in the database and read back with Get; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbText30_Default()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Text30";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryText30(Src, Tgt, 0));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Text30, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbText30_InitPkTrue()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Text30";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryText30(Src, Tgt, 1));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Text30, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields false.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbText30_InitPkFalse()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Text30";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryText30(Src, Tgt, 2));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Text30, seeded to KEEP; the source
    // is stored in the database and read back with Get; SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbText30_SkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Text30";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryText30(Src, Tgt, 3));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Text30, seeded to KEEP; the source
    // is stored in the database and read back with Get; InitPrimaryKeyFields false and SkipFieldsNotMatchingType true.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbText30_InitPkFalseSkipMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Text30";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert(false);
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryText30(Src, Tgt, 4));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'T');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;
}

// ---- Round 3: the source buffer of TransferFields. The temporary-source cells of the first codeunit insert the source and call TransferFields once.
// Here the same shape (default arguments, the same removed source fields into the same four target types) with the source buffer in four other
// states: a temporary source never inserted, a temporary source after Insert and Modify, a temporary source filled by Get after Insert, and a stored
// (not temporary) source whose content came from TransferFields out of a second record of the same table. Control cells: a LIVE Code[10] source
// field (not removed) into a live Code[20] field of the same number, in the same four buffer states. Own table 87976, codeunit 87977.
table 87976 "TFX Live Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Live; Code[10]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 87977 "TFX TransferFields Buffers"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryCode5(var Src: Record "TFX Src Removed"; var Tgt: Record "TFX Tgt Code5")
    begin
        Tgt.TransferFields(Src);
    end;

    [TryFunction]
    local procedure TryCode250(var Src: Record "TFX Src Removed"; var Tgt: Record "TFX Tgt Code250")
    begin
        Tgt.TransferFields(Src);
    end;

    [TryFunction]
    local procedure TryText5(var Src: Record "TFX Src Removed"; var Tgt: Record "TFX Tgt Text5")
    begin
        Tgt.TransferFields(Src);
    end;

    [TryFunction]
    local procedure TryText2048(var Src: Record "TFX Src Removed"; var Tgt: Record "TFX Tgt Text2048")
    begin
        Tgt.TransferFields(Src);
    end;

    [TryFunction]
    local procedure TryLive(var Src: Record "TFX Live Src"; var Tgt: Record "TFX Db Tgt Code20")
    begin
        Tgt.TransferFields(Src);
    end;

    local procedure Initialize()
    var
        Src: Record "TFX Src Removed";
        LiveSrc: Record "TFX Live Src";
        TgtCode5: Record "TFX Tgt Code5";
        TgtCode250: Record "TFX Tgt Code250";
        TgtText5: Record "TFX Tgt Text5";
        TgtText2048: Record "TFX Tgt Text2048";
        TgtCode20: Record "TFX Db Tgt Code20";
    begin
        Src.DeleteAll();
        LiveSrc.DeleteAll();
        TgtCode5.DeleteAll();
        TgtCode250.DeleteAll();
        TgtText5.DeleteAll();
        TgtText2048.DeleteAll();
        TgtCode20.DeleteAll();
    end;

    local procedure Report(var Observer: Codeunit "Probe Observer"; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe('result', 'no error')
        else
            Observer.ObserveError('result');
    end;

    // removed Code and Text source fields of a temporary source never inserted (built in memory only) into live Code[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode5_TempNeverInserted()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source never inserted (built in memory only) into live Code[250] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode250_TempNeverInserted()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Code250";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode250(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source never inserted (built in memory only) into live Text[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText5_TempNeverInserted()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Text5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source never inserted (built in memory only) into live Text[2048] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText2048_TempNeverInserted()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Text2048";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText2048(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // control: a LIVE Code[10] source field (not removed) of a temporary source never inserted (built in memory only) into the live Code[20] field of the same number, seeded to KEEP, default arguments.
    [Test]
    procedure TransferFields_LiveCode10IntoCode20_TempNeverInserted()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Live Src" temporary;
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Live := 'SRC';
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryLive(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'SRC');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source after Insert, then Modify into live Code[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode5_TempInsertModify()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Src.Keep := 6;
        Src.Modify();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '6');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source after Insert, then Modify into live Code[250] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode250_TempInsertModify()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Code250";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Src.Keep := 6;
        Src.Modify();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode250(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '6');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source after Insert, then Modify into live Text[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText5_TempInsertModify()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Text5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Src.Keep := 6;
        Src.Modify();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '6');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source after Insert, then Modify into live Text[2048] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText2048_TempInsertModify()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Text2048";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Src.Keep := 6;
        Src.Modify();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText2048(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '6');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // control: a LIVE Code[10] source field (not removed) of a temporary source after Insert, then Modify into the live Code[20] field of the same number, seeded to KEEP, default arguments.
    [Test]
    procedure TransferFields_LiveCode10IntoCode20_TempInsertModify()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Live Src" temporary;
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Live := 'SRC';
        Src.Insert();
        Src.Keep := 6;
        Src.Modify();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryLive(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '6');
        Observer.Expect('live', 'SRC');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source filled by Get after Insert into live Code[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode5_TempInsertGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source filled by Get after Insert into live Code[250] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode250_TempInsertGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Code250";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode250(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source filled by Get after Insert into live Text[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText5_TempInsertGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Text5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a temporary source filled by Get after Insert into live Text[2048] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText2048_TempInsertGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Src Removed" temporary;
        Tgt: Record "TFX Tgt Text2048";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Insert();
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText2048(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // control: a LIVE Code[10] source field (not removed) of a temporary source filled by Get after Insert into the live Code[20] field of the same number, seeded to KEEP, default arguments.
    [Test]
    procedure TransferFields_LiveCode10IntoCode20_TempInsertGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Live Src" temporary;
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Live := 'SRC';
        Src.Insert();
        Clear(Src);
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryLive(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'SRC');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a stored source filled by TransferFields from a second record (the target of an earlier TransferFields, used as the source) into live Code[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode5_StoredFromTransfer()
    var
        Observer: Codeunit "Probe Observer";
        First: Record "TFX Src Removed";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code5";
    begin
        Initialize();
        First."No." := 'A';
        First.Keep := 5;
        First.Insert(false);
        Clear(First);
        First.Get('A');
        Src.TransferFields(First);
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a stored source filled by TransferFields from a second record (the target of an earlier TransferFields, used as the source) into live Code[250] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoCode250_StoredFromTransfer()
    var
        Observer: Codeunit "Probe Observer";
        First: Record "TFX Src Removed";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Code250";
    begin
        Initialize();
        First."No." := 'A';
        First.Keep := 5;
        First.Insert(false);
        Clear(First);
        First.Get('A');
        Src.TransferFields(First);
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryCode250(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a stored source filled by TransferFields from a second record (the target of an earlier TransferFields, used as the source) into live Text[5] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText5_StoredFromTransfer()
    var
        Observer: Codeunit "Probe Observer";
        First: Record "TFX Src Removed";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text5";
    begin
        Initialize();
        First."No." := 'A';
        First.Keep := 5;
        First.Insert(false);
        Clear(First);
        First.Get('A');
        Src.TransferFields(First);
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // removed Code and Text source fields of a stored source filled by TransferFields from a second record (the target of an earlier TransferFields, used as the source) into live Text[2048] target fields seeded to K<field no.>, default arguments.
    [Test]
    procedure TransferFields_RemovedTextCodeIntoText2048_StoredFromTransfer()
    var
        Observer: Codeunit "Probe Observer";
        First: Record "TFX Src Removed";
        Src: Record "TFX Src Removed";
        Tgt: Record "TFX Tgt Text2048";
    begin
        Initialize();
        First."No." := 'A';
        First.Keep := 5;
        First.Insert(false);
        Clear(First);
        First.Get('A');
        Src.TransferFields(First);
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.F11 := 'K11';
        Tgt.F12 := 'K12';
        Tgt.F13 := 'K13';
        Tgt.F14 := 'K14';
        Tgt.F15 := 'K15';
        Tgt.F16 := 'K16';
        Report(Observer, TryText2048(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('f11', Tgt.F11);
        Observer.Observe('f12', Tgt.F12);
        Observer.Observe('f13', Tgt.F13);
        Observer.Observe('f14', Tgt.F14);
        Observer.Observe('f15', Tgt.F15);
        Observer.Observe('f16', Tgt.F16);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('f11', 'K11');
        Observer.Expect('f12', 'K12');
        Observer.Expect('f13', 'K13');
        Observer.Expect('f14', 'K14');
        Observer.Expect('f15', 'K15');
        Observer.Expect('f16', 'K16');
        Observer.Verify();
    end;

    // control: a LIVE Code[10] source field (not removed) of a stored source filled by TransferFields from a second record (the target of an earlier TransferFields, used as the source) into the live Code[20] field of the same number, seeded to KEEP, default arguments.
    [Test]
    procedure TransferFields_LiveCode10IntoCode20_StoredFromTransfer()
    var
        Observer: Codeunit "Probe Observer";
        First: Record "TFX Live Src";
        Src: Record "TFX Live Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        First."No." := 'A';
        First.Keep := 5;
        First.Live := 'SRC';
        First.Insert(false);
        Clear(First);
        First.Get('A');
        Src.TransferFields(First);
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryLive(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'SRC');
        Observer.Verify();
    end;
}

// ---- Round 4: live controls into a narrower target. A LIVE (not removed) Text[30] source field and a LIVE Code[10] source field holding ten characters
// into the live Code[5] field of the same number of table TFX Db Tgt Code5, default arguments, to contrast the removed-field cells above. Own table
// 87978, codeunit 87979.
table 87978 "TFX Live Src Text30"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(5; Live; Text[30]) { }
        field(9; Keep; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 87979 "TFX TransferFields Narrow"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryText30(var Src: Record "TFX Live Src Text30"; var Tgt: Record "TFX Db Tgt Code5")
    begin
        Tgt.TransferFields(Src);
    end;

    [TryFunction]
    local procedure TryCode10(var Src: Record "TFX Live Src"; var Tgt: Record "TFX Db Tgt Code5")
    begin
        Tgt.TransferFields(Src);
    end;

    local procedure Initialize()
    var
        Text30Src: Record "TFX Live Src Text30";
        Code10Src: Record "TFX Live Src";
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Text30Src.DeleteAll();
        Code10Src.DeleteAll();
        Tgt.DeleteAll();
    end;

    local procedure Report(var Observer: Codeunit "Probe Observer"; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe('result', 'no error')
        else
            Observer.ObserveError('result');
    end;


    // control: a live Text[30] source field holding 8 characters into the live Code[5] field of the same number, seeded to KEEP, default arguments; the source is a temporary record after Insert.
    [Test]
    procedure TransferFields_LiveText30IntoCode5_Text30Long()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Live Src Text30" temporary;
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Live := 'ABCDEFGH';
        Src.Insert();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryText30(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Ignore('result|text');
        Observer.Expect('result|code', 'DB:TypeMisMatch');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '3');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // control: a live Text[30] source field holding 2 characters into the live Code[5] field of the same number, seeded to KEEP, default arguments; the source is a temporary record after Insert.
    [Test]
    procedure TransferFields_LiveText30IntoCode5_Text30Short()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Live Src Text30" temporary;
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Live := 'AB';
        Src.Insert();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryText30(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'AB');
        Observer.Verify();
    end;

    // control: a live Code[10] source field holding 10 characters into the live Code[5] field of the same number, seeded to KEEP, default arguments;
    // the source is a temporary record after Insert.
    [Test]
    procedure TransferFields_LiveCode10IntoCode5_TenCharacters()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Live Src" temporary;
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        Src."No." := 'A';
        Src.Keep := 5;
        Src.Live := 'ABCDEFGHIJ';
        Src.Insert();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode10(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Ignore('result|text');
        Observer.Expect('result|code', 'DB:TypeMisMatch');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '3');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;
}

// ---- Round 5: the source buffer is read by a variable that inserted nothing. In the cells above the variable that is the source of TransferFields
// inserted the row itself (Insert, Clear, Get or SetRange, FindFirst). Here ANOTHER variable (a local helper procedure, as a test library does)
// inserts the row in the same test, and the source variable only calls Get, or SetRange and FindFirst. Default arguments. The removed Code[10] field
// of table TFX Db Src into live Code[20], Code[10], Code[5] and Text[30] fields (seeded to KEEP), and the removed Code[10] field of Customer into the
// live Code[20] field of Contact (seeded to KEEPME). Cells: the row inserted in the open transaction and read with Get; read with SetRange and
// FindFirst; inserted and committed (Commit) before the Get. Controls: the same with a LIVE Code[10] field of table TFX Live Src (not removed)
// into the live Code[20] field of TFX Db Tgt Code20. Codeunit 87980.
codeunit 87980 "TFX TransferFields Other Var"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryCode20(var Src: Record "TFX Db Src"; var Tgt: Record "TFX Db Tgt Code20")
    begin
        Tgt.TransferFields(Src);
    end;

    [TryFunction]
    local procedure TryCode10(var Src: Record "TFX Db Src"; var Tgt: Record "TFX Db Tgt Code10")
    begin
        Tgt.TransferFields(Src);
    end;

    [TryFunction]
    local procedure TryCode5(var Src: Record "TFX Db Src"; var Tgt: Record "TFX Db Tgt Code5")
    begin
        Tgt.TransferFields(Src);
    end;

    [TryFunction]
    local procedure TryText30(var Src: Record "TFX Db Src"; var Tgt: Record "TFX Db Tgt Text30")
    begin
        Tgt.TransferFields(Src);
    end;

    [TryFunction]
    local procedure TryContact(var Cust: Record Customer; var Cont: Record Contact)
    begin
        Cont.TransferFields(Cust);
    end;

    [TryFunction]
    local procedure TryLive(var Src: Record "TFX Live Src"; var Tgt: Record "TFX Db Tgt Code20")
    begin
        Tgt.TransferFields(Src);
    end;

    local procedure Initialize()
    var
        Src: Record "TFX Db Src";
        LiveSrc: Record "TFX Live Src";
        Cust: Record Customer;
        TgtCode20: Record "TFX Db Tgt Code20";
        TgtCode10: Record "TFX Db Tgt Code10";
        TgtCode5: Record "TFX Db Tgt Code5";
        TgtText30: Record "TFX Db Tgt Text30";
    begin
        Src.DeleteAll();
        LiveSrc.DeleteAll();
        Cust.SetRange("No.", 'TFXC1');
        Cust.DeleteAll();
        TgtCode20.DeleteAll();
        TgtCode10.DeleteAll();
        TgtCode5.DeleteAll();
        TgtText30.DeleteAll();
    end;

    // The committed rows of the Commit cells are removed again and the removal is committed.
    local procedure Cleanup()
    begin
        Initialize();
        Commit();
    end;

    local procedure Report(var Observer: Codeunit "Probe Observer"; Ok: Boolean)
    begin
        if Ok then
            Observer.Observe('result', 'no error')
        else
            Observer.ObserveError('result');
    end;

    // The rows are inserted by variables of these procedures, not by the variable that is later read.
    local procedure InsertDbSrc()
    var
        Maker: Record "TFX Db Src";
    begin
        Maker."No." := 'A';
        Maker.Keep := 5;
        Maker.Insert(false);
    end;

    local procedure InsertLiveSrc()
    var
        Maker: Record "TFX Live Src";
    begin
        Maker."No." := 'A';
        Maker.Keep := 5;
        Maker.Live := 'SRC';
        Maker.Insert(false);
    end;

    local procedure InsertCustomer()
    var
        Maker: Record Customer;
    begin
        Maker."No." := 'TFXC1';
        Maker.Name := 'Probe';
        Maker.Insert(false);
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code20, seeded to KEEP; the row is inserted by another variable in the open transaction; the source
    // variable is read with Get only; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode20_OtherVarGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        InsertDbSrc();
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode20(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code10, seeded to KEEP; the row is inserted by another variable in the open transaction; the source
    // variable is read with Get only; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode10_OtherVarGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code10";
    begin
        Initialize();
        InsertDbSrc();
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode10(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code5, seeded to KEEP; the row is inserted by another variable in the open transaction; the source
    // variable is read with Get only; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode5_OtherVarGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        InsertDbSrc();
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Text30, seeded to KEEP; the row is inserted by another variable in the open transaction; the source
    // variable is read with Get only; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbText30_OtherVarGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Text30";
    begin
        Initialize();
        InsertDbSrc();
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryText30(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the row is inserted by another variable in the open transaction; the source variable is read with Get only; default arguments.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_OtherVarGet()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        InsertCustomer();
        Cust.Get('TFXC1');
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXC1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // control: a LIVE Code[10] field (not removed) of table TFX Live Src into the live Code[20] field of the same number of table TFX Db Tgt Code20,
    // seeded to KEEP; the row is inserted by another variable in the open transaction; the source variable is read with Get only; default arguments.
    [Test]
    procedure TransferFields_LiveCode10IntoCode20_OtherVarGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Live Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        InsertLiveSrc();
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryLive(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'SRC');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code20, seeded to KEEP; the row is inserted by another variable in the open transaction; the source
    // variable is read with SetRange and FindFirst only; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode20_OtherVarFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        InsertDbSrc();
        Src.SetRange("No.", 'A');
        Src.FindFirst();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode20(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code10, seeded to KEEP; the row is inserted by another variable in the open transaction; the source
    // variable is read with SetRange and FindFirst only; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode10_OtherVarFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code10";
    begin
        Initialize();
        InsertDbSrc();
        Src.SetRange("No.", 'A');
        Src.FindFirst();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode10(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code5, seeded to KEEP; the row is inserted by another variable in the open transaction; the source
    // variable is read with SetRange and FindFirst only; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode5_OtherVarFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        InsertDbSrc();
        Src.SetRange("No.", 'A');
        Src.FindFirst();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Text30, seeded to KEEP; the row is inserted by another variable in the open transaction; the source
    // variable is read with SetRange and FindFirst only; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbText30_OtherVarFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Text30";
    begin
        Initialize();
        InsertDbSrc();
        Src.SetRange("No.", 'A');
        Src.FindFirst();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryText30(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the row is inserted by another variable in the open transaction; the source variable is read with SetRange and FindFirst only; default arguments.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_OtherVarFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        InsertCustomer();
        Cust.SetRange("No.", 'TFXC1');
        Cust.FindFirst();
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXC1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // control: a LIVE Code[10] field (not removed) of table TFX Live Src into the live Code[20] field of the same number of table TFX Db Tgt Code20,
    // seeded to KEEP; the row is inserted by another variable in the open transaction; the source variable is read with SetRange and FindFirst only; default arguments.
    [Test]
    procedure TransferFields_LiveCode10IntoCode20_OtherVarFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Live Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        InsertLiveSrc();
        Src.SetRange("No.", 'A');
        Src.FindFirst();
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryLive(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'SRC');
        Observer.Verify();
    end;

    // a removed Code[10] field of table TFX Db Src into the live field of the same number of table TFX Db Tgt Code5, seeded to KEEP; the row is inserted by another variable and committed (Commit) before the read; the source
    // variable is read with Get only; default arguments.
    [Test]
    procedure TransferFields_RemovedCode10IntoDbCode5_OtherVarCommitGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Db Src";
        Tgt: Record "TFX Db Tgt Code5";
    begin
        Initialize();
        InsertDbSrc();
        Commit();
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryCode5(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Cleanup();
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'KEEP');
        Observer.Verify();
    end;

    // a removed Code[10] table extension field on Customer into the live Code[20] table extension field of the same number on Contact, seeded to
    // KEEPME; the row is inserted by another variable and committed (Commit) before the read; the source variable is read with Get only; default arguments.
    [Test]
    procedure TransferFields_RemovedExtensionCodeIntoContact_OtherVarCommitGet()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        Cont: Record Contact;
    begin
        Initialize();
        InsertCustomer();
        Commit();
        Cust.Get('TFXC1');
        Cont."No." := 'TFXK1';
        Cont."TFX Db Ticket" := 'KEEPME';
        Report(Observer, TryContact(Cust, Cont));
        Observer.Observe('no', Cont."No.");
        Observer.Observe('name', Cont.Name);
        Observer.Observe('ticket', Cont."TFX Db Ticket");
        Cleanup();
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'TFXC1');
        Observer.Expect('name', 'Probe');
        Observer.Expect('ticket', 'KEEPME');
        Observer.Verify();
    end;

    // control: a LIVE Code[10] field (not removed) of table TFX Live Src into the live Code[20] field of the same number of table TFX Db Tgt Code20,
    // seeded to KEEP; the row is inserted by another variable and committed (Commit) before the read; the source variable is read with Get only; default arguments.
    [Test]
    procedure TransferFields_LiveCode10IntoCode20_OtherVarCommitGet()
    var
        Observer: Codeunit "Probe Observer";
        Src: Record "TFX Live Src";
        Tgt: Record "TFX Db Tgt Code20";
    begin
        Initialize();
        InsertLiveSrc();
        Commit();
        Src.Get('A');
        Tgt."No." := 'T';
        Tgt.Keep := 3;
        Tgt.Live := 'KEEP';
        Report(Observer, TryLive(Src, Tgt));
        Observer.Observe('no', Tgt."No.");
        Observer.Observe('keep', Format(Tgt.Keep));
        Observer.Observe('live', Tgt.Live);
        Cleanup();
        Observer.Expect('result', 'no error');
        Observer.Expect('no', 'A');
        Observer.Expect('keep', '5');
        Observer.Expect('live', 'SRC');
        Observer.Verify();
    end;
}
