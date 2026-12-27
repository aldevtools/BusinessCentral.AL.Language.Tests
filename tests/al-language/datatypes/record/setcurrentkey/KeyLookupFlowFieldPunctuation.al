// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setcurrentkey-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021); own tables 73461, 73462, 73463 and 73464, test codeunits 73465 and 73466
// local object: the CalcFormula definitions and the field types are what the tests measure.
// Probe (al-runner issues 10555 and 12228): in which order does SetCurrentKey on a Lookup FlowField put Code and Text values that hold
//   punctuation, digits, mixed case and non-ASCII letters?
// Area: per type Code[20] and Text[50], the order of FindSet ascending and descending for (a) a stored field in a secondary key,
//   (b) a lookup FlowField first in the key, (c) the lookup after an Integer field, and (d) rows whose lookup values are all equal, so
//   the Code primary key decides. Each of (a) to (c) also with SetRange on a value with punctuation and SetFilter with a range over
//   punctuation. Text also has lower and mixed case values and a SetRange on a lower case value.
// Measured: (b) and (c) give the same list as (a) for both types, and (d) gives the order of a Code key.
// BC versions: 27.5, 28.5 and 29.0 by CI

table 73461 "REC KLP Code Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; V; Code[20]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; V) { }
    }
}

table 73462 "REC KLP Code Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
        field(2; "Src No."; Integer) { }
        field(3; Grp; Integer) { }
        field(10; V; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC KLP Code Src".V where("No." = field("Src No.")));
            Editable = false;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 73463 "REC KLP Text Src"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; V; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(K2; V) { }
    }
}

table 73464 "REC KLP Text Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[20]) { }
        field(2; "Src No."; Integer) { }
        field(3; Grp; Integer) { }
        field(10; V; Text[50])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC KLP Text Src".V where("No." = field("Src No.")));
            Editable = false;
        }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 73465 "REC KLP Code Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Values: List of [Text];

    local procedure Init()
    var
        S: Record "REC KLP Code Src";
        L: Record "REC KLP Code Line";
    begin
        S.DeleteAll();
        L.DeleteAll();
        Clear(Values);
        Values.Add('A-1');
        Values.Add('A_1');
        Values.Add('A.1');
        Values.Add('A/1');
        Values.Add('A1');
        Values.Add('A10');
        Values.Add('A2');
        Values.Add('AB');
        Values.Add('A B');
        Values.Add('''A');
        Values.Add('10');
        Values.Add('9');
        Values.Add('Ä1');
        Values.Add('AE1');
        Values.Add('ß');
        Values.Add('');
    end;

    local procedure Seed()
    var
        S: Record "REC KLP Code Src";
        L: Record "REC KLP Code Line";
        i: Integer;
    begin
        Init();
        for i := 1 to Values.Count() do begin
            S."No." := i;
            S.V := CopyStr(Values.Get(i), 1, MaxStrLen(S.V));
            S.Insert();
            L.Id := 'L' + Format(100 + i);
            L."Src No." := i;
            L.Grp := 1;
            L.Insert();
        end;
    end;

    local procedure SeedTies()
    var
        S: Record "REC KLP Code Src";
        L: Record "REC KLP Code Line";
        i: Integer;
    begin
        Init();
        S."No." := 1;
        S.V := 'SAME';
        S.Insert();
        for i := 1 to Values.Count() do begin
            L.Id := CopyStr(Values.Get(i), 1, MaxStrLen(L.Id));
            L."Src No." := 1;
            L.Grp := 1;
            L.Insert();
        end;
    end;

    local procedure KeyOrder(): Text
    begin
        exit('asc=[][10][9][''A][A B][A.1][A/1][A_1][A1][A-1][Ä1][A10][A2][AB][AE1][ß] desc=[ß][AE1][AB][A2][A10][Ä1][A-1][A1][A_1][A/1][A.1][A B][''A][9][10][]');
    end;

    local procedure OneValue(): Text
    begin
        exit('asc=[A_1] desc=[A_1]');
    end;

    local procedure NoRow(): Text
    begin
        exit('asc= desc=');
    end;

    local procedure DotToAB(): Text
    begin
        exit('asc=[A.1][A/1][A_1][A1][A-1][Ä1][A10][A2][AB] desc=[AB][A2][A10][Ä1][A-1][A1][A_1][A/1][A.1]');
    end;

    local procedure ApplyFilter(var S: Record "REC KLP Code Src"; FilterNo: Integer)
    begin
        case FilterNo of
            1:
                S.SetRange(V, 'A_1');
            2:
                S.SetFilter(V, '%1..%2', 'A-1', 'A_1');
            3:
                S.SetFilter(V, '%1..%2', 'A.1', 'AB');
        end;
    end;

    local procedure ApplyLineFilter(var L: Record "REC KLP Code Line"; FilterNo: Integer)
    begin
        case FilterNo of
            1:
                L.SetRange(V, 'A_1');
            2:
                L.SetFilter(V, '%1..%2', 'A-1', 'A_1');
            3:
                L.SetFilter(V, '%1..%2', 'A.1', 'AB');
        end;
    end;

    local procedure ReadSrc(FilterNo: Integer; Asc: Boolean) R: Text
    var
        S: Record "REC KLP Code Src";
    begin
        S.SetCurrentKey(V);
        S.Ascending(Asc);
        ApplyFilter(S, FilterNo);
        if S.FindSet() then
            repeat
                R += '[' + S.V + ']';
            until S.Next() = 0;
    end;

    local procedure ReadLine(FilterNo: Integer; Asc: Boolean; Second: Boolean) R: Text
    var
        L: Record "REC KLP Code Line";
    begin
        if Second then
            L.SetCurrentKey(Grp, V)
        else
            L.SetCurrentKey(V);
        L.Ascending(Asc);
        ApplyLineFilter(L, FilterNo);
        L.SetAutoCalcFields(V);
        if L.FindSet() then
            repeat
                R += '[' + L.V + ']';
            until L.Next() = 0;
    end;

    local procedure ReadTies(KeyNo: Integer; Asc: Boolean) R: Text
    var
        L: Record "REC KLP Code Line";
    begin
        case KeyNo of
            1:
                L.SetCurrentKey(V);
            2:
                L.SetCurrentKey(Grp, V);
        end;
        L.Ascending(Asc);
        if L.FindSet() then
            repeat
                R += '[' + L.Id + ']';
            until L.Next() = 0;
    end;

    local procedure Stored(FilterNo: Integer): Text
    begin
        Seed();
        exit('asc=' + ReadSrc(FilterNo, true) + ' desc=' + ReadSrc(FilterNo, false));
    end;

    local procedure Lookup(FilterNo: Integer; Second: Boolean): Text
    begin
        Seed();
        exit('asc=' + ReadLine(FilterNo, true, Second) + ' desc=' + ReadLine(FilterNo, false, Second));
    end;

    local procedure Ties(KeyNo: Integer): Text
    begin
        SeedTies();
        exit('asc=' + ReadTies(KeyNo, true) + ' desc=' + ReadTies(KeyNo, false));
    end;

    [Test]
    procedure CodeStoredKey_Punctuation_Order()
    begin
        Assert.AreEqual(KeyOrder(), Stored(0), 'stored Code field in a secondary key');
    end;

    [Test]
    procedure CodeLookupFirst_Punctuation_Order()
    begin
        Assert.AreEqual(KeyOrder(), Lookup(0, false), 'Code lookup first in the key');
    end;

    [Test]
    procedure CodeLookupSecond_Punctuation_Order()
    begin
        Assert.AreEqual(KeyOrder(), Lookup(0, true), 'Code lookup after an Integer field');
    end;

    [Test]
    procedure CodePrimaryKey_Punctuation_Order()
    begin
        Assert.AreEqual(KeyOrder(), Ties(0), 'Code primary key');
    end;

    [Test]
    procedure CodeLookupFirst_EqualValues_PrimaryKeyOrder()
    begin
        Assert.AreEqual(KeyOrder(), Ties(1), 'equal Code lookup values, lookup first');
    end;

    [Test]
    procedure CodeLookupSecond_EqualValues_PrimaryKeyOrder()
    begin
        Assert.AreEqual(KeyOrder(), Ties(2), 'equal Code lookup values, lookup after an Integer field');
    end;

    [Test]
    procedure CodeStoredKey_RangeOnOneValue()
    begin
        Assert.AreEqual(OneValue(), Stored(1), 'SetRange on a stored Code value');
    end;

    [Test]
    procedure CodeLookupFirst_RangeOnOneValue()
    begin
        Assert.AreEqual(OneValue(), Lookup(1, false), 'SetRange on a Code lookup first in the key');
    end;

    [Test]
    procedure CodeLookupSecond_RangeOnOneValue()
    begin
        Assert.AreEqual(OneValue(), Lookup(1, true), 'SetRange on a Code lookup after an Integer field');
    end;

    [Test]
    procedure CodeStoredKey_FilterDashToUnderscore()
    begin
        Assert.AreEqual(NoRow(), Stored(2), 'range A-1..A_1 on a stored Code field');
    end;

    [Test]
    procedure CodeLookupFirst_FilterDashToUnderscore()
    begin
        Assert.AreEqual(NoRow(), Lookup(2, false), 'range A-1..A_1 on a Code lookup first in the key');
    end;

    [Test]
    procedure CodeLookupSecond_FilterDashToUnderscore()
    begin
        Assert.AreEqual(NoRow(), Lookup(2, true), 'range A-1..A_1 on a Code lookup after an Integer field');
    end;

    [Test]
    procedure CodeStoredKey_FilterDotToAB()
    begin
        Assert.AreEqual(DotToAB(), Stored(3), 'range A.1..AB on a stored Code field');
    end;

    [Test]
    procedure CodeLookupFirst_FilterDotToAB()
    begin
        Assert.AreEqual(DotToAB(), Lookup(3, false), 'range A.1..AB on a Code lookup first in the key');
    end;

    [Test]
    procedure CodeLookupSecond_FilterDotToAB()
    begin
        Assert.AreEqual(DotToAB(), Lookup(3, true), 'range A.1..AB on a Code lookup after an Integer field');
    end;
}

codeunit 73466 "REC KLP Text Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Values: List of [Text];

    local procedure Init()
    var
        S: Record "REC KLP Text Src";
        L: Record "REC KLP Text Line";
    begin
        S.DeleteAll();
        L.DeleteAll();
        Clear(Values);
        // Lower and mixed case go in first, so that a tie by primary key can be told from a case rule.
        Values.Add('a-1');
        Values.Add('a_1');
        Values.Add('a.1');
        Values.Add('a/1');
        Values.Add('a1');
        Values.Add('ab');
        Values.Add('a b');
        Values.Add('''a');
        Values.Add('ä1');
        Values.Add('ae1');
        Values.Add('A-1');
        Values.Add('A_1');
        Values.Add('A.1');
        Values.Add('A/1');
        Values.Add('A1');
        Values.Add('A10');
        Values.Add('A2');
        Values.Add('AB');
        Values.Add('A B');
        Values.Add('''A');
        Values.Add('10');
        Values.Add('9');
        Values.Add('Ä1');
        Values.Add('AE1');
        Values.Add('ß');
        Values.Add('');
        Values.Add('Ab');
        Values.Add('aB');
        Values.Add('a10');
        Values.Add('a2');
    end;

    local procedure Seed()
    var
        S: Record "REC KLP Text Src";
        L: Record "REC KLP Text Line";
        i: Integer;
    begin
        Init();
        for i := 1 to Values.Count() do begin
            S."No." := i;
            S.V := CopyStr(Values.Get(i), 1, MaxStrLen(S.V));
            S.Insert();
            L.Id := 'L' + Format(100 + i);
            L."Src No." := i;
            L.Grp := 1;
            L.Insert();
        end;
    end;

    local procedure SeedTies()
    var
        S: Record "REC KLP Text Src";
        L: Record "REC KLP Text Line";
        Ids: List of [Text];
        Id: Text;
    begin
        Init();
        S."No." := 1;
        S.V := 'Same';
        S.Insert();
        Ids.Add('A-1');
        Ids.Add('A_1');
        Ids.Add('A.1');
        Ids.Add('A/1');
        Ids.Add('A1');
        Ids.Add('A10');
        Ids.Add('A2');
        Ids.Add('AB');
        Ids.Add('A B');
        Ids.Add('''A');
        Ids.Add('10');
        Ids.Add('9');
        Ids.Add('Ä1');
        Ids.Add('AE1');
        Ids.Add('ß');
        Ids.Add('');
        foreach Id in Ids do begin
            L.Id := CopyStr(Id, 1, MaxStrLen(L.Id));
            L."Src No." := 1;
            L.Grp := 1;
            L.Insert();
        end;
    end;

    local procedure TextOrder(): Text
    begin
        exit('asc=[][10][9][''a][''A][a b][A B][a.1][A.1][a/1][A/1][a_1][A_1][a1][a-1][A1][A-1][ä1][Ä1][a10][A10][a2][A2][ab][aB][Ab][AB][ae1][AE1][ß] desc=[ß][AE1][ae1][AB][Ab][aB][ab][A2][a2][A10][a10][Ä1][ä1][A-1][A1][a-1][a1][A_1][a_1][A/1][a/1][A.1][a.1][A B][a b][''A][''a][9][10][]');
    end;

    local procedure CodeKeyOrder(): Text
    begin
        exit('asc=[][10][9][''A][A B][A.1][A/1][A_1][A1][A-1][Ä1][A10][A2][AB][AE1][ß] desc=[ß][AE1][AB][A2][A10][Ä1][A-1][A1][A_1][A/1][A.1][A B][''A][9][10][]');
    end;

    local procedure OneValue(): Text
    begin
        exit('asc=[A_1] desc=[A_1]');
    end;

    local procedure NoRow(): Text
    begin
        exit('asc= desc=');
    end;

    local procedure DotToAB(): Text
    begin
        exit('asc=[A.1][a/1][A/1][a_1][A_1][a1][a-1][A1][A-1][ä1][Ä1][a10][A10][a2][A2][ab][aB][Ab][AB] desc=[AB][Ab][aB][ab][A2][a2][A10][a10][Ä1][ä1][A-1][A1][a-1][a1][A_1][a_1][A/1][a/1][A.1]');
    end;

    local procedure LowerCaseValue(): Text
    begin
        exit('asc=[ab] desc=[ab]');
    end;

    local procedure ApplyFilter(var S: Record "REC KLP Text Src"; FilterNo: Integer)
    begin
        case FilterNo of
            1:
                S.SetRange(V, 'A_1');
            2:
                S.SetFilter(V, '%1..%2', 'A-1', 'A_1');
            3:
                S.SetFilter(V, '%1..%2', 'A.1', 'AB');
            4:
                S.SetRange(V, 'ab');
        end;
    end;

    local procedure ApplyLineFilter(var L: Record "REC KLP Text Line"; FilterNo: Integer)
    begin
        case FilterNo of
            1:
                L.SetRange(V, 'A_1');
            2:
                L.SetFilter(V, '%1..%2', 'A-1', 'A_1');
            3:
                L.SetFilter(V, '%1..%2', 'A.1', 'AB');
            4:
                L.SetRange(V, 'ab');
        end;
    end;

    local procedure ReadSrc(FilterNo: Integer; Asc: Boolean) R: Text
    var
        S: Record "REC KLP Text Src";
    begin
        S.SetCurrentKey(V);
        S.Ascending(Asc);
        ApplyFilter(S, FilterNo);
        if S.FindSet() then
            repeat
                R += '[' + S.V + ']';
            until S.Next() = 0;
    end;

    local procedure ReadLine(FilterNo: Integer; Asc: Boolean; Second: Boolean) R: Text
    var
        L: Record "REC KLP Text Line";
    begin
        if Second then
            L.SetCurrentKey(Grp, V)
        else
            L.SetCurrentKey(V);
        L.Ascending(Asc);
        ApplyLineFilter(L, FilterNo);
        L.SetAutoCalcFields(V);
        if L.FindSet() then
            repeat
                R += '[' + L.V + ']';
            until L.Next() = 0;
    end;

    local procedure ReadTies(KeyNo: Integer; Asc: Boolean) R: Text
    var
        L: Record "REC KLP Text Line";
    begin
        case KeyNo of
            1:
                L.SetCurrentKey(V);
            2:
                L.SetCurrentKey(Grp, V);
        end;
        L.Ascending(Asc);
        if L.FindSet() then
            repeat
                R += '[' + L.Id + ']';
            until L.Next() = 0;
    end;

    local procedure Stored(FilterNo: Integer): Text
    begin
        Seed();
        exit('asc=' + ReadSrc(FilterNo, true) + ' desc=' + ReadSrc(FilterNo, false));
    end;

    local procedure Lookup(FilterNo: Integer; Second: Boolean): Text
    begin
        Seed();
        exit('asc=' + ReadLine(FilterNo, true, Second) + ' desc=' + ReadLine(FilterNo, false, Second));
    end;

    local procedure Ties(KeyNo: Integer): Text
    begin
        SeedTies();
        exit('asc=' + ReadTies(KeyNo, true) + ' desc=' + ReadTies(KeyNo, false));
    end;

    [Test]
    procedure TextStoredKey_Punctuation_Order()
    begin
        Assert.AreEqual(TextOrder(), Stored(0), 'stored Text field in a secondary key');
    end;

    [Test]
    procedure TextLookupFirst_Punctuation_Order()
    begin
        Assert.AreEqual(TextOrder(), Lookup(0, false), 'Text lookup first in the key');
    end;

    [Test]
    procedure TextLookupSecond_Punctuation_Order()
    begin
        Assert.AreEqual(TextOrder(), Lookup(0, true), 'Text lookup after an Integer field');
    end;

    [Test]
    procedure TextLookupFirst_EqualValues_PrimaryKeyOrder()
    begin
        Assert.AreEqual(CodeKeyOrder(), Ties(1), 'equal Text lookup values, lookup first');
    end;

    [Test]
    procedure TextLookupSecond_EqualValues_PrimaryKeyOrder()
    begin
        Assert.AreEqual(CodeKeyOrder(), Ties(2), 'equal Text lookup values, lookup after an Integer field');
    end;

    [Test]
    procedure TextStoredKey_RangeOnOneValue()
    begin
        Assert.AreEqual(OneValue(), Stored(1), 'SetRange on a stored Text value');
    end;

    [Test]
    procedure TextLookupFirst_RangeOnOneValue()
    begin
        Assert.AreEqual(OneValue(), Lookup(1, false), 'SetRange on a Text lookup first in the key');
    end;

    [Test]
    procedure TextLookupSecond_RangeOnOneValue()
    begin
        Assert.AreEqual(OneValue(), Lookup(1, true), 'SetRange on a Text lookup after an Integer field');
    end;

    [Test]
    procedure TextStoredKey_FilterDashToUnderscore()
    begin
        Assert.AreEqual(NoRow(), Stored(2), 'range A-1..A_1 on a stored Text field');
    end;

    [Test]
    procedure TextLookupFirst_FilterDashToUnderscore()
    begin
        Assert.AreEqual(NoRow(), Lookup(2, false), 'range A-1..A_1 on a Text lookup first in the key');
    end;

    [Test]
    procedure TextLookupSecond_FilterDashToUnderscore()
    begin
        Assert.AreEqual(NoRow(), Lookup(2, true), 'range A-1..A_1 on a Text lookup after an Integer field');
    end;

    [Test]
    procedure TextStoredKey_FilterDotToAB()
    begin
        Assert.AreEqual(DotToAB(), Stored(3), 'range A.1..AB on a stored Text field');
    end;

    [Test]
    procedure TextLookupFirst_FilterDotToAB()
    begin
        Assert.AreEqual(DotToAB(), Lookup(3, false), 'range A.1..AB on a Text lookup first in the key');
    end;

    [Test]
    procedure TextLookupSecond_FilterDotToAB()
    begin
        Assert.AreEqual(DotToAB(), Lookup(3, true), 'range A.1..AB on a Text lookup after an Integer field');
    end;

    [Test]
    procedure TextStoredKey_RangeOnLowerCaseValue()
    begin
        Assert.AreEqual(LowerCaseValue(), Stored(4), 'SetRange ab on a stored Text field');
    end;

    [Test]
    procedure TextLookupFirst_RangeOnLowerCaseValue()
    begin
        Assert.AreEqual(LowerCaseValue(), Lookup(4, false), 'SetRange ab on a Text lookup first in the key');
    end;

    [Test]
    procedure TextLookupSecond_RangeOnLowerCaseValue()
    begin
        Assert.AreEqual(LowerCaseValue(), Lookup(4, true), 'SetRange ab on a Text lookup after an Integer field');
    end;
}
