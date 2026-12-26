// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-movedto-property
// Scope: in-scope
// Fixtures used: tables 56933 to 56939 in cross-app fixtures A, B, N and V; "LT MVR List Reader" (codeunit 56908)
// Probe: al-runner corpus bump probe. The object and field lists show the live table only: a Moved stub adds no row, a Moved table without a live
//   table has none, and a Moved field is no field. The test app and fixture V (which sees only the stubs' apps) read the same.
// local object: the Moved state of a table's declarations is under test.
// BC versions: 27, 28, 29 (values measured on BC 28.5)

codeunit 56906 "LT MVR List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Pair_AllObj()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|LT MVR XA Row|XApp A][Table|LT MVR XA Row|XApp A]', Reader.Rows('AllObj', 56933), 'read from the test app');
        Assert.AreEqual('[TableData|LT MVR XA Row|XApp A][Table|LT MVR XA Row|XApp A]', FromV('AllObj', 56933), 'read from fixture V');
    end;

    [Test]
    procedure Pair_WithCaption()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|LT MVR XA Row|Live caption|Normal|XApp A|XApp A][Table|LT MVR XA Row|Live caption|Normal|XApp A|XApp A]', Reader.Rows('WithCaption', 56933), 'read from the test app');
        Assert.AreEqual('[TableData|LT MVR XA Row|Live caption|Normal|XApp A|XApp A][Table|LT MVR XA Row|Live caption|Normal|XApp A|XApp A]', FromV('WithCaption', 56933), 'read from fixture V');
    end;

    [Test]
    procedure Pair_TableMeta()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[LT MVR XA Row|Live caption|No|XApp A]', Reader.Rows('TableMeta', 56933), 'read from the test app');
        Assert.AreEqual('[LT MVR XA Row|Live caption|No|XApp A]', FromV('TableMeta', 56933), 'read from fixture V');
    end;

    [Test]
    procedure Pair_Field()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[1|Id|Integer|Id|No|XApp A][2|Name|Text30|Name|No|XApp A]', Reader.Rows('Field', 56933), 'read from the test app');
        Assert.AreEqual('[1|Id|Integer|Id|No|XApp A][2|Name|Text30|Name|No|XApp A]', FromV('Field', 56933), 'read from fixture V');
    end;

    [Test]
    procedure Pair_Key()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[1|Id|No][2|$systemId|No]', Reader.Rows('Key', 56933), 'read from the test app');
        Assert.AreEqual('[1|Id|No][2|$systemId|No]', FromV('Key', 56933), 'read from fixture V');
        #if BC28PLUS
        Assert.AreEqual('[1|XApp A][2|XApp A]', Reader.Rows('KeyApp', 56933), 'read from the test app');
        Assert.AreEqual('[1|XApp A][2|XApp A]', FromV('KeyApp', 56933), 'read from fixture V');
        #endif
    end;

    [Test]
    procedure Pair_Relations()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[2000000002|2000000120|1][2000000004|2000000120|1]', Reader.Rows('Relations', 56933), 'read from the test app');
        Assert.AreEqual('[2000000002|2000000120|1][2000000004|2000000120|1]', FromV('Relations', 56933), 'read from fixture V');
    end;

    [Test]
    procedure NamespacePair_AllObj()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|LT MVR XA Ns Row|XApp A][Table|LT MVR XA Ns Row|XApp A]', Reader.Rows('AllObj', 56934), 'read from the test app');
        Assert.AreEqual('[TableData|LT MVR XA Ns Row|XApp A][Table|LT MVR XA Ns Row|XApp A]', FromV('AllObj', 56934), 'read from fixture V');
    end;

    [Test]
    procedure NamespacePair_WithCaption()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|LT MVR XA Ns Row|Live caption|Normal|XApp A|XApp A][Table|LT MVR XA Ns Row|Live caption|Normal|XApp A|XApp A]', Reader.Rows('WithCaption', 56934), 'read from the test app');
        Assert.AreEqual('[TableData|LT MVR XA Ns Row|Live caption|Normal|XApp A|XApp A][Table|LT MVR XA Ns Row|Live caption|Normal|XApp A|XApp A]', FromV('WithCaption', 56934), 'read from fixture V');
    end;

    [Test]
    procedure NamespacePair_TableMeta()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[LT MVR XA Ns Row|Live caption|No|XApp A]', Reader.Rows('TableMeta', 56934), 'read from the test app');
        Assert.AreEqual('[LT MVR XA Ns Row|Live caption|No|XApp A]', FromV('TableMeta', 56934), 'read from fixture V');
    end;

    [Test]
    procedure NamespacePair_Field()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[1|Id|Integer|live id|No|XApp A][2|Name|Text30|live name|No|XApp A][3|Stamp|Text50|live stamp|No|XApp A][4|Num|Integer|Num|No|XApp A][5|Checked|Integer|Checked|No|XApp A]', Reader.Rows('Field', 56934), 'read from the test app');
        Assert.AreEqual('[1|Id|Integer|live id|No|XApp A][2|Name|Text30|live name|No|XApp A][3|Stamp|Text50|live stamp|No|XApp A][4|Num|Integer|Num|No|XApp A][5|Checked|Integer|Checked|No|XApp A]', FromV('Field', 56934), 'read from fixture V');
    end;

    [Test]
    procedure NamespacePair_Key()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[1|Id|No][2|$systemId|No]', Reader.Rows('Key', 56934), 'read from the test app');
        Assert.AreEqual('[1|Id|No][2|$systemId|No]', FromV('Key', 56934), 'read from fixture V');
        #if BC28PLUS
        Assert.AreEqual('[1|XApp A][2|XApp A]', Reader.Rows('KeyApp', 56934), 'read from the test app');
        Assert.AreEqual('[1|XApp A][2|XApp A]', FromV('KeyApp', 56934), 'read from fixture V');
        #endif
    end;

    [Test]
    procedure NamespacePair_Relations()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[2000000002|2000000120|1][2000000004|2000000120|1]', Reader.Rows('Relations', 56934), 'read from the test app');
        Assert.AreEqual('[2000000002|2000000120|1][2000000004|2000000120|1]', FromV('Relations', 56934), 'read from fixture V');
    end;

    [Test]
    procedure ShapePair_AllObj()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|LT MVR XA Shape Row|XApp A][Table|LT MVR XA Shape Row|XApp A]', Reader.Rows('AllObj', 56935), 'read from the test app');
        Assert.AreEqual('[TableData|LT MVR XA Shape Row|XApp A][Table|LT MVR XA Shape Row|XApp A]', FromV('AllObj', 56935), 'read from fixture V');
    end;

    [Test]
    procedure ShapePair_WithCaption()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|LT MVR XA Shape Row|Live caption|Normal|XApp A|XApp A][Table|LT MVR XA Shape Row|Live caption|Normal|XApp A|XApp A]', Reader.Rows('WithCaption', 56935), 'read from the test app');
        Assert.AreEqual('[TableData|LT MVR XA Shape Row|Live caption|Normal|XApp A|XApp A][Table|LT MVR XA Shape Row|Live caption|Normal|XApp A|XApp A]', FromV('WithCaption', 56935), 'read from fixture V');
    end;

    [Test]
    procedure ShapePair_TableMeta()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[LT MVR XA Shape Row|Live caption|No|XApp A]', Reader.Rows('TableMeta', 56935), 'read from the test app');
        Assert.AreEqual('[LT MVR XA Shape Row|Live caption|No|XApp A]', FromV('TableMeta', 56935), 'read from fixture V');
    end;

    [Test]
    procedure ShapePair_Field()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[1|Id|Integer|live id|No|XApp A][2|Name|Text30|live name|No|XApp A][3|Stamp|Text50|live stamp|No|XApp A][4|Num|Integer|Num|No|XApp A][5|Checked|Integer|Checked|No|XApp A]', Reader.Rows('Field', 56935), 'read from the test app');
        Assert.AreEqual('[1|Id|Integer|live id|No|XApp A][2|Name|Text30|live name|No|XApp A][3|Stamp|Text50|live stamp|No|XApp A][4|Num|Integer|Num|No|XApp A][5|Checked|Integer|Checked|No|XApp A]', FromV('Field', 56935), 'read from fixture V');
    end;

    [Test]
    procedure ShapePair_Key()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[1|Id|No][2|$systemId|No]', Reader.Rows('Key', 56935), 'read from the test app');
        Assert.AreEqual('[1|Id|No][2|$systemId|No]', FromV('Key', 56935), 'read from fixture V');
        #if BC28PLUS
        Assert.AreEqual('[1|XApp A][2|XApp A]', Reader.Rows('KeyApp', 56935), 'read from the test app');
        Assert.AreEqual('[1|XApp A][2|XApp A]', FromV('KeyApp', 56935), 'read from fixture V');
        #endif
    end;

    [Test]
    procedure ShapePair_Relations()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[2000000002|2000000120|1][2000000004|2000000120|1]', Reader.Rows('Relations', 56935), 'read from the test app');
        Assert.AreEqual('[2000000002|2000000120|1][2000000004|2000000120|1]', FromV('Relations', 56935), 'read from fixture V');
    end;

    [Test]
    procedure MovedField_AllObj()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|LT MVR XV Holder|XApp V][Table|LT MVR XV Holder|XApp V]', Reader.Rows('AllObj', 56938), 'read from the test app');
        Assert.AreEqual('[TableData|LT MVR XV Holder|XApp V][Table|LT MVR XV Holder|XApp V]', FromV('AllObj', 56938), 'read from fixture V');
    end;

    [Test]
    procedure MovedField_WithCaption()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|LT MVR XV Holder|LT MVR XV Holder|Normal|XApp V|XApp V][Table|LT MVR XV Holder|LT MVR XV Holder|Normal|XApp V|XApp V]', Reader.Rows('WithCaption', 56938), 'read from the test app');
        Assert.AreEqual('[TableData|LT MVR XV Holder|LT MVR XV Holder|Normal|XApp V|XApp V][Table|LT MVR XV Holder|LT MVR XV Holder|Normal|XApp V|XApp V]', FromV('WithCaption', 56938), 'read from fixture V');
    end;

    [Test]
    procedure MovedField_TableMeta()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[LT MVR XV Holder|LT MVR XV Holder|No|XApp V]', Reader.Rows('TableMeta', 56938), 'read from the test app');
        Assert.AreEqual('[LT MVR XV Holder|LT MVR XV Holder|No|XApp V]', FromV('TableMeta', 56938), 'read from fixture V');
    end;

    [Test]
    procedure MovedField_Field()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[1|Id|Integer|Id|No|XApp V][3|Plain|Integer|Plain|No|XApp V]', Reader.Rows('Field', 56938), 'read from the test app');
        Assert.AreEqual('[1|Id|Integer|Id|No|XApp V][3|Plain|Integer|Plain|No|XApp V]', FromV('Field', 56938), 'read from fixture V');
    end;

    [Test]
    procedure MovedField_Key()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[1|Id|No][2|$systemId|No]', Reader.Rows('Key', 56938), 'read from the test app');
        Assert.AreEqual('[1|Id|No][2|$systemId|No]', FromV('Key', 56938), 'read from fixture V');
        #if BC28PLUS
        Assert.AreEqual('[1|XApp V][2|XApp V]', Reader.Rows('KeyApp', 56938), 'read from the test app');
        Assert.AreEqual('[1|XApp V][2|XApp V]', FromV('KeyApp', 56938), 'read from fixture V');
        #endif
    end;

    [Test]
    procedure MovedField_Relations()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[2000000002|2000000120|1][2000000004|2000000120|1]', Reader.Rows('Relations', 56938), 'read from the test app');
        Assert.AreEqual('[2000000002|2000000120|1][2000000004|2000000120|1]', FromV('Relations', 56938), 'read from fixture V');
    end;

    [Test]
    procedure MovedWithoutLive_AllObj()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('', Reader.Rows('AllObj', 56939), 'read from the test app');
        Assert.AreEqual('', FromV('AllObj', 56939), 'read from fixture V');
    end;

    [Test]
    procedure MovedWithoutLive_WithCaption()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('', Reader.Rows('WithCaption', 56939), 'read from the test app');
        Assert.AreEqual('', FromV('WithCaption', 56939), 'read from fixture V');
    end;

    [Test]
    procedure MovedWithoutLive_TableMeta()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('', Reader.Rows('TableMeta', 56939), 'read from the test app');
        Assert.AreEqual('', FromV('TableMeta', 56939), 'read from fixture V');
    end;

    [Test]
    procedure MovedWithoutLive_Field()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('', Reader.Rows('Field', 56939), 'read from the test app');
        Assert.AreEqual('', FromV('Field', 56939), 'read from fixture V');
    end;

    [Test]
    procedure MovedWithoutLive_Key()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('', Reader.Rows('Key', 56939), 'read from the test app');
        Assert.AreEqual('', FromV('Key', 56939), 'read from fixture V');
        #if BC28PLUS
        Assert.AreEqual('', Reader.Rows('KeyApp', 56939), 'read from the test app');
        Assert.AreEqual('', FromV('KeyApp', 56939), 'read from fixture V');
        #endif
    end;

    [Test]
    procedure MovedWithoutLive_Relations()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('', Reader.Rows('Relations', 56939), 'read from the test app');
        Assert.AreEqual('', FromV('Relations', 56939), 'read from fixture V');
    end;

    [Test]
    procedure Twin_AllObj()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|LT MVR Twin|XApp A][Table|LT MVR Twin|XApp A]', Reader.Rows('AllObj', 56936), 'read from the test app');
        Assert.AreEqual('[TableData|LT MVR Twin|XApp A][Table|LT MVR Twin|XApp A]', FromV('AllObj', 56936), 'read from fixture V');
    end;

    [Test]
    procedure Twin_WithCaption()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[TableData|LT MVR Twin|Live caption|Normal|XApp A|XApp A][Table|LT MVR Twin|Live caption|Normal|XApp A|XApp A]', Reader.Rows('WithCaption', 56936), 'read from the test app');
        Assert.AreEqual('[TableData|LT MVR Twin|Live caption|Normal|XApp A|XApp A][Table|LT MVR Twin|Live caption|Normal|XApp A|XApp A]', FromV('WithCaption', 56936), 'read from fixture V');
    end;

    [Test]
    procedure Twin_TableMeta()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[LT MVR Twin|Live caption|No|XApp A]', Reader.Rows('TableMeta', 56936), 'read from the test app');
        Assert.AreEqual('[LT MVR Twin|Live caption|No|XApp A]', FromV('TableMeta', 56936), 'read from fixture V');
    end;

    [Test]
    procedure Twin_Field()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[1|Id|Integer|live id|No|XApp A][2|Name|Text30|live name|No|XApp A][3|Stamp|Text50|live stamp|No|XApp A][4|Num|Integer|Num|No|XApp A][5|Checked|Integer|Checked|No|XApp A]', Reader.Rows('Field', 56936), 'read from the test app');
        Assert.AreEqual('[1|Id|Integer|live id|No|XApp A][2|Name|Text30|live name|No|XApp A][3|Stamp|Text50|live stamp|No|XApp A][4|Num|Integer|Num|No|XApp A][5|Checked|Integer|Checked|No|XApp A]', FromV('Field', 56936), 'read from fixture V');
    end;

    [Test]
    procedure Twin_Key()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[1|Id|No][2|$systemId|No]', Reader.Rows('Key', 56936), 'read from the test app');
        Assert.AreEqual('[1|Id|No][2|$systemId|No]', FromV('Key', 56936), 'read from fixture V');
        #if BC28PLUS
        Assert.AreEqual('[1|XApp A][2|XApp A]', Reader.Rows('KeyApp', 56936), 'read from the test app');
        Assert.AreEqual('[1|XApp A][2|XApp A]', FromV('KeyApp', 56936), 'read from fixture V');
        #endif
    end;

    [Test]
    procedure Twin_Relations()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('[2000000002|2000000120|1][2000000004|2000000120|1]', Reader.Rows('Relations', 56936), 'read from the test app');
        Assert.AreEqual('[2000000002|2000000120|1][2000000004|2000000120|1]', FromV('Relations', 56936), 'read from fixture V');
    end;

    [Test]
    procedure Pair_RecordRef()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('no=56933 name=LT MVR XA Row caption=Live caption fields=2 :1/Id/Id/Integer/4,2/Name/Name/Text/30, insert=Yes after=1 found=Yes row=900//', Reader.RefCells(56933), 'from the test app');
        Assert.AreEqual('no=56933 name=LT MVR XA Row caption=Live caption fields=2 :1/Id/Id/Integer/4,2/Name/Name/Text/30, insert=Yes after=1 found=Yes row=900//', FromV('Ref', 56933), 'from fixture V');
    end;

    [Test]
    procedure NamespacePair_RecordRef()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('no=56934 name=LT MVR XA Ns Row caption=Live caption fields=5 :1/Id/live id/Integer/4,2/Name/live name/Text/30,3/Stamp/live stamp/Text/50,4/Num/Num/Integer/4,5/Checked/Checked/Integer/4, insert=Yes after=1 found=Yes row=900//live insert,/7/0/', Reader.RefCells(56934), 'from the test app');
        Assert.AreEqual('no=56934 name=LT MVR XA Ns Row caption=Live caption fields=5 :1/Id/live id/Integer/4,2/Name/live name/Text/30,3/Stamp/live stamp/Text/50,4/Num/Num/Integer/4,5/Checked/Checked/Integer/4, insert=Yes after=1 found=Yes row=900//live insert,/7/0/', FromV('Ref', 56934), 'from fixture V');
    end;

    [Test]
    procedure ShapePair_RecordRef()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('no=56935 name=LT MVR XA Shape Row caption=Live caption fields=5 :1/Id/live id/Integer/4,2/Name/live name/Text/30,3/Stamp/live stamp/Text/50,4/Num/Num/Integer/4,5/Checked/Checked/Integer/4, insert=Yes after=1 found=Yes row=900///7/0/', Reader.RefCells(56935), 'from the test app');
        Assert.AreEqual('no=56935 name=LT MVR XA Shape Row caption=Live caption fields=5 :1/Id/live id/Integer/4,2/Name/live name/Text/30,3/Stamp/live stamp/Text/50,4/Num/Num/Integer/4,5/Checked/Checked/Integer/4, insert=Yes after=1 found=Yes row=900///7/0/', FromV('Ref', 56935), 'from fixture V');
    end;

    [Test]
    procedure MovedField_RecordRef()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('no=56938 name=LT MVR XV Holder caption=LT MVR XV Holder fields=2 :1/Id/Id/Integer/4,3/Plain/Plain/Integer/4, insert=Yes after=1 found=Yes row=900/0/', Reader.RefCells(56938), 'from the test app');
        Assert.AreEqual('no=56938 name=LT MVR XV Holder caption=LT MVR XV Holder fields=2 :1/Id/Id/Integer/4,3/Plain/Plain/Integer/4, insert=Yes after=1 found=Yes row=900/0/', FromV('Ref', 56938), 'from fixture V');
    end;

    [Test]
    procedure Twin_RecordRef()
    var
        Reader: Codeunit "LT MVR List Reader";
    begin
        Assert.AreEqual('no=56936 name=LT MVR Twin caption=Live caption fields=5 :1/Id/live id/Integer/4,2/Name/live name/Text/30,3/Stamp/live stamp/Text/50,4/Num/Num/Integer/4,5/Checked/Checked/Integer/4, insert=Yes after=1 found=Yes row=900//live insert,/7/0/', Reader.RefCells(56936), 'from the test app');
        Assert.AreEqual('no=56936 name=LT MVR Twin caption=Live caption fields=5 :1/Id/live id/Integer/4,2/Name/live name/Text/30,3/Stamp/live stamp/Text/50,4/Num/Num/Integer/4,5/Checked/Checked/Integer/4, insert=Yes after=1 found=Yes row=900//live insert,/7/0/', FromV('Ref', 56936), 'from fixture V');
    end;

    [Test]
    procedure MovedWithoutLive_RecordRefOpenFails()
    var
        Reader: Codeunit "LT MVR List Reader";
        Ref: RecordRef;
    begin
        asserterror Ref.Open(56939);
        Assert.ExpectedError('You tried to invoke the Table object with the ID 56939 from the object');
    end;

    [Test]
    procedure CountPerPackage_LiveApp()
    var
        Reader: Codeunit "LT MVR List Reader";
        TempExchange: Record "LT MVR XB Exchange" temporary;
    begin
        Assert.AreEqual('AllObj 8:56933,56934,56935,56936,56933,56934,56935,56936, WithCaption 8', Reader.Counts('cd6a4292-f27b-4af9-89bc-15a5956f5c71'), 'read from the test app');
        TempExchange.Cell := 'Counts';
        TempExchange.Result := 'cd6a4292-f27b-4af9-89bc-15a5956f5c71';
        Codeunit.Run(56902, TempExchange);
        Assert.AreEqual('AllObj 8:56933,56934,56935,56936,56933,56934,56935,56936, WithCaption 8', TempExchange.Result, 'read from fixture V');
    end;

    [Test]
    procedure CountPerPackage_StubApp()
    var
        Reader: Codeunit "LT MVR List Reader";
        TempExchange: Record "LT MVR XB Exchange" temporary;
    begin
        Assert.AreEqual('AllObj 2:56937,56937, WithCaption 2', Reader.Counts('c87ced6d-11a6-4ad2-87c7-ac10083d0a2f'), 'read from the test app');
        TempExchange.Cell := 'Counts';
        TempExchange.Result := 'c87ced6d-11a6-4ad2-87c7-ac10083d0a2f';
        Codeunit.Run(56902, TempExchange);
        Assert.AreEqual('AllObj 2:56937,56937, WithCaption 2', TempExchange.Result, 'read from fixture V');
    end;

    [Test]
    procedure CountPerPackage_TwinStubApp()
    var
        Reader: Codeunit "LT MVR List Reader";
        TempExchange: Record "LT MVR XB Exchange" temporary;
    begin
        Assert.AreEqual('AllObj 0: WithCaption 0', Reader.Counts('01a5e2c7-4f3b-4d1e-9b6a-2c8d7e1f0a53'), 'read from the test app');
        TempExchange.Cell := 'Counts';
        TempExchange.Result := '01a5e2c7-4f3b-4d1e-9b6a-2c8d7e1f0a53';
        Codeunit.Run(56902, TempExchange);
        Assert.AreEqual('AllObj 0: WithCaption 0', TempExchange.Result, 'read from fixture V');
    end;

    [Test]
    procedure CountPerPackage_HolderApp()
    var
        Reader: Codeunit "LT MVR List Reader";
        TempExchange: Record "LT MVR XB Exchange" temporary;
    begin
        Assert.AreEqual('AllObj 2:56938,56938, WithCaption 2', Reader.Counts('5b0e7c3d-91a4-4f6e-b2d8-3c7a1e9f4d26'), 'read from the test app');
        TempExchange.Cell := 'Counts';
        TempExchange.Result := '5b0e7c3d-91a4-4f6e-b2d8-3c7a1e9f4d26';
        Codeunit.Run(56902, TempExchange);
        Assert.AreEqual('AllObj 2:56938,56938, WithCaption 2', TempExchange.Result, 'read from fixture V');
    end;

    local procedure FromV(Cell: Text[30]; TableId: Integer): Text
    var
        TempExchange: Record "LT MVR XB Exchange" temporary;
    begin
        TempExchange.Id := TableId;
        TempExchange.Cell := Cell;
        Codeunit.Run(56902, TempExchange);
        exit(TempExchange.Result);
    end;
}
