table 62110 "LT SWNB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; PK; Code[10]) { }
        field(2; N; Integer) { }
    }
    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

// Writes the row W; run from a TransactionModel None test, where the write succeeds.
codeunit 62134 "LT SWNB Writer"
{
    trigger OnRun()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.Get('W');
        Row.N += 1;
        Row.Modify();
    end;
}

// One stale write of a committed row: B reads it, A changes and stores it, B writes.
// Write 1 = Modify, 2 = Delete, 3 = Rename. Each write has its own row.
codeunit 62111 "LT SWNB Cells"
{
    var
        Assert: Codeunit Assert;

    procedure Seed()
    var
        Row: Record "LT SWNB Row";
    begin
        Row.DeleteAll();
        Add('1');
        Add('2');
        Add('3');
        Add('R');
        Add('W');
    end;

    local procedure Add(Key1: Code[10])
    var
        Row: Record "LT SWNB Row";
    begin
        Row.PK := Key1;
        Row.N := 1;
        Row.Insert();
    end;

    procedure ExpectNoTransaction()
    begin
        Assert.ExpectedErrorCode('DB:BWTMissing');
        Assert.ExpectedError('A transaction must be started before changes can be made to the database.');
    end;

    procedure ExpectRaised(Write: Integer)
    begin
        asserterror Stale(Write);
        Assert.ExpectedErrorCode('DB:RecordChanged');
        Assert.ExpectedError('The changes to the LT SWNB Row record cannot be saved because some information on the page is not up-to-date. Close the page, reopen it, and try again.');
    end;

    // BC 28 and later accept the write, BC 27 raises.
    procedure ExpectAcceptedFrom28(Write: Integer)
#if BC28PLUS
    var
        Row: Record "LT SWNB Row";
#endif
    begin
#if BC28PLUS
        Stale(Write);
        case Write of
            1:
                begin
                    Row.Get('1');
                    Assert.AreEqual(11, Row.N, 'the stale Modify stores the value of B');
                end;
            2:
                Assert.IsFalse(Row.Get('2'), 'the stale Delete removes the row');
            3:
                Assert.IsTrue(Row.Get('3X'), 'the stale Rename moves the row');
        end;
#else
        ExpectRaised(Write);
#endif
    end;

    local procedure Stale(Write: Integer)
    var
        A: Record "LT SWNB Row";
        B: Record "LT SWNB Row";
    begin
        B.Get(Format(Write));
        A.Get(Format(Write));
        A.N += 1;
        A.Modify();
        B.N += 10;
        case Write of
            1:
                B.Modify();
            2:
                B.Delete();
            3:
                B.Rename(B.PK + 'X');
        end;
    end;
}
