// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-dotnet-interoperability
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; LT PS Cell (LtPsCell.al); the permission sets of LtPsR4Sets.al,
//   tests/al-language-xapp-a/LtPsR4Sets.al and the extensions of LtPsR4Extensions.al and tests/al-language/permissions/LtPsR4Extensions.al
// Probe: al-runner issue 10439, round 4. Depth chains longer than Indent 4 in both scopes, the System proper-prefix classes, the Tenant
//   equal-name scope pairs and the extension layouts. NavUserAccountHelper.GetPermissionSetRelations is described in LtPsCell.al.
// local object: the test codeunit holds the call shapes under test
// BC versions: 27.5+

codeunit 99259 "LT PS Probe R4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT PS Cell";

    local procedure Own(): Guid
    begin
        exit(Cell.OwnAppId());
    end;

    local procedure Null(): Guid
    var
        Id: Guid;
    begin
        exit(Id);
    end;

    local procedure Fixture(): Guid
    begin
        exit(Cell.FixtureAppId());
    end;

    local procedure TenantChain12()
    var
        Null: Guid;
    begin
        Cell.Rel('LTPS T1', 'LTPS T2', Null, 1, 0);
        Cell.Rel('LTPS T2', 'LTPS T3', Null, 1, 0);
        Cell.Rel('LTPS T3', 'LTPS T4', Null, 1, 0);
        Cell.Rel('LTPS T4', 'LTPS T5', Null, 1, 0);
        Cell.Rel('LTPS T5', 'LTPS T6', Null, 1, 0);
        Cell.Rel('LTPS T6', 'LTPS T7', Null, 1, 0);
        Cell.Rel('LTPS T7', 'LTPS T8', Null, 1, 0);
        Cell.Rel('LTPS T8', 'LTPS T9', Null, 1, 0);
        Cell.Rel('LTPS T9', 'LTPS T10', Null, 1, 0);
        Cell.Rel('LTPS T10', 'LTPS T11', Null, 1, 0);
        Cell.Rel('LTPS T11', 'LTPS T12', Null, 1, 0);
    end;

    [Test]
    procedure S_DEPTH_4()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system depth 4', Cell.Safe('LTPS D1', Own(), 0, 4, 20, false));
        Observer.Expect('system depth 4', 'n=5 | LTPS D1/OWN/0>LTPS D2/OWN/0 t0 i0 | LTPS D2/OWN/0>LTPS D3/OWN/0 t0 i1 | LTPS D3/OWN/0>LTPS D4/OWN/0 t0 i2 | LTPS D4/OWN/0>LTPS D5/OWN/0 t0 i3 | LTPS D5/OWN/0>LTPS D6/OWN/0 t0 i4');
        Observer.Verify();
    end;

    [Test]
    procedure S_DEPTH_5()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system depth 5', Cell.Safe('LTPS D1', Own(), 0, 5, 20, false));
        Observer.Expect('system depth 5', 'n=6 | LTPS D1/OWN/0>LTPS D2/OWN/0 t0 i0 | LTPS D2/OWN/0>LTPS D3/OWN/0 t0 i1 | LTPS D3/OWN/0>LTPS D4/OWN/0 t0 i2 | LTPS D4/OWN/0>LTPS D5/OWN/0 t0 i3 | LTPS D5/OWN/0>LTPS D6/OWN/0 t0 i4 | LTPS D6/OWN/0>LTPS D7/OWN/0 t0 i5');
        Observer.Verify();
    end;

    [Test]
    procedure S_DEPTH_6()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system depth 6', Cell.Safe('LTPS D1', Own(), 0, 6, 20, false));
        Observer.Expect('system depth 6', 'n=7 | LTPS D1/OWN/0>LTPS D2/OWN/0 t0 i0 | LTPS D2/OWN/0>LTPS D3/OWN/0 t0 i1 | LTPS D3/OWN/0>LTPS D4/OWN/0 t0 i2 | LTPS D4/OWN/0>LTPS D5/OWN/0 t0 i3 | LTPS D5/OWN/0>LTPS D6/OWN/0 t0 i4 | LTPS D6/OWN/0>LTPS D7/OWN/0 t0 i5 | LTPS D7/OWN/0>LTPS D8/OWN/0 t0 i6');
        Observer.Verify();
    end;

    [Test]
    procedure S_DEPTH_9()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system depth 9', Cell.Safe('LTPS D1', Own(), 0, 9, 20, false));
        Observer.Expect('system depth 9', 'n=10 | LTPS D1/OWN/0>LTPS D2/OWN/0 t0 i0 | LTPS D2/OWN/0>LTPS D3/OWN/0 t0 i1 | LTPS D3/OWN/0>LTPS D4/OWN/0 t0 i2 | LTPS D4/OWN/0>LTPS D5/OWN/0 t0 i3 | LTPS D5/OWN/0>LTPS D6/OWN/0 t0 i4 | LTPS D6/OWN/0>LTPS D7/OWN/0 t0 i5 | LTPS D7/OWN/0>LTPS D8/OWN/0 t0 i6 | LTPS D8/OWN/0>LTPS D9/OWN/0 t0 i7 | LTPS D9/OWN/0>LTPS D10/OWN/0 t0 i8 | LTPS D10/OWN/0>LTPS D11/OWN/0 t0 i9');
        Observer.Verify();
    end;

    [Test]
    procedure S_DEPTH_11()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system depth 11', Cell.Safe('LTPS D1', Own(), 0, 11, 20, false));
        Observer.Expect('system depth 11', 'n=11 | LTPS D1/OWN/0>LTPS D2/OWN/0 t0 i0 | LTPS D2/OWN/0>LTPS D3/OWN/0 t0 i1 | LTPS D3/OWN/0>LTPS D4/OWN/0 t0 i2 | LTPS D4/OWN/0>LTPS D5/OWN/0 t0 i3 | LTPS D5/OWN/0>LTPS D6/OWN/0 t0 i4 | LTPS D6/OWN/0>LTPS D7/OWN/0 t0 i5 | LTPS D7/OWN/0>LTPS D8/OWN/0 t0 i6 | LTPS D8/OWN/0>LTPS D9/OWN/0 t0 i7 | LTPS D9/OWN/0>LTPS D10/OWN/0 t0 i8 | LTPS D10/OWN/0>LTPS D11/OWN/0 t0 i9 | LTPS D11/OWN/0>LTPS D12/OWN/0 t0 i10');
        Observer.Verify();
    end;

    [Test]
    procedure S_DEPTH_12()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system depth 12', Cell.Safe('LTPS D1', Own(), 0, 12, 20, false));
        Observer.Expect('system depth 12', 'n=11 | LTPS D1/OWN/0>LTPS D2/OWN/0 t0 i0 | LTPS D2/OWN/0>LTPS D3/OWN/0 t0 i1 | LTPS D3/OWN/0>LTPS D4/OWN/0 t0 i2 | LTPS D4/OWN/0>LTPS D5/OWN/0 t0 i3 | LTPS D5/OWN/0>LTPS D6/OWN/0 t0 i4 | LTPS D6/OWN/0>LTPS D7/OWN/0 t0 i5 | LTPS D7/OWN/0>LTPS D8/OWN/0 t0 i6 | LTPS D8/OWN/0>LTPS D9/OWN/0 t0 i7 | LTPS D9/OWN/0>LTPS D10/OWN/0 t0 i8 | LTPS D10/OWN/0>LTPS D11/OWN/0 t0 i9 | LTPS D11/OWN/0>LTPS D12/OWN/0 t0 i10');
        Observer.Verify();
    end;

    [Test]
    procedure S_DEPTH_MAX()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system depth 2147483647', Cell.Safe('LTPS D1', Own(), 0, 2147483647, 20, false));
        Observer.Expect('system depth 2147483647', 'n=11 | LTPS D1/OWN/0>LTPS D2/OWN/0 t0 i0 | LTPS D2/OWN/0>LTPS D3/OWN/0 t0 i1 | LTPS D3/OWN/0>LTPS D4/OWN/0 t0 i2 | LTPS D4/OWN/0>LTPS D5/OWN/0 t0 i3 | LTPS D5/OWN/0>LTPS D6/OWN/0 t0 i4 | LTPS D6/OWN/0>LTPS D7/OWN/0 t0 i5 | LTPS D7/OWN/0>LTPS D8/OWN/0 t0 i6 | LTPS D8/OWN/0>LTPS D9/OWN/0 t0 i7 | LTPS D9/OWN/0>LTPS D10/OWN/0 t0 i8 | LTPS D10/OWN/0>LTPS D11/OWN/0 t0 i9 | LTPS D11/OWN/0>LTPS D12/OWN/0 t0 i10');
        Observer.Verify();
    end;

    [Test]
    procedure T_DEPTH_4()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        TenantChain12();
        Observer.Observe('tenant depth 4', Cell.Safe('LTPS T1', Null, 1, 4, 20, false));
        Observer.Expect('tenant depth 4', 'n=5 | LTPS T1/NULL/1>LTPS T2/NULL/1 t0 i0 | LTPS T2/NULL/1>LTPS T3/NULL/1 t0 i1 | LTPS T3/NULL/1>LTPS T4/NULL/1 t0 i2 | LTPS T4/NULL/1>LTPS T5/NULL/1 t0 i3 | LTPS T5/NULL/1>LTPS T6/NULL/1 t0 i4');
        Observer.Verify();
    end;

    [Test]
    procedure T_DEPTH_5()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        TenantChain12();
        Observer.Observe('tenant depth 5', Cell.Safe('LTPS T1', Null, 1, 5, 20, false));
        Observer.Expect('tenant depth 5', 'n=6 | LTPS T1/NULL/1>LTPS T2/NULL/1 t0 i0 | LTPS T2/NULL/1>LTPS T3/NULL/1 t0 i1 | LTPS T3/NULL/1>LTPS T4/NULL/1 t0 i2 | LTPS T4/NULL/1>LTPS T5/NULL/1 t0 i3 | LTPS T5/NULL/1>LTPS T6/NULL/1 t0 i4 | LTPS T6/NULL/1>LTPS T7/NULL/1 t0 i5');
        Observer.Verify();
    end;

    [Test]
    procedure T_DEPTH_6()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        TenantChain12();
        Observer.Observe('tenant depth 6', Cell.Safe('LTPS T1', Null, 1, 6, 20, false));
        Observer.Expect('tenant depth 6', 'n=7 | LTPS T1/NULL/1>LTPS T2/NULL/1 t0 i0 | LTPS T2/NULL/1>LTPS T3/NULL/1 t0 i1 | LTPS T3/NULL/1>LTPS T4/NULL/1 t0 i2 | LTPS T4/NULL/1>LTPS T5/NULL/1 t0 i3 | LTPS T5/NULL/1>LTPS T6/NULL/1 t0 i4 | LTPS T6/NULL/1>LTPS T7/NULL/1 t0 i5 | LTPS T7/NULL/1>LTPS T8/NULL/1 t0 i6');
        Observer.Verify();
    end;

    [Test]
    procedure T_DEPTH_9()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        TenantChain12();
        Observer.Observe('tenant depth 9', Cell.Safe('LTPS T1', Null, 1, 9, 20, false));
        Observer.Expect('tenant depth 9', 'n=10 | LTPS T1/NULL/1>LTPS T2/NULL/1 t0 i0 | LTPS T2/NULL/1>LTPS T3/NULL/1 t0 i1 | LTPS T3/NULL/1>LTPS T4/NULL/1 t0 i2 | LTPS T4/NULL/1>LTPS T5/NULL/1 t0 i3 | LTPS T5/NULL/1>LTPS T6/NULL/1 t0 i4 | LTPS T6/NULL/1>LTPS T7/NULL/1 t0 i5 | LTPS T7/NULL/1>LTPS T8/NULL/1 t0 i6 | LTPS T8/NULL/1>LTPS T9/NULL/1 t0 i7 | LTPS T9/NULL/1>LTPS T10/NULL/1 t0 i8 | LTPS T10/NULL/1>LTPS T11/NULL/1 t0 i9');
        Observer.Verify();
    end;

    [Test]
    procedure T_DEPTH_11()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        TenantChain12();
        Observer.Observe('tenant depth 11', Cell.Safe('LTPS T1', Null, 1, 11, 20, false));
        Observer.Expect('tenant depth 11', 'n=11 | LTPS T1/NULL/1>LTPS T2/NULL/1 t0 i0 | LTPS T2/NULL/1>LTPS T3/NULL/1 t0 i1 | LTPS T3/NULL/1>LTPS T4/NULL/1 t0 i2 | LTPS T4/NULL/1>LTPS T5/NULL/1 t0 i3 | LTPS T5/NULL/1>LTPS T6/NULL/1 t0 i4 | LTPS T6/NULL/1>LTPS T7/NULL/1 t0 i5 | LTPS T7/NULL/1>LTPS T8/NULL/1 t0 i6 | LTPS T8/NULL/1>LTPS T9/NULL/1 t0 i7 | LTPS T9/NULL/1>LTPS T10/NULL/1 t0 i8 | LTPS T10/NULL/1>LTPS T11/NULL/1 t0 i9 | LTPS T11/NULL/1>LTPS T12/NULL/1 t0 i10');
        Observer.Verify();
    end;

    [Test]
    procedure T_DEPTH_12()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        TenantChain12();
        Observer.Observe('tenant depth 12', Cell.Safe('LTPS T1', Null, 1, 12, 20, false));
        Observer.Expect('tenant depth 12', 'n=11 | LTPS T1/NULL/1>LTPS T2/NULL/1 t0 i0 | LTPS T2/NULL/1>LTPS T3/NULL/1 t0 i1 | LTPS T3/NULL/1>LTPS T4/NULL/1 t0 i2 | LTPS T4/NULL/1>LTPS T5/NULL/1 t0 i3 | LTPS T5/NULL/1>LTPS T6/NULL/1 t0 i4 | LTPS T6/NULL/1>LTPS T7/NULL/1 t0 i5 | LTPS T7/NULL/1>LTPS T8/NULL/1 t0 i6 | LTPS T8/NULL/1>LTPS T9/NULL/1 t0 i7 | LTPS T9/NULL/1>LTPS T10/NULL/1 t0 i8 | LTPS T10/NULL/1>LTPS T11/NULL/1 t0 i9 | LTPS T11/NULL/1>LTPS T12/NULL/1 t0 i10');
        Observer.Verify();
    end;

    [Test]
    procedure T_DEPTH_MAX()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        TenantChain12();
        Observer.Observe('tenant depth 2147483647', Cell.Safe('LTPS T1', Null, 1, 2147483647, 20, false));
        Observer.Expect('tenant depth 2147483647', 'n=11 | LTPS T1/NULL/1>LTPS T2/NULL/1 t0 i0 | LTPS T2/NULL/1>LTPS T3/NULL/1 t0 i1 | LTPS T3/NULL/1>LTPS T4/NULL/1 t0 i2 | LTPS T4/NULL/1>LTPS T5/NULL/1 t0 i3 | LTPS T5/NULL/1>LTPS T6/NULL/1 t0 i4 | LTPS T6/NULL/1>LTPS T7/NULL/1 t0 i5 | LTPS T7/NULL/1>LTPS T8/NULL/1 t0 i6 | LTPS T8/NULL/1>LTPS T9/NULL/1 t0 i7 | LTPS T9/NULL/1>LTPS T10/NULL/1 t0 i8 | LTPS T10/NULL/1>LTPS T11/NULL/1 t0 i9 | LTPS T11/NULL/1>LTPS T12/NULL/1 t0 i10');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix letters', Cell.Safe('LTPS PFX', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix letters', 'n=4 | LTPS PFX/OWN/0>LTPS TA/OWN/0 t0 i0 | LTPS PFX/OWN/0>LTPS TB/OWN/0 t0 i0 | LTPS PFX/OWN/0>LTPS TBZ/OWN/0 t0 i0 | LTPS PFX/OWN/0>LTPS TBZQ/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX_SPACE()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix SPACE', Cell.Safe('LTPS PA1', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix SPACE', 'n=2 | LTPS PA1/OWN/0>LTPS QA/OWN/0 t0 i0 | LTPS PA1/OWN/0>LTPS QA 1/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX_UNDERSCORE()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix UNDERSCORE', Cell.Safe('LTPS PA2', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix UNDERSCORE', 'n=2 | LTPS PA2/OWN/0>LTPS QB/OWN/0 t0 i0 | LTPS PA2/OWN/0>LTPS QB_1/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX_HYPHEN()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix HYPHEN', Cell.Safe('LTPS PA3', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix HYPHEN', 'n=2 | LTPS PA3/OWN/0>LTPS QC/OWN/0 t0 i0 | LTPS PA3/OWN/0>LTPS QC-1/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX_DOT()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix DOT', Cell.Safe('LTPS PA4', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix DOT', 'n=2 | LTPS PA4/OWN/0>LTPS QD/OWN/0 t0 i0 | LTPS PA4/OWN/0>LTPS QD.1/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX_PAREN()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix PAREN', Cell.Safe('LTPS PA5', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix PAREN', 'n=2 | LTPS PA5/OWN/0>LTPS QE/OWN/0 t0 i0 | LTPS PA5/OWN/0>LTPS QE(1)/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX_DIGIT()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix DIGIT', Cell.Safe('LTPS PA6', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix DIGIT', 'n=2 | LTPS PA6/OWN/0>LTPS QF/OWN/0 t0 i0 | LTPS PA6/OWN/0>LTPS QF1/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX_PLUS()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix PLUS', Cell.Safe('LTPS PA7', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix PLUS', 'n=2 | LTPS PA7/OWN/0>LTPS QG/OWN/0 t0 i0 | LTPS PA7/OWN/0>LTPS QG+1/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX_BANG()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix BANG', Cell.Safe('LTPS PA8', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix BANG', 'n=2 | LTPS PA8/OWN/0>LTPS QH/OWN/0 t0 i0 | LTPS PA8/OWN/0>LTPS QH!1/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX_AT()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix AT', Cell.Safe('LTPS PA9', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix AT', 'n=2 | LTPS PA9/OWN/0>LTPS QJ/OWN/0 t0 i0 | LTPS PA9/OWN/0>LTPS QJ@1/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_SYS_PFX_LETTER()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Observer.Observe('system prefix LETTER', Cell.Safe('LTPS PB1', Own(), 0, 0, 10, false));
        Observer.Expect('system prefix LETTER', 'n=2 | LTPS PB1/OWN/0>LTPS QZ/OWN/0 t0 i0 | LTPS PB1/OWN/0>LTPS QZZ/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_TEN_PFX()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Cell.Rel('LTPS TPFX', 'LTPS TTB', Null, 1, 0);
        Cell.Rel('LTPS TPFX', 'LTPS TTBZ', Null, 1, 0);
        Observer.Observe('tenant prefix', Cell.Safe('LTPS TPFX', Null, 1, 0, 10, false));
        Observer.Expect('tenant prefix', 'n=2 | LTPS TPFX/NULL/1>LTPS TTB/NULL/1 t0 i0 | LTPS TPFX/NULL/1>LTPS TTBZ/NULL/1 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_TEN_EQ1()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Cell.Rel('LTPS TEQ1', 'LTPS EQ1', Null, 1, 0);
        Cell.Rel('LTPS TEQ1', 'LTPS EQ1', Own(), 0, 0);
        Observer.Observe('tenant equal names null tenant own system', Cell.Safe('LTPS TEQ1', Null, 1, 0, 10, false));
        Observer.Expect('tenant equal names null tenant own system', 'n=2 | LTPS TEQ1/NULL/1>LTPS EQ1/NULL/1 t0 i0 | LTPS TEQ1/NULL/1>LTPS EQ1/OWN/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_TEN_EQ_SYS_TEN()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        asserterror Cell.Rel('LTPS TEQ3', 'LTPS EQ3', Null, 0, 0);
        if GetLastErrorCode <> 'DB:Ok' then
            Error('Wrong error code %1 text %2', GetLastErrorCode, GetLastErrorText);
        if GetLastErrorText <> 'Das Feld "App-ID" darf für Berechtigungssätze des Bereichs "System" nicht leer sein.' then
            Error('Wrong error text %1', GetLastErrorText);
        Cell.Rel('LTPS TEQ3', 'LTPS EQ3', Own(), 1, 0);
        Observer.Observe('own tenant row only', Cell.Safe('LTPS TEQ3', Null, 1, 0, 10, false));
        Observer.Expect('own tenant row only', 'n=1 | LTPS TEQ3/NULL/1>LTPS EQ3/OWN/1 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_TEN_EQ_TEN_TEN()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Cell.Rel('LTPS TEQ4', 'LTPS EQ4', Null, 1, 0);
        Cell.Rel('LTPS TEQ4', 'LTPS EQ4', Own(), 1, 0);
        Observer.Observe('tenant equal names both tenant', Cell.Safe('LTPS TEQ4', Null, 1, 0, 10, false));
        Observer.Expect('tenant equal names both tenant', 'n=2 | LTPS TEQ4/NULL/1>LTPS EQ4/NULL/1 t0 i0 | LTPS TEQ4/NULL/1>LTPS EQ4/OWN/1 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_TEN_EQ_SYS_TEN_BASE()
    var
        Null: Guid;
    begin
        Cell.Initialize();
        asserterror Cell.Rel('LTPS TEQ5', 'LTPS EQ5', Null, 0, 0);
        if GetLastErrorCode <> 'DB:Ok' then
            Error('Wrong error code %1 text %2', GetLastErrorCode, GetLastErrorText);
        if GetLastErrorText <> 'Das Feld "App-ID" darf für Berechtigungssätze des Bereichs "System" nicht leer sein.' then
            Error('Wrong error text %1', GetLastErrorText);
    end;

    [Test]
    procedure O_TEN_EQ_TEN_TEN_BASE()
    var
        Observer: Codeunit "Probe Observer";
        Null: Guid;
    begin
        Cell.Initialize();
        Cell.Rel('LTPS TEQ6', 'LTPS EQ6', Null, 1, 0);
        Cell.Rel('LTPS TEQ6', 'LTPS EQ6', Cell.BaseAppId(), 1, 0);
        Observer.Observe('both tenant base', Cell.Safe('LTPS TEQ6', Null, 1, 0, 10, false));
        Observer.Expect('both tenant base', 'n=2 | LTPS TEQ6/NULL/1>LTPS EQ6/NULL/1 t0 i0 | LTPS TEQ6/NULL/1>LTPS EQ6/BASE/1 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure O_TEN_EQ2()
    var
        Result: Text;
        Null: Guid;
    begin
        Cell.Initialize();
        Cell.Rel('LTPS TEQ2', 'LTPS EQ2', Own(), 0, 0);
        Cell.Rel('LTPS TEQ2', 'LTPS EQ2', Own(), 1, 0);
        Result := Cell.Safe('LTPS TEQ2', Null, 1, 0, 10, false);
        if StrPos(Result, 'ERROR[DB:RecordExists]') <> 1 then
            Error('Expected DB:RecordExists but got %1', Result);
    end;

    [Test]
    procedure X_BASE0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_BASE0', Cell.Safe('LTPSR BASE0', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_BASE0', 'n=1 | LTPSR BASE0/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_BASE1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_BASE1', Cell.Safe('LTPSR BASE1', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_BASE1', 'n=2 | LTPSR BASE1/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSR BASE1/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_BASE2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_BASE2', Cell.Safe('LTPSR BASE2', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_BASE2', 'n=3 | LTPSR BASE2/FIXA/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSR BASE2/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSR BASE2/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_TWOONE()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_TWOONE', Cell.Safe('LTPSR TWOONE', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_TWOONE', 'n=3 | LTPSR TWOONE/FIXA/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSR TWOONE/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSR TWOONE/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_TWOOWN()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_TWOOWN', Cell.Safe('LTPSR TWOOWN', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_TWOOWN', 'n=3 | LTPSR TWOOWN/FIXA/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSR TWOOWN/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSR TWOOWN/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_MIX()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_MIX', Cell.Safe('LTPSR MIX', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_MIX', 'n=3 | LTPSR MIX/FIXA/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSR MIX/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSR MIX/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_THREE()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_THREE', Cell.Safe('LTPSR THREE', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_THREE', 'n=4 | LTPSR THREE/FIXA/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSR THREE/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSR THREE/FIXA/0>LTPSR ADD3/FIXA/0 t0 i0 | LTPSR THREE/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_MANY()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_MANY', Cell.Safe('LTPSR MANY', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_MANY', 'n=4 | LTPSR MANY/FIXA/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSR MANY/FIXA/0>LTPSX ADD2/FIXA/0 t0 i0 | LTPSR MANY/FIXA/0>LTPSR ADD3/FIXA/0 t0 i0 | LTPSR MANY/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_DUPB()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_DUPB', Cell.Safe('LTPSR DUPB', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_DUPB', 'n=1 | LTPSR DUPB/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_DUP2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_DUP2', Cell.Safe('LTPSR DUP2', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_DUP2', 'n=2 | LTPSR DUP2/FIXA/0>LTPSX ADD1/FIXA/0 t0 i0 | LTPSR DUP2/FIXA/0>LTPSX LEAF/FIXA/0 t0 i0');
        Observer.Verify();
    end;

    [Test]
    procedure X_DUPX()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Initialize();
        Observer.Observe('X_DUPX', Cell.Safe('LTPSR DUPX', Fixture(), 0, 2, 10, false));
        Observer.Expect('X_DUPX', 'n=1 | LTPSR DUPX/FIXA/0>LTPSX ADD1/FIXA/0 t1 i0');
        Observer.Verify();
    end;

}