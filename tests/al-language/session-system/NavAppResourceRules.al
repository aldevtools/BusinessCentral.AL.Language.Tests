// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/navapp/navapp-listresources-method
// Scope: in-scope
// Fixtures used: none; the resources in session/res added here: lrc (7 files), nbb and nbb.v1 (4 files), j (17 files, see below)
// local object: ids 79185 to 79189 are free in the whole tree (check-object-ids).
// Probe (al-runner PR 10804, follow-up of NavAppResourceFilterShapes.al): (1) which names NavApp.ListResources(Filter) returns for names
//   with a dot before the extension ("a.b.lrc"), a basename that differs in one letter ("dup.lrc", "dXup.lrc"), a folder name with a dot
//   ("nbb.v1"), a name with a blank ("a b.nbb"), upper case, a question mark, and stars before and inside a path; (2) whether that list is
//   the same in a test, in ordinary code called from a test, and in the install code of the app (OnInstallAppPerCompany stores the readings;
//   the tests read the stored text); (3) what NavApp.GetResourceAsJson(Name) and GetResourceAsJson(Name, TextEncoding::UTF8) do for a
//   resource that holds a whole number or array, or an object behind a byte order mark, with a blank or a /* */ comment before, inside
//   or after the value (j/j01.json to j/j17.json: 42, 42 LF, 42 with a blank, 42 /* c */, /* c */ 42, [1,/* c */2], [1,2] /* c */, BOM {"x":1},
//   BOM {"x":1} LF, BOM {"x":1} /* c */, BOM {"x":/* c */1}, {"x":1} /* c */, /* c */ {"x":1}, [1,2], [1,2] LF, BOM {"x":1} with two blanks,
//   BOM /* c */ {"x":1}). Group 7 keeps the order BC returns (not sorted); the other groups sort the names. Each cell lists the count and
//   the names, or 'E code text'.
//   Facts: the cells record what BC returned; the rule that gives these lists is not claimed here. A filter without a wildcard finds names
//   that end in it also in the middle of a basename (b.lrc finds lrc/a.b.lrc and lrc/m/n/xa.b.lrc) and not dXup.lrc for dup.lrc; '?' is not a
//   wildcard; case is significant. The readings are the same in a test, in ordinary code and in install code. A resource with a whole number
//   or array, or with a byte order mark and an object, raises InvalidJsonData 'The data does not represent a valid JSON token.' for both
//   calls, with or without a blank or a comment; an object without a byte order mark with a comment after the value reads as an object.
//   Measured with a standalone app on local BC 28.5 (Linux, W1, en-US session) on 2026-12-15; 27.5 and 29.0 by the PR run.
// BC versions: 27, 28, 29 by CI
codeunit 79186 "PB Resource Rules"
{
    procedure Sorted(Filter: Text): Text
    var
        Names: List of [Text];
        Sorted: List of [Text];
        Name: Text;
        I: Integer;
        R: Text;
    begin
        if not TryList(Filter, Names) then begin
            R := 'E ' + GetLastErrorCode() + ' ' + GetLastErrorText();
            ClearLastError();
            exit(R);
        end;
        foreach Name in Names do begin
            I := 1;
            while Before(Sorted, I, Name) do
                I += 1;
            if I > Sorted.Count() then
                Sorted.Add(Name)
            else
                Sorted.Insert(I, Name);
        end;
        R := Format(Names.Count());
        foreach Name in Sorted do
            R += ' ' + Name;
        exit(R);
    end;

    local procedure Before(L: List of [Text]; I: Integer; Name: Text): Boolean
    begin
        if I > L.Count() then
            exit(false);
        exit(L.Get(I) < Name);
    end;

    [TryFunction]
    local procedure TryList(Filter: Text; var Names: List of [Text])
    begin
        Names := NavApp.ListResources(Filter);
    end;

    local procedure Raw(Filter: Text): Text
    var
        Names: List of [Text];
        Name: Text;
        R: Text;
    begin
        if not TryList(Filter, Names) then begin
            R := 'E ' + GetLastErrorCode() + ' ' + GetLastErrorText();
            ClearLastError();
            exit(R);
        end;
        foreach Name in Names do
            R += Name + ',';
        exit(R);
    end;

    [TryFunction]
    local procedure TryRead(Name: Text; Utf8: Boolean; var J: JsonObject)
    begin
        if Utf8 then
            J := NavApp.GetResourceAsJson(Name, TextEncoding::UTF8)
        else
            J := NavApp.GetResourceAsJson(Name);
    end;

    local procedure ReadJson(Name: Text): Text
    var
        J: JsonObject;
        R: Text;
        K: Integer;
    begin
        for K := 0 to 1 do begin
            Clear(J);
            if TryRead(Name, K = 1, J) then
                R += 'ok(keys=' + Format(J.Keys.Count()) + ')'
            else
                R += 'E ' + GetLastErrorCode() + ' ' + GetLastErrorText();
            ClearLastError();
            R += ' / ';
        end;
        exit(Name + ' => ' + R);
    end;

    // The readings of group G, one text per filter: 'filter => count name name'. Groups 1 to 6 sort the names, group 7 keeps BC's order.
    procedure Readings(G: Integer): Text
    var
        R: Text;
    begin
        case G of
            1:
                R := 'dup.lrc => ' + Sorted('dup.lrc') + ' | ' + 'dXup.lrc => ' + Sorted('dXup.lrc') + ' | ' + 'a.b.lrc => ' + Sorted('a.b.lrc') + ' | ' + 'b.lrc => ' + Sorted('b.lrc') + ' | ' + 'm/dup.lrc => ' + Sorted('m/dup.lrc') + ' | ' + 'm/dXup.lrc => ' + Sorted('m/dXup.lrc') + ' | ' + 'm/a.b.lrc => ' + Sorted('m/a.b.lrc') + ' | ' + 'n/dup.lrc => ' + Sorted('n/dup.lrc') + ' | ' + 'xa.b.lrc => ' + Sorted('xa.b.lrc') + ' | ' + 'lrc/a.b.lrc => ' + Sorted('lrc/a.b.lrc');
            2:
                R := '*m/dup.lrc => ' + Sorted('*m/dup.lrc') + ' | ' + '*m/dXup.lrc => ' + Sorted('*m/dXup.lrc') + ' | ' + '*m/a.b.lrc => ' + Sorted('*m/a.b.lrc') + ' | ' + '*n/dup.lrc => ' + Sorted('*n/dup.lrc') + ' | ' + '*dup.lrc => ' + Sorted('*dup.lrc') + ' | ' + '*dXup.lrc => ' + Sorted('*dXup.lrc') + ' | ' + '*a.b.lrc => ' + Sorted('*a.b.lrc') + ' | ' + '*b.lrc => ' + Sorted('*b.lrc') + ' | ' + '*.b.lrc => ' + Sorted('*.b.lrc');
            3:
                R := '*up.lrc => ' + Sorted('*up.lrc') + ' | ' + '*Xup.lrc => ' + Sorted('*Xup.lrc') + ' | ' + '*m/b.lrc => ' + Sorted('*m/b.lrc') + ' | ' + '*lrc/dup.lrc => ' + Sorted('*lrc/dup.lrc') + ' | ' + '*/dup.lrc => ' + Sorted('*/dup.lrc') + ' | ' + '*/m/dup.lrc => ' + Sorted('*/m/dup.lrc') + ' | ' + '*/a.b.lrc => ' + Sorted('*/a.b.lrc') + ' | ' + '*m/n/dup.lrc => ' + Sorted('*m/n/dup.lrc') + ' | ' + 'lrc/*/dup.lrc => ' + Sorted('lrc/*/dup.lrc') + ' | ' + '*m/xa.b.lrc => ' + Sorted('*m/xa.b.lrc');
            4:
                R := 'q.nbb => ' + Sorted('q.nbb') + ' | ' + 'z.nbb => ' + Sorted('z.nbb') + ' | ' + '*q.nbb => ' + Sorted('*q.nbb') + ' | ' + '*.nbb => ' + Sorted('*.nbb') + ' | ' + 'a b.nbb => ' + Sorted('a b.nbb') + ' | ' + 'sub/a b.nbb => ' + Sorted('sub/a b.nbb') + ' | ' + '*a b.nbb => ' + Sorted('*a b.nbb') + ' | ' + 'nbb.v1/* => ' + Sorted('nbb.v1/*') + ' | ' + 'nbb.v1/q.nbb => ' + Sorted('nbb.v1/q.nbb') + ' | ' + 'nbb/?.nbb => ' + Sorted('nbb/?.nbb');
            5:
                R := 'nrs/?.yaml => ' + Sorted('nrs/?.yaml') + ' | ' + 'NRS/* => ' + Sorted('NRS/*') + ' | ' + '*.YAML => ' + Sorted('*.YAML') + ' | ' + '*.yaml => ' + Sorted('*.yaml') + ' | ' + 'a.yaml => ' + Sorted('a.yaml') + ' | ' + 'A.yaml => ' + Sorted('A.yaml') + ' | ' + 'nrs/A.yaml => ' + Sorted('nrs/A.yaml') + ' | ' + '?.yaml => ' + Sorted('?.yaml') + ' | ' + 'd.y?ml => ' + Sorted('d.y?ml') + ' | ' + 'Q.nbb => ' + Sorted('Q.nbb');
            6:
                R := '*Q.nbb => ' + Sorted('*Q.nbb') + ' | ' + 'nbb.V1/* => ' + Sorted('nbb.V1/*') + ' | ' + '*nbb.v1/q.nbb => ' + Sorted('*nbb.v1/q.nbb') + ' | ' + '*v1/q.nbb => ' + Sorted('*v1/q.nbb') + ' | ' + 'nbb/sub/*.nbb => ' + Sorted('nbb/sub/*.nbb') + ' | ' + '*b.nbb => ' + Sorted('*b.nbb') + ' | ' + '*z.nbb => ' + Sorted('*z.nbb') + ' | ' + 'nbb/*.nbb => ' + Sorted('nbb/*.nbb') + ' | ' + 'nbb/z.nbb => ' + Sorted('nbb/z.nbb') + ' | ' + 'sub/q.nbb => ' + Sorted('sub/q.nbb');
            7:
                R := 'lrc/* => ' + Raw('lrc/*') + ' | ' + '*.yaml => ' + Raw('*.yaml') + ' | ' + 'nbb/* => ' + Raw('nbb/*') + ' | ' + '*.nbb => ' + Raw('*.nbb') + ' | ' + '*.lrc => ' + Raw('*.lrc');
            8:
                R := ReadJson('j/j01.json') + ' | ' + ReadJson('j/j02.json') + ' | ' + ReadJson('j/j03.json') + ' | ' + ReadJson('j/j04.json') + ' | ' + ReadJson('j/j05.json') + ' | ' + ReadJson('j/j06.json');
            9:
                R := ReadJson('j/j07.json') + ' | ' + ReadJson('j/j08.json') + ' | ' + ReadJson('j/j09.json') + ' | ' + ReadJson('j/j10.json') + ' | ' + ReadJson('j/j11.json') + ' | ' + ReadJson('j/j12.json');
            10:
                R := ReadJson('j/j13.json') + ' | ' + ReadJson('j/j14.json') + ' | ' + ReadJson('j/j15.json') + ' | ' + ReadJson('j/j16.json') + ' | ' + ReadJson('j/j17.json');
        end;
        exit(R);
    end;
}

table 79185 "PB Resource Store"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Val; Text[2048]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 79187 "PB Resource Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Store: Record "PB Resource Store";
        Rules: Codeunit "PB Resource Rules";
        G: Integer;
    begin
        for G := 1 to 7 do begin
            Store.Id := G;
            Store.Val := CopyStr(Rules.Readings(G), 1, 2048);
            if not Store.Insert() then;
        end;
    end;
}

codeunit 79188 "PB Resource Ordinary"
{
    procedure Readings(G: Integer): Text
    var
        Rules: Codeunit "PB Resource Rules";
    begin
        exit(Rules.Readings(G));
    end;
}

codeunit 79189 "PB Resource Rule Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Verify(G: Integer; Actual: Text; Expected: List of [Text])
    var
        Cells: List of [Text];
        I: Integer;
    begin
        Cells := Actual.Split(' | ');
        if Cells.Count() <> Expected.Count() then
            Error('G%1 count %2: %3', G, Cells.Count(), Actual);
        for I := 1 to Expected.Count() do
            if Cells.Get(I) <> Expected.Get(I) then
                Error('G%1 cell %2: %3', G, I, Cells.Get(I));
    end;

    [Test]
    procedure Group1_Test()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected1(Expected);
        Verify(1, Rules.Readings(1), Expected);
    end;

    [Test]
    procedure Group1_Ordinary()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected1(Expected);
        Verify(1, Ord.Readings(1), Expected);
    end;

    [Test]
    procedure Group1_Install()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected1(Expected);
        Verify(1, Stored(1), Expected);
    end;

    [Test]
    procedure Group2_Test()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected2(Expected);
        Verify(2, Rules.Readings(2), Expected);
    end;

    [Test]
    procedure Group2_Ordinary()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected2(Expected);
        Verify(2, Ord.Readings(2), Expected);
    end;

    [Test]
    procedure Group2_Install()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected2(Expected);
        Verify(2, Stored(2), Expected);
    end;

    [Test]
    procedure Group3_Test()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected3(Expected);
        Verify(3, Rules.Readings(3), Expected);
    end;

    [Test]
    procedure Group3_Ordinary()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected3(Expected);
        Verify(3, Ord.Readings(3), Expected);
    end;

    [Test]
    procedure Group3_Install()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected3(Expected);
        Verify(3, Stored(3), Expected);
    end;

    [Test]
    procedure Group4_Test()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected4(Expected);
        Verify(4, Rules.Readings(4), Expected);
    end;

    [Test]
    procedure Group4_Ordinary()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected4(Expected);
        Verify(4, Ord.Readings(4), Expected);
    end;

    [Test]
    procedure Group4_Install()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected4(Expected);
        Verify(4, Stored(4), Expected);
    end;

    [Test]
    procedure Group5_Test()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected5(Expected);
        Verify(5, Rules.Readings(5), Expected);
    end;

    [Test]
    procedure Group5_Ordinary()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected5(Expected);
        Verify(5, Ord.Readings(5), Expected);
    end;

    [Test]
    procedure Group5_Install()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected5(Expected);
        Verify(5, Stored(5), Expected);
    end;

    [Test]
    procedure Group6_Test()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected6(Expected);
        Verify(6, Rules.Readings(6), Expected);
    end;

    [Test]
    procedure Group6_Ordinary()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected6(Expected);
        Verify(6, Ord.Readings(6), Expected);
    end;

    [Test]
    procedure Group6_Install()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected6(Expected);
        Verify(6, Stored(6), Expected);
    end;

    [Test]
    procedure Group7_Test()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected7(Expected);
        Verify(7, Rules.Readings(7), Expected);
    end;

    [Test]
    procedure Group7_Ordinary()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected7(Expected);
        Verify(7, Ord.Readings(7), Expected);
    end;

    [Test]
    procedure Group7_Install()
    var
        Rules: Codeunit "PB Resource Rules";
        Ord: Codeunit "PB Resource Ordinary";
        Expected: List of [Text];
    begin
        Expected7(Expected);
        Verify(7, Stored(7), Expected);
    end;

    [Test]
    procedure Json1()
    var
        Rules: Codeunit "PB Resource Rules";
        Expected: List of [Text];
    begin
        Expected8(Expected);
        Verify(8, Rules.Readings(8), Expected);
    end;

    [Test]
    procedure Json2()
    var
        Rules: Codeunit "PB Resource Rules";
        Expected: List of [Text];
    begin
        Expected9(Expected);
        Verify(9, Rules.Readings(9), Expected);
    end;

    [Test]
    procedure Json3()
    var
        Rules: Codeunit "PB Resource Rules";
        Expected: List of [Text];
    begin
        Expected10(Expected);
        Verify(10, Rules.Readings(10), Expected);
    end;

    local procedure Stored(G: Integer): Text
    var
        Store: Record "PB Resource Store";
    begin
        Store.Get(G);
        exit(Store.Val);
    end;

    local procedure Expected1(var L: List of [Text])
    begin
        L.Add('dup.lrc => 3 lrc/dup.lrc lrc/m/dup.lrc lrc/m/n/dup.lrc');
        L.Add('dXup.lrc => 1 lrc/m/dXup.lrc');
        L.Add('a.b.lrc => 3 lrc/a.b.lrc lrc/m/a.b.lrc lrc/m/n/xa.b.lrc');
        L.Add('b.lrc => 3 lrc/a.b.lrc lrc/m/a.b.lrc lrc/m/n/xa.b.lrc');
        L.Add('m/dup.lrc => 1 lrc/m/dup.lrc');
        L.Add('m/dXup.lrc => 1 lrc/m/dXup.lrc');
        L.Add('m/a.b.lrc => 1 lrc/m/a.b.lrc');
        L.Add('n/dup.lrc => 1 lrc/m/n/dup.lrc');
        L.Add('xa.b.lrc => 1 lrc/m/n/xa.b.lrc');
        L.Add('lrc/a.b.lrc => 1 lrc/a.b.lrc');
    end;

    local procedure Expected2(var L: List of [Text])
    begin
        L.Add('*m/dup.lrc => 3 lrc/m/dup.lrc lrc/m/dXup.lrc lrc/m/n/dup.lrc');
        L.Add('*m/dXup.lrc => 1 lrc/m/dXup.lrc');
        L.Add('*m/a.b.lrc => 2 lrc/m/a.b.lrc lrc/m/n/xa.b.lrc');
        L.Add('*n/dup.lrc => 1 lrc/m/n/dup.lrc');
        L.Add('*dup.lrc => 4 lrc/dup.lrc lrc/m/dup.lrc lrc/m/dXup.lrc lrc/m/n/dup.lrc');
        L.Add('*dXup.lrc => 1 lrc/m/dXup.lrc');
        L.Add('*a.b.lrc => 3 lrc/a.b.lrc lrc/m/a.b.lrc lrc/m/n/xa.b.lrc');
        L.Add('*b.lrc => 3 lrc/a.b.lrc lrc/m/a.b.lrc lrc/m/n/xa.b.lrc');
        L.Add('*.b.lrc => 3 lrc/a.b.lrc lrc/m/a.b.lrc lrc/m/n/xa.b.lrc');
    end;

    local procedure Expected3(var L: List of [Text])
    begin
        L.Add('*up.lrc => 4 lrc/dup.lrc lrc/m/dup.lrc lrc/m/dXup.lrc lrc/m/n/dup.lrc');
        L.Add('*Xup.lrc => 1 lrc/m/dXup.lrc');
        L.Add('*m/b.lrc => 2 lrc/m/a.b.lrc lrc/m/n/xa.b.lrc');
        L.Add('*lrc/dup.lrc => 4 lrc/dup.lrc lrc/m/dup.lrc lrc/m/dXup.lrc lrc/m/n/dup.lrc');
        L.Add('*/dup.lrc => 4 lrc/dup.lrc lrc/m/dup.lrc lrc/m/dXup.lrc lrc/m/n/dup.lrc');
        L.Add('*/m/dup.lrc => 3 lrc/m/dup.lrc lrc/m/dXup.lrc lrc/m/n/dup.lrc');
        L.Add('*/a.b.lrc => 3 lrc/a.b.lrc lrc/m/a.b.lrc lrc/m/n/xa.b.lrc');
        L.Add('*m/n/dup.lrc => 1 lrc/m/n/dup.lrc');
        L.Add('lrc/*/dup.lrc => 3 lrc/m/dup.lrc lrc/m/dXup.lrc lrc/m/n/dup.lrc');
        L.Add('*m/xa.b.lrc => 1 lrc/m/n/xa.b.lrc');
    end;

    local procedure Expected4(var L: List of [Text])
    begin
        L.Add('q.nbb => 2 nbb.v1/q.nbb nbb/sub/q.nbb');
        L.Add('z.nbb => 1 nbb/z.nbb');
        L.Add('*q.nbb => 2 nbb.v1/q.nbb nbb/sub/q.nbb');
        L.Add('*.nbb => 4 nbb.v1/q.nbb nbb/sub/a b.nbb nbb/sub/q.nbb nbb/z.nbb');
        L.Add('a b.nbb => 1 nbb/sub/a b.nbb');
        L.Add('sub/a b.nbb => 1 nbb/sub/a b.nbb');
        L.Add('*a b.nbb => 1 nbb/sub/a b.nbb');
        L.Add('nbb.v1/* => 1 nbb.v1/q.nbb');
        L.Add('nbb.v1/q.nbb => 1 nbb.v1/q.nbb');
        L.Add('nbb/?.nbb => 0');
    end;

    local procedure Expected5(var L: List of [Text])
    begin
        L.Add('nrs/?.yaml => 0');
        L.Add('NRS/* => 0');
        L.Add('*.YAML => 1 nrs/Upper.YAML');
        L.Add('*.yaml => 4 nrs/a.yaml nrs/b.yaml nrs/sub/d.yaml nrs/sub/deep/f.yaml');
        L.Add('a.yaml => 1 nrs/a.yaml');
        L.Add('A.yaml => 0');
        L.Add('nrs/A.yaml => 0');
        L.Add('?.yaml => 0');
        L.Add('d.y?ml => 0');
        L.Add('Q.nbb => 0');
    end;

    local procedure Expected6(var L: List of [Text])
    begin
        L.Add('*Q.nbb => 0');
        L.Add('nbb.V1/* => 0');
        L.Add('*nbb.v1/q.nbb => 1 nbb.v1/q.nbb');
        L.Add('*v1/q.nbb => 1 nbb.v1/q.nbb');
        L.Add('nbb/sub/*.nbb => 2 nbb/sub/a b.nbb nbb/sub/q.nbb');
        L.Add('*b.nbb => 4 nbb.v1/q.nbb nbb/sub/a b.nbb nbb/sub/q.nbb nbb/z.nbb');
        L.Add('*z.nbb => 1 nbb/z.nbb');
        L.Add('nbb/*.nbb => 3 nbb/sub/a b.nbb nbb/sub/q.nbb nbb/z.nbb');
        L.Add('nbb/z.nbb => 1 nbb/z.nbb');
        L.Add('sub/q.nbb => 1 nbb/sub/q.nbb');
    end;

    local procedure Expected7(var L: List of [Text])
    begin
        L.Add('lrc/* => lrc/dup.lrc,lrc/m/n/dup.lrc,lrc/m/n/xa.b.lrc,lrc/m/dXup.lrc,lrc/m/dup.lrc,lrc/a.b.lrc,lrc/m/a.b.lrc,');
        L.Add('*.yaml => nrs/sub/deep/f.yaml,nrs/sub/d.yaml,nrs/b.yaml,nrs/a.yaml,');
        L.Add('nbb/* => nbb/sub/q.nbb,nbb/sub/a b.nbb,nbb/z.nbb,');
        L.Add('*.nbb => nbb.v1/q.nbb,nbb/sub/q.nbb,nbb/sub/a b.nbb,nbb/z.nbb,');
        L.Add('*.lrc => lrc/dup.lrc,lrc/m/n/dup.lrc,lrc/m/n/xa.b.lrc,lrc/m/dXup.lrc,lrc/m/dup.lrc,lrc/a.b.lrc,lrc/m/a.b.lrc,');
    end;

    local procedure Expected8(var L: List of [Text])
    begin
        L.Add('j/j01.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j02.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j03.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j04.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j05.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j06.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
    end;

    local procedure Expected9(var L: List of [Text])
    begin
        L.Add('j/j07.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j08.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j09.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j10.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j11.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j12.json => ok(keys=1) / ok(keys=1) / ');
    end;

    local procedure Expected10(var L: List of [Text])
    begin
        L.Add('j/j13.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j14.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j15.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j16.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
        L.Add('j/j17.json => E InvalidJsonData The data does not represent a valid JSON token. / E InvalidJsonData The data does not represent a valid JSON token. / ');
    end;
}
