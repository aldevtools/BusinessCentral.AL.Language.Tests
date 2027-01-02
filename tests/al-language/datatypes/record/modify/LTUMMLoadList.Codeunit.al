// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setloadfields-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021); table 93280
// Facts: al-runner issue 12998. Measured on a BC 28.5 service tier with a standalone app; the other versions are checked by the corpus CI.
// BC versions: 27+
/// <summary>
/// A record variable B reads a committed row (N = 1, M = 1) and runs an unchanged Modify. The load list of B changes before or after it,
/// or B reads the field M. Then another variable adds 1 to N or to M, and B writes N + 10. The result is the stored row or the error.
/// </summary>
codeunit 93284 "LT UMM Load List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Full_SetAfter_NChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('fullsetafter', 1, 0), 'every field loaded, SetLoadFields(N) after the unchanged Modify');
    end;

    [Test]
    procedure Full_SetAfter_MChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('fullsetafter', 0, 1), 'every field loaded, SetLoadFields(N) after the unchanged Modify');
    end;

    [Test]
    procedure Full_SetBefore_NChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('fullsetbefore', 1, 0), 'every field loaded, SetLoadFields(N) before the unchanged Modify');
    end;

    [Test]
    procedure Full_SetBefore_MChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('fullsetbefore', 0, 1), 'every field loaded, SetLoadFields(N) before the unchanged Modify');
    end;

    [Test]
    procedure Partial_NChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('', 1, 0), 'M is not loaded');
    end;

    [Test]
    procedure Partial_BothListed_NChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('both', 1, 0), 'SetLoadFields(N, M)');
    end;

    [Test]
    procedure Partial_ReadBefore_NChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('readbefore', 1, 0), 'M is read before the unchanged Modify');
    end;

    [Test]
    procedure Partial_ReadBefore_MChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('readbefore', 0, 1), 'M is read before the unchanged Modify');
    end;

    [Test]
    procedure Partial_ReadAfter_NChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('readafter', 1, 0), 'M is read after the unchanged Modify');
    end;

    [Test]
    procedure Partial_ReadAfter_MChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('readafter', 0, 1), 'M is read after the unchanged Modify');
    end;

    [Test]
    procedure Partial_ReadLast_NChanged_Refused()
    begin
        Assert.IsTrue(
            Outcome('readlast', 1, 0).StartsWith('The field ''N'' on table ''LT UMM Row'' has changed in the database between initial and JIT load.'),
            'M is read after the other write');
    end;

    [Test]
    procedure Partial_AddBefore_NChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('addbefore', 1, 0), 'AddLoadFields(M) before the unchanged Modify');
    end;

    [Test]
    procedure Partial_AddBefore_MChanged()
    begin
        Assert.AreEqual('N=11 M=2', Outcome('addbefore', 0, 1), 'AddLoadFields(M) before the unchanged Modify');
    end;

    [Test]
    procedure Partial_AddAfter_NChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('addafter', 1, 0), 'AddLoadFields(M) after the unchanged Modify');
    end;

    [Test]
    procedure Partial_AddAfter_MChanged()
    begin
        Assert.AreEqual('N=11 M=2', Outcome('addafter', 0, 1), 'AddLoadFields(M) after the unchanged Modify');
    end;

    [Test]
    procedure Partial_SetAfter_NChanged()
    begin
        Assert.AreEqual('N=11 M=1', Outcome('setafter', 1, 0), 'SetLoadFields(N, M) after the unchanged Modify');
    end;

    [Test]
    procedure Partial_SetAfter_MChanged()
    begin
        Assert.AreEqual('N=11 M=2', Outcome('setafter', 0, 1), 'SetLoadFields(N, M) after the unchanged Modify');
    end;

    local procedure Outcome(How: Text; AddN: Integer; AddM: Integer): Text
    var
        B: Record "LT UMM Row";
        Other: Record "LT UMM Row";
        Stored: Record "LT UMM Row";
        ReadOfM: Integer;
    begin
        Stored.DeleteAll();
        Stored.PK := 'K';
        Stored.N := 1;
        Stored.M := 1;
        Stored.Insert();
        Commit();
        Clear(Stored);
        asserterror
        begin
            case How of
                'fullsetbefore', 'fullsetafter':
                    ;
                'both':
                    B.SetLoadFields(N, M);
                else
                    B.SetLoadFields(N);
            end;
            B.Get('K');
            case How of
                'fullsetbefore':
                    B.SetLoadFields(N);
                'readbefore':
                    ReadOfM := B.M;
                'addbefore':
                    B.AddLoadFields(M);
            end;
            B.Modify();
            case How of
                'fullsetafter':
                    B.SetLoadFields(N);
                'readafter':
                    ReadOfM := B.M;
                'addafter':
                    B.AddLoadFields(M);
                'setafter':
                    B.SetLoadFields(N, M);
            end;
            Other.Get('K');
            Other.N += AddN;
            Other.M += AddM;
            Other.Modify();
            if How = 'readlast' then
                ReadOfM := B.M;
            B.N += 10;
            B.Modify();
            Stored.Get('K');
            Error('N=%1 M=%2', Stored.N, Stored.M);
        end;
        if GetLastErrorCode() = 'DB:RecordChanged' then
            exit(GetLastErrorCode());
        exit(GetLastErrorText());
    end;
}
