// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-query-object
// Scope: in-scope
// Fixtures used: OuterFilterSkipLinkObjects.al, OuterFilterSkipLinkQueries.al, OuterFilterSkipLinkData.al
// Probe: values observed on a BC 28.5 service tier with a standalone app.
// Facts: a query link of a third data item below a child without a row, for Integer, Code, Text, Boolean, Option, Enum,
//   Date, DateTime, Time, Duration, Decimal, Guid, BigInteger and RecordId.
//   A link part that reads the parent compares the parent value, past the missing child.
//   A link part that reads the missing child compares the type default, and finds a row that holds it.
//   Text links ignore trailing blanks and keep the case of the letters apart.
//   A full outer join below the missing child links by the default too; a child ColumnFilter that the default passes
//   keeps that parent.
// Each result lists the rows as <parent>:<child Id>:<third Id>[:<fourth Id>]. 0 means no row, an empty parent no parent.
// S0 to S3 are the sets of third rows of "LT SK Data".
// Not measured: a skipped missing item that is the first data item; more than one skipped level; an InnerJoin third
//   data item; blank and other values of one type in the two parts of a link; DateTime below a right outer join.

codeunit 52080 "LT SK Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "LT SK Data";

    // S: link to the parent. M: one part to the parent, one to the child.
    local procedure ParentLinks(): Text
    begin
        exit('S0[S[A:0:1 A:0:2 B:0:0 Y:5:1 Y:5:2 Z:0:3 Z:0:4] M[A:0:1 B:0:0 Y:5:2 Z:0:3]]' +
            'S1[S[A:0:1 A:0:2 B:0:0 Y:5:1 Y:5:2 Z:0:0] M[A:0:1 B:0:0 Y:5:2 Z:0:0]]' +
            'S2[S[A:0:0 B:0:0 Y:5:0 Z:0:3 Z:0:4] M[A:0:0 B:0:0 Y:5:0 Z:0:3]]' +
            'S3[S[A:0:2 B:0:0 Y:5:2 Z:0:4] M[A:0:0 B:0:0 Y:5:2 Z:0:0]]');
    end;

    // C adds a link to the child only.
    local procedure ParentAndChildLinks(): Text
    begin
        exit('S0[S[A:0:1 A:0:2 B:0:0 Y:5:1 Y:5:2 Z:0:3 Z:0:4] M[A:0:1 B:0:0 Y:5:2 Z:0:3] C[A:0:3 A:0:4 B:0:3 B:0:4 Y:5:1 Y:5:2 Z:0:3 Z:0:4]]' +
            'S1[S[A:0:1 A:0:2 B:0:0 Y:5:1 Y:5:2 Z:0:0] M[A:0:1 B:0:0 Y:5:2 Z:0:0] C[A:0:0 B:0:0 Y:5:1 Y:5:2 Z:0:0]]' +
            'S2[S[A:0:0 B:0:0 Y:5:0 Z:0:3 Z:0:4] M[A:0:0 B:0:0 Y:5:0 Z:0:3] C[A:0:3 A:0:4 B:0:3 B:0:4 Y:5:0 Z:0:3 Z:0:4]]' +
            'S3[S[A:0:2 B:0:0 Y:5:2 Z:0:4] M[A:0:0 B:0:0 Y:5:2 Z:0:0] C[A:0:4 B:0:4 Y:5:2 Z:0:4]]');
    end;

    local procedure FullJoinRows(): Text
    begin
        exit('S0[F[:0:3:0 A:0:2:2 B:1:1:1] N[:0:3:0 A:0:2:2 B:1:1:1 C:2:1:1]]' +
            'S1[F[:0:3:0 A:0:0:0 B:1:1:1] N[:0:3:0 A:0:0:0 B:1:1:1 C:2:1:1]]' +
            'S2[F[A:0:2:2 B:1:0:0] N[A:0:2:2 B:1:0:0 C:2:0:0]]');
    end;

    [Test]
    procedure SkipLink_Integer()
    begin
        Assert.AreEqual(ParentLinks(), Data.Rows(1), 'Integer');
    end;

    [Test]
    procedure SkipLink_Code()
    begin
        Assert.AreEqual(ParentLinks(), Data.Rows(2), 'Code');
    end;

    // Parents S ('a '), U ('A') and W (' ') as well; third rows 5 to 8 hold 'a ', 'A', ' ' and a blank M.
    [Test]
    procedure SkipLink_Text_TrailingBlankAndCase()
    var
        Expected: Text;
    begin
        Expected := 'S0[S[A:0:1 A:0:2 A:0:5 A:0:8 B:0:0 S:0:1 S:0:2 S:0:5 S:0:8 U:0:6 W:0:3 W:0:4 W:0:7 Y:5:1 Y:5:2 Y:5:5 Y:5:8 Z:0:3 Z:0:4 Z:0:7] M[A:0:1 A:0:5 A:0:8 B:0:0 S:0:1 S:0:5 S:0:8 U:0:6 W:0:3 W:0:7 Y:5:2 Z:0:3 Z:0:7]]' +
            'S1[S[A:0:1 A:0:2 A:0:5 A:0:8 B:0:0 S:0:1 S:0:2 S:0:5 S:0:8 U:0:6 W:0:0 Y:5:1 Y:5:2 Y:5:5 Y:5:8 Z:0:0] M[A:0:1 A:0:5 A:0:8 B:0:0 S:0:1 S:0:5 S:0:8 U:0:6 W:0:0 Y:5:2 Z:0:0]]' +
            'S2[S[A:0:0 B:0:0 S:0:0 U:0:0 W:0:3 W:0:4 W:0:7 Y:5:0 Z:0:3 Z:0:4 Z:0:7] M[A:0:0 B:0:0 S:0:0 U:0:0 W:0:3 W:0:7 Y:5:0 Z:0:3 Z:0:7]]' +
            'S3[S[A:0:2 B:0:0 S:0:2 U:0:0 W:0:4 Y:5:2 Z:0:4] M[A:0:0 B:0:0 S:0:0 U:0:0 W:0:0 Y:5:2 Z:0:0]]';
        Assert.AreEqual(Expected, Data.Rows(3), 'Text');
    end;

    [Test]
    procedure SkipLink_Boolean()
    var
        Expected: Text;
    begin
        Expected := 'S0[S[A:0:1 A:0:2 B:0:3 B:0:4 Y:5:1 Y:5:2 Z:0:3 Z:0:4] M[A:0:1 B:0:3 Y:5:2 Z:0:3]]' +
            'S1[S[A:0:1 A:0:2 B:0:0 Y:5:1 Y:5:2 Z:0:0] M[A:0:1 B:0:0 Y:5:2 Z:0:0]]' +
            'S2[S[A:0:0 B:0:3 B:0:4 Y:5:0 Z:0:3 Z:0:4] M[A:0:0 B:0:3 Y:5:0 Z:0:3]]' +
            'S3[S[A:0:2 B:0:4 Y:5:2 Z:0:4] M[A:0:0 B:0:0 Y:5:2 Z:0:0]]';
        Assert.AreEqual(Expected, Data.Rows(4), 'Boolean');
    end;

    [Test]
    procedure SkipLink_Option()
    begin
        Assert.AreEqual(ParentLinks(), Data.Rows(5), 'Option');
    end;

    [Test]
    procedure SkipLink_Enum()
    begin
        Assert.AreEqual(ParentLinks(), Data.Rows(6), 'Enum');
    end;

    [Test]
    procedure SkipLink_Date()
    begin
        Assert.AreEqual(ParentLinks(), Data.Rows(7), 'Date');
    end;

    [Test]
    procedure SkipAndChildLink_DateTime()
    begin
        Assert.AreEqual(ParentAndChildLinks(), Data.Rows(8), 'DateTime');
    end;

    [Test]
    procedure SkipAndChildLink_Time()
    begin
        Assert.AreEqual(ParentAndChildLinks(), Data.Rows(9), 'Time');
    end;

    [Test]
    procedure SkipAndChildLink_Duration()
    begin
        Assert.AreEqual(ParentAndChildLinks(), Data.Rows(10), 'Duration');
    end;

    [Test]
    procedure SkipLink_Decimal()
    begin
        Assert.AreEqual(ParentLinks(), Data.Rows(11), 'Decimal');
    end;

    [Test]
    procedure SkipLink_Guid()
    begin
        Assert.AreEqual(ParentLinks(), Data.Rows(12), 'Guid');
    end;

    [Test]
    procedure SkipLink_BigInteger()
    begin
        Assert.AreEqual(ParentLinks(), Data.Rows(13), 'BigInteger');
    end;

    [Test]
    procedure SkipAndChildLink_RecordId()
    begin
        Assert.AreEqual(ParentAndChildLinks(), Data.Rows(14), 'RecordId');
    end;

    // F: child ColumnFilter = const(''), full outer third, left fourth. N: the same without the filter.
    [Test]
    procedure FullJoinBelowMissingChild_DateTime()
    begin
        Assert.AreEqual(FullJoinRows(), Data.FullRows(1), 'DateTime');
    end;

    [Test]
    procedure FullJoinBelowMissingChild_Code()
    begin
        Assert.AreEqual(FullJoinRows(), Data.FullRows(2), 'Code');
    end;

    [Test]
    procedure SaveAsCsv_SkipLink_DateTime()
    begin
        Assert.AreEqual('P,Cid,Tid/A,0,1/A,0,2/B,0,0/Y,5,1/Y,5,2/Z,0,3/Z,0,4/', Data.CsvSkipDateTime(), 'CSV');
    end;

    [Test]
    procedure SaveAsCsv_MixedLink_Text()
    begin
        Assert.AreEqual('P,Cid,Tid/A,0,1/A,0,5/A,0,8/B,0,0/S,0,1/S,0,5/S,0,8/U,0,6/W,0,3/W,0,7/Y,5,2/Z,0,3/Z,0,7/', Data.CsvMixedText(), 'CSV');
    end;

    [Test]
    procedure SaveAsCsv_FullJoin_DateTime()
    begin
        Assert.AreEqual('P,Cid,Tid,Fid/,0,3,0/A,0,2,2/B,1,1,1/', Data.CsvFullDateTime(), 'CSV');
    end;
}
