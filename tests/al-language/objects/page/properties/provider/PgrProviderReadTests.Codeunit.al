// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: local "PGR" tables, pages and log (PgrTables.al, PgrParts.al, PgrHosts.al, PgrLog.Codeunit.al); shared Assert
// local object: the trigger declarations and SubPageLink of the part pages are what is under test
//
// WHAT runs on a linked part after its Provider showed no row (header H2) and shows a row again (header H1),
// when the test then moves, filters or asks First()? Every test starts: OpenView, H1, H2, H1.
// H1 and H3 each have one line with two detail rows. Reports are the short form of codeunit "PGR Log".
// Measured on BC 28.5.
codeunit 94057 "PGR Provider Read Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        H1: Record "PGR Header";
        H2: Record "PGR Header";
        H3: Record "PGR Header";
        Log: Codeunit "PGR Log";
        Assert: Codeunit Assert;

    [Test]
    procedure ProviderPart_Back_FirstRunsNothing()
    begin
        Run(1);
        Assert.AreEqual(Back() + ' FIRST: true info=one CLOSE:', Log.Result(), 'First');
    end;

    [Test]
    procedure ProviderPart_Back_FirstTwiceRunsNothing()
    begin
        Run(2);
        Assert.AreEqual(Back() + ' FIRST: true FIRST: true info=one CLOSE:', Log.Result(), 'FirstTwice');
    end;

    [Test]
    procedure ProviderPart_Back_NextPreviousFirst()
    begin
        Run(3);
        Assert.AreEqual(Back() + ' NEXT:' + Step(Tag(10), 'two') + ' true PREV:' + Step(Tag(10), 'one') + ' true FIRST: true info=one CLOSE:', Log.Result(), 'NextPrevious');
    end;

    [Test]
    procedure ProviderPart_Back_NextFirst()
    begin
        Run(4);
        Assert.AreEqual(Back() + ' NEXT:' + Step(Tag(10), 'two') + ' true FIRST:' + Step(Tag(10), 'one') + ' true info=one CLOSE:', Log.Result(), 'Next');
    end;

    [Test]
    procedure ProviderPart_Back_FilterFirst()
    var
        T: Text;
    begin
        Run(5);
        T := '@0/2{Info: <>zzz}[10,K1,G,]';
        Assert.AreEqual(
            Back() + ' FILTER: find' + T + ' row' + T + ' next' + T + ' row' + T + ' next' + T + ' row' + T + ' find' + T + ' row' + T + ' curr(one)' + T + ' FIRST: true info=one CLOSE:',
            Log.Result(), 'Filter');
    end;

    [Test]
    procedure ProviderPart_Back_KeyOfFirstRowFirst()
    begin
        Run(6);
        Assert.AreEqual(Back() + ' KEY: true FIRST: true info=one CLOSE:', Log.Result(), 'KeyFirstRow');
    end;

    [Test]
    procedure ProviderPart_Back_KeyOfLaterRowFirst()
    begin
        Run(7);
        Assert.AreEqual(Back() + ' KEY:' + Step(Tag(10), 'two') + ' true FIRST:' + Step(Tag(10), 'one') + ' true info=one CLOSE:', Log.Result(), 'KeyLaterRow');
    end;

    [Test]
    procedure ProviderPart_Back_PreviousFirst()
    begin
        Run(8);
        Assert.AreEqual(Back() + ' PREV: false FIRST: true info=one CLOSE:', Log.Result(), 'Previous');
    end;

    [Test]
    procedure ProviderPart_Back_LastFirst()
    begin
        Run(9);
        Assert.AreEqual(Back() + ' LAST:' + Step(Tag(10), 'two') + ' true FIRST:' + Step(Tag(10), 'one') + ' true info=one CLOSE:', Log.Result(), 'Last');
    end;

    [Test]
    procedure ProviderPart_Back_MoveToOtherLineFirst()
    begin
        Run(10);
        Assert.AreEqual(Back() + ' H3:' + OtherLine() + ' FIRST: true info=five CLOSE:', Log.Result(), 'Move1');
    end;

    [Test]
    procedure ProviderPart_Back_MoveThereAndBackFirst()
    var
        T: Text;
    begin
        Run(11);
        T := Tag(10);
        Assert.AreEqual(
            Back() + ' H3:' + OtherLine() + ' H1: hostcall(five)' + Tag(20) + ' find' + T + ' row' + T + ' next' + T + ' next' + T + ' row' + T + ' next' + T + ' row' + T + ' find' + T + ' row' + T + ' curr(two)' + T +
            ' FIRST:' + Step(T, 'one') + ' true info=one CLOSE:',
            Log.Result(), 'Move2');
    end;

    local procedure Tag(Line: Integer): Text
    begin
        exit('@0/2[' + Format(Line) + ',K1,G,]');
    end;

    // What "PGR Det Find" runs when it loads its two rows.
    local procedure Loads(T: Text; Info: Text): Text
    begin
        exit('find' + T + ' row' + T + ' next' + T + ' row' + T + ' next' + T + ' row' + T + ' next' + T + ' find' + T + ' row' + T + ' curr(' + Info + ')' + T);
    end;

    // What it runs when it goes to another loaded row.
    local procedure Step(T: Text; Info: Text): Text
    begin
        exit(' row' + T + ' find' + T + ' row' + T + ' curr(' + Info + ')' + T);
    end;

    local procedure Back(): Text
    var
        T: Text;
    begin
        T := Tag(10);
        exit('OPEN: open@0/5 hostcall()@0/5 ' + Loads(T, 'one') + ' hostcall(one)' + T +
            ' H2: hostcall(one)' + T + ' hostcall(one)' + T + ' curr()@0/5 BACK: hostcall()@0/5 ' + Loads(T, 'one') + ' info=one');
    end;

    local procedure OtherLine(): Text
    var
        T: Text;
    begin
        T := Tag(10);
        exit(' hostcall(one)' + T + ' hostcall(one)' + T + ' curr()@0/5 hostcall()@0/5 ' + Loads(Tag(20), 'five'));
    end;

    local procedure Run(S: Integer)
    var
        Host: TestPage "PGR Host Find";
    begin
        Initialize();
        Log.Step('OPEN:');
        Host.OpenView();
        Host.GoToRecord(H1);
        Log.Step('H2:');
        Host.GoToRecord(H2);
        Log.Step('BACK:');
        Host.GoToRecord(H1);
        Log.Step('info=' + Host.Det.Info.Value());
        case S of
            1:
                First(Host);
            2:
                begin
                    First(Host);
                    First(Host);
                end;
            3:
                begin
                    Log.Step('NEXT:');
                    Log.Step(Format(Host.Det.Next(), 0, 9));
                    Log.Step('PREV:');
                    Log.Step(Format(Host.Det.Previous(), 0, 9));
                    First(Host);
                end;
            4:
                begin
                    Log.Step('NEXT:');
                    Log.Step(Format(Host.Det.Next(), 0, 9));
                    First(Host);
                end;
            5:
                begin
                    Log.Step('FILTER:');
                    Host.Det.Filter.SetFilter(Info, '<>zzz');
                    First(Host);
                end;
            6:
                begin
                    Log.Step('KEY:');
                    Log.Step(Format(Host.Det.GoToKey(1), 0, 9));
                    First(Host);
                end;
            7:
                begin
                    Log.Step('KEY:');
                    Log.Step(Format(Host.Det.GoToKey(3), 0, 9));
                    First(Host);
                end;
            8:
                begin
                    Log.Step('PREV:');
                    Log.Step(Format(Host.Det.Previous(), 0, 9));
                    First(Host);
                end;
            9:
                begin
                    Log.Step('LAST:');
                    Log.Step(Format(Host.Det.Last(), 0, 9));
                    First(Host);
                end;
            10:
                begin
                    Log.Step('H3:');
                    Host.GoToRecord(H3);
                    First(Host);
                end;
            11:
                begin
                    Log.Step('H3:');
                    Host.GoToRecord(H3);
                    Log.Step('H1:');
                    Host.GoToRecord(H1);
                    First(Host);
                end;
        end;
        Log.Step('info=' + Host.Det.Info.Value());
        Log.Step('CLOSE:');
        Host.Close();
    end;

    local procedure First(var Host: TestPage "PGR Host Find")
    begin
        Log.Step('FIRST:');
        Log.Step(Format(Host.Det.First(), 0, 9));
    end;

    local procedure Initialize()
    var
        Line: Record "PGR Line";
        Det: Record "PGR Detail";
        G: Guid;
    begin
        H1.DeleteAll();
        Line.DeleteAll();
        Det.DeleteAll();
        Evaluate(G, '{11111111-2222-3333-4444-555555555555}');
        Clear(H1);
        H1."No." := 'H1';
        H1.Insert();
        Clear(H2);
        H2."No." := 'H2';
        H2.Insert();
        Clear(H3);
        H3."No." := 'H3';
        H3.Insert();
        Line."Header No." := 'H1';
        Line."Line No." := 10;
        Line."Code Key" := 'K1';
        Line."Guid Key" := G;
        Line.Insert();
        Line."Header No." := 'H3';
        Line."Line No." := 20;
        Line.Insert();
        Add(1, 10, G, 'one');
        Add(3, 10, G, 'two');
        Add(5, 20, G, 'five');
        Add(6, 20, G, 'six');
        Det."Entry No." := 2;
        Det.Info := 'blank';
        Det.Insert();
        Commit();
        Log.Reset();
        Log.ShortReports();
    end;

    local procedure Add(No: Integer; IntRef: Integer; GuidRef: Guid; Info: Text[30])
    var
        Det: Record "PGR Detail";
    begin
        Det."Entry No." := No;
        Det."Int Ref" := IntRef;
        Det."Code Ref" := 'K1';
        Det."Guid Ref" := GuidRef;
        Det.Info := Info;
        Det.Insert();
    end;
}
